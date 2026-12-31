# Prompt dokümanları (PDD)

Bu klasör, Müzayede uygulamasının **Prompt Driven Development** dokümanlarıdır. Uygulamanın bütün kodu
bu dokümanlar yapay zekâya verilerek üretildi ve her değişiklikte önce bu dokümanlar güncellendi.
Kodu paketlere ayırdığımız gibi promptlar da konu konu ayrılmıştır.

## Yapı

```
prompts/
├─ 00-proje/                 Projenin tamamı için bağlam
│  ├─ 01-genel-bakis.md      problem, akış, roller, modüller, kapsam dışı, sözlük (İLK OKUNACAK)
│  ├─ 02-fonksiyonel.md      bütün gereksinimler (FR / NFR), modüllere bağlantılı
│  ├─ 03-mimari.md           katmanlar, başlatma, yönlendirme, dosya listesi
│  ├─ 04-veritabani.md       17 koleksiyon, alanlar, ilişkiler, transaction'lar, indeksler
│  ├─ 05-arayuz.md           tasarım dili, renk, yazı, bileşenler, ekran desenleri
│  └─ 06-kurulum-ve-yayin.md kurulum, Firebase Console, APK yayını
├─ 01-security/
│  ├─ authentication.md      giriş yöntemi, şifre saklama, token (JWT), doğrulama, şifremi unuttum, MFA
│  └─ authorization.md       roller, ekran erişimi, CRUD yetki tablosu, Security Rules ilkeleri
├─ 02-modules/               Her özellik bir modül
│  └─ <modül>/
│     ├─ base.md             amaç, kapsam, gereksinimler, ekran listesi, kod dosyaları, ilişkiler
│     ├─ rules.md            iş kuralları, durum makineleri, alanlar, doğrulamalar
│     └─ screens/<ekran>.md  her ekran ayrı dosya: amaç, gösterilenler, işlemler, hatalar, durumlar, yetki, kabul ölçütleri
├─ 03-quality/
│  ├─ kod-kurallari.md       isimlendirme, uzunluk sınırları, katmanlar, hata yönetimi, yorumlar, git
│  └─ paketler-ve-surumler.md izin verilen paketler, Android izinleri, kurulu sürümler
├─ log.md                    tarihli prompt ve karar kaydı (5 Aralık → bugün)
└─ arsiv/                    geliştirme sırasındaki aşama promptları (izlenebilirlik için)
```

## Hangi konunun promptu nerede?

| Soru | Dosya |
|---|---|
| Login / kayıt / şifremi unuttum ekranı | [02-modules/kimlik/screens/](02-modules/kimlik/screens/giris.md) |
| Şifre nasıl saklanıyor, token ne, MFA var mı? | [01-security/authentication.md](01-security/authentication.md) |
| Hangi rol neyi görür / yapar? | [01-security/authorization.md](01-security/authorization.md) |
| Kod yazım kuralları, isimlendirme | [03-quality/kod-kurallari.md](03-quality/kod-kurallari.md) |
| Hangi kütüphane, hangi sürüm? | [03-quality/paketler-ve-surumler.md](03-quality/paketler-ve-surumler.md) |
| Veritabanı / koleksiyonlar | [00-proje/04-veritabani.md](00-proje/04-veritabani.md) |
| İlan verme | [02-modules/ilanlar/screens/ilan-ver.md](02-modules/ilanlar/screens/ilan-ver.md) |
| Kapalı teklif | [02-modules/teklifler/](02-modules/teklifler/base.md) |
| Google Meet, GPS, harita | [02-modules/anlasma/](02-modules/anlasma/base.md) |
| Kamera (profil fotoğrafı) | [02-modules/profil/rules.md](02-modules/profil/rules.md) |
| Kredi, bloke, aktarım | [02-modules/cuzdan/rules.md](02-modules/cuzdan/rules.md) |
| Bildirimler | [02-modules/bildirimler/](02-modules/bildirimler/base.md) |
| Yönetici / moderatör paneli | [02-modules/yonetim/](02-modules/yonetim/base.md), [02-modules/moderasyon/](02-modules/moderasyon/base.md) |
| Hangi gün hangi prompt verildi? | [log.md](log.md) |

## Modüller

| Modül | Ekranlar |
|---|---|
| [kimlik](02-modules/kimlik/base.md) | Açılış, Tanıtım, Giriş, Kayıt, Şifremi unuttum, E-posta doğrulama, Koşullar, Askıya alındı, Sayfa bulunamadı |
| [profil](02-modules/profil/base.md) | Profilim, Kullanıcı profili, Profili düzenle |
| [ilanlar](02-modules/ilanlar/base.md) | Ana iskelet, Keşfet, Tüm açık ilanlar, İlan detayı, İlan ver, İlanlarım, Favorilerim |
| [teklifler](02-modules/teklifler/base.md) | Teklif ver, Gelen teklifler, Tekliflerim |
| [anlasma](02-modules/anlasma/base.md) | Anlaşmalar, Anlaşma detayı, Görüşmeyi planla, Konum seç |
| [cuzdan](02-modules/cuzdan/base.md) | Cüzdan |
| [mesajlar](02-modules/mesajlar/base.md) | Mesajlar, Sohbet |
| [bildirimler](02-modules/bildirimler/base.md) | Bildirimler |
| [degerlendirme](02-modules/degerlendirme/base.md) | Değerlendir |
| [moderasyon](02-modules/moderasyon/base.md) | Moderatör paneli, Uyuşmazlık detayı, Şikâyet et, Sorun bildir |
| [yonetim](02-modules/yonetim/base.md) | Admin paneli, Kullanıcılar, Katalog, İstatistikler, İşlem kayıtları |
| [ayarlar](02-modules/ayarlar/base.md) | Ayarlar, Şifreyi değiştir, Hesabı sil |

## Yapay zekâya nasıl verilir?

1. Her istekte önce `00-proje/01-genel-bakis.md` ve `03-quality/kod-kurallari.md`.
2. Veri veya yetkiyle ilgiliyse `00-proje/04-veritabani.md` ve `01-security/`.
3. Üzerinde çalışılan modülün `base.md` + `rules.md` + ilgili `screens/*.md`.
4. İstek: "Şu ekran dosyasındaki kabul ölçütlerini karşılayacak şekilde ... yap; kurallar dışına çıkma."
5. Çıktı kontrol edilir (`flutter analyze`, telefonda test, kullanılan paket ve sürüm), sonra `log.md`'ye yazılır.

## Kod ile tutarlılık

Dokümanlar uygulamanın **v1.2.0** haline göre yazılmıştır (31 Aralık 2026). Eski kararlar `arsiv/` klasöründe ve `log.md`'de durur.
