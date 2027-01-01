# Anlaşma: iş kuralları

## Taraflar
`requesterId` = teklif veren = **ödeyen**; `providerId` = ilan sahibi = **görüşmeyi yapan, krediyi alan**. `participants` = ikisi.

## Durum makinesi (`agreements.status`)
```
active → in_session     (iki taraf da "Hazırım"; sessionStartedAt sunucu saati)
active → cancelled      (taraflardan biri, görüşme başlamadan; sebep zorunlu; kredi iade, ilan tekrar açık)
in_session → delivered  (1 saat doldu ya da "Görüşmeyi bitir")
delivered → completed   (iki taraf da onayladı; kredi aktarıldı)
active | in_session | delivered → disputed   ("Sorun var")
disputed → completed | cancelled             (yönetici kararı: aktarım | iade)
```

## Kabul (tek transaction, `AgreementService`)
Teklif `accepted`, anlaşma `active`, ilan `in_agreement` (+ `agreementId`), aynı ilanın diğer bekleyen teklifleri `rejected`,
ödeyenin cüzdanı `balance -= X, blocked += X`, `credit_transactions/{agreementId}_block`. Bakiye yetmezse işlem reddedilir.

## Görüşme planı
1. **Sadece ilan sahibi** planlar ve düzenler (rules: `providerId == uid`). Tarih-saat (`meetingAt`) **zorunlu**.
2. **Online:** `meetingLink` https ile başlamalı (≤300). Yapıştırılan metinden ilk bağlantı ayıklanır (`extractMeetingLink`; https'siz `meet.google.com/...` kabul, sondaki noktalama atılır).
   "Meet'te toplantı oluştur" `meet.google.com/new`'i açar; kullanıcı bağlantıyı Meet'ten kopyalar ve kutuya yapıştırır (yapıştır simgesi panoyu sadece basılınca okur). 14. turdaki otomatik pano önerisi 15. turda kullanıcı isteğiyle kaldırıldı.
3. **Yüz yüze:** "Konum seç" ekranında haritadan seçilen nokta `meetingGeo` (GeoPoint) olarak yazılır, `meetingLink` null. Not (`meetingPlace`, ≤120) isteğe bağlı.
   Eski (v1.1.0) görüşmelerde `meetingLink`'te Haritalar bağlantısı olabilir; bunlar "Haritada aç" ile gösterilir.
4. Plan değişirse iki tarafın "Hazırım"ı sıfırlanır; karşı tarafa "Görüşme planlandı" bildirimi gider.

## Konum ve harita
- GPS: `geolocator`; sadece kullanıcı butona basınca ve uygulama açıkken (ön plan). Arka plan konumu YOK.
- Konum servisi kapalı → "Konum kapalı" + Konumu aç; izin reddedildi → harita yine açılır (Türkiye merkezli), yer elle seçilir; kalıcı ret → "Ayarları aç".
- Harita: OpenStreetMap karoları (`tile.openstreetmap.org`), `userAgentPackageName` gönderilir, köşede "© OpenStreetMap katkıcıları" yazar (lisans).
- Anlaşma ekranında izin önceden verilmişse konum sessizce alınır, mavi nokta ve "x km uzakta" gösterilir; değilse "Konumumu göster" ile istenir.
- "Yol tarifi": `https://www.google.com/maps/dir/?api=1&destination=lat,lng`.

## Sayaç ve bitiş
- Her görüşme **1 saat** (`Agreement.lessonLength`), kredi miktarından bağımsız. Bitiş saklanmaz: `sessionStartedAt + 1 saat`.
- Sunucu fonksiyonu olmadığı için süre dolunca uygulamayı açık tutan taraf `endIfOver` ile durumu `delivered` yapar; rules zamanı kontrol eder.

## Onay ve aktarım
İkinci onay aynı transaction'da: `completed`, ödeyen `blocked -= X`, ilan sahibi `balance += X`, `credit_transactions/{agreementId}_transfer`, ilan `completed`.
Bir anlaşma için `_refund` ve `_transfer`'den yalnızca biri olabilir (deterministik id).
