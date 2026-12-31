# Ekran: Moderatör paneli

| | |
|---|---|
| Dosya | `lib/screens/moderator/moderator_home_screen.dart` |
| Rota | `/moderator` |
| Erişim | Moderatör, yönetici |

## Amaç
Açık şikâyetler, uyuşmazlıklar ve gizli ilanlar.

## Gösterilenler
- Şikâyetler: hedef türü ve adı, sebep, tarih
- Uyuşmazlıklar: durum, sebep
- Gizli ilanlar

## Kullanıcı işlemleri
- Şikâyet: Çözüldü / Reddet (onaylı, kayıt tutulur)
- Uyuşmazlığa dokun → detay
- Gizli ilan: aç / Tekrar göster

## Doğrulama ve hata mesajları
- "İşlem yapılamadı."

## Durumlar (yükleniyor / boş / hata)
- Boş durumlar: "Kullanıcıların şikâyetleri burada sırayla görünür.", "Taraflar \"Sorun var\" dediğinde burada görünür.", "Moderatörlerin gizlediği ilanlar burada listelenir."
- Her bölüm için ayrı hata mesajı

## Veri ve yetki
- reports (status open), disputes, listings (isHidden); rules: isStaff()

## Kabul ölçütleri
- Normal kullanıcı /moderator adresine gidemez (router) ve verileri okuyamaz (rules)
