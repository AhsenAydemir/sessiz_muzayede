# Ekran: Hesabın askıya alındı

| | |
|---|---|
| Dosya | `lib/screens/auth/banned_screen.dart` |
| Rota | `/banned` |
| Erişim | Askıya alınmış kullanıcı |

## Amaç
Yönetici tarafından askıya alınan kullanıcının görebildiği tek ekran.

## Gösterilenler
- "Hesabın askıya alındı" ve açıklama

## Kullanıcı işlemleri
- Çıkış yap

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Statik

## Veri ve yetki
- users.isBanned canlı dinlenir; rules isBanned kullanıcının yazmasını reddeder

## Kabul ölçütleri
- Yönetici askıya aldığı anda kullanıcı bu ekrana geçer; askı kalkınca Keşfet'e döner
