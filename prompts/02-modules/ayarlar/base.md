# Modül: Ayarlar

## Amaç ve kapsam
Görünüm (tema), hesap işlemleri (e-posta, şifreyi değiştir, çıkış, hesabı sil) ve hakkında bilgileri.
Güvenlik ayrıntıları: [../../01-security/authentication.md](../../01-security/authentication.md) §9.

## Gereksinimler
FR-12.1 – FR-12.4.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Ayarlar | [screens/ayarlar.md](screens/ayarlar.md) |
| Şifreyi değiştir | [screens/sifreyi-degistir.md](screens/sifreyi-degistir.md) |
| Hesabı sil | [screens/hesabi-sil.md](screens/hesabi-sil.md) |

## Kod
`providers/settings_provider.dart` (tema, SharedPreferences), `providers/session_provider.dart` (`verifyForDeletion`, `deleteAccount`),
`services/auth_service.dart` (`reauthenticate`, `updatePassword`, `deleteCurrentUser`, `sendPasswordReset`).

## Koleksiyonlar
Silmede: `users`, `avatars`, `favorites`, `listings` (açıklar iptal), `bids` (bekleyenler geri çekilir); okuma: `wallets`.

## Test
"8. tur" bölümü (T12.x).
