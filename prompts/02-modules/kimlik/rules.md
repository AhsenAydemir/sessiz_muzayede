# Kimlik: iş kuralları

1. **Oturum durumları** (`SessionStatus`): `unknown` → `signedOut` | `loadingProfile` → `ready` | `profileMissing`.
   Router her durum değişiminde yeniden çalışır (bkz. authorization.md §3).
2. **Kayıt tek transaction'dır** (`UserService`): `users/{uid}` (rol `user`, `isBanned: false`, `termsAcceptedAt`),
   `wallets/{uid}` (`balance: 3`, `blocked: 0`, `lastTxId: "{uid}_welcome"`), `credit_transactions/{uid}_welcome`.
   Profil eksik kalırsa (`profileMissing`) açılış ekranı tekrar dener; hoş geldin kredisi deterministik id sayesinde iki kez verilmez.
3. **Doğrulama kuralları** (`validators.dart`): ad ≥ 2 karakter; e-posta biçimi; şifre ≥ 6 karakter; şifre tekrarı aynı; koşullar kutusu işaretli.
4. **E-posta doğrulama kapısı:** `createdAt > AppConstants.emailVerificationSince` olan ve `emailVerified == false` hesap sadece doğrulama ekranını görür.
5. **Askı:** `users.isBanned == true` → sadece "Hesabın askıya alındı" ekranı; rules tüm yazmaları reddeder (`isActiveUser()`).
6. **Tanıtım** cihaz başına bir kez gösterilir (`SharedPreferences: onboardingSeen`); Ayarlar > Nasıl çalışır? ile tekrar açılır.
7. **Hata mesajları** `firebase_error_mapper.dart` tablosundan gelir; hesap varlığını sızdıran mesaj yok.
8. Giriş sonrası kullanıcı giriş/kayıt ekranında kalmaz; router ana sayfaya (Keşfet) gönderir.
