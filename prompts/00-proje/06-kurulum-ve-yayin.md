# Kurulum ve yayın

## 1. Geliştirme ortamı
- Windows, Flutter stable, Android Studio (SDK), VS Code.
- `android/app/build.gradle.kts`: `minSdk = 23` (cloud_firestore), `compileSdk = 37` (permission_handler).
- `pubspec.yaml` sürümü `x.y.z+n`: her yeni APK'da `n` (versionCode) artar.

## 2. Projeyi kurma
```powershell
git clone https://github.com/AhsenAydemir/sessiz_muzayede.git
cd sessiz_muzayede
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure --project=<firebase-proje-id> --platforms=android
powershell -ExecutionPolicy Bypass -File tools\surumleri_yaz.ps1
flutter run
```
`lib/firebase_options.dart` ve `android/app/google-services.json` repoda yoktur; `flutterfire configure` üretir.

## 3. Firebase Console
1. Authentication > Sign-in method: yalnızca **Email/Password**. Şablonlar: gönderen adı "Müzayede", dil Türkçe.
2. Firestore Database oluştur (eur3). `firestore.rules` içeriğini **Rules** sekmesine yapıştır → **Publish**.
3. İlk yönetici: `users/{uid}.role = "admin"` (Console'dan elle).
4. Yönetici panelinde "Örnek kataloğu yükle" ile kategoriler ve beceriler.

## 4. Değişiklik akışı (her tur)
1. Prompt güncellenir (modül dosyası, gerekirse security), `log.md`'ye kayıt.
2. Kod → `flutter analyze` (sıfır uyarı) → rules değiştiyse Console'da yayınla → `flutter run` ile telefonda test → test tablosu.
3. Commit sırası: `prompts docs` → `firestore.rules` → kod; `git push`.

## 5. APK yayını
1. `pubspec.yaml` sürümünü artır.
2. `flutter build apk --release` (APK her zaman aynı bilgisayarda derlenir; imza aynı kalsın ki eski sürümün üstüne kurulsun).
3. `Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\Muzayede-vX.Y.Z.apk`
4. GitHub > Releases > Draft a new release > tag `vX.Y.Z` > APK'yı ekle > **Latest** > Publish.
5. İndirme linki her zaman: https://github.com/AhsenAydemir/sessiz_muzayede/releases/latest (QR: `docs/indir_qr.png`).
