import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/default_catalog.dart';
import '../core/constants/firestore_collections.dart';
import '../models/skill.dart';
import '../models/skill_category.dart';
import '../models/user_skill.dart';
import 'firebase_error_mapper.dart';

/// categories, skills, user_skills ve katalog değişikliklerinin admin_logs kaydı.
class CatalogService {
  CatalogService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection(FirestoreCollections.categories);
  CollectionReference<Map<String, dynamic>> get _skills =>
      _db.collection(FirestoreCollections.skills);
  CollectionReference<Map<String, dynamic>> get _userSkills =>
      _db.collection(FirestoreCollections.userSkills);
  CollectionReference<Map<String, dynamic>> get _adminLogs =>
      _db.collection(FirestoreCollections.adminLogs);

  // ---------- Okuma ----------

  Stream<List<SkillCategory>> watchCategories() {
    return _categories.orderBy('order').snapshots().map((snap) => snap.docs
        .map((d) => SkillCategory.fromMap(d.id, d.data()))
        .toList());
  }

  // Bileşik indeks gerekmesin diye sıralama istemcide
  Stream<List<Skill>> watchSkills() {
    return _skills.snapshots().map((snap) {
      final list = snap.docs.map((d) => Skill.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  Stream<List<UserSkill>> watchUserSkills(String uid) {
    return _userSkills.where('uid', isEqualTo: uid).snapshots().map((snap) {
      final list =
          snap.docs.map((d) => UserSkill.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => a.skillName.compareTo(b.skillName));
      return list;
    });
  }

  // ---------- Admin: katalog ----------

  Map<String, dynamic> _log({
    required String actorId,
    required String action,
    required String targetType,
    required String targetId,
    required String details,
  }) {
    return {
      'actorId': actorId,
      'actorRole': 'admin',
      'action': action,
      'targetType': targetType,
      'targetId': targetId,
      'details': details,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// id null → yeni kategori. Kayıt + admin_logs aynı batch'te.
  Future<void> saveCategory({
    String? id,
    required String name,
    required String icon,
    required int order,
    required bool isActive,
    required String actorId,
  }) async {
    try {
      final batch = _db.batch();
      final ref = id == null ? _categories.doc() : _categories.doc(id);
      final data = {
        'name': name.trim(),
        'icon': icon,
        'order': order,
        'isActive': isActive,
      };
      if (id == null) {
        batch.set(ref, {...data, 'createdAt': FieldValue.serverTimestamp()});
      } else {
        batch.update(ref, data);
      }
      batch.set(
        _adminLogs.doc(),
        _log(
          actorId: actorId,
          action: 'category_save',
          targetType: 'category',
          targetId: ref.id,
          details: '${id == null ? 'Eklendi' : 'Güncellendi'}: ${name.trim()}'
              '${isActive ? '' : ' (pasif)'}',
        ),
      );
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> saveSkill({
    String? id,
    required String name,
    required String categoryId,
    required bool isActive,
    required String actorId,
  }) async {
    try {
      final batch = _db.batch();
      final ref = id == null ? _skills.doc() : _skills.doc(id);
      final data = {
        'name': name.trim(),
        'categoryId': categoryId,
        'isActive': isActive,
      };
      if (id == null) {
        batch.set(ref, {...data, 'createdAt': FieldValue.serverTimestamp()});
      } else {
        batch.update(ref, data);
      }
      batch.set(
        _adminLogs.doc(),
        _log(
          actorId: actorId,
          action: 'skill_save',
          targetType: 'skill',
          targetId: ref.id,
          details: '${id == null ? 'Eklendi' : 'Güncellendi'}: ${name.trim()}'
              '${isActive ? '' : ' (pasif)'}',
        ),
      );
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Boş veritabanına örnek kategori + becerileri yükler.
  /// Rules'taki get() sınırına takılmamak için her kategori ayrı batch.
  Future<void> seedDefaults(String actorId) async {
    try {
      for (var i = 0; i < defaultCatalog.length; i++) {
        final item = defaultCatalog[i];
        final batch = _db.batch();
        final categoryRef = _categories.doc();
        batch.set(categoryRef, {
          'name': item.name,
          'icon': item.icon,
          'order': i + 1,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
        for (final skillName in skillsWithOther(item)) {
          batch.set(_skills.doc(), {
            'name': skillName,
            'categoryId': categoryRef.id,
            'isActive': true,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
      await _adminLogs.add(_log(
        actorId: actorId,
        action: 'catalog_seed',
        targetType: 'catalog',
        targetId: '-',
        details: 'Örnek katalog yüklendi (${defaultCatalog.length} kategori)',
      ));
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Mevcut kataloğu yeni listeye göre günceller (silmeden):
  /// - Kategori adı (ya da eski adı, aliases) eşleşirse ad/ikon/sıra güncellenir,
  ///   yoksa yeni kategori açılır.
  /// - Beceri adı herhangi bir kategoride varsa yeni kategorisine taşınır,
  ///   yoksa eklenir.
  /// - Listede olmayan eski kategoriler pasif yapılır (eski ilanlar bozulmaz).
  /// Dönen değer: (eklenen kategori, eklenen beceri).
  Future<(int, int)> upgradeCatalog(String actorId) async {
    try {
      final catSnap = await _categories.get();
      final skillSnap = await _skills.get();
      String key(String s) => s.trim().toLowerCase();
      final catsByName = {for (final d in catSnap.docs) key('${d.data()['name']}'): d.reference};
      final skillsByName = {for (final d in skillSnap.docs) key('${d.data()['name']}'): d};
      final usedCategoryIds = <String>{};
      var addedCats = 0;
      var addedSkills = 0;

      for (var i = 0; i < defaultCatalog.length; i++) {
        final item = defaultCatalog[i];
        final batch = _db.batch();
        DocumentReference<Map<String, dynamic>>? ref = catsByName[key(item.name)];
        for (final alias in item.aliases) {
          ref ??= catsByName[key(alias)];
        }
        if (ref == null) {
          ref = _categories.doc();
          batch.set(ref, {
            'name': item.name,
            'icon': item.icon,
            'order': i + 1,
            'isActive': true,
            'createdAt': FieldValue.serverTimestamp(),
          });
          addedCats++;
        } else {
          batch.update(ref, {
            'name': item.name,
            'icon': item.icon,
            'order': i + 1,
            'isActive': true,
          });
        }
        usedCategoryIds.add(ref.id);
        for (final skillName in skillsWithOther(item)) {
          final existing = skillsByName[key(skillName)];
          if (existing == null) {
            final skillRef = _skills.doc();
            batch.set(skillRef, {
              'name': skillName,
              'categoryId': ref.id,
              'isActive': true,
              'createdAt': FieldValue.serverTimestamp(),
            });
            addedSkills++;
          } else if (existing.data()['categoryId'] != ref.id ||
              existing.data()['isActive'] != true) {
            batch.update(existing.reference, {'categoryId': ref.id, 'isActive': true});
          }
        }
        await batch.commit();
      }

      // Yeni listede karşılığı olmayan eski kategoriler pasif
      final leftovers = catSnap.docs.where((d) => !usedCategoryIds.contains(d.id)).toList();
      if (leftovers.isNotEmpty) {
        final batch = _db.batch();
        for (final d in leftovers) {
          batch.update(d.reference, {'isActive': false});
        }
        await batch.commit();
      }

      await _adminLogs.add(_log(
        actorId: actorId,
        action: 'catalog_seed',
        targetType: 'catalog',
        targetId: '-',
        details: 'Katalog güncellendi: $addedCats yeni kategori, $addedSkills yeni beceri',
      ));
      return (addedCats, addedSkills);
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // ---------- Kullanıcı becerileri ----------

  Future<void> addUserSkill({
    required String uid,
    required Skill skill,
    required int level,
  }) async {
    try {
      await _userSkills.doc(UserSkill.docId(uid, skill.id)).set({
        'uid': uid,
        'skillId': skill.id,
        'skillName': skill.name,
        'categoryId': skill.categoryId,
        'level': level,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> updateUserSkillLevel(String userSkillId, int level) async {
    try {
      await _userSkills.doc(userSkillId).update({'level': level});
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> removeUserSkill(String userSkillId) async {
    try {
      await _userSkills.doc(userSkillId).delete();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
