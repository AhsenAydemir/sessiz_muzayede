import 'package:flutter/foundation.dart';

import '../core/constants/app_enums.dart';
import '../core/utils/app_exception.dart';
import '../models/admin_log.dart';
import '../models/app_user.dart';
import '../services/admin_service.dart';

/// Admin paneli: kullanıcılar, istatistikler, işlem kayıtları.
class AdminProvider extends ChangeNotifier {
  AdminProvider(this._service);

  final AdminService _service;

  bool _isBusy = false;
  String? _errorMessage;

  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Stream<List<AppUser>> watchUsers() => _service.watchUsers();
  Stream<List<AdminLog>> watchLogs() => _service.watchLogs();

  /// İstatistikler; hata AppException olarak fırlar (FutureBuilder yakalar).
  Future<AdminStats> fetchStats() => _service.fetchStats();

  Future<bool> updateUser({
    required AppUser user,
    required UserRole role,
    required bool isBanned,
    required String adminId,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _service.updateUser(
          user: user, role: role, isBanned: isBanned, adminId: adminId);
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
