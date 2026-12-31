# Proje genel bakış: Müzayede

> **Yapay zekâya:** Bu projede kod üretmeden önce sırasıyla şunları oku:
> 1) bu dosya, 2) [../03-quality/kod-kurallari.md](../03-quality/kod-kurallari.md),
> 3) [03-mimari.md](03-mimari.md), 4) [04-veritabani.md](04-veritabani.md),
> 5) [../01-security/](../01-security/authentication.md), 6) üzerinde çalışılan modülün `base.md`, `rules.md` ve ilgili `screens/*.md` dosyası.
> Bu dosyalarda yazmayan bir özellik, paket veya ekran ekleme; belirsizlik varsa sor.

## 1. Problem

Herkesin öğretebileceği bir şey var, ama özel ders pahalı. Müzayede, kullanıcıların bildikleri bir beceriyi
**para yerine krediyle** birbirlerine öğrettiği bir yetenek takası uygulamasıdır.

## 2. Temel akış

1. **İlanı öğreten açar** ("Ne öğretiyorsun?"): beceri, başlık, açıklama, **en az kredi**, teklif süresi.
2. Öğrenmek isteyen ilanı bulur ve **kapalı teklif** verir (sessiz müzayede): teklif ≥ en az kredi ve ≤ kullanılabilir bakiye. Teklif verenler birbirinin tutarını göremez; ilanda sadece "{n} kişi teklif verdi" görünür.
3. İlan sahibi bir teklifi **kabul eder** ya da **reddeder**. Karşı teklif yok. Kabulde **anlaşma** oluşur, teklif verenin kredisi **bloke** edilir, diğer teklifler reddedilir.
4. İlan sahibi görüşmeyi planlar: **Online** (Google Meet bağlantısı) ya da **Yüz yüze** (uygulama içi haritadan, GPS ile seçilen buluşma noktası) + zorunlu tarih-saat.
5. İki taraf da **Hazırım** deyince 1 saatlik sayaç başlar. Her görüşme **sabit 1 saattir**; kredi miktarı teklifle belirlenir.
6. Görüşme bitince iki taraf da **onaylar** → bloke kredi ilan sahibine **aktarılır**; taraflar birbirini 1–5 yıldızla değerlendirir.
7. Sorun olursa **uyuşmazlık** açılır: moderatör inceler, yönetici iade ya da aktarım kararı verir.

Kayıtta her kullanıcıya **3 hoş geldin kredisi** verilir. Para, ödeme sistemi ve satın alma YOKTUR.

## 3. Roller

| Rol | Ne yapar? |
|---|---|
| Kullanıcı | İlan verir, teklif verir, görüşme yapar, mesajlaşır, değerlendirir, şikâyet ve uyuşmazlık açar |
| Moderatör | + şikâyetleri çözer, ilanları gizler/gösterir, uyuşmazlıkları incelemeye alır |
| Yönetici | + kullanıcı rolü ve askısı, kategori/beceri kataloğu, istatistik, işlem kaydı, uyuşmazlık kararı |

Ayrıntı: [../01-security/authorization.md](../01-security/authorization.md).

## 4. Modüller

| Modül | Kapsam |
|---|---|
| [kimlik](../02-modules/kimlik/base.md) | Açılış, tanıtım, kayıt, giriş, şifremi unuttum, e-posta doğrulama, koşullar, askı ekranı |
| [profil](../02-modules/profil/base.md) | Kendi profilim, başkasının profili, profili düzenle, profil fotoğrafı (kamera) |
| [ilanlar](../02-modules/ilanlar/base.md) | Keşfet, arama, tüm açık ilanlar, ilan detayı, ilan ver/düzenle, ilanlarım, favoriler |
| [teklifler](../02-modules/teklifler/base.md) | Teklif ver, gelen teklifler, tekliflerim |
| [anlasma](../02-modules/anlasma/base.md) | Anlaşmalar, görüşme planı (Meet / harita + GPS), sayaç, onay, iptal |
| [cuzdan](../02-modules/cuzdan/base.md) | Bakiye, bloke, kredi hareketleri |
| [mesajlar](../02-modules/mesajlar/base.md) | Sohbet listesi, birebir sohbet |
| [bildirimler](../02-modules/bildirimler/base.md) | Uygulama içi bildirimler |
| [degerlendirme](../02-modules/degerlendirme/base.md) | 1–5 yıldız + yorum |
| [moderasyon](../02-modules/moderasyon/base.md) | Şikâyet, uyuşmazlık, moderatör paneli |
| [yonetim](../02-modules/yonetim/base.md) | Yönetici paneli: kullanıcılar, katalog, istatistik, işlem kaydı |
| [ayarlar](../02-modules/ayarlar/base.md) | Tema, şifreyi değiştir, hesabı sil, hakkında |

## 5. Teknoloji (değiştirilemez)

Flutter / Dart 3 (Material 3), hedef Android · Firebase Authentication + Cloud Firestore (Spark planı, Cloud Functions ve Storage yok) · provider · go_router.
Paketlerin tam listesi ve sürümleri: [../03-quality/paketler-ve-surumler.md](../03-quality/paketler-ve-surumler.md).

## 6. Kapsam dışı (bilinçli kararlar)

| Yok | Neden |
|---|---|
| Push bildirim | Gönderim sunucu (Cloud Functions, Blaze) ister; anahtarı istemciye koymak güvenlik açığı |
| OTP / MFA, kodla e-posta doğrulama | Sunucu ve ücretli Identity Platform ister |
| "Şunu öğrenmek istiyorum" talep ilanı | Tek akış: ilanı öğreten açar (8. tur kararı) |
| Otomatik Meet toplantısı | Google OAuth + uygulama onayı ister |
| Para / ödeme | Sadece kredi |

## 7. Sözlük

| Terim | Anlamı |
|---|---|
| Kredi | Uygulamanın tek değer birimi; tam sayı, > 0 |
| Harcanabilir / Bloke | `wallets.balance` / `wallets.blocked` |
| Kapalı teklif | Miktarını sadece ilan sahibinin gördüğü teklif |
| Anlaşma | Kabul edilen teklifle oluşan görüşme kaydı (id = teklif id) |
| Görüşme | 1 saatlik online ya da yüz yüze buluşma |
| Personel | Moderatör ve yönetici |
| Tur | Kullanıcı geri bildirimiyle yapılan düzeltme turu (log.md'de tarihli) |
