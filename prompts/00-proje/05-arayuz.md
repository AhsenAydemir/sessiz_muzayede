# Arayüz kuralları (UI/UX, "Canlı ve Cesur")

> Bütün ekranlar bu kılavuza uyar. Kod karşılığı: `lib/core/theme/app_theme.dart`
> (`AppColors`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppTheme`) ve `lib/widgets/neo_box.dart`.
> Renk ve ölçü ekranlarda elle yazılmaz. Ekran bazındaki ayrıntılar: `02-modules/*/screens/`.

## Genel kurallar

- Açık ve koyu tema; varsayılan sistem, seçim Ayarlar'dan (cihaza kaydedilir).
- Boşluk: `AppSpacing` (xs 4, sm 8, md 16, lg 24, xl 32). Köşe: `AppRadius` (sm 12, md 16, lg 24, pill).
- Alt menü 5 öğe: **Keşfet, Anlaşma, İlan ver (+, sekme değil, formu açar), Mesajlar, Profil**. Üstte kredi rozeti ve bildirim zili.
- **Responsive:** sabit piksel genişlik yok. Formlar `maxWidth: 480`, liste/detay `maxWidth: 720` ile ortalanır; uzun içerik kaydırılır.
- Her veri ekranında yükleniyor / hata (Tekrar dene) / boş (açıklama + eylem) durumu.
- Butonlar kısa fiil: "Teklif ver", "Mesaj gönder", "Hesabı sil". Cümle gibi buton yok.
- Arayüzde "ders", "öğrenci", "öğretmen" kelimeleri kullanılmaz: "görüşme", "Teklifi veren", "İlanın sahibi". Metinler bakana göre yazılır ("senin hesabına aktarılır").
- Kredi "5 kredi" diye yazılır; her görüşme "1 saatlik görüşme". Kredi ile saat ilişkilendirilmez.
- Row ya da AlertDialog içindeki FilledButton/OutlinedButton'a `minimumSize: Size(88, 40)` verilir.


## 1. Tasarım dili
```text
Neo-brütalist ve oyunbaz: lila zemin üstünde kalın mürekkep çerçeveli,
BULANIKSIZ ofset gölgeli bloklar; her kategori ve vurgulu kart parlak bir
renk taşır. Genç, enerjik, akılda kalıcı; "yetenek takası" fikrinin
eğlenceli ve paylaşımcı tarafını öne çıkarır.
TEK CESUR UNSUR: çerçeve + sert gölge. Sadece vurgulu bloklarda (NeoBox)
kullanılır; liste, menü, form içi gibi ikincil yüzeyler gölgesiz, düz
çerçeveli kalır. Profil fotoğrafı yoksa kişiler renkli, çerçeveli baş harf avatarlarıyla
gösterilir (fotoğraf `avatars` koleksiyonunda; Storage yok).
```

## 2. Renkler (AppColors)
```text
  ink        #17131F  metin, çerçeve, sert gölge, ana buton zemini
                      (saf siyah değil; lila zemine uyan koyu mor)
  background #F3EEFF  lila sayfa zemini
  surface    #FFFFFF  kart, input, alt menü
  muted      #5D566B  ikincil metin (lila ve beyaz üstünde 4.5:1 geçer)
  Vurgular (accents, bu sırayla döner — accentAt(i)):
    pink #FF9FD0, blue #8FB0FF, yellow #FFD23F, lime #C6F432,
    mint #7BE0B5, orange #FFA463
  Rol eşlemesi: lime = seçili/başarı (seçili sekme, cüzdan),
    yellow = kredi (CreditBadge, CreditPill), pink = profil/FAB,
    blue = herkese açık profil.
  Vurgu zeminlerinde metin HER ZAMAN ink (kontrast ≥ 7:1).
  Koyu tema: background #16121E, surface #221D2E, ink yerine #F3EEFF
  (çerçeve ve gölge açık renk olur), muted #B3ABC4; vurgu blokları aynı
  parlak renkte kalır, içlerindeki metin ink.
```

## 3. Yazı
```text
  Tek aile: Space Grotesk (google_fonts; GoogleFonts.spaceGrotesk her stile
  tek tek uygulanır, bkz. 03b logic). headlineLarge 700, satır 1.0, harf
  aralığı -1.2 (Keşfet başlığı 38 px, 2 satır); headlineMedium 700 1.05
  -0.9; headlineSmall/titleLarge 700; titleMedium/titleSmall/labelLarge 700.
  Gövde 400, satır yüksekliği 1.45.
  YASAKLAR (yapay zekâ şablonu görüntüsü): BÜYÜK HARF etiket, başlıkta tek
  kelimeyi farklı renk/italik yapmak, "A · B · C" orta noktalı bilgi
  dizileri, buton/link sonunda "→", gereksiz üst etiketler.
  Bilgiler cümleyle ya da ayrı etiketlerle yazılır ("12 Ara 2026 tarihinden
  beri üye", TagChip'ler).
```

## 4. Ölçüler
```text
  Boşluk (AppSpacing): xs 4, sm 8, md 16, lg 24, xl 32. Sayfa yatay kenarı 20.
  Yarıçap (AppRadius): sm 10 (çip, etiket, küçük kutu), md 14 (buton, input,
  arama, kategori kutusu), lg 20 (kart, alt sayfa, dialog), pill.
  Çerçeve: 2 px (kart, buton, input, çip); 1.5 px (etiket, seviye rozeti,
  menü ikon kutusu); 2.5 px (logo, büyük avatar).
  Sert gölge (AppShadows.hard): 3 px küçük öğe (rozet, kare buton, kategori),
  4 px standart (kart, arama), 5 px ana blok (cüzdan, profil üstü, giriş
  formu). Bulanıklık her zaman 0.
  Dokunma hedefi ≥ 48×48; buton yüksekliği 54 (Row içinde 52).
```

## 5. Bileşenler
```text
  NeoBox({color, padding, radius=20, shadow=4, borderWidth=2, onTap}):
    Container(sert gölge) > Material(renk, RoundedRectangleBorder + ink
    çerçeve, Clip.antiAlias) > InkWell > Padding. Tüm vurgulu bloklar bu.
  Card (tema): beyaz, 2 px ink çerçeve, radius 20, GÖLGESİZ — ikincil
    listeler (menü, ayarlar, admin listeleri) için.
  FilledButton: ink zemin, beyaz yazı, radius 14, yükseklik 54.
  OutlinedButton: beyaz zemin, 2 px ink çerçeve, ink yazı.
  TextButton: ink, altı çizili.
  FAB: pembe, 2 px ink çerçeve, radius 14, elevation 0.
  Input: beyaz, 2 px ink çerçeve (odakta 3 px), radius 14.
  SearchField: NeoBox(radius 14) içinde çerçevesiz TextField, solda
    search_rounded, sağda tune_rounded filtre. Hint 'Ne öğrenmek istiyorsun?'.
  FilterChip: beyaz + 2 px çerçeve, radius 10; seçili: ink zemin, beyaz yazı.
  TagChip: beyaz (ya da verilen renk) + 1.5 px çerçeve, radius 10, 13 w600.
  CreditBadge: sarı NeoBox(radius 10, gölge 3), toll_rounded + "N kredi".
  CreditPill: sarı, 2 px çerçeve, radius 8, toll_rounded + "N kredi".
  SquareIconButton: beyaz NeoBox(radius 10, gölge 3), 22 px ikon.
  UserAvatar: vurgu rengi (ad karakter kodları toplamı → accentAt), ink
    çerçeveli daire, ink baş harfler w700.
  EmptyState: 80 px lime kare (radius 20, çerçeve + gölge 4) içinde 36 px
    ikon; başlık titleLarge; açıklama muted, ne yapılacağını söyler.
  Alt menü (NavigationBar): beyaz, yükseklik 72; seçili sekme lime zeminli
    2 px çerçeveli kutu (radius 10), etiket w700; diğerleri w500.
  AppBar: zemin rengi, gölgesiz, başlık 22 w700 sola yaslı.
  Switch: açıkken lime ray, ink düğme, ink çerçeve.
  SnackBar: ink zemin, beyaz yazı, radius 14, floating.
  Dialog / alt sayfa: beyaz, 2 px çerçeve, radius 20.
```

## 6. Ekran desenleri
```text
  Keşfet: CustomScrollView + SliverAppBar (floating, snap: aşağı kaydırınca
    gizlenir, yukarıda geri gelir); başlık kullanıcının avatarı (r18,
    fotoğraf varsa fotoğraf) + adı (titleMedium w700); sağda CreditBadge
    (sağ boşluk 4), zil, favoriler. Gövde (8. tur): SearchField ('Beceri ya da kişi
    ara'); altında sarı NeoBox 'Tüm açık ilanlar' girişi
    ('{n} ilan teklif bekliyor', → /listings); 'Kategoriler' ve TÜM
    kategoriler renkli ızgarada (NeoBox, order → accentAt, sabit yükseklik
    128: ikon 26 + ad en çok 2 satır + beceriler en çok 2 satır); kategoriye
    dokununca /listings?category=id. Keşfet'te ilan listesi YOK.
    Arama yazılınca: 'Kişiler (n)' Card içinde en çok 8 ListTile (avatar,
    ad, şehir, sağda yıldız + ortalama (sayı) ya da 'Yeni'), 'İlanlar (n)'
    en çok 5 ListingCard + 'Tümünü gör' (→ /listings?q=).
  Tüm açık ilanlar (/listings): AppBar kategori adı ya da 'Tüm açık
    ilanlar'; SearchField ('İlanlarda ara'), FilterChip'ler (Yeni, 3
    krediden başlayan, Son 2 gün), yatay ChoiceChip kategoriler ('Tüm
    kategoriler' + her kategori ikonlu), '{n} ilan', ListingCard'lar.
  İlan ver formu: başlık 'Ne öğretiyorsun?' + açıklama; ilk alan
    SkillPickerField (aramalı alt sayfa: beceri adı + kategori; seçilince
    'Gitar · Müzik'), Başlık, Açıklama, CreditStepper 'En az kredi', teklif
    süresi çipleri, 'İlanı yayınla'.
  İlan kartı ve detayında kredi rozeti 'En az X kredi'. Detayda ziyaretçi
    butonu 'Teklif ver' (kredisi yetmiyorsa 'Kredin yetmiyor' kapalı +
    açıklama); teklif alt sayfasında kullanılabilir kredi yazar.
  Gelen teklifler: en yüksek kredi üstte.
  Alt menü etiketleri tek satır: Keşfet, Anlaşma, İlan ver, Mesajlar, Profil
    (etiket harf aralığı 0).
  Kaydırma: dört ana sekmede üst çubuk sayfayla kayar (floating + snap);
    geri butonlu iç sayfalarda sabit. Sekme değiştirip geri dönünce sayfa
    en üstten açılır (kaydırma yeri hatırlanmaz).
  Kartlar (ilan, anlaşma, teklif): kişinin avatarı solda üst satırda
    (r18) + ad; sağda süre/durum; sonra başlık; en altta etiketler + kredi.
  Avatar: profil fotoğrafı varsa çerçeveli daire içinde fotoğraf, yoksa baş
    harfler; kendi profilinde sağ altta sarı kamera rozeti (dokun → galeri /
    kaldır).
  Profil sekmesi (TEK profil ekranı, standart sosyal uygulama düzeni):
    pembe NeoBox üst alan (avatar r34 + kamera rozeti, ad, e-posta, çerçeveli
    beyaz meta etiketleri: rol, şehir, '{tarih} tarihinden beri' ve hemen
    bio); avatara dokununca fotoğraf tam ekran (Dialog.fullscreen, siyah,
    InteractiveViewer), fotoğraf yoksa değiştirme menüsü; sarı kamera rozeti
    her zaman menü (Fotoğrafı görüntüle / Kamerayla çek / Galeriden seç /
    Fotoğrafı kaldır). Kamera: önce Android izin penceresi (permission_handler);
    kalıcı reddedilmişse 'Kamera izni kapalı' + 'Ayarları aç'.
    OutlinedButton 'Profili düzenle', lime NeoBox cüzdan (iki sayı 40 w700
    arasında 2 px ink ayırıcı), kısa Card menü (Teklifler, Favorilerim,
    [Moderatör paneli], [Admin paneli], en altta herkeste 'Çıkış yap'),
    sonra başkalarının da gördüğü
    bölümler: 'İlanlarım' (sağda 'Tümü' → /my-listings), 'Değerlendirmeler';
    ayrı "herkese açık profilim" ekranı YOK.
  Başkasının profili (/users/:uid, AppBar 'Profil'): mavi NeoBox üst alan
    (avatar r52, ad headlineSmall, şehir, '{tarih} tarihinden beri üye',
    bio; avatara dokununca tam ekran), FilledButton 'Mesaj gönder', 'İlanları'
    (açık ilanlar, ListingCard), 'Değerlendirmeler', 'Kullanıcıyı şikâyet et'.
    Bölümler ortak widget'tır: widgets/profile_sections.dart.
  Profili düzenle: ad, şehir, hakkımda.
  İlan kartı: beyaz NeoBox; solda 44 px vurgu renkli çerçeveli ikon
    kutusu, başlık, sağda CreditPill; açıklama 3 satır; TagChip'ler.
  Giriş/kayıt: sola yaslı lime logo (56), headlineLarge başlık, muted alt
    başlık, form beyaz NeoBox(gölge 5) içinde, genişlik ≤ 440.
```

## 7. UX kuralları
```text
  - Her liste: yükleniyor / boş (EmptyState) / hata (ErrorView + Tekrar dene).
  - Boş durum ve hata metni ne olduğunu ve ne yapılacağını söyler; özür
    dilemez, belirsiz değildir.
  - Silme ve çıkış gibi geri alınamaz işlemler onay penceresi ister.
  - Butonlar işlem sırasında kilitlenir, içinde küçük gösterge döner.
  - Buton metni yapılan işi söyler ("İlanı yayınla", "Teklif ver") ve
    sonuç mesajı aynı fiili kullanır ("Teklifin gönderildi.").
  - Henüz açılmamış özellikler gizlenmez, bilgi SnackBar'ı gösterir.
  - Metinler Türkçe, samimi ("sen" dili), kısa, cümle düzeninde.
  - Animasyon: sadece kullanıcı eylemine cevap (InkWell dalgası, sayfa
    geçişi); dekoratif giriş animasyonu yok.
  - Responsive: içerik sütunu maxWidth 720, formlar 440–480; kategori
    ızgarası > 560 px'te 3 sütun.
  - Erişilebilirlik: ikon butonlarda tooltip; renk tek başına anlam taşımaz
    (durum rozetlerinde metin var); vurgu zeminlerinde metin ink.

GİRİŞ EKRANI (2026-12-20): başlık 'Hoş geldin', alt açıklama yok.
FAVORİ KALBİ: seçiliyken AppColors.heart (#E0367A), değilken çizgi ikon.

PROFİL MENÜSÜ (2026-12-20, 7. tur): Teklifler, Favorilerim, [Moderatör
  paneli], [Admin paneli], Çıkış yap (herkeste en altta). İlanlar profil bölümünden ('Tümü'), beceriler
  Profili düzenle'den yönetilir. Ayarlar sadece sağ üst dişlide.

KAVRAMLAR (7. tur, kullanıcıyla netleştirildi): uygulamada üç kavram var.
  İlan = öğrenmek istediğin şey. Teklif = ilana verilen kredi teklifi
  (Teklifler: Gönderdiklerim / Bana gelen). Beceri = profilde etiket.
  Ayrı "hizmet/yetenek" listesi ve profilden doğrudan talep YOK.

İLK AÇILIŞ TANITIMI (7. tur): 3 sayfa PageView, her sayfada renkli NeoBox
  içinde 96 px ikon, headlineMedium başlık, ortalı metin:
  1) sarı, volunteer_activism: 'Bildiğini öğret'
  2) lime, toll: 'Para yok, kredi var' (her görüşme 1 saat; hoş geldin kredisi yazılı)
  3) pembe, gavel: 'Kapalı teklif'
  Sağ üstte 'Geç', altta nokta göstergesi (seçili uzun pembe) ve 'İleri' /
  son sayfada 'Başla'. Ayarlar > Hakkında > 'Nasıl çalışır?' ile tekrar
  açılır.

HESAP (8. tur): Kayıt ekranında CheckboxListTile 'Kullanım koşullarını ve
  KVKK aydınlatma metnini okudum, kabul ediyorum.' (işaretlenmeden kayıt yok,
  hata satırı) + 'Metni oku' (→ /terms). E-posta doğrulama (/verify-email):
  AuthScaffold 'E-postanı doğrula', 'Doğruladım', 'Tekrar gönder (60 sn)',
  spam notu, 'Farklı bir e-postayla kayıt ol (çıkış yap)'; 5 sn'de bir
  kendiliğinden kontrol. Ayarlar > Hesap > kırmızı 'Hesabımı sil' (→
  /settings/delete-account): ne olacağı maddeleri, şifre alanı, kırmızı
  'Hesabımı kalıcı olarak sil' + onay penceresi. Ayarlar > Hakkında >
  'Koşullar ve KVKK'.

GÖRÜŞME PLANI (9.–10. tur): Anlaşma detayında görüşme kartını sadece ilan
  sahibi (providerId) doldurur ve düzenler: 'Görüşmeyi planla' alt sayfası
  (Online: 'Meet'te toplantı oluştur' → meet.google.com/new açılır, bağlantı
  kopyalanıp yapıştırılır; metinden bağlantı ayıklanır / Yüz yüze: yer) +
  ZORUNLU 'Tarih ve saat seç'; kart 'Görüşme zamanı: {tarih} (1 saat)'.
  Teklifi veren kartı görür; plan yoksa '{ilan sahibi} görüşmenin bağlantısını
  ve zamanını ekleyince burada görünür. Zaman uymazsa yukarıdan mesajlaşın.'
  Arayüzde 'ders', 'öğrenci', 'öğretmen' kelimeleri kullanılmaz.

AD VE HESAP (11. tur): Görünen ad 'Müzayede' (AppConstants.appName, simge
  altı, e-posta gönderen adı). Hesabımı sil: önce şifre ve süren anlaşma
  kontrolü (hata alanın altında), ancak geçerse kırmızı onay penceresi.

AYARLAR VE BUTON ADLARI (12. tur, kullanıcı: "standart uygulamalarda butonlar
  cümle gibi mi?"): Ayarlar üç bölüm: Görünüm (tema), Hesap (E-posta bilgisi,
  'Şifreyi değiştir' ›, 'Çıkış yap', kırmızı 'Hesabı sil'), Hakkında ('Nasıl
  çalışır?' ›, 'Kullanım koşulları ve gizlilik' ›, 'Sürüm' — sağda uygulama sürümü).
  Şifreyi değiştir ekranı: Mevcut şifre, Yeni şifre, Yeni şifre (tekrar),
  'Kaydet', 'Şifreni mi unuttun?' (sıfırlama e-postası). Buton adları kısa
  fiil: 'Mesaj gönder', 'Değerlendir', 'Görüşmeyi onayla', 'Görüşmeyi bitir',
  'Şikâyet et', 'Hesabı sil', 'Çıkış yap', 'Teklif verene iade et', 'İlan
  sahibine aktar'. Alt yazı (subtitle) ile açıklama eklenmez.
```
