# Mesajlar: iş kuralları

1. Sohbet id'si iki uid'in alfabetik birleşimidir; iki kişi arasında tek sohbet olur.
2. Mesaj belgesi tam olarak `senderId`, `text`, `createdAt` alanlarını içerir; metin 1–1000 karakter, boş mesaj gönderilmez.
3. Sadece taraflar okur ve yazar (aktif kullanıcı).
   - **Düzenle:** sadece gönderen, `createdAt`'ten sonraki **15 dakika** içinde (`ChatMessage.editWindow`, rules `duration.value(15, 'm')`); `text` ve `editedAt` değişir; balonda "düzenlendi".
   - **Sil:** sadece gönderen, süre sınırı yok; `deleted: true`, `deletedAt`. İki tarafta da "Bu mesaj silindi" görünür. Metin belgede **saklanır** (şikâyet ve inceleme için), arayüzde gösterilmez. Belge silinmez; silinen mesaj düzenlenemez.
   - Düzenlenen/silinen mesaj sohbetin son mesajıysa aynı batch'te sohbet önizlemesi (`lastMessage`) güncellenir.
4. Sohbet belgesinde son mesaj, gönderen, tarih ve `unreadBy` (okumamış taraf) listesi tutulur; mesaj gönderilince karşı taraf `unreadBy`'a eklenir, sohbet açılınca çıkarılır.
5. Her mesaj için bildirim **yazılmaz**; Mesajlar rozeti yeterlidir.
6. **Okundu:** karşı taraf `unreadBy`'da değilse bütün mesajlarım okunmuştur → ✓✓ (mavi); değilse ✓; sunucuya ulaşmamışsa saat simgesi.
7. **Gün ayracı:** iki mesaj farklı günlerdeyse arasına "Bugün" / "Dün" / "28 Aralık" (başka yılsa yıl da) başlığı.
8. **Kopyala:** metin panoya yazılır ("Mesaj kopyalandı.").
