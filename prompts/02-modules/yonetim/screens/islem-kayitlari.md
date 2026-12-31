# Ekran: İşlem kayıtları

| | |
|---|---|
| Dosya | `lib/screens/admin/admin_logs_screen.dart` |
| Rota | `/admin/logs` |
| Erişim | Yönetici |

## Amaç
Personelin yaptığı işlemlerin değiştirilemez geçmişi.

## Gösterilenler
- Son 100 kayıt: işlemi yapan, işlem türü, hedef, not, tarih

## Kullanıcı işlemleri
- Geri

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Boş: "Henüz kayıt yok"
- Hata: "Kayıtlar yüklenemedi."

## Veri ve yetki
- admin_logs (rules: okuma isAdmin; update/delete false)

## Kabul ölçütleri
- Rol değişikliği ve ilan gizleme burada görünür
