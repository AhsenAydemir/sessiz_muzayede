# Ekran: Ayarlar

| | |
|---|---|
| Dosya | `lib/screens/settings/settings_screen.dart` |
| Rota | `/settings` |
| Erişim | Giriş yapmış herkes |

## Amaç
Uygulama ve hesap ayarları.

## Gösterilenler
- Görünüm: Sistem / Açık / Koyu
- Hesap: E-posta (salt okunur), Şifreyi değiştir ›, Çıkış yap, Hesabı sil (kırmızı)
- Hakkında: Nasıl çalışır? ›, Kullanım koşulları ve gizlilik ›, Sürüm (1.2.0)

## Kullanıcı işlemleri
- Tema seçimi anında uygulanır
- Şifreyi değiştir → /settings/change-password
- Çıkış yap (onaylı)
- Hesabı sil → /settings/delete-account
- Nasıl çalışır? → tanıtım
- Koşullar → /terms

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Statik + oturum bilgisi

## Veri ve yetki
- SettingsProvider, SessionProvider

## Kabul ölçütleri
- Koyu tema seçilip uygulama kapatılıp açılınca koyu kalır
