import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_enums.dart';
import '../core/constants/firestore_collections.dart';
import '../models/admin_log.dart';
import '../models/app_user.dart';
import 'firebase_error_mapper.dart';

/// Admin: kullanıcı yönetimi, istatistikler, işlem kayıtları.
class AdminService {
  AdminService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String name) => _db.collection(name);

  Stream<List<AppUser>> watchUsers() {
    return _col(FirestoreCollections.users).snapshots().map((snap) {
      final list = snap.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
      return list;
    });
  }

  /// Rol ve askı durumu + admin_logs, tek batch.
  Future<void> updateUser({
    required AppUser user,
    required UserRole role,
    required bool isBanned,
    required String adminId,
  }) async {
    try {
      final batch = _db.batch();
      batch.update(_col(FirestoreCollections.users).doc(user.id), {
        'role': role.value,
        'isBanned': isBanned,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      void log(String action, String details) {
        batch.set(_col(FirestoreCollections.adminLogs).doc(), {
          'actorId': adminId,
          'actorRole': UserRole.admin.value,
          'action': action,
          'targetType': 'user',
          'targetId': user.id,
          'details': details,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (role != user.role) {
        log('role_change', '${user.displayName}: ${user.role.label} rolünden ${role.label} rolüne');
      }
      if (isBanned != user.isBanned) {
        log(isBanned ? 'ban' : 'unban', user.displayName);
      }
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Son 100 işlem kaydı (tek alanlı sıralama, indeks gerekmez).
  Stream<List<AdminLog>> watchLogs() {
    return _col(FirestoreCollections.adminLogs)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs.map((d) => AdminLog.fromMap(d.id, d.data())).toList());
  }

  /// İstatistikler: sayılar Firestore count() ile sunucuda hesaplanır
  /// (belgeler indirilmez); kredi toplamı cüzdanlardan istemcide. Her sayım ayrı denenir; biri hata verirse
  /// değeri null olur, hata errors listesine yazılır.
  Future<AdminStats> fetchStats() async {
    final errors = <String>[];

    Future<int?> count(String label, Query<Map<String, dynamic>> q) async {
      try {
        return (await q.count().get()).count ?? 0;
      } catch (e) {
        debugPrint('İstatistik hatası ($label): $e');
        errors.add('$label: ${_short(e)}');
        return null;
      }
    }

    final users = _col(FirestoreCollections.users);
    final listings = _col(FirestoreCollections.listings);
    final agreements = _col(FirestoreCollections.agreements);

    final results = await Future.wait<int?>([
      count('Kullanıcı', users),
      count('Askıdaki', users.where('isBanned', isEqualTo: true)),
      count('İlan', listings),
      count('Açık ilan', listings.where('status', isEqualTo: ListingStatus.open.value)),
      count('Anlaşma', agreements),
      count('Tamamlanan', agreements.where('status', isEqualTo: AgreementStatus.completed.value)),
      count('İptal', agreements.where('status', isEqualTo: AgreementStatus.cancelled.value)),
      count('Uyuşmazlık', agreements.where('status', isEqualTo: AgreementStatus.disputed.value)),
      count('Şikâyet', _col(FirestoreCollections.reports)
          .where('status', isEqualTo: ReportStatus.open.value)),
      count('Değerlendirme', _col(FirestoreCollections.reviews)),
    ]);

    int? balance;
    int? blocked;
    try {
      // sum() aggregate bu projede failed-precondition verdi; cüzdan sayısı
      // küçük olduğu için cüzdanlar okunup istemcide toplanır.
      final wallets = await _col(FirestoreCollections.wallets).get();
      balance = 0;
      blocked = 0;
      for (final d in wallets.docs) {
        balance = balance! + ((d.data()['balance'] as num?)?.toInt() ?? 0);
        blocked = blocked! + ((d.data()['blocked'] as num?)?.toInt() ?? 0);
      }
    } catch (e) {
      debugPrint('İstatistik hatası (Kredi toplamı): $e');
      errors.add('Kredi toplamı: ${_short(e)}');
    }

    return AdminStats(
      users: results[0],
      bannedUsers: results[1],
      listings: results[2],
      openListings: results[3],
      agreements: results[4],
      completedAgreements: results[5],
      cancelledAgreements: results[6],
      disputedAgreements: results[7],
      openReports: results[8],
      reviews: results[9],
      totalBalance: balance,
      totalBlocked: blocked,
      errors: errors,
    );
  }

  /// Hata mesajının ilk satırı (ekranda kısa göstermek için).
  static String _short(Object e) {
    final text = e is FirebaseException ? '${e.code} ${e.message ?? ''}' : '$e';
    final firstLine = text.split('\n').first;
    return firstLine.length > 160 ? '${firstLine.substring(0, 160)}...' : firstLine;
  }
}

/// Admin istatistik ekranının verisi. Alınamayan değer null.
class AdminStats {
  const AdminStats({
    required this.users,
    required this.bannedUsers,
    required this.listings,
    required this.openListings,
    required this.agreements,
    required this.completedAgreements,
    required this.cancelledAgreements,
    required this.disputedAgreements,
    required this.openReports,
    required this.reviews,
    required this.totalBalance,
    required this.totalBlocked,
    this.errors = const [],
  });

  final int? users;
  final int? bannedUsers;
  final int? listings;
  final int? openListings;
  final int? agreements;
  final int? completedAgreements;
  final int? cancelledAgreements;
  final int? disputedAgreements;
  final int? openReports;
  final int? reviews;
  final int? totalBalance;
  final int? totalBlocked;
  final List<String> errors;

  /// Devam eden = toplam − tamamlanan − iptal − uyuşmazlık.
  int? get ongoingAgreements {
    final parts = [agreements, completedAgreements, cancelledAgreements, disputedAgreements];
    if (parts.any((p) => p == null)) return null;
    return agreements! - completedAgreements! - cancelledAgreements! - disputedAgreements!;
  }
}
