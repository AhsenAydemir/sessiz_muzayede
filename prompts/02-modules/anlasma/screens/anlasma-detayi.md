# Ekran: Anlaşma detayı

| | |
|---|---|
| Dosya | `lib/screens/agreements/agreement_detail_screen.dart` |
| Rota | `/agreement/:id` |
| Erişim | Anlaşmanın tarafları (personel okuyabilir) |

## Amaç
Görüşmenin bütün yaşam döngüsü tek ekranda.

## Gösterilenler
- Başlık, kredi, "1 saatlik görüşme"
- Taraflar: Teklifi veren / İlanın sahibi (sen)
- Mesaj gönder
- Bakana göre kredi açıklaması ("{ad} adlı kişinin X kredisi bloke… senin hesabına aktarılır")
- Görüşme kartı: Online → Bağlantıyı aç / Kopyala; Yüz yüze → not + uygulama içi harita, mavi nokta, "x km uzakta", Yol tarifi, Konumumu göster; tarih-saat; ilan sahibine Düzenle
- Hazırım / karşı tarafın durumu, sayaç "Kalan süre 59:59"
- Görüşme bitti kartı: iki tarafın onay durumu
- Tamamlanınca Değerlendir

## Kullanıcı işlemleri
- Görüşmeyi planla / Düzenle (sadece ilan sahibi) → alt sayfa
- Hazırım
- Görüşmeyi bitir (onaylı)
- Görüşmeyi onayla (onaylı, "Onaylarsan X kredi … aktarılır. Bu işlem geri alınamaz.")
- Sorun var → uyuşmazlık alt sayfası
- Anlaşmayı iptal et (görüşme başlamadan, sebep zorunlu)
- Değerlendir (tamamlanınca)

## Doğrulama ve hata mesajları
- "Kısa bir sebep yaz"
- "Onaylanamadı." / "İptal edilemedi." / "Bitirilemedi."

## Durumlar (yükleniyor / boş / hata)
- Taraf değilse: "Bu anlaşmanın tarafı değilsin ya da anlaşma yok."
- Plan yoksa: "Görüşme henüz planlanmadı"
- Yükleniyor / hata

## Veri ve yetki
- agreements/{id} canlı; rules: taraflar okur, plan sadece providerId, geçişler durum makinesine göre

## Kabul ölçütleri
- Gerçek Meet bağlantısı açılır; iki taraf Hazırım deyince 1:00:00 sayaç başlar; iki onayda kredi aktarılır (T12.14, Meet uçtan uca testi)
- Yüz yüze görüşmede iki taraf da haritayı görür (T14.3)
