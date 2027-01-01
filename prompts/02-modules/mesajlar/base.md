# Modül: Mesajlar

## Amaç ve kapsam
İki kullanıcı arasında birebir, canlı mesajlaşma (görüşme gününü ve saatini konuşmak için): mesaj gönderme, kopyalama,
kendi mesajını düzenleme (15 dk) ve silme, okundu tikleri, gün ayraçları.
Kapsam dışı: grup sohbeti, fotoğraf/dosya (Storage ücretli), sesli mesaj, yanıtla, "yazıyor...", emoji tepkisi.

## Gereksinimler
FR-7.1 – FR-7.3.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Mesajlar (sohbet listesi) | [screens/sohbet-listesi.md](screens/sohbet-listesi.md) |
| Sohbet | [screens/sohbet.md](screens/sohbet.md) |

## Kod
`services/chat_service.dart` (`send`, `editMessage`, `deleteMessage`, `markRead`), `providers/chat_provider.dart` (sohbetler canlı, okunmamış sayısı), `models/chat_message.dart` (`editWindow`, `canEdit`, `deletedText`), `core/utils/date_format.dart` (`formatClock`, `formatDayHeader`).

## Koleksiyonlar
`conversations/{uidA}_{uidB}` (alfabetik sıralı iki uid), alt koleksiyon `messages`.

## Diğer modüllerle ilişki
Profilden ve anlaşmadan "Mesaj gönder" ile açılır. Okunmamış sohbet sayısı alt menüde rozet.
