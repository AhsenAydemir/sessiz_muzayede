# Authentication (Kimlik doğrulama)

> Bu dosya, kullanıcının **kim olduğunun** nasıl doğrulandığını tanımlar.
> Kimin **neyi yapabileceği** için: [authorization.md](authorization.md).
> Ekranlar: [02-modules/kimlik](../02-modules/kimlik/base.md), [02-modules/ayarlar](../02-modules/ayarlar/base.md).

## 1. Sağlayıcı ve kütüphane

| Konu | Karar |
|---|---|
| Kimlik sağlayıcı | **Firebase Authentication** (Google'ın yönetilen hizmeti). Kendi şifre tablomuz YOK. |
| Paket | `firebase_auth` (sürüm: [paketler-ve-surumler.md](../03-quality/paketler-ve-surumler.md)). Başka bir auth/kripto paketi EKLENMEZ. |
| Erişim kuralı | `FirebaseAuth` yalnızca `lib/services/auth_service.dart` içinde kullanılır. Ekranlar `AuthFormProvider` / `SessionProvider` üzerinden çağırır. |

## 2. Giriş yöntemi

- **Tek yöntem: e-posta + şifre.** Telefon/SMS, Google ile giriş, anonim giriş YOK.
- Firebase Console > Authentication > Sign-in method: yalnızca **Email/Password** açık.
- **OTP / MFA (çok faktörlü doğrulama): YOK.** Firebase'de MFA, ücretli Identity Platform yükseltmesi ve SMS ister; ders projesi Spark planında. Bu bilinçli bir karardır ve README'de sınırlama olarak yazılıdır.

## 3. Kayıt (register)

1. Alanlar: ad (en az 2 karakter), e-posta (biçim kontrolü), şifre (en az 6 karakter), **Kullanım koşulları ve KVKK onay kutusu** (işaretlenmeden kayıt olmaz).
2. `createUserWithEmailAndPassword` → Firebase hesabı oluşur.
3. Aynı akışta Firestore'da tek transaction:
   - `users/{uid}`: ad, e-posta, `role: "user"` (her zaman), `isBanned: false`, `termsAcceptedAt: serverTimestamp`
   - `wallets/{uid}`: `balance: 3` (hoş geldin kredisi), `blocked: 0`
   - `credit_transactions/{uid}_welcome` (deterministik id: hoş geldin kredisi iki kez verilemez)
4. `sendEmailVerification()` ile doğrulama e-postası gönderilir (dil: Türkçe).

## 4. Şifrenin saklanması

- Şifre **uygulamada ve Firestore'da hiçbir zaman saklanmaz, loglanmaz.** Sadece Firebase Auth'a HTTPS (TLS) ile gönderilir.
- Firebase Auth şifreyi **tuzlanmış (salted) ve değiştirilmiş scrypt** algoritmasıyla hash'leyerek saklar. Biz hash'i göremeyiz, geri çeviremeyiz.
- Uygulama tarafında ekstra şifreleme yapılmaz (çift şifreleme güvenlik kazandırmaz, anahtar yönetimi sorunu yaratır).
- Firestore'da şifrelenmiş saklanması gereken başka hassas alan yok (kart, TC no vb. toplanmıyor). E-posta `users` belgesinde düz metindir; bu bir sınırlamadır (authorization.md §5).

## 5. Oturum ve token

| Konu | Karar |
|---|---|
| Token tipi | Firebase **ID token = JWT** (imzalı, ~1 saat geçerli) + **refresh token**. |
| Yenileme | `firebase_auth` ID token'ı süresi dolmadan otomatik yeniler; uygulama kodu token'a dokunmaz. |
| Sunucuya iletimi | Firestore SDK her istekte ID token'ı ekler; Security Rules'ta `request.auth.uid` olarak okunur. |
| Oturumun hatırlanması | SDK oturumu cihazda güvenli şekilde saklar; uygulama yeniden açılınca kullanıcı girişli gelir. |
| Oturum durumu | `SessionProvider`: `authStateChanges()` + `users/{uid}` canlı dinlenir. Durumlar: `unknown`, `signedOut`, `loadingProfile`, `profileMissing`, `ready`. |
| Rol / askı değişikliği | `users/{uid}` canlı dinlendiği için yönetici rolü veya askıyı değiştirdiği anda uygulama yönlendirmeyi günceller (yeniden giriş gerekmez). |

## 6. Giriş (login) ve hata mesajları

`signInWithEmailAndPassword`. Firebase hata kodları `services/firebase_error_mapper.dart` içinde Türkçeye çevrilir:

| Firebase kodu | Kullanıcıya gösterilen |
|---|---|
| `user-not-found`, `wrong-password`, `invalid-credential` | "E-posta veya şifre hatalı." (hangisinin yanlış olduğu **söylenmez**: hesap var mı yok mu tahmin edilmesin) |
| `invalid-email` | "E-posta adresi geçersiz." |
| `too-many-requests` | "Çok fazla deneme yapıldı. Biraz sonra tekrar dene." (Firebase'in kaba kuvvet koruması) |
| `network-request-failed` | "İnternet bağlantısı yok." |
| `user-disabled` | "Bu hesap devre dışı bırakılmış." |

## 7. E-posta doğrulama

- 23 Aralık 2026 12:00 UTC'den sonra açılan hesaplar e-postasını doğrulamadan uygulamaya **giremez** (router kapısı: `needsEmailVerification`). Eski test hesapları muaf (`AppConstants.emailVerificationSince`).
- Doğrulama **bağlantıyla** yapılır. Kodla (OTP) doğrulama YOK: kod üretip göndermek sunucu (Cloud Functions) ister.
- Doğrulama ekranı: 5 saniyede bir `reloadUser()` ile otomatik kontrol; "Doğruladım" ile anında kontrol; "Tekrar gönder" 60 saniyede bir (sayaçlı); "Çıkış yap".
- Not: Bu kontrol istemci tarafında bir kapıdır. Rules tarafında `email_verified` şartı aranmaz (sınırlama).

## 8. Şifremi unuttum

1. Kullanıcı e-postasını yazar → `sendPasswordResetEmail` (dil: Türkçe).
2. Başarılı ekranı: "{e-posta} adresine şifre sıfırlama bağlantısı gönderdik. Gelen kutunu ve **spam klasörünü** kontrol et."
3. Bağlantı Firebase'in güvenli sayfasını açar; yeni şifre orada belirlenir. Uygulama şifreyi görmez.
4. **Mail ulaşmazsa:** Kullanıcı spam'e bakar, ekrandan tekrar ister. Firebase, e-posta numaralandırma (enumeration) korumasıyla kayıtlı olmayan adres için de aynı başarı mesajını döndürür; böylece "bu e-postayla hesap var mı" öğrenilemez. Ağ hatası olursa "İnternet bağlantısı yok." gösterilir, ekran kapanmaz.
5. SMS ile sıfırlama YOK (telefon numarası toplanmıyor).

## 9. Şifre değiştirme ve hassas işlemler

- **Şifreyi değiştir** (Ayarlar): mevcut şifre + yeni şifre (2 kez, en az 6 karakter). Önce `reauthenticateWithCredential` (yeniden doğrulama), sonra `updatePassword`. Yanlış mevcut şifre → "Şifre hatalı."
- **Hesabı sil**: önce şifreyle yeniden doğrulama ve bloke kredi kontrolü (süren anlaşma varsa silinemez), sonra onay penceresi, sonra tek batch'te veri temizliği ve `user.delete()`.
- Hassas işlemlerden önce yeniden doğrulama, Firebase'in "son girişi eski" (`requires-recent-login`) korumasını da karşılar.

## 10. Çıkış

`signOut()` → `SessionProvider` `signedOut` olur → router giriş ekranına yönlendirir; oturuma bağlı provider'lar (cüzdan, sohbet, bildirim, favori) dinlemeyi bırakır.

## 11. Yapay zekâya talimat

- Bu dosyada yazmayan bir giriş yöntemi, auth paketi veya kendi şifreleme kodu EKLEME.
- Şifreyi hiçbir yere (Firestore, SharedPreferences, log) yazma.
- Hata mesajlarını tabloya göre ver; "kullanıcı bulunamadı" gibi hesap varlığını sızdıran mesaj yazma.
