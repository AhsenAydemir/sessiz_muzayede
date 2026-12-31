# Ekran: İlanlarım

| | |
|---|---|
| Dosya | `lib/screens/listings/my_listings_screen.dart` |
| Rota | `/my-listings` |
| Erişim | İlan sahibi |

## Amaç
Kullanıcının kendi ilanları: Açık ve Geçmiş sekmeleri.

## Gösterilenler
- Açık sekmesi: açık ve anlaşmadaki ilanlar
- Geçmiş sekmesi: iptal edilen, süresi dolan, tamamlanan

## Kullanıcı işlemleri
- İlana dokun → detay (oradan düzenle/iptal/sil)
- İlan ver

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Boş: "Açık ilanın yok" / "Geçmiş ilan yok"
- Hata: "İlanların yüklenemedi."

## Veri ve yetki
- listings where ownerId == uid; açılışta süresi geçen açık ilanlar expired yapılır

## Kabul ölçütleri
- Süresi dolan ilan Geçmiş'e geçer ve teklif almaz
