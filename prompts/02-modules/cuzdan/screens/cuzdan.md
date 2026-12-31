# Ekran: Cüzdan

| | |
|---|---|
| Dosya | `lib/screens/wallet/wallet_screen.dart` |
| Rota | `/wallet` |
| Erişim | Cüzdan sahibi |

## Amaç
Kredi durumu ve hareket geçmişi.

## Gösterilenler
- Sarı kutu: Harcanabilir kredi, "{n} kredi devam eden anlaşmalarda bloke", açıklama
- Hareketler: tür (Hoş geldin kredisi, Bloke edildi, İade, Kazanıldı / Blokeden aktarıldı), ilgili ilan başlığı, tarih, bakana göre işaret ve renk (+ yeşil / −)

## Kullanıcı işlemleri
- Geri

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Boş: "Henüz hareket yok" + "Kredi kazandıkça ve harcadıkça burada görünür."
- Hata: "Hareketler yüklenemedi."

## Veri ve yetki
- wallets/{uid} (sahibi), credit_transactions where participants contains uid

## Kabul ölçütleri
- Kayıttan sonra +3; kabulde bloke; çift onayda ilan sahibinde +X görünür
