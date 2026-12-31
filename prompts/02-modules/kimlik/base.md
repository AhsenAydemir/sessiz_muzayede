# Modül: Kimlik (giriş öncesi akış)

## Amaç ve kapsam
Kullanıcının uygulamaya güvenli şekilde girmesini sağlar: ilk açılış tanıtımı, kayıt, giriş, şifre sıfırlama,
e-posta doğrulama, koşullar metni ve askıya alınmış hesap ekranı. Teknik güvenlik kararları
(şifre saklama, token, MFA) [../../01-security/authentication.md](../../01-security/authentication.md) dosyasındadır.

## Gereksinimler
FR-1.1 – FR-1.7 ([../../00-proje/02-fonksiyonel.md](../../00-proje/02-fonksiyonel.md)).

## Ekranlar
| Ekran | Dosya |
|---|---|
| Açılış | [screens/acilis.md](screens/acilis.md) |
| Tanıtım | [screens/tanitim.md](screens/tanitim.md) |
| Giriş | [screens/giris.md](screens/giris.md) |
| Kayıt | [screens/kayit.md](screens/kayit.md) |
| Şifremi unuttum | [screens/sifremi-unuttum.md](screens/sifremi-unuttum.md) |
| E-posta doğrulama | [screens/eposta-dogrulama.md](screens/eposta-dogrulama.md) |
| Kullanım koşulları ve gizlilik | [screens/kosullar.md](screens/kosullar.md) |
| Hesabın askıya alındı | [screens/askiya-alindi.md](screens/askiya-alindi.md) |
| Sayfa bulunamadı | [screens/sayfa-bulunamadi.md](screens/sayfa-bulunamadi.md) |

## Kod
| Katman | Dosya |
|---|---|
| Service | `services/auth_service.dart` (FirebaseAuth), `services/user_service.dart` (profil + hoş geldin kredisi) |
| Provider | `providers/session_provider.dart` (oturum durumu, rol, askı), `providers/auth_form_provider.dart` (form işlemleri), `providers/settings_provider.dart` (tanıtım görüldü) |
| Router | `core/router/app_router.dart` (`redirect` kapısı) |
| Yardımcı | `core/utils/validators.dart`, `services/firebase_error_mapper.dart` |

## Koleksiyonlar
`users`, `wallets`, `credit_transactions` (sadece hoş geldin kaydı).

## Diğer modüllerle ilişki
- Kayıt, [cuzdan](../cuzdan/base.md) modülündeki hoş geldin kredisini oluşturur.
- Askı ve rol, [yonetim](../yonetim/base.md) modülünden değiştirilir; router anında yönlendirir.
- Şifre değiştirme ve hesap silme [ayarlar](../ayarlar/base.md) modülündedir.

## Test
`docs/test_senaryolari.md` → "Kimlik ve profil", "8. tur" bölümleri.
