# Ekran: Şifreyi değiştir

| | |
|---|---|
| Dosya | `lib/screens/settings/change_password_screen.dart` |
| Rota | `/settings/change-password` |
| Erişim | Giriş yapmış herkes |

## Amaç
Mevcut şifreyle doğrulayıp yeni şifre belirler.

## Gösterilenler
- Mevcut şifre, Yeni şifre, Yeni şifre (tekrar) (göster/gizle)
- Kaydet
- Şifreni mi unuttun?

## Kullanıcı işlemleri
- Kaydet → reauthenticate + updatePassword → "Şifren değiştirildi."
- Şifreni mi unuttun? → sıfırlama e-postası ("E-posta gönderildi.")

## Doğrulama ve hata mesajları
- "Mevcut şifreni gir"
- Yanlış mevcut şifre: "Şifre hatalı."
- "Şifreler aynı değil"
- "Yeni şifre eskisiyle aynı olamaz"
- En az 6 karakter

## Durumlar (yükleniyor / boş / hata)
- Kaydederken yükleniyor

## Veri ve yetki
- FirebaseAuth (auth_service)

## Kabul ölçütleri
- Yeni şifreyle çıkış-giriş yapılabilir
