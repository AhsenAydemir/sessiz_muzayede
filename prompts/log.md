# Prompt ve karar kaydı (log)

> Her kayıt: tarih-saat, aşama/tur, değişen dosyalar, kullanıcının isteği, verilen karar ve sonuç.
> 31 Aralık'tan önceki kayıtlardaki `global/...` ve `modules/...` yolları artık `arsiv/global/` ve `arsiv/asama-modulleri/` altındadır.

## 2027-01-01 19:00 · 15. tur: mesajlaşma ve Meet önerisinin kaldırılması

- **İstek:** (1) Meet'ten dönünce çıkan sarı "Kopyaladığın bağlantı" kutusu bağlantıyı harf harf alt alta gösteriyor ve rahatsız ediyor; kaldırılsın, bağlantı elle yapıştırılsın. (2) Mesajlarda silme, düzenleme gibi normal sohbet özellikleri yok.
- **Karar (kullanıcıyla netleşti):** Pano önerisi tamamen kaldırıldı (yapıştır simgesi kalıyor). Mesajlara WhatsApp standardında: basılı tut menüsü (Kopyala / Düzenle / Sil), düzenleme 15 dk ve "düzenlendi", silme iki taraftan "Bu mesaj silindi" (metin inceleme için saklanır), ✓ / ✓✓ okundu tikleri, gün ayraçları. Kapsam dışı: fotoğraf/dosya, sesli mesaj, yanıtla, yazıyor, tepkiler.
- **Dosyalar:** `02-modules/mesajlar/{base,rules}.md`, `screens/sohbet.md`, `02-modules/anlasma/{base,rules}.md`, `screens/gorusmeyi-planla.md`, `00-proje/02-fonksiyonel.md` (FR-5.2, FR-7.2, FR-7.3), `00-proje/04-veritabani.md` (messages: editedAt, deleted, deletedAt), `01-security/authorization.md`, `firestore.rules` (messages update: sadece gönderen, 15 dk / silindi işareti; conversations: son mesaj önizlemesi), kod: `chat_message.dart`, `chat_service.dart`, `chat_provider.dart`, `chat_screen.dart`, `date_format.dart`, `meeting_sheet.dart`. Sürüm 1.2.1. Testler T15.1–T15.5.

## 2026-12-31 23:45 · Prompt yapısının yeniden düzenlenmesi

- **İstek:** Hoca derste (31 Aralık) proje puanının ağırlığının promptlardan geleceğini, promptların kod gibi paket paket ayrılmasını istedi: ayrı `security` (authentication, authorization), modül klasörleri ve her ekran için ayrı dosya, ayrı kod kuralları (quality), "login'in promptu nerede?" sorusuna anında cevap.
- **Karar:** Kod değiştirilmeden promptlar bu yapıya göre uygulamanın v1.2.0 haline göre baştan yazıldı; biçim md (daha az token). Aşama promptları `arsiv/`'e taşındı.
- **Yeni dosyalar:** `README.md` (dizin), `00-proje/` (genel bakış, fonksiyonel, mimari, veritabanı, arayüz, kurulum), `01-security/authentication.md` (e-posta/şifre, scrypt, JWT, doğrulama, şifremi unuttum, MFA neden yok), `01-security/authorization.md` (rol–ekran ve CRUD tabloları), `02-modules/` (12 özellik modülü, 43 ekran/alt sayfa dosyası), `03-quality/kod-kurallari.md` (metot ≤ 40 satır, build ≤ 80, fiille başlayan metot adları, paket doğrulama), `03-quality/paketler-ve-surumler.md`.
- **Kod:** sadece yorum satırları düzeltildi (`models/bid.dart`, `listing_detail_screen.dart`, `listing_bids_screen.dart`, `avatar_service.dart`); `tools/surumleri_yaz.ps1` yeni sürüm dosyasına yazacak şekilde güncellendi (geolocator, flutter_map, latlong2 eklendi).

## 2026-12-05 → 2026-12-30 · Aşama kayıtları (özgün metin)

```text
################################################################################
# SESSİZ MÜZAYEDE — PROMPT LOG
# Biçim: [YYYY-MM-DD HH:MM] AŞAMA | DOSYA(LAR) | NE İSTENDİ / NE DEĞİŞTİ
# Her yeni prompt veya prompt değişikliği en alta eklenir; eski kayıt silinmez.
################################################################################

[2026-12-04 21:00] GLOBAL | prompts/global/base.txt
  Proje amacı (yetenek takası + sessiz teklif), roller (user/moderator/admin),
  teknoloji yığını (Flutter, Firebase Spark, Auth, Firestore, provider,
  go_router), paket ekleme komutları, Android ayarları, kalite şartları, PDD süreci.

[2026-12-04 21:00] GLOBAL | prompts/global/rule.txt
  Kodlama kuralları (A1–A15), rol/güvenlik (B1–B6), kredi kuralları (C1–C8:
  1 kredi = 1 saat, 3 hoş geldin kredisi, deterministik tx id, transaction
  zorunluluğu), durum makineleri (ilan, teklif, anlaşma, uyuşmazlık, şikâyet),
  arayüz kuralları.

[2026-12-04 21:00] GLOBAL | prompts/global/architecture.txt
  Katmanlar (screens → providers → services → Firebase), klasör yapısı,
  provider kurulumu, tüm go_router yolları ve redirect sırası, 34 ekranın aşama
  dağılımı, modül klasörleri.

[2026-12-04 21:00] GLOBAL | prompts/global/database.txt
  20 koleksiyon (alan, tip, id kuralı, erişim özeti), 5 atomik transaction
  (kayıt, kabul+bloke, iptal+iade, tamamlama+aktarım, admin kararı), sorgular,
  bileşik indeksler.

[2026-12-04 21:20] AŞAMA 1 | prompts/modules/01_kurulum/{base,rule,logic,screens,authorization}.txt
  Flutter projesi oluşturma, paketler, flutterfire configure, tema (seed
  0xFF2F4858), enum'lar ve sabitler, SessionProvider, rol bazlı GoRouter,
  ortak widget'lar (LoadingView, EmptyState, ErrorView, AppLogo), geçici
  ekranlar, Aşama 1 Security Rules (yardımcı fonksiyonlar + users kendi okuma
  + varsayılan red), sürüm yazma betiği.

[2026-12-04 21:42] AŞAMA 1 | prompts/modules/01_kurulum/logic.txt
  flutter analyze "prefer_initializing_formals" uyarısı: SessionProvider
  constructor'ı konumsal parametreye çevrildi (this._authService,
  this._userService); main.dart çağrısı buna göre güncellendi.

[2026-12-04 22:27] GLOBAL | prompts/global/base.txt, README.md
  Proje tanımından "zaman bankası" ifadesi çıkarıldı; tanım "yetenek takası
  pazarı" olarak güncellendi. İşleyiş değişmedi.

[2026-12-05 19:10] GLOBAL | prompts/global/rule.txt, database.txt, architecture.txt
  Hoca duyurusu (CRUD, responsive, ayarlar, istatistik) doğrultusunda:
  B6 silme kuralı gevşetildi (services, listings[cancelled/expired],
  user_skills, notifications, favorites, reports[open] silinebilir);
  E6 responsive (ConstrainedBox maxWidth 420–480 / 720), E7 buton minimumSize
  kuralı eklendi; /settings ve /admin/stats yolları, SettingsScreen ve
  AdminStatsScreen ekran listesine eklendi (36 ekran); auth_form_provider,
  settings_provider, firebase_error_mapper klasör yapısına eklendi; redirect
  8 adıma çıkarıldı (SessionStatus).

[2026-12-05 19:10] AŞAMA 2 | prompts/modules/02_kimlik_profil/{base,rule,logic,screens,authorization}.txt
  Kayıt/giriş/şifre sıfırlama, tek transaction'da profil + cüzdan + 3 hoş
  geldin kredisi (idempotent ensureProfile), canlı profil dinleme
  (SessionStatus), askıya alma ekranı, HomeShell (StatefulShellRoute 4 sekme),
  profil, profil düzenleme, ayarlar (tema), CreditBadge, WalletProvider.
  Rules: users/wallets/credit_transactions (getAfter ile çapraz kontrol).
  Test senaryoları T1–T13 base.txt'de.

[2026-12-05 21:10] GLOBAL | prompts/global/architecture.txt, database.txt
  category.dart → skill_category.dart (SkillCategory; Flutter'ın Category
  anotasyonuyla isim çakışması), category_icons.dart ve default_catalog.dart
  sabitleri, user_skill_provider ve service_offer_provider, service_card ve
  level_chip widget'ları eklendi. admin_logs action listesine "catalog_seed".
  services/user_skills/skills sorguları bileşik indekssiz (istemcide sıralama);
  services indeksi listeden çıkarıldı.

[2026-12-05 21:10] AŞAMA 3 | prompts/modules/03_katalog_hizmet/{base,rule,logic,screens,authorization}.txt
  Admin katalog yönetimi (kategori/beceri ekle-düzenle-pasif, örnek katalog,
  admin_logs), kullanıcı becerileri (seviyeli, CRUD), sunulan hizmetler
  (tam CRUD + aktif/pasif), herkese açık profil ("Krediyle talep et" butonu
  arayüzde; mantığı Aşama 5), admin paneli menüsü. Rules: categories, skills,
  user_skills, services, admin_logs. Test senaryoları T1–T10.

[2026-12-05 21:12] AŞAMA 3 | lib/widgets/service_card.dart (prompts/global/rule.txt A16)
  flutter analyze "use_null_aware_elements": `if (x != null) x!` yerine
  null-aware eleman `?x` kullanıldı. Kural A16 olarak eklendi.

[2026-12-05 21:50] GLOBAL | prompts/global/ui_ux.txt (YENİ), functional.txt (YENİ), base.txt, rule.txt, architecture.txt
  Hoca duyurusundaki "UI/UX kılavuzu" ve "fonksiyonel gereksinimler"
  dokümanları eklendi. Tasarım dili kullanıcının seçtiği referansa göre
  belirlendi: açık gri zemin, beyaz radius-24 kartlar, elektrik mavisi
  #1652F0 + turuncu #FF7A1A, Plus Jakarta Sans (google_fonts). rule.txt E1–E3
  ui_ux.txt'ye bağlandı; base.txt'ye google_fonts paketi; architecture.txt'ye
  yeni widget'lar ve 03b_tasarim modülü eklendi.

[2026-12-05 21:50] AŞAMA 3b | prompts/modules/03b_tasarim/{base,rule,logic,screens,authorization}.txt
  Tasarım sistemi uygulandı: AppTheme yeniden yazıldı (AppColors, AppRadius),
  TagChip, SectionTitle, SquareIconButton, SearchField eklendi; Keşfet
  (arama, filtre çipleri, kategori ızgarası), Profil (hero + mavi cüzdan),
  Herkese açık profil (hero + Mesaj/Krediyle talep et), giriş/kayıt kartı
  yeniden düzenlendi. İşlev ve rules değişmedi.

[2026-12-06 23:15] AŞAMA 3b | lib/core/theme/app_theme.dart, prompts/modules/03b_tasarim/logic.txt
  flutter analyze "argument_type_not_assignable (TextTheme → TextTheme?)":
  GoogleFonts.plusJakartaSansTextTheme(...) kaldırıldı; TextTheme, Flutter'ın
  varsayılan textTheme'inin 15 stiline tek tek GoogleFonts.plusJakartaSans(
  textStyle: s) uygulanarak elle kuruluyor (_withFont / _font).

[2026-12-06 23:55] GLOBAL + AŞAMA 3b | prompts/global/ui_ux.txt (YENİDEN), modules/03b_tasarim/*
  İlk tasarım denemesi (Plus Jakarta Sans, mavi/turuncu) kullanıcıya "düşük
  seviye" geldi. Tasarım tuvalinde 4 Keşfet ekranı çizildi (A Gece
  Müzayedesi, B Sıcak Topluluk, C Canlı ve Cesur, D Siyah-Beyaz Premium);
  kullanıcı C'yi seçti. frontend-design skill'i yüklendi ve şablon karşıtı
  kuralları uygulandı: BÜYÜK HARF etiket, "A · B" orta noktalı diziler, "→",
  saf siyah kaldırıldı. Yeni dil: lila #F3EEFF zemin, mürekkep #17131F,
  2 px çerçeve + bulanıksız ofset gölge (NeoBox), vurgular pembe/mavi/sarı/
  limon/nane/turuncu (accentAt), Space Grotesk. app_theme.dart yeniden yazıldı;
  neo_box.dart eklendi; logo, rozetler, avatar, etiketler, arama, boş durum,
  hizmet kartı, giriş formu, Keşfet ve iki profil ekranı yeni dile geçirildi.

[2026-12-07 14:30] AŞAMA 4 | prompts/modules/04_ilanlar/{base,rule,logic,screens,authorization}.txt
  İlanlar modülü: listings ve favorites koleksiyonları, ilan CRUD (aç,
  düzenle, iptal, sil), Keşfet canlı akış + Türkçe duyarlı arama + 4 hızlı
  filtre + kategori süzme, ilan detayı, İlanlarım (Açık/Geçmiş), Favorilerim,
  alt menüde pembe + (İlan ver), moderatör/admin gizle/göster (admin_logs).
  Süre dolumu Cloud Functions olmadan: sahibi İlanlarım'ı açınca 'expired'.
  firestore.rules'a listings + favorites eklendi. Aşama 3'te not edilen hata
  düzeltildi: seçili FilterChip yazısı siyahtı, chipTheme.labelStyle rengi
  WidgetStateColor ile seçiliyken beyaz yapıldı.

[2026-12-07 10:40] GLOBAL | functional.txt, database.txt, rule.txt (D2, D3), architecture.txt
  Kullanıcı önerisiyle görüşme modeli kararı: uygulama içi görüntülü arama
  yok (WebRTC/TURN ve ücretli SDK riskleri). Anlaşmada Online (dış
  bağlantı) / Yüz yüze seçilir; iki taraf "Hazırım" deyince kredi × 1 saat
  sayaç başlar; süre dolunca (endsAt, rules ile doğrulanır) görüşme biter;
  sonra çift onay ve kredi aktarımı. Demo modu: 1 kredi = 1 dakika
  (app_config/general, sadece admin). Anlaşma durumuna in_session eklendi;
  agreements'a meetingType/Link/Place/At, requesterReady/providerReady,
  sessionStartedAt/EndsAt alanları eklendi. Uygulama: Aşama 6 ve 9.

[2026-12-07 10:55] AŞAMA 5 | prompts/modules/05_teklifler/{base,rule,logic,screens,authorization}.txt
  Teklif modülü: bids + counter_offers, ilana kapalı teklif, profilden
  doğrudan talep, reddet / karşı teklif / karşı teklifi kabul / geri çek /
  düzenle / yeniden teklif. Gelen teklifler ve Teklifler (Gönderdiklerim,
  Bana gelen) ekranları. Ortak CreditOfferSheet; stepper widget'a taşındı.
  "Kabul et" anlaşma ile birlikte Aşama 6'da. Rules'a bids ve
  counter_offers durum makinesi eklendi.

[2026-12-07 10:45] AŞAMA 5 | lib/services/bid_service.dart, screens/bids/my_bids_screen.dart, modules/05_teklifler/{logic,screens}.txt
  Test sonrası kullanıcı isteği: "Bana gelen" sekmesinde sadece doğrudan
  talepler vardı, ilan teklifleri sadece ilan sayfasındaydı. Tek yerden
  yönetim için iki sorgu (ilanlarıma gelen + hizmetlerime gelen)
  StreamController ile birleştirildi. İlan sayfasındaki "Gelen teklifler"
  kalıyor.

[2026-12-12 11:00] GLOBAL | functional.txt, database.txt, modules/05_teklifler/base.txt
  Kullanıcı kararı: demo modu (1 kredi = 1 dakika, app_config) kaldırıldı;
  kural her zaman 1 kredi = 1 saat. app_config koleksiyonu planlanmıyor.
  Görüşme bitişi saklanmıyor: sessionStartedAt + kredi saat hesaplanır.

[2026-12-12 11:40] AŞAMA 6 | prompts/modules/06_anlasma/{base,rule,logic,screens,authorization}.txt
  Anlaşma modülü: teklif kabulü (T2 transaction: anlaşma + teklif accepted +
  ilan in_agreement + bloke hareketi + cüzdan increment), ilanın diğer
  tekliflerinin reddi, Anlaşmalar sekmesi (Süren/Biten), Anlaşma detayı,
  görüşme planı (Online bağlantı / Yüz yüze yer, url_launcher), Hazırım,
  geri sayım, süre dolunca ve erken bitirme, görüşme öncesi iptal (T3:
  iade). Rules: agreements, cüzdan bloke/iade, bloke/iade hareketleri,
  ilan ve teklif yeni geçişleri. Paket: url_launcher.

[2026-12-12 12:00] AŞAMA 6 | lib/core/utils/link_opener.dart, screens/agreements/meeting_sheet.dart, modules/06_anlasma/{logic,screens,rule}.txt
  Kullanıcı isteği: online görüşmede kullanıcı kendisi toplantı açmasın,
  uygulama iki tarafa aynı bağlantıyı versin. Google Meet otomatik oda için
  Calendar API + OAuth gerektirdiğinden Jitsi Meet seçildi: uygulama
  https://meet.jit.si/SessizMuzayede-{rastgele} odası üretir, kutu dolu
  gelir; istenirse kendi Meet/Zoom bağlantısı yapıştırılır.

[2026-12-12 12:25] AŞAMA 6 | lib/core/utils/link_opener.dart, screens/agreements/meeting_sheet.dart, modules/06_anlasma/{logic,screens,rule}.txt
  Jitsi denemesinde telefonda Jitsi uygulaması olmadığı için Play Store
  açıldı. Kullanıcı kararı: herkeste olan Google Meet kullanılacak.
  Otomatik Meet bağlantısı Google API + OAuth gerektirdiği için yarı
  otomatik yol seçildi: "Meet'te toplantı oluştur" (meet.google.com/new)
  → bağlantıyı kopyala → yapıştır ikonu. Jitsi kodu kaldırıldı.

[2026-12-12 13:10] AŞAMA 7 | prompts/modules/07_mesaj_bildirim/{base,rule,logic,screens,authorization}.txt, global/{database,architecture,functional}.txt
  Mesajlaşma ve bildirim modülü. Kullanıcı ihtiyacı: görüşme gün/saatini
  iki taraf uygulamada konuşabilsin. conversations ("a_b" id, unreadBy ile
  okunmadı rozeti), messages alt koleksiyonu, notifications. Bildirimler
  işlemi yapan kullanıcı tarafından başarılı işlemden sonra yazılır (Cloud
  Functions yok); mesaj başına bildirim yok. Zil + Bildirimler ekranı,
  Mesajlar sekmesi + rozet, profil ve anlaşmadan sohbet başlatma.

[2026-12-12 14:40] AŞAMA 8-9 | prompts/modules/08_cuzdan/*, prompts/modules/09_onay_degerlendirme/*, global/{database,functional,architecture}.txt
  Kullanıcı isteği: kredi aktarılmadığı için testler yapılamıyor, 8 ve 9
  birlikte yazıldı. Cüzdan ekranı (bakiye, bloke, hareketler), görüşme
  sonrası çift onay ve T4 aktarım transaction'ı (ödeyenin blokesi −X,
  hizmet verenin bakiyesi +X, ilan tamamlandı), değerlendirme (1–5 yıldız,
  yorum; profilde ortalama). deliveries koleksiyonu görüşme modeli nedeniyle
  kaldırıldı. "Sorun var" Aşama 10'da uyuşmazlığa bağlanacak.

[2026-12-12 14:12] GLOBAL | global/rule.txt (A17), lib/models/review.dart
  flutter analyze uyarısı (avoid_types_as_parameter_names): fold
  parametresi `sum` → `acc`. Kural A17 olarak eklendi.

[2026-12-12 19:30] AŞAMA 10 | prompts/modules/10_uyusmazlik_yonetim/*, global/{database,functional,architecture}.txt
  Uyuşmazlık (T6 açma, moderatör inceleme, admin T5 iade/aktarım kararı),
  şikâyet (ilan ve kullanıcı; ReportSheet), moderatör paneli (Şikâyetler /
  Uyuşmazlıklar), admin paneli (İstatistikler count/sum aggregate,
  Kullanıcılar rol/askı, İşlem kayıtları). Rules: disputes, reports,
  anlaşma/ilan/cüzdan için admin karar geçişleri. Ayrı ReportFormScreen
  yerine alt sayfa; dispute detay yolu /disputes/:id (taraflar da görür).

[2026-12-12 18:30] AŞAMA 10 | lib/services/admin_service.dart, screens/admin/admin_stats_screen.dart, modules/10_uyusmazlik_yonetim/{logic,rule}.txt
  Test: İstatistikler ekranı genel hata verdi. Her sayım ayrı denenip hata
  ayrıntısı ekranda gösterildi → sadece "Kredi toplamı" (wallets sum()
  aggregate) failed-precondition. Toplam artık cüzdanlar okunup istemcide
  hesaplanıyor; count() sorguları değişmedi.

[2026-12-12 19:40] AŞAMA 11 (1. tur) | prompts/modules/11_test_cila/*, global/{ui_ux,database,functional,base}.txt
  Kullanıcı telefonda gezip geri bildirim verdi: alt menü 'Anlaşmalar' iki
  satır → 'Anlaşma'; slogan → 'Yeteneğini sahnede göster!' (kullanıcı
  seçimi); 'Selam' kaldırıldı → logo + ad; 'Yakında biten' → 'Son 2 gün';
  Udemy benzeri 27 kategori (akademik dersler ayrı) + silmeden 'Kataloğu
  güncelle'; profil fotoğrafı (Storage Blaze istediği için avatars
  koleksiyonunda küçük base64 JPEG, image_picker; kullanıcı onayıyla);
  profilde 'Verebildikleri' / 'Aradıkları'.

[2026-12-12 19:12] GLOBAL | global/rule.txt (A18), lib/providers/avatar_provider.dart
  unnecessary_import: foundation zaten Uint8List sağlıyor; dart:typed_data
  importu kaldırıldı. Kural A18.

[2026-12-12 19:35] AŞAMA 11 (2. tur) | modules/11_test_cila/{base,screens}.txt, global/{ui_ux,functional}.txt
  Kullanıcı geri bildirimi: kredi rozeti sağa; sol üstte kullanıcının
  avatarı + adı; kategori kutuları eşit yükseklik ve hepsi görünür; kamerayla
  çekme; kayan üst çubuk (SliverAppBar floating/snap); akademik dersler
  Udemy gibi tek 'Akademik Dersler' kategorisinde ayrı beceriler (kullanıcı
  onayı) → 22 kategori.

[2026-12-12 19:55] AŞAMA 11 (3. tur) | modules/11_test_cila/base.txt, global/ui_ux.txt
  Kullanıcı: profil üst çubuğu sabit, Keşfet kayıyor; tutarlı olsun. Karar:
  ana sekmelerde kayan çubuk, iç sayfalarda sabit. Sohbet başlığına avatar;
  ilan/anlaşma kartlarında kişinin fotoğrafı solda üstte.

[2026-12-12 20:30] AŞAMA 11 (4. tur, kod taraması) | modules/{01,02,03,03b}/screens.txt, modules/11_test_cila/base.txt, docs/test_senaryolari.md
  Kullanıcı isteği: tekrar tekrar düzeltme olmasın, Aşama 11 eksiksiz
  bitsin. Kod taraması: UI metinlerinde orta nokta/ok temizlendi; ilk
  modüllere eksik test senaryoları eklendi; tüm senaryolar
  docs/test_senaryolari.md'de toplandı (81). Son test turu bu tabloyla.

[2026-12-20 13:00] PDD PROVASI 1 | global/architecture.txt, global/database.txt
  PDD kontrolü (hoca promptlardan %80-90 aynı proje bekliyor): koddaki 130
  .dart dosyasının hepsi promptlarda geçiyor; tüm koleksiyonlar ve paketler
  tanımlı. Eksikler giderildi: architecture.txt rota listesi son hale
  getirildi (/agreement/:id, kaldırılan Delivery/Review/DisputeForm/
  ReportForm/TransactionHistory ekranları not edildi, alt sayfalar
  eklendi), ekran listesi 33 ekran + 5 alt sayfa, klasör ağacı koddan
  dosya açıklamalarıyla yeniden üretildi, modül klasör adı 06_anlasma
  düzeltildi; database.txt başlığına koleksiyon değişiklikleri yazıldı.

[2026-12-20 14:00] AŞAMA 11 (5. tur, test turu) | modules/11_test_cila/{base,screens}.txt, global/{ui_ux,database}.txt, docs/test_senaryolari.md
  Test turu: kalan gruplar telefonda denendi, hepsi geçti (sonuçlar
  docs/test_senaryolari.md'ye işlendi; 12 senaryo ⏳). Geri bildirim
  düzeltmeleri: çift Ayarlar girişi, giriş ekranı metni, Keşfet sloganı
  kaldırıldı, kategori başına 'Diğer ...' becerisi, koyu pembe favori
  kalbi, iki yönlü kaydırarak bildirim silme, moderatör paneline 'Gizli
  ilanlar' sekmesi.

[2026-12-20 21:00] AŞAMA 11 (6. tur) | global/{database,functional,ui_ux,rule,architecture}.txt, modules/03_katalog_hizmet/{base,screens}.txt, modules/11_test_cila/{base,screens}.txt, docs/test_senaryolari.md
  Kullanıcı: "ilanlar, teklifler, hizmetler, beceriler hepsi aynı şey
  gibi, karışık değil mi?" Değerlendirme: ilan (almak), teklif (pazarlık),
  hizmet (vermek) gerekli; beceri ile hizmet çakışıyor. Kullanıcı onayıyla
  user_skills kaldırıldı, seviye services.level'a taşındı; 'Hizmetlerim' →
  'Verdiklerim'; profilde tek 'Verebildikleri' bölümü; 'Sana uygun'
  services'e göre. Rules: services level (eski kayıtlarda isteğe bağlı),
  user_skills bloğu kaldırıldı. Koleksiyon sayısı 19.

[2026-12-20 22:00] AŞAMA 11 (7. tur) | firestore.rules, global/{base,database,functional,ui_ux,rule,architecture}.txt, modules/01_kurulum/screens.txt, modules/02_kimlik_profil/rule.txt, modules/03_katalog_hizmet/{base,screens}.txt, modules/05_teklifler/base.txt, modules/11_test_cila/{base,screens}.txt, docs/test_senaryolari.md, tools/surumleri_yaz.ps1
  Kullanıcı: "Verdiklerim / Verebildiklerim isimleri kötü; uygulamalarda
  tek profil sekmesi olur." İlk deneme (Yeteneklerim bölümü + Keşfet'te
  İlanlar/Yetenekler seçici) telefonda denendi; kullanıcı: "ya teklif
  verirsin ya teklif alırsın; beceriler profilde konum ve tarihin yanında
  etiket olsun; önce kavramları netleştirelim." Netleşen üç kavram: İlan,
  Teklif (Gönderdiklerim / Bana gelen), Beceri (profil etiketi). Kullanıcı
  onayıyla: services ve doğrudan talep kaldırıldı; users.skillIds etiketleri
  (Profili düzenle'de katalogdan, en çok 10); 'Sana uygun' etiketlere göre;
  tek standart Profil sekmesi ('Herkese açık profilim' yok, başkasının
  profilinde 'Mesaj gönder'); alt menü 'Anlaşma' kaldı; menü 'Teklifler';
  ilk açılış tanıtımı (/onboarding); tema ve tanıtım bayrağı
  shared_preferences ile cihazda. Koleksiyon sayısı 18 (şart 15), ekran 31.

[2026-12-20 22:15] AŞAMA 11 (7. tur testi) | core/router/app_router.dart, screens/profile/my_profile_screen.dart, global/{ui_ux,architecture}.txt, modules/11_test_cila/{base,screens}.txt, docs/test_senaryolari.md
  Telefonda T11.10–T11.16 geçti. Kullanıcı: sekmeler arası dönünce sayfa
  kaldığı yerden açılmasın, en üstten başlasın; çıkış için tüm ilanları
  kaydırmak istemiyorum, menünün en altına koy. → Sadece seçili sekme ağaçta
  (navigatorContainerBuilder); 'Çıkış yap' menünün en altında.

[2026-12-20 23:25] YAYIN v1.0.0 | global/base.txt, modules/11_test_cila/base.txt, docs/indir_qr.png
  Uygulama simgesi (limon zemin + tokmak, flutter_launcher_icons 0.14;
  ilk eklemede 0.9.3 geldi, ^0.14.4 ile güncellendi), görünen ad 'Sessiz
  Müzayede'. Release APK telefonda denendi (tanıtım, giriş, sekmeler).
  GitHub Releases v1.0.0 (SessizMuzayede-v1.0.0.apk, 60 MB). Paylaşım linki
  ve QR: https://github.com/AhsenAydemir/sessiz_muzayede/releases/latest
  (her zaman son sürüm).

[2026-12-23 20:30] AŞAMA 11 (8. tur) | firestore.rules, global/{base,database,functional,ui_ux,rule,architecture}.txt, modules/04_ilanlar/base.txt, modules/05_teklifler/base.txt, modules/11_test_cila/{base,screens}.txt, docs/test_senaryolari.md, docs/8_tur_notlar.md, tools/surumleri_yaz.ps1
  Kullanıcı eksikleri tek tek bildirdi, önce konuşulup netleştirildi
  ("en son tamamını düzeltiriz"): ilan formunda kategori+beceri tekrarı;
  fotoğraf büyümeli; kamera için gerçek uygulama gibi izin; kişi araması ve
  sıralama; Keşfet'te ilan listesi olmasın, 'Tüm açık ilanlar' girişi olsun.
  Claude ekledi ve kullanıcı onayladı: e-posta doğrulama, hesap silme,
  koşullar/KVKK onayı; push yok (sınırlama). Sonra kavram düzeltmesi:
  "ilanı sadece öğreten açsın, öğrenmek isteyen ilanı bulup teklif versin;
  buton 'İlan ver' kalsın, başlık 'Ne öğretiyorsun?', kredi sayısı zorunlu."
  Uygulandı: ters model (ödeyen = teklif veren), minCredits, canAfford,
  tek alanlı form, yeni Keşfet + AllListingsScreen + kişi araması, beceri
  etiketleri ve 'Sana uygun' kaldırıldı, tam ekran fotoğraf, kamera izni
  (permission_handler), VerifyEmailScreen, TermsScreen, DeleteAccountScreen.
  Sürüm 1.1.0. Testler T12.1–T12.12 + yeniden denenecek T4/T5 satırları (107).

[2026-12-23 20:45] AŞAMA 11 (9. tur) | firestore.rules, global/{base,database,functional,ui_ux,rule,architecture}.txt, modules/11_test_cila/base.txt, docs/test_senaryolari.md
  8. tur kurulumunda: permission_handler_android compileSdk 37 istedi →
  android/app/build.gradle(.kts) compileSdk = 37; route_paths null-aware
  uyarısı düzeltildi. Testte ilk 5 madde geçti. Kullanıcı: kredi-saat
  çelişkisi; fotoğraf bulanık; Meet: "linki öğretmen koysun, tarihi saati de
  öğretmen belirlesin, uymazsa mesajlaşıp karar verirler, zorunlu olmalı."
  Uygulandı: her ders 1 saat (sayaç sabit), 1 kredi = 1 saat metinleri
  kaldırıldı, ders planı sadece öğretmende + zorunlu tarih-saat (rules),
  fotoğraf 800 px. Testler T12.13–T12.16.

[2026-12-23 21:40] AŞAMA 11 (9. tur, test sonrası) | firestore.rules, global/{base,database,functional,ui_ux,rule,architecture}.txt, modules/05_teklifler/base.txt, modules/11_test_cila/base.txt, docs/test_senaryolari.md
  Telefonda: fotoğraf net, yazılar doğru, Deneme teklif verdi. Kullanıcı
  karşı teklifi, öğrenci/öğretmen etiketlerini, "krediyi öder/dersi verir"
  ifadelerini ve açılıştaki "Profilin hazırlanıyor" yazısını istemedi;
  kendi adının "adlı kişiye" diye yazılmasını düzeltmek istedi; Meet
  bağlantısı yapıştırınca https hatası aldı. Uygulandı: karşı teklif ve
  counter_offers tamamen kaldırıldı (17 koleksiyon), nötr etiketler,
  bakana göre metinler, bağlantı ayıklama, açılış yazısı yok.
  Testler T12.17–T12.20.

[2026-12-23 21:45] AŞAMA 11 (10. tur) | global/*.txt, modules/11_test_cila/{base,screens}.txt, docs/test_senaryolari.md
  9. tur testleri geçti. Kullanıcı: buton adı 'Teklif ver' olsun; "ders"
  kelimesi yanlış ("bunun adı ders değil"). Arayüzde 'ders' → 'görüşme',
  'Kredi teklif et' → 'Teklif ver'. Test T12.21.

[2026-12-24 22:15] AŞAMA 11 (11. tur) | global/ui_ux.txt, modules/11_test_cila/base.txt, docs/test_senaryolari.md
  Testler: kamera reddi ✅, koşullar kutusu ✅, e-posta doğrulama ✅, hesap
  silme ✅. Kullanıcı: yanlış şifrede önce şifre uyarısı olmalı; KVKK'daki
  "ders projesi" notu kalksın; doğrulama maili "noreply" değil Müzayede
  adıyla gelsin; uygulamanın adı her yerde Müzayede olsun; doğrulama kodu
  isteği (Firebase sadece link destekler → açıklandı). Uygulandı: silmede
  önce doğrulama, appName 'Müzayede', tanıtım 3. sayfa 'Kapalı teklif'.

[2026-12-24 22:45] AŞAMA 11 (12. tur) | global/{ui_ux,functional,architecture}.txt, modules/11_test_cila/base.txt, docs/test_senaryolari.md
  Hesap silme sırası ✅, uygulama adı Müzayede ✅ (manifest label, Firebase
  şablon gönderen adı). Kullanıcı Ayarlar'daki cümle gibi "Şifre sıfırlama
  bağlantısı gönder" satırını ve genel olarak uzun buton adlarını eleştirdi
  ("gerçek bir uygulama olacak bu her şeyiyle"). Uygulandı: standart Ayarlar
  (Şifreyi değiştir ekranı, Hesabı sil, Sürüm satırı), tüm uygulamada kısa
  fiil buton adları. Testler T12.23–T12.25.

[2026-12-24 23:40] AŞAMA 11 (13. tur) | modules/06_anlasma/{rule,screens}.txt, global/database.txt, firestore.rules, docs/test_senaryolari.md
  Meet uçtan uca testi ✅ (gerçek bağlantı, iki taraf Hazırım, 1:00:00 sayaç,
  Görüşmeyi bitir, iki onay, kredi aktarımı). Meet'in "katılma isteği"
  ekranı Meet'in kendi kuralı (toplantı sahibi içeri alır). Kullanıcı: yüz
  yüzede yer elle yazılmasın, haritadan konum gönderilsin; bağlantı yazarken
  "BOTTOM OVERFLOWED" şeridi. Uygulandı: Haritalar konum bağlantısı (zorunlu)
  + isteğe bağlı not, 'Haritada aç'; alt sayfalar kaydırılabilir;
  Şifreyi değiştir'de yanlış şifre → 'Şifre hatalı.'. Kullanıcı onayıyla ilan
  detayında teklif sayısı (miktarlar gizli; listings.bidCount + rules 5b).
  Testler T13.1–T13.5.

[2026-12-25 00:10] AŞAMA 11 (13. tur, devam) | modules/04_ilanlar/screens.txt, modules/05_teklifler/logic.txt
  Kullanıcı: ilan detayında "Favori" ayrı büyük buton, yazı alt satıra
  kayıyor; uygulamanın her yerinde kalp var, standart olsun. Geri çekilen
  teklif tekrar verilince "yetkin yok". Uygulandı: kalp kutunun sağında
  (FavoriteHeartButton ortak widget), 'Teklif ver' tam genişlik; teklif
  verme transaction ile veritabanındaki teklife bakar (varsa yeniler, yoksa
  açar + sayaç). Testler T13.6–T13.7.

[2026-12-30 15:00] AŞAMA 11 (14. tur) | global/{architecture,database,functional,base}.txt, modules/06_anlasma/*, firestore.rules, docs/test_senaryolari.md
  Kullanıcı geçen yılın ödev şartlarını (kamera, GPS haritası) paylaştı;
  bu yılın şartı değil ama "etkileyici cihaz özellikleri" istendi. Seçilen:
  GPS + uygulama içi harita, Meet pano önerisi (push bildirim Blaze/Cloud
  Functions istediği için eklenmedi; Mermaid diyagramı istenmedi).
  Kararlar: Haritalar bağlantısı yapıştırma kalktı → harita seçici; harita
  OpenStreetMap (flutter_map, ücretsiz, anahtarsız). Uygulandı: Konum seç
  ekranı (37. ekran), anlaşmada harita + mesafe + Yol tarifi, meetingGeo
  (GeoPoint) + rules, Meet pano önerisi, sürüm 1.2.0. Testler T14.1–T14.6.
```
