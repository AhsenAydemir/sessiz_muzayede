# Ekran: Tanıtım (Onboarding)

| | |
|---|---|
| Dosya | `lib/screens/onboarding_screen.dart` |
| Rota | `/onboarding` |
| Erişim | Ziyaretçi (ilk açılış); Ayarlar > Nasıl çalışır? |

## Amaç
Uygulamanın fikrini 3 sayfada anlatır.

## Gösterilenler
- Sayfa 1 "Bildiğini öğret"
- Sayfa 2 "Para yok, kredi var" (her görüşme 1 saat)
- Sayfa 3 "Kapalı teklif"
- Sayfa göstergesi (seçili nokta uzun)

## Kullanıcı işlemleri
- Kaydırarak ya da İleri ile ilerle
- Geç / son sayfada Başla: onboardingSeen = true, giriş ekranına geçer

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Statik içerik, veri yüklenmez

## Veri ve yetki
- SettingsProvider.completeOnboarding() → SharedPreferences

## Kabul ölçütleri
- Tanıtım bir cihazda bir kez görünür; çıkış yapınca tekrar görünmez
