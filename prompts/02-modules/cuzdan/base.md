# Modül: Cüzdan ve kredi

## Amaç ve kapsam
Kullanıcının harcanabilir ve bloke kredisini, bütün kredi hareketlerini gösterir. Kredi hareketlerini diğer modüller
(kayıt, kabul, iptal, onay, yönetici kararı) transaction ile oluşturur; cüzdan ekranı sadece okur.

## Gereksinimler
FR-6.1, FR-6.2.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Cüzdan | [screens/cuzdan.md](screens/cuzdan.md) |
(Özet ayrıca Profil'de "Cüzdanım" kartında ve üst çubuktaki kredi rozetinde.)

## Kod
`services/wallet_service.dart`, `providers/wallet_provider.dart` (oturuma bağlı, canlı), `widgets/credit_badge.dart`, `widgets/credit_pill.dart`.

## Koleksiyonlar
`wallets/{uid}`, `credit_transactions/{txId}`.

## Test
"Cüzdan", "Onay, aktarım ve değerlendirme".
