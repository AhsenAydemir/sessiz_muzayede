# Sessiz Müzayede

Kullanıcıların yeteneklerini kredi karşılığında takas ettiği beceri pazarı: 1 kredi = 1 saat. Kullanıcılar ilan açar,
diğerleri **sessiz (kapalı) teklif** verir; anlaşmada kredi bloke edilir, çift onayla aktarılır.

- Flutter (Android), Firebase Auth + Cloud Firestore (Spark plan, Cloud Functions yok)
- provider + go_router, rol bazlı yönlendirme (user / moderator / admin)
- Yetkilendirme: `firestore.rules`
- PDD: tüm promptlar `prompts/` altında, kronoloji `prompts/log.txt`

## Kurulum (Windows)

```powershell
flutter create --org com.sessizmuzayede --project-name sessiz_muzayede --platforms android sessiz_muzayede
cd sessiz_muzayede
flutter pub add flutter_localizations --sdk=flutter
flutter pub add firebase_core firebase_auth cloud_firestore provider go_router intl
dart pub global activate flutterfire_cli
flutterfire configure --project=<firebase-proje-id> --platforms=android
powershell -ExecutionPolicy Bypass -File tools\surumleri_yaz.ps1
flutter run
```

Firebase Console: Email/Password girişini aç, Firestore (eur3) oluştur, `firestore.rules`
içeriğini Rules sekmesine yapıştırıp yayınla. İlk admin: `users/{uid}.role = "admin"` (Console'dan elle).

`lib/firebase_options.dart` ve `google-services.json` repoda yok; `flutterfire configure` üretir.

## Prompt yapısı

```
prompts/
  global/   base.txt rule.txt architecture.txt database.txt
  modules/  01_kurulum ... 11_test_cila  (her biri: base rule logic screens authorization)
  log.txt
```
