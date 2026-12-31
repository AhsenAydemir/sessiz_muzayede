# Ekran: İlan detayı

| | |
|---|---|
| Dosya | `lib/screens/listings/listing_detail_screen.dart` |
| Rota | `/listings/:id` |
| Erişim | Giriş yapmış herkes (gizli ilan: sahibi ve personel) |

## Amaç
İlanın bütün bilgisi ve role/sahipliğe göre işlemler.

## Gösterilenler
- Renkli kutu: kategori, durum, kalp (sahibi değilse), başlık
- Etiketler: "En az {n} kredi", "1 saatlik görüşme", "Henüz teklif yok" / "{n} kişi teklif verdi", beceri, kalan gün, bitiş
- "Teklif miktarlarını sadece ilanın sahibi görür ve birini seçer."
- Açıklama
- İlan sahibi kartı (profile gider)
- Teklifin varsa durumu (teklif kartı)

## Kullanıcı işlemleri
- Ziyaretçi: Teklif ver (tam genişlik; teklif alt sayfası: teklifler modülü), kalp, İlanı şikâyet et
- Sahibi: Gelen teklifler, İlanı düzenle, İlanı iptal et (onaylı), İlanı sil (iptal/süresi dolmuş)
- Personel: İlanı gizle / İlanı tekrar göster (onaylı, kayıt tutulur)

## Doğrulama ve hata mesajları
- Bakiye yetersiz: buton "Kredin yetmiyor", pasif
- İlan kapalı: "Teklife kapalı"
- Gizli ilan uyarısı: "Bu ilan bir moderatör tarafından gizlendi; akışta görünmüyor."

## Durumlar (yükleniyor / boş / hata)
- İlan yok: "Sahibi silmiş ya da bir moderatör kaldırmış olabilir."
- Yükleniyor / hata

## Veri ve yetki
- listings/{id} canlı; bids/{id}_{uid} (kendi teklifim); favorites; rules: gizli ilanı sadece sahibi ve personel okur

## Kabul ölçütleri
- Sahibi kendi ilanında Teklif ver görmez
- Teklif verilince sayı 1 artar, düzenleyince artmaz
