# Ekran: Açılış (Splash)

| | |
|---|---|
| Dosya | `lib/screens/splash_screen.dart` |
| Rota | `/splash` |
| Erişim | Herkes |

## Amaç
Oturum ve profil yüklenirken gösterilir. Yönlendirmeyi kendisi yapmaz; router oturum durumuna göre yönlendirir.

## Gösterilenler
- Ortada uygulama logosu (yazı yok)
- Profil yüklenemezse hata mesajı ve butonlar

## Kullanıcı işlemleri
- Tekrar dene: profili yeniden yükler
- Çıkış yap: oturumu kapatır

## Doğrulama ve hata mesajları
- "Profilin yüklenemedi. Bağlantını kontrol edip tekrar dene."

## Durumlar (yükleniyor / boş / hata)
- Yükleniyor: logo
- Hata: mesaj + Tekrar dene / Çıkış yap

## Veri ve yetki
- SessionProvider durumu: unknown / loadingProfile / profileMissing

## Kabul ölçütleri
- Uygulama açılışında birkaç saniye içinde doğru ekrana (tanıtım, giriş ya da Keşfet) geçilir
