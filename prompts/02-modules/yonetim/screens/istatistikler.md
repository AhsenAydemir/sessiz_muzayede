# Ekran: İstatistikler

| | |
|---|---|
| Dosya | `lib/screens/admin/admin_stats_screen.dart` |
| Rota | `/admin/stats` |
| Erişim | Yönetici |

## Amaç
Sistemin anlık sayıları.

## Gösterilenler
- Kullanıcılar: Toplam kullanıcı, Askıdaki
- İlanlar: Toplam ilan, Açık ilan
- Anlaşmalar: Toplam, Süren, Tamamlanan, İptal, Uyuşmazlıkta
- Kredi: Harcanabilir (toplam), Bloke (toplam)
- Topluluk: Değerlendirme, Açık şikâyet

## Kullanıcı işlemleri
- Yenile (üst çubuktaki buton)

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Yükleniyor
- Hata: "İstatistikler alınamadı: …"
- Bir kısmı alınamazsa "Alınamayan sayılar" listesi

## Veri ve yetki
- AdminService.fetchStats(): count() / sum() toplu sorguları

## Kabul ölçütleri
- Sayılar Firestore Console ile tutarlı
