# Ekran: Hesabı sil

| | |
|---|---|
| Dosya | `lib/screens/settings/delete_account_screen.dart` |
| Rota | `/settings/delete-account` |
| Erişim | Giriş yapmış herkes (bloke kredisi yoksa) |

## Amaç
Hesabı kalıcı olarak siler (KVKK ve mağaza kuralları gereği).

## Gösterilenler
- "Silinince ne olur?" listesi (geri alınamaz, krediler silinir, ilanlar iptal, teklifler geri çekilir, profil/fotoğraf/favoriler silinir, geçmiş kayıtlarda ad kalır)
- Şifren (güvenlik için)
- Hesabı sil (kırmızı)

## Kullanıcı işlemleri
- Hesabı sil → önce şifre + bloke kontrolü → onay penceresi → silme → "Hesabın silindi." → giriş ekranı

## Doğrulama ve hata mesajları
- Yanlış şifre: "Şifre hatalı." (pencere açılmaz)
- Bloke kredi: "Süren bir anlaşman varsa önce onu tamamlaman ya da iptal etmen gerekir."

## Durumlar (yükleniyor / boş / hata)
- Silme sırasında yükleniyor, buton kilitli

## Veri ve yetki
- SessionProvider.verifyForDeletion() → deleteAccount(); rules: users delete sadece kendisi ve blocked == 0

## Kabul ölçütleri
- Silinen hesapla tekrar giriş yapılamaz; o e-postayla yeni kayıt açılabilir
