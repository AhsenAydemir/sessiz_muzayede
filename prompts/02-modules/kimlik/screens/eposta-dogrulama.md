# Ekran: E-posta doğrulama

| | |
|---|---|
| Dosya | `lib/screens/auth/verify_email_screen.dart` |
| Rota | `/verify-email` |
| Erişim | Doğrulanmamış yeni hesap |

## Amaç
E-postadaki doğrulama linkine tıklanana kadar uygulamayı kilitler.

## Gösterilenler
- "E-postanı doğrula", kullanıcının e-postası
- "Linke tıkla, sonra buraya dön." ve spam uyarısı
- Doğruladım, Tekrar gönder ({n} sn sayaçlı), Çıkış yap

## Kullanıcı işlemleri
- Otomatik: 5 saniyede bir reloadUser()
- Doğruladım: anında kontrol
- Tekrar gönder: 60 saniyede bir
- Çıkış yap

## Doğrulama ve hata mesajları
- "Henüz doğrulanmamış. E-postadaki linke tıkladıktan sonra tekrar dene."
- "Doğrulama e-postası tekrar gönderildi."

## Durumlar (yükleniyor / boş / hata)
- Kontrol sırasında buton yükleniyor

## Veri ve yetki
- FirebaseAuth.currentUser.emailVerified; Timer'lar dispose()'da iptal edilir

## Kabul ölçütleri
- Linke tıklayıp uygulamaya dönünce birkaç saniye içinde Keşfet açılır
