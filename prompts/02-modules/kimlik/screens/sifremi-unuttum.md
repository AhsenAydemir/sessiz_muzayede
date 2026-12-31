# Ekran: Şifremi unuttum

| | |
|---|---|
| Dosya | `lib/screens/auth/forgot_password_screen.dart` |
| Rota | `/forgot-password` |
| Erişim | Ziyaretçi |

## Amaç
Şifre sıfırlama bağlantısı gönderir.

## Gösterilenler
- "Şifreni mi unuttun?" ve açıklama
- E-posta alanı
- Bağlantı gönder
- Gönderilince: "{e-posta} adresine şifre sıfırlama bağlantısı gönderdik. Gelen kutunu ve spam klasörünü kontrol et." + Girişe dön

## Kullanıcı işlemleri
- Bağlantı gönder → sendPasswordResetEmail (Türkçe)
- Girişe dön

## Doğrulama ve hata mesajları
- Geçersiz e-posta: alan uyarısı
- Ağ hatası: "İnternet bağlantısı yok." (ekran açık kalır, tekrar denenebilir)
- Kayıtlı olmayan adres için de aynı başarı mesajı (hesap varlığı sızdırılmaz)

## Durumlar (yükleniyor / boş / hata)
- Gönderilirken yükleniyor
- Hata: SnackBar "Gönderilemedi."

## Veri ve yetki
- FirebaseAuth.sendPasswordResetEmail

## Kabul ölçütleri
- Gelen e-postadaki bağlantıyla yeni şifre belirlenip giriş yapılabilir
