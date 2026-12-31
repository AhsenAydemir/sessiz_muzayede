# Ekran: Görüşmeyi planla (alt sayfa)

| | |
|---|---|
| Dosya | `lib/screens/agreements/meeting_sheet.dart` |
| Rota | `alt sayfa (anlaşma detayından)` |
| Erişim | Sadece ilan sahibi |

## Amaç
Görüşmenin şeklini, yerini/bağlantısını ve zamanını belirler ya da düzenler.

## Gösterilenler
- "Görüşme 1 saat. Karşı tarafa uymazsa mesajlaşın, sonra buradan düzenle."
- Online | Yüz yüze seçimi
- Online: Meet'te toplantı oluştur, açıklama, "Kopyaladığın bağlantı: … [Kullan]" önerisi, Görüşme bağlantısı (yapıştır simgesi)
- Yüz yüze: seçilen yerin küçük haritası, Konum seç / Konumu değiştir, Not (isteğe bağlı)
- Tarih ve saat seç
- Kaydet

## Kullanıcı işlemleri
- Meet'te toplantı oluştur → meet.google.com/new; dönünce pano kontrolü
- Kullan → bağlantı kutuya gelir
- Yapıştır simgesi → panodaki bağlantı
- Konum seç → Konum seç ekranı
- Kaydet → "Görüşme bilgisi kaydedildi."

## Doğrulama ve hata mesajları
- Geçersiz bağlantı: "Geçerli bir bağlantı yapıştır (ör. meet.google.com/abc-defg-hij)"
- Yüz yüze konum yok: "Buluşma yerini haritada seç."
- Tarih yok: "Görüşmenin tarihini ve saatini seç."
- "Panoda bağlantı yok. Önce Meet'ten kopyala."
- Klavye açılınca içerik kaydırılır

## Durumlar (yükleniyor / boş / hata)
- Kaydederken buton yükleniyor

## Veri ve yetki
- agreements update: meetingType, meetingLink, meetingPlace, meetingGeo, meetingAt (rules: providerId == uid, validMeeting, meetingAt timestamp)

## Kabul ölçütleri
- Pano önerisi Meet açılıp dönüldükten sonra çıkar (T14.6)
- Konum seçmeden yüz yüze kaydedilemez (T14.2)
