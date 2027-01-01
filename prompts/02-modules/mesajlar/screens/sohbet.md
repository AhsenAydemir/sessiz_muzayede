# Ekran: Sohbet

| | |
|---|---|
| Dosya | `lib/screens/chats/chat_screen.dart` |
| Rota | `/chat/:id` |
| Erişim | Sohbetin tarafları |

## Amaç
Birebir canlı mesajlaşma.

## Gösterilenler
- Üstte karşı tarafın avatarı ve adı (dokununca profili)
- Gün ayraçları: Bugün, Dün, 28 Aralık
- Mesaj balonları (benimkiler sağda, lime): metin, "düzenlendi", saat, benim mesajımda ✓ / ✓✓ (okundu, mavi) / saat simgesi (gönderiliyor)
- Silinen mesaj: 🚫 "Bu mesaj silindi" (italik)
- Düzenlerken yazma kutusunun üstünde "Mesajı düzenle" şeridi (eski metin + X)
- Altta Mesaj yaz + Gönder (düzenlerken ✓ Kaydet)

## Kullanıcı işlemleri
- Mesaj gönder
- Mesaja basılı tut → menü: Kopyala; kendi mesajımsa Düzenle (15 dk içinde) ve Sil
- Düzenle → metin kutuya gelir, ✓ ile kaydedilir, X ile vazgeçilir
- Sil → "Mesaj silinsin mi? Mesaj iki taraftan da kalkar." → Sil
- Ekran açılınca sohbet okundu işaretlenir

## Doğrulama ve hata mesajları
- "Mesaj gönderilemedi." / "Mesaj düzenlenemedi." / "Mesaj silinemedi."
- 15 dakika geçtiyse: "Mesaj sadece gönderildikten sonraki 15 dakika içinde düzenlenebilir." (menüde Düzenle de görünmez)

## Durumlar (yükleniyor / boş / hata)
- Boş: "İlk mesajı sen yaz" + "Görüşme için uygun gün ve saati konuşabilirsiniz."
- "Sohbet bulunamadı"
- Hata: "Mesajlar yüklenemedi."

## Veri ve yetki
- conversations/{id}/messages (rules: okuma/yazma participants; düzenleme ve silme işareti sadece gönderen)

## Kabul ölçütleri
- İki telefonda mesaj anında görünür
- Düzenlenen mesaj karşı tarafta "düzenlendi" ile, silinen mesaj "Bu mesaj silindi" olarak görünür (T15.2–T15.4)
- Karşı taraf sohbeti açınca tikler maviye döner (T15.5)
