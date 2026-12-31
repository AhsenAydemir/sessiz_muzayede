# Ekran: Sohbet

| | |
|---|---|
| Dosya | `lib/screens/chats/chat_screen.dart` |
| Rota | `/chat/:id` |
| Erişim | Sohbetin tarafları |

## Amaç
Birebir canlı mesajlaşma.

## Gösterilenler
- Üstte karşı tarafın avatarı ve adı
- Mesaj balonları (benimkiler sağda, lime), saat
- Altta Mesaj yaz + gönder

## Kullanıcı işlemleri
- Mesaj gönder
- Ekran açılınca sohbet okundu işaretlenir

## Doğrulama ve hata mesajları
- "Mesaj gönderilemedi."

## Durumlar (yükleniyor / boş / hata)
- Boş: "İlk mesajı sen yaz" + "Görüşme için uygun gün ve saati konuşabilirsiniz."
- "Sohbet bulunamadı"
- Hata: "Mesajlar yüklenemedi."

## Veri ve yetki
- conversations/{id}/messages (rules: participants)

## Kabul ölçütleri
- İki telefonda mesaj anında görünür
