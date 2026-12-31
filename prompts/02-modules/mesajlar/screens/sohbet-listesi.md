# Ekran: Mesajlar

| | |
|---|---|
| Dosya | `lib/screens/chats/chat_list_screen.dart` |
| Rota | `/chats (alt menü: Mesajlar)` |
| Erişim | Giriş yapmış herkes |

## Amaç
Sohbetlerin listesi.

## Gösterilenler
- Karşı tarafın avatarı ve adı, son mesaj ("Sen: …"), tarih
- Okunmamışlar kalın ve noktalı

## Kullanıcı işlemleri
- Sohbete dokun → sohbet ekranı

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Boş: "Henüz mesajın yok" + "Bir profilde ya da anlaşmada \"Mesaj\" butonuyla sohbet başlat."

## Veri ve yetki
- conversations where participants contains uid

## Kabul ölçütleri
- Yeni mesaj gelince liste ve rozet canlı güncellenir
