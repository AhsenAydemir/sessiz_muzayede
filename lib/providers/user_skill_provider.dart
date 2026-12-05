import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/skill.dart';
import '../models/user_skill.dart';
import '../services/catalog_service.dart';

/// Kullanıcının becerileri: listele, ekle, seviye değiştir, sil.
class UserSkillProvider extends ChangeNotifier {
  UserSkillProvider(this._service);

  final CatalogService _service;

  bool _isBusy = false;
  String? _errorMessage;

  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  // Ekran initState'te bir kez çağırır
  Stream<List<UserSkill>> watchSkillsOf(String uid) =>
      _service.watchUserSkills(uid);

  Future<bool> add(String uid, Skill skill, int level) =>
      _run(() => _service.addUserSkill(uid: uid, skill: skill, level: level));

  Future<bool> updateLevel(String userSkillId, int level) =>
      _run(() => _service.updateUserSkillLevel(userSkillId, level));

  Future<bool> remove(String userSkillId) =>
      _run(() => _service.removeUserSkill(userSkillId));

  Future<bool> _run(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
