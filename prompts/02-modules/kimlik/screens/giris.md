# Ekran: Giriş

| | |
|---|---|
| Dosya | `lib/screens/auth/login_screen.dart` |
| Rota | `/login` |
| Erişim | Ziyaretçi |

## Amaç
E-posta ve şifreyle giriş.

## Gösterilenler
- Başlık "Hoş geldin"
- E-posta, Şifre (göster/gizle)
- Giriş yap butonu
- Şifremi unuttum
- Hesabın yok mu? Kayıt ol

## Kullanıcı işlemleri
- Giriş yap → AuthFormProvider.signIn()
- Şifremi unuttum → /forgot-password
- Kayıt ol → /register

## Doğrulama ve hata mesajları
- Boş / geçersiz e-posta, kısa şifre: alan altında uyarı
- Yanlış bilgiler: "E-posta veya şifre hatalı."
- Çok deneme: "Çok fazla deneme yapıldı..."
- Ağ yok: "İnternet bağlantısı yok."

## Durumlar (yükleniyor / boş / hata)
- Gönderilirken butonda yükleniyor, tekrar basılamaz
- Hata: SnackBar

## Veri ve yetki
- FirebaseAuth.signInWithEmailAndPassword (auth_service)

## Kabul ölçütleri
- Doğru bilgilerle giriş Keşfet'i açar; yanlış bilgide Türkçe mesaj, uygulama çökmez
