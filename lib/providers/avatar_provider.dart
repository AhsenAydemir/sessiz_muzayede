import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../core/utils/app_exception.dart';
import '../services/avatar_service.dart';

/// Profil fotoğraflarının önbelleği. Her kullanıcının fotoğrafı bir kez
/// okunur; UserAvatar uid verilirse buradan fotoğrafı gösterir.
class AvatarProvider extends ChangeNotifier {
  AvatarProvider(this._service);

  final AvatarService _service;
  final Map<String, Uint8List?> _cache = {};
  final Set<String> _loading = {};
  bool _isBusy = false;

  bool get isBusy => _isBusy;

  /// Önbellekte varsa fotoğraf; yoksa yüklemeyi başlatır ve null döner.
  Uint8List? photoOf(String uid) {
    if (uid.isEmpty) return null;
    if (_cache.containsKey(uid)) return _cache[uid];
    if (!_loading.contains(uid)) {
      _loading.add(uid);
      _service.fetch(uid).then((bytes) {
        _cache[uid] = bytes;
        _loading.remove(uid);
        notifyListeners();
      });
    }
    return null;
  }

  /// Galeriden seç ya da kamerayla çek (fromCamera), 800 px'e küçült
  /// (tam ekranda da net görünsün; kamera izni ekranda önceden istenir),
  /// kaydet. Hata mesajı ya da null döner. Kullanıcı vazgeçerse de null.
  Future<String?> pickAndSave(String uid, {bool fromCamera = false}) async {
    final file = await ImagePicker().pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 65,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > AvatarService.maxBytes) {
      return 'Fotoğraf çok büyük. Başka bir fotoğraf dene.';
    }
    return _guard(() async {
      await _service.save(uid, bytes);
      _cache[uid] = bytes;
    });
  }

  Future<String?> remove(String uid) => _guard(() async {
        await _service.remove(uid);
        _cache[uid] = null;
      });

  Future<String?> _guard(Future<void> Function() action) async {
    _isBusy = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on AppException catch (e) {
      return e.message;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
