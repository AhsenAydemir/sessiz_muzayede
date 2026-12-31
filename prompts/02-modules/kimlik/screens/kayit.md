# Ekran: Kayıt

| | |
|---|---|
| Dosya | `lib/screens/auth/register_screen.dart` |
| Rota | `/register` |
| Erişim | Ziyaretçi |

## Amaç
Yeni hesap oluşturur; 3 hoş geldin kredisi verir ve doğrulama e-postası gönderir.

## Gösterilenler
- Başlık "Hesap oluştur"
- Ad Soyad, E-posta, Şifre (en az 6), Şifre tekrar
- Onay kutusu: "Kullanım koşullarını ve KVKK aydınlatma metnini okudum, kabul ediyorum." + Metni oku
- Bilgi: kayıtta 3 hoş geldin kredisi

## Kullanıcı işlemleri
- Kayıt ol → hesap + profil + cüzdan + hoş geldin kredisi (tek transaction)
- Metni oku → /terms
- Giriş yap → /login

## Doğrulama ve hata mesajları
- Kutu işaretli değil: "Kayıt olmak için onaylamalısın."
- "Şifreler aynı değil"
- "Bu e-posta ile zaten bir hesap var."
- "Şifre çok zayıf. En az 6 karakter kullan."

## Durumlar (yükleniyor / boş / hata)
- Gönderilirken yükleniyor
- Hata: SnackBar

## Veri ve yetki
- users, wallets, credit_transactions/{uid}_welcome (create kuralları: rol user, ban false, bakiye 3)

## Kabul ölçütleri
- Kayıttan sonra E-posta doğrulama ekranı açılır; cüzdanda 3 kredi görünür
