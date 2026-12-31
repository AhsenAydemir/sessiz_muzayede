# Ekran: Değerlendir (alt sayfa)

| | |
|---|---|
| Dosya | `lib/widgets/review_sheet.dart` |
| Rota | `alt sayfa (anlaşma detayından)` |
| Erişim | Tamamlanan anlaşmanın tarafı, bir kez |

## Amaç
Karşı tarafı puanlamak.

## Gösterilenler
- "{ad} nasıldı?"
- 1–5 yıldız
- Yorum (isteğe bağlı, 500)
- "Değerlendirmen profilinde herkese görünür ve sonradan değiştirilemez."
- Değerlendirmeyi gönder

## Kullanıcı işlemleri
- Gönder → "Değerlendirmen kaydedildi."

## Doğrulama ve hata mesajları
- Yıldız seçilmeden gönderilemez
- "Kaydedilemedi."
- Klavye açılınca kaydırılır

## Durumlar (yükleniyor / boş / hata)
- Gönderirken yükleniyor

## Veri ve yetki
- reviews create (rules: tamamlanmış anlaşmanın tarafı, karşı taraf, bir kez)

## Kabul ölçütleri
- Değerlendirme karşı tarafın profilinde ortalamaya eklenir
