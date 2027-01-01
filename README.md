# Müzayede

**Bildiğini öğret, kredi kazan; kredinle başkasından öğren.**

Müzayede, kullanıcıların bildikleri bir beceriyi (İngilizce, pilates, veri tabanı, keman…) birbirlerine öğrettiği bir yetenek takası uygulaması. Para yok, **kredi** var. Öğreten kişi ilan açar; öğrenmek isteyenler **kapalı teklif** verir. Teklifleri yalnızca ilan sahibi görür ve birini seçer. Görüşme 1 saattir. İki taraf da görüşmeyi onaylayınca bloke edilen kredi öğretene geçer.

Mobil Yazılım Geliştirme dersi dönem projesi. Flutter + Firebase ile ve **PDD (Prompt Driven Development)** yaklaşımıyla geliştirildi.

<p>
  <a href="https://github.com/AhsenAydemir/sessiz_muzayede/releases/latest"><b>⬇ Android APK'yı indir (son sürüm)</b></a>
</p>

<img src="docs/indir_qr.png" width="160" alt="İndirme QR kodu">

## Ekranlar

<table>
  <tr>
    <td><img src="docs/ekranlar/01_kesfet.jpg" width="220"><br>Keşfet: arama, kategoriler</td>
    <td><img src="docs/ekranlar/02_ilan_detayi.jpg" width="220"><br>İlan detayı: kapalı teklif</td>
    <td><img src="docs/ekranlar/03_ilan_ver.jpg" width="220"><br>İlan ver</td>
  </tr>
  <tr>
    <td><img src="docs/ekranlar/04_gorusmeyi_planla.jpg" width="220"><br>Görüşmeyi planla (Meet)</td>
    <td><img src="docs/ekranlar/05_anlasma_harita.jpg" width="220"><br>Yüz yüze: harita + yol tarifi</td>
    <td><img src="docs/ekranlar/06_anlasma_onay.jpg" width="220"><br>Çift onay</td>
  </tr>
  <tr>
    <td><img src="docs/ekranlar/07_cuzdan.jpg" width="220"><br>Cüzdan ve hareketler</td>
    <td><img src="docs/ekranlar/08_profil.jpg" width="220"><br>Profil</td>
    <td><img src="docs/ekranlar/09_ayarlar.jpg" width="220"><br>Ayarlar</td>
  </tr>
</table>

## Nasıl çalışır?

1. **İlan ver:** Öğreten kişi beceriyi, başlığı, açıklamayı, en az krediyi ve teklif süresini girer.
2. **Teklif ver:** Öğrenmek isteyen, en az kredi ile kullanılabilir bakiyesi arasında bir teklif verir. Teklif miktarları gizlidir; ilanda sadece "3 kişi teklif verdi" görünür.
3. **Kabul:** İlan sahibi bir teklifi kabul eder. Anlaşma oluşur, teklif verenin kredisi **bloke** edilir ve diğer teklifler reddedilir.
4. **Görüşmeyi planla:** İlan sahibi tarih-saati ve şunlardan birini girer:
   - **Online:** Google Meet bağlantısı
   - **Yüz yüze:** Uygulamanın içindeki haritadan, GPS konumuyla seçilen buluşma noktası
5. **Görüşme:** İki taraf da "Hazırım" deyince 1 saatlik sayaç başlar.
6. **Onay ve değerlendirme:** İki taraf da onaylayınca kredi öğretene aktarılır ve taraflar birbirini puanlar. Sorun varsa uyuşmazlık açılır; moderatör karar verir.

## Özellikler

| Alan | Neler var? |
|---|---|
| Kimlik doğrulama | Kayıt (kullanım koşulları onayı), e-posta doğrulama, giriş, çıkış, şifre sıfırlama, şifre değiştirme, hesap silme |
| Roller | **Kullanıcı**, **Moderatör** (uyuşmazlık ve şikâyetler), **Yönetici** (kullanıcılar, roller, askıya alma, katalog, istatistik, işlem kaydı) |
| Arama ve filtre | Beceri veya kişi araması, kategoriler, "Tüm açık ilanlar" filtreleri |
| İletişim | Birebir mesajlaşma (kopyala, 15 dk içinde düzenle, sil, okundu tikleri, gün ayraçları), uygulama içi bildirimler |
| Kredi | Cüzdan, bloke, aktarım ve iade hareketleri (silinemez kayıtlar) |
| Cihaz özellikleri | **Kamera** (profil fotoğrafı, izin penceresiyle), **GPS** ve **uygulama içi harita** (OpenStreetMap), Meet ve Google Haritalar'ı açma |
| Arayüz | Açık ve koyu tema, responsive düzen, her listede yükleniyor / hata / boş ekranları |

## Teknoloji

- **Flutter / Dart 3** (Material 3), hedef platform Android
- **Firebase Authentication** (e-posta/şifre), **Cloud Firestore** (Spark planı)
- **provider** (durum yönetimi), **go_router** (rol bazlı yönlendirme)
- **image_picker** + **permission_handler** (kamera), **geolocator** (GPS), **flutter_map** + **latlong2** (harita)
- **url_launcher**, **shared_preferences**, **intl** (Türkçe tarih)

Paketlerin listesi ve kurulu sürümleri: `prompts/03-quality/paketler-ve-surumler.md`.

## Mimari

```
Ekran (screens/)  →  Provider (providers/)  →  Service (services/)  →  Firebase
arayüz               durum: yükleniyor/hata      Firestore okuma/yazma,     Security Rules
                                                 transaction                ile kontrol
```

```
lib/
  core/       sabitler, router, tema, yardımcılar
  models/     Firestore belgelerinin Dart sınıfları (fromMap / toMap)
  services/   Firebase ile konuşan sınıflar
  providers/  ekran durumu (ChangeNotifier)
  screens/    37 ekran, özelliklere göre klasörlenmiş
  widgets/    ortak bileşenler
```

## Veri modeli (17 koleksiyon)

`users`, `wallets`, `credit_transactions`, `categories`, `skills`, `listings`, `favorites`, `bids`, `agreements`, `conversations`, `messages` (alt koleksiyon), `notifications`, `reviews`, `disputes`, `reports`, `avatars`, `admin_logs`

Alanlar, ilişkiler, transaction'lar ve sorgular: `prompts/00-proje/04-veritabani.md`.

Kredi aktarımı, teklif kabulü ve iade gibi birden çok belgeyi değiştiren işlemler **transaction** ile yapılır; ya hepsi olur ya hiçbiri.

## Güvenlik

Yetkilendirme sadece butonları gizleyerek yapılmıyor. Her okuma ve yazma **`firestore.rules`** ile sunucu tarafında da kontrol ediliyor. Varsayılan "her şey kapalı"; açılan her yetki kuralda tek tek yazılı. Bazı örnekler:

- Bir kullanıcı sadece kendi ilanını düzenleyebilir.
- Teklif, en az krediden küçük ya da bakiyeden büyük olamaz.
- Kredi hareketleri değiştirilemez ve silinemez.
- Kullanıcı rolünü sadece yönetici değiştirebilir.

## PDD dokümantasyonu

Promptlar kod gibi konu konu ayrılmıştır; dizin ve "hangi konunun promptu nerede?" tablosu: **[prompts/README.md](prompts/README.md)**.

```
prompts/
  00-proje/      genel bakış, fonksiyonel gereksinimler, mimari, veritabanı, arayüz, kurulum
  01-security/   authentication.md, authorization.md
  02-modules/    12 özellik modülü: base.md, rules.md, screens/<ekran>.md (her ekran ayrı dosya)
  03-quality/    kod-kurallari.md, paketler-ve-surumler.md
  log.md         tarihli prompt ve karar kaydı
  arsiv/         geliştirme aşamalarının özgün promptları
docs/test_senaryolari.md   test senaryoları ve sonuçları
```

## Kurulum (geliştirici)

```powershell
git clone https://github.com/AhsenAydemir/sessiz_muzayede.git
cd sessiz_muzayede
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure --project=<firebase-proje-id> --platforms=android
flutter run
```

Firebase Console'da yapılacaklar:
1. Authentication'da **E-posta/Şifre** girişini aç.
2. Firestore veritabanını oluştur.
3. `firestore.rules` içeriğini **Rules** sekmesine yapıştırıp yayınla.
4. İlk yöneticiyi elle ata: `users/{uid}.role = "admin"`.

`lib/firebase_options.dart` ve `android/app/google-services.json` güvenlik için repoda yok; `flutterfire configure` bunları oluşturur.

## Bilinen sınırlamalar

- **Push bildirim yok.** Bildirimler uygulama içinde görünür. Telefona bildirim göndermek bir sunucu (Cloud Functions, ücretli Blaze planı) gerektiriyor. Gönderim anahtarını uygulamanın içine koymak ise güvenlik açığı olurdu.
- **Otomatik güncelleme yok.** Uygulama Play Store'da değil; yeni sürüm aynı linkten indirilip eskisinin üstüne kurulur. Kurulumda Play Protect'in "tara" uyarısı normaldir.
- **E-posta doğrulama sadece bağlantıyla** yapılıyor; kodla doğrulama sunucu gerektiriyor.
- **Meet toplantısı elle oluşturuluyor.** Otomatik oluşturma Google hesabıyla giriş ve Google'ın uygulama onayını gerektiriyor.
- **Kişi araması istemcide** yapılıyor (Firestore metin içi aramayı desteklemiyor); kullanıcı sayısı küçükken yeterli.
- **E-posta adresleri** `users` belgesinde tutulduğu için giriş yapmış diğer kullanıcılar tarafından okunabilir. Gerçek bir yayında e-posta ayrı, sadece sahibinin okuyabildiği bir belgeye taşınmalı.
