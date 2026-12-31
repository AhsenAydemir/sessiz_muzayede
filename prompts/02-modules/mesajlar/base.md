# Modül: Mesajlar

## Amaç ve kapsam
İki kullanıcı arasında birebir, canlı mesajlaşma (görüşme gününü ve saatini konuşmak için). Grup sohbeti yok.

## Gereksinimler
FR-7.1.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Mesajlar (sohbet listesi) | [screens/sohbet-listesi.md](screens/sohbet-listesi.md) |
| Sohbet | [screens/sohbet.md](screens/sohbet.md) |

## Kod
`services/chat_service.dart`, `providers/chat_provider.dart` (sohbetler canlı, okunmamış sayısı).

## Koleksiyonlar
`conversations/{uidA}_{uidB}` (alfabetik sıralı iki uid), alt koleksiyon `messages`.

## Diğer modüllerle ilişki
Profilden ve anlaşmadan "Mesaj gönder" ile açılır. Okunmamış sohbet sayısı alt menüde rozet.
