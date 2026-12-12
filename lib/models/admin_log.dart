import 'package:cloud_firestore/cloud_firestore.dart';

/// admin_logs/{id}: moderatör/admin işlem kaydı. Değiştirilemez.
class AdminLog {
  AdminLog({
    required this.id,
    required this.actorId,
    required this.actorRole,
    required this.action,
    required this.targetType,
    required this.targetId,
    required this.details,
    this.createdAt,
  });

  final String id;
  final String actorId;
  final String actorRole;
  final String action;
  final String targetType;
  final String targetId;
  final String details;
  final DateTime? createdAt;

  /// Ekranda gösterilecek Türkçe işlem adı.
  String get actionLabel => switch (action) {
        'role_change' => 'Rol değiştirildi',
        'ban' => 'Kullanıcı askıya alındı',
        'unban' => 'Askı kaldırıldı',
        'hide_listing' => 'İlan gizlendi',
        'unhide_listing' => 'İlan tekrar gösterildi',
        'report_resolve' => 'Şikâyet çözüldü',
        'report_dismiss' => 'Şikâyet reddedildi',
        'dispute_review' => 'Uyuşmazlık incelemeye alındı',
        'dispute_refund' => 'Uyuşmazlık: kredi iade edildi',
        'dispute_transfer' => 'Uyuşmazlık: kredi aktarıldı',
        'category_save' => 'Kategori kaydedildi',
        'skill_save' => 'Beceri kaydedildi',
        'catalog_seed' => 'Örnek katalog yüklendi',
        _ => action,
      };

  factory AdminLog.fromMap(String id, Map<String, dynamic> map) {
    return AdminLog(
      id: id,
      actorId: map['actorId'] as String? ?? '',
      actorRole: map['actorRole'] as String? ?? '',
      action: map['action'] as String? ?? '',
      targetType: map['targetType'] as String? ?? '',
      targetId: map['targetId'] as String? ?? '',
      details: map['details'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
