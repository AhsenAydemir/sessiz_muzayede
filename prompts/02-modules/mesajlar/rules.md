# Mesajlar: iş kuralları

1. Sohbet id'si iki uid'in alfabetik birleşimidir; iki kişi arasında tek sohbet olur.
2. Mesaj belgesi tam olarak `senderId`, `text`, `createdAt` alanlarını içerir; metin 1–1000 karakter, boş mesaj gönderilmez.
3. Mesajlar **değiştirilemez ve silinemez**; sadece taraflar okur ve yazar (aktif kullanıcı).
4. Sohbet belgesinde son mesaj, gönderen, tarih ve `unreadBy` (okumamış taraf) listesi tutulur; mesaj gönderilince karşı taraf `unreadBy`'a eklenir, sohbet açılınca çıkarılır.
5. Her mesaj için bildirim **yazılmaz**; Mesajlar rozeti yeterlidir.
