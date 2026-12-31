# Ekran: Sorun bildir (alt sayfa)

| | |
|---|---|
| Dosya | `lib/widgets/dispute_sheet.dart` |
| Rota | `alt sayfa (anlaşma detayı: Sorun var)` |
| Erişim | Anlaşmanın tarafı |

## Amaç
Anlaşmada uyuşmazlık açmak.

## Gösterilenler
- "Sorun bildir", "Bir moderatör inceler, yönetici iade ya da aktarım kararı verir."
- Sebep seçimi
- Ne oldu? (en az 20 karakter; örnek: "Saatinde bağlantıya girmedi, mesajlara da cevap vermiyor.")
- Sorunu bildir

## Kullanıcı işlemleri
- Gönder → "Sorun bildirildi. Kredi karar verilene kadar bloke."

## Doğrulama ve hata mesajları
- "Bir sebep seç"
- "Ne olduğunu en az 20 karakterle anlat"

## Durumlar (yükleniyor / boş / hata)
- Gönderirken yükleniyor

## Veri ve yetki
- disputes create + agreements disputed (transaction)

## Kabul ölçütleri
- Anlaşma "Uyuşmazlık" durumuna geçer, kredi bloke kalır
