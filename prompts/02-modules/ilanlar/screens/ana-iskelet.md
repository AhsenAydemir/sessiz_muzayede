# Ekran: Ana iskelet (alt menü)

| | |
|---|---|
| Dosya | `lib/screens/home/home_shell.dart` |
| Rota | `/ (StatefulShellRoute)` |
| Erişim | Giriş yapmış herkes |

## Amaç
Alt gezinme çubuğunu ve sekmeleri taşır.

## Gösterilenler
- Alt menü: Keşfet, Anlaşma, İlan ver (+), Mesajlar (okunmamış sayısı rozeti), Profil
- Seçili sekme lime zeminli

## Kullanıcı işlemleri
- Sekmeye dokun → o dal açılır (sayfa en üstten)
- + (İlan ver) sekme değildir, ilan formunu açar

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- —

## Veri ve yetki
- StatefulShellRoute; ChatProvider.unreadCount

## Kabul ölçütleri
- Sekme değiştirip geri dönünce sayfa en üstten açılır
