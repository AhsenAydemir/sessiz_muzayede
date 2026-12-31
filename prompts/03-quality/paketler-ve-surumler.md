# Paketler ve sürümler

> **Kural:** Bu tabloda olmayan paket projeye eklenmez. Yeni paket gerekiyorsa önce buraya satır eklenir
> (ad, amaç, neden bu paket), sonra `flutter pub add` çalıştırılır, en son `tools/surumleri_yaz.ps1` ile
> aşağıdaki sürüm bloğu güncellenir ve kodda kullanılan sürümün bu blokla aynı olduğu kontrol edilir.

## Bağımlılıklar

| Paket | Amaç | Neden bu paket / not |
|---|---|---|
| `firebase_core` | Firebase bağlantısı | Resmi (Google, firebase.google.com) |
| `firebase_auth` | E-posta/şifre girişi, doğrulama, sıfırlama | Resmi. Şifre hash'i Firebase'de (scrypt), token JWT |
| `cloud_firestore` | Veritabanı, transaction, canlı dinleme | Resmi |
| `provider` | Durum yönetimi (`ChangeNotifier`) | Flutter ekibinin önerdiği, sade |
| `go_router` | Rotalar, rol bazlı yönlendirme (`redirect`) | Resmi (flutter.dev) |
| `intl` + `flutter_localizations` (SDK) | Türkçe tarih ve Material metinleri | Resmi |
| `google_fonts` | Space Grotesk yazı tipi | Resmi |
| `url_launcher` | Meet, Google Haritalar, yol tarifi bağlantılarını açmak | Resmi (flutter.dev) |
| `image_picker` | Kamera / galeriden profil fotoğrafı (800 px, kalite 65) | Resmi (flutter.dev) |
| `permission_handler` | Kamera izni ve "Ayarları aç" | Yaygın, doğrulanmış yayıncı (baseflow.com) |
| `shared_preferences` | Tema ve "tanıtım görüldü" bilgisi (cihazda) | Resmi. Hassas veri yazılmaz |
| `geolocator` | GPS konumu, izin, mesafe hesabı | Doğrulanmış yayıncı (baseflow.com). Sadece ön planda konum; arka plan konumu YOK |
| `flutter_map` (^8) | Uygulama içi harita (OpenStreetMap) | Ücretsiz, API anahtarı istemez (fleaflet.dev). Google Maps SDK kredi kartı ister |
| `latlong2` | Enlem/boylam tipi (`LatLng`) | `flutter_map`'in bağımlılığı |
| `flutter_launcher_icons` (dev) | Uygulama simgesi üretimi | Sadece geliştirmede |

## Android izinleri (`android/app/src/main/AndroidManifest.xml`)

| İzin | Neden | Ne zaman istenir |
|---|---|---|
| `INTERNET` | Firebase | Kurulumda (otomatik) |
| `CAMERA` | Profil fotoğrafı çekmek | "Kamerayla çek"e basınca |
| `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | Buluşma yerini haritada konumunla seçmek, mesafe | "Konum seç" / "Konumumu göster"e basınca |

İzin reddedilirse uygulama çökmez; açıklayıcı pencere ve "Ayarları aç" gösterilir.

## Kurulu sürümler

Aşağıdaki blok `powershell -ExecutionPolicy Bypass -File tools\surumleri_yaz.ps1` ile `pubspec.lock`'tan otomatik yazılır; elle düzenlenmez.

```
# >>> SURUMLER_BASLANGIC
Flutter: Flutter 3.47.5 ÔÇó channel stable ÔÇó https://github.com/flutter/flutter.git
Dart:    Tools ÔÇó Dart 3.13.4 ÔÇó DevTools 2.60.0

dependencies (pubspec.lock):
  firebase_core: 5.2.0
  firebase_auth: 7.1.0
  cloud_firestore: 7.2.0
  provider: 6.1.5+1
  go_router: 18.1.5
  intl: 0.20.3
  google_fonts: 9.0.0
  url_launcher: 6.3.3
  image_picker: 1.2.4
  shared_preferences: 2.5.6
  permission_handler: 13.1.1
  geolocator: 14.2.0
  flutter_map: 8.0.0
  latlong2: 0.9.1
  flutter_localizations: sdk: flutter

Yazılma tarihi: 2027-01-01 00:05
# <<< SURUMLER_BITIS
```
