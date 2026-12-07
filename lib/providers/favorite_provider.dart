import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/favorite.dart';
import '../models/listing.dart';
import '../services/listing_service.dart';

/// Giriş yapan kullanıcının favorileri (canlı). Kalp ikonları bunu dinler.
class FavoriteProvider extends ChangeNotifier {
  FavoriteProvider(this._service);

  final ListingService _service;
  StreamSubscription<List<Favorite>>? _sub;
  String? _uid;
  bool _disposed = false;

  List<Favorite> _favorites = const [];
  Set<String> _ids = const {};
  bool _isLoading = false;
  String? _errorMessage;

  List<Favorite> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool isFavorite(String listingId) => _ids.contains(listingId);

  /// ProxyProvider'dan çağrılır; build sırasında notify etmez.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _favorites = const [];
    _ids = const {};
    _isLoading = uid != null;
    if (uid == null) {
      scheduleMicrotask(_safeNotify);
      return;
    }
    _sub = _service.watchFavorites(uid).listen((list) {
      _favorites = list;
      _ids = list.map((f) => f.listingId).toSet();
      _isLoading = false;
      _safeNotify();
    }, onError: (Object error) {
      debugPrint('Favoriler dinlenemedi: $error');
      _isLoading = false;
      _errorMessage = 'Favoriler yüklenemedi.';
      _safeNotify();
    });
  }

  /// Ekliyse çıkarır, değilse ekler. Hata mesajı döner (başarıda null).
  Future<String?> toggle(Listing listing) async {
    final uid = _uid;
    if (uid == null) return 'Önce giriş yap.';
    try {
      if (isFavorite(listing.id)) {
        await _service.removeFavorite(uid, listing.id);
      } else {
        await _service.addFavorite(uid, listing);
      }
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  Future<String?> remove(String listingId) async {
    final uid = _uid;
    if (uid == null) return 'Önce giriş yap.';
    try {
      await _service.removeFavorite(uid, listingId);
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
