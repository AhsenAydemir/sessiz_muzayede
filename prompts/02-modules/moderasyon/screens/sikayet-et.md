# Ekran: Şikâyet et (alt sayfa)

| | |
|---|---|
| Dosya | `lib/widgets/report_sheet.dart` |
| Rota | `alt sayfa (ilan detayı, profil, değerlendirme)` |
| Erişim | Aktif kullanıcı |

## Amaç
İlanı, kullanıcıyı ya da değerlendirmeyi moderatörlere bildirmek.

## Gösterilenler
- "{İlan/Kullanıcı/Değerlendirme} şikâyet et"
- Sebep seçimi
- Açıklama (isteğe bağlı)
- Şikâyeti gönder

## Kullanıcı işlemleri
- Gönder → "Şikâyetin moderatörlere iletildi. Teşekkürler."

## Doğrulama ve hata mesajları
- "Bir sebep seç"
- "Gönderilemedi."

## Durumlar (yükleniyor / boş / hata)
- Gönderirken yükleniyor

## Veri ve yetki
- reports create (aktif kullanıcı)

## Kabul ölçütleri
- Şikâyet moderatör panelinde görünür
