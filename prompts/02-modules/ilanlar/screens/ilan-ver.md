# Ekran: İlan ver / düzenle

| | |
|---|---|
| Dosya | `lib/screens/listings/listing_form_screen.dart` |
| Rota | `/listings/new, /listings/:id/edit` |
| Erişim | Aktif kullanıcı (düzenleme: sahibi, açık ilan) |

## Amaç
"Ne öğretiyorsun?" formu ile ilan yayınlar ya da açık ilanı düzenler.

## Gösterilenler
- Başlık "Ne öğretiyorsun?" ve kapalı teklif açıklaması
- Beceri (tek, aramalı alan; kategori beceriden gelir)
- Başlık (5–80, örnek: "Denklemler: 1 saatte temel çözüm yolları")
- Açıklama (20–1000)
- En az kredi (1–40, artı/eksi)
- Teklif süresi: 1 / 3 / 7 / 14 / 30 gün (düzenlemede "Değiştirme")
- "Teklifler {tarih} tarihine kadar açık kalır."

## Kullanıcı işlemleri
- İlanı yayınla → "İlan yayınlandı."
- Değişiklikleri kaydet → "İlan güncellendi."

## Doğrulama ve hata mesajları
- Beceri seçilmedi
- "En az 5 karakter" / "En az 20 karakter"
- "Sadece açık ilanlar düzenlenebilir."
- "Yayınlanamadı." / "Kaydedilemedi."

## Durumlar (yükleniyor / boş / hata)
- Düzenlemede ilan yükleniyor / "İlan bulunamadı."
- Kaydederken buton yükleniyor

## Veri ve yetki
- listings create (aktif kullanıcı, ownerId == uid, alan beyaz listesi), update (sahibi, open)

## Kabul ölçütleri
- Yayınlanan ilan Tüm açık ilanlar'da ve ilgili kategoride görünür
