import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/skill.dart';
import '../models/skill_category.dart';
import '../services/catalog_service.dart';

/// Kategori + beceri önbelleği (canlı) ve admin katalog işlemleri.
class CatalogProvider extends ChangeNotifier {
  CatalogProvider(this._service);

  final CatalogService _service;
  StreamSubscription<List<SkillCategory>>? _categorySub;
  StreamSubscription<List<Skill>>? _skillSub;
  bool _active = false;
  bool _disposed = false;

  List<SkillCategory> _categories = const [];
  List<Skill> _skills = const [];
  bool _isLoading = false;
  bool _isBusy = false;
  String? _errorMessage;

  List<SkillCategory> get categories => _categories;
  List<Skill> get skills => _skills;
  bool get isLoading => _isLoading;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  List<SkillCategory> get activeCategories =>
      _categories.where((c) => c.isActive).toList();

  /// Kategorinin becerileri; "Diğer ..." seçenekleri listenin sonunda.
  List<Skill> skillsOf(String? categoryId, {bool onlyActive = true}) {
    final list = _skills
        .where((s) => s.categoryId == categoryId && (!onlyActive || s.isActive))
        .toList();
    final others = list.where((s) => s.name.startsWith('Diğer')).toList();
    return [...list.where((s) => !s.name.startsWith('Diğer')), ...others];
  }

  SkillCategory? categoryById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Skill? skillById(String id) {
    for (final s in _skills) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Oturum hazırken dinler, çıkışta bırakır (ProxyProvider'dan çağrılır).
  void bind(bool active) {
    if (active == _active) return;
    _active = active;
    _categorySub?.cancel();
    _skillSub?.cancel();
    _categories = const [];
    _skills = const [];
    _errorMessage = null;
    _isLoading = active;
    if (!active) {
      scheduleMicrotask(_safeNotify);
      return;
    }
    _categorySub = _service.watchCategories().listen((list) {
      _categories = list;
      _isLoading = false;
      _safeNotify();
    }, onError: _onError);
    _skillSub = _service.watchSkills().listen((list) {
      _skills = list;
      _safeNotify();
    }, onError: _onError);
  }

  void _onError(Object error) {
    debugPrint('Katalog dinlenemedi: $error');
    _isLoading = false;
    _errorMessage = 'Kategoriler yüklenemedi.';
    _safeNotify();
  }

  Future<bool> saveCategory({
    String? id,
    required String name,
    required String icon,
    required int order,
    required bool isActive,
    required String actorId,
  }) {
    return _run(() => _service.saveCategory(
          id: id,
          name: name,
          icon: icon,
          order: order,
          isActive: isActive,
          actorId: actorId,
        ));
  }

  Future<bool> saveSkill({
    String? id,
    required String name,
    required String categoryId,
    required bool isActive,
    required String actorId,
  }) {
    return _run(() => _service.saveSkill(
          id: id,
          name: name,
          categoryId: categoryId,
          isActive: isActive,
          actorId: actorId,
        ));
  }

  Future<bool> seedDefaults(String actorId) {
    return _run(() => _service.seedDefaults(actorId));
  }

  /// Kataloğu yeni geniş listeye göre günceller. Başarılıysa
  /// (eklenen kategori, eklenen beceri), değilse null.
  Future<(int, int)?> upgradeCatalog(String actorId) async {
    (int, int)? result;
    final ok = await _run(() async {
      result = await _service.upgradeCatalog(actorId);
    });
    return ok ? result : null;
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    _safeNotify();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isBusy = false;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _categorySub?.cancel();
    _skillSub?.cancel();
    super.dispose();
  }
}
