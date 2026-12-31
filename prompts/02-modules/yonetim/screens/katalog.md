# Ekran: Katalog yönetimi

| | |
|---|---|
| Dosya | `lib/screens/admin/admin_catalog_screen.dart` |
| Rota | `/admin/catalog` |
| Erişim | Yönetici |

## Amaç
Kategori ve becerileri yönetmek.

## Gösterilenler
- Sekmeler: Kategoriler, Beceriler
- Kategori: ad, ikon, "Sıra {n}, {m} beceri", Aktif/Pasif
- Beceri: ad, kategori, Aktif/Pasif
- Katalog boşsa: örnek katalog yükleme önerisi
- Kataloğu güncelle

## Kullanıcı işlemleri
- Yeni kategori / beceri (pencere) → Kaydet
- Düzenle
- Aktif ↔ Pasif
- Kataloğu güncelle → "Katalog güncellendi: {x} yeni kategori, {y} yeni beceri."

## Doğrulama ve hata mesajları
- "En az 2 karakter"
- "Bu isimde bir kategori zaten var."
- "Bu kategoride aynı isimde beceri var."

## Durumlar (yükleniyor / boş / hata)
- Yükleniyor / hata / boş

## Veri ve yetki
- categories, skills (rules: isAdmin; delete yok) + admin_logs

## Kabul ölçütleri
- Pasif beceri ilan formunda seçilemez; mevcut ilanlar etkilenmez
