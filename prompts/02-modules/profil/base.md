# Modül: Profil

## Amaç ve kapsam
Kullanıcının kendini tanıtması ve başkalarının kim olduğunu görmesi: ad, şehir, hakkında, profil fotoğrafı,
ilanlar, değerlendirmeler. Kendi profilinde ayrıca cüzdan özeti ve kısayol menüsü vardır.
Profil fotoğrafı telefonun **kamerasıyla** çekilebilir (cihaz özelliği).

## Gereksinimler
FR-2.1 – FR-2.4.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Profil (kendi profilim, alt menü sekmesi) | [screens/profilim.md](screens/profilim.md) |
| Başkasının profili | [screens/kullanici-profili.md](screens/kullanici-profili.md) |
| Profili düzenle | [screens/profili-duzenle.md](screens/profili-duzenle.md) |

## Kod
| Katman | Dosya |
|---|---|
| Service | `services/user_service.dart`, `services/avatar_service.dart` |
| Provider | `providers/session_provider.dart` (profil), `providers/avatar_provider.dart` (fotoğraf + önbellek) |
| Widget | `widgets/user_avatar.dart`, `widgets/photo_viewer.dart` (tam ekran), `widgets/camera_permission.dart`, `widgets/profile_sections.dart`, `widgets/review_list.dart` |

## Koleksiyonlar
`users` (ad, şehir, hakkında), `avatars/{uid}` (fotoğraf), okuma: `listings`, `reviews`, `wallets`.

## Diğer modüllerle ilişki
İlan kartları, sohbet ve değerlendirmeler profili açar ([ilanlar](../ilanlar/base.md), [mesajlar](../mesajlar/base.md), [degerlendirme](../degerlendirme/base.md)).
"Mesaj gönder" sohbet açar; "Şikâyet et" [moderasyon](../moderasyon/base.md) şikâyeti oluşturur.

## Test
"Kimlik ve profil", "8. tur" bölümleri.
