# Mimari

> Yeni dosya bu yapının dışına eklenmez. Kod kuralları: [../03-quality/kod-kurallari.md](../03-quality/kod-kurallari.md).

## 1. Katmanlar

```
screens/    Arayüz: sadece gösterir ve kullanıcı etkileşimini alır
   │  context.watch / context.read
providers/  ChangeNotifier: durum (isLoading, errorMessage), iş akışı, bildirim gönderme
   │  metot çağrısı
services/   Firebase erişimi: FirebaseAuth, FirebaseFirestore, transaction, hata çevirisi
   │
Firebase    Authentication + Cloud Firestore + Security Rules (firestore.rules)

models/     Bütün katmanların kullandığı veri sınıfları (fromMap / toMap)
core/       Sabitler, enum'lar, router, tema, yardımcılar
widgets/    Birden çok ekranda kullanılan bileşenler
```

Repository katmanı **bilinçli olarak yok**: tek veri kaynağı Firestore olduğu için service sınıfları doğrudan bu görevi görür.

## 2. Başlatma (`lib/main.dart`)

1. `WidgetsFlutterBinding.ensureInitialized()` → `Firebase.initializeApp()` → `initializeDateFormatting('tr_TR')` → `SharedPreferences`.
2. `MultiProvider` (dependency injection):
   - **Servisler** `Provider<XService>`: durumsuz, tek örnek.
   - **Provider'lar** `ChangeNotifierProvider`: `SessionProvider`, `SettingsProvider`, `AuthFormProvider`, `ListingProvider`, `BidProvider`, `AgreementProvider`, `ReviewProvider`, `ModerationProvider`, `AvatarProvider`, `AdminProvider`.
   - **Oturuma bağlı** `ChangeNotifierProxyProvider<SessionProvider, X>`: `WalletProvider`, `CatalogProvider`, `FavoriteProvider`, `ChatProvider`, `NotificationProvider`; kullanıcı değişince kendini yeni kullanıcıya bağlar.
3. `app.dart`: `MaterialApp.router` (açık/koyu tema, Türkçe yerelleştirme, `routerConfig`).

## 3. Yönlendirme (`lib/core/router/`)

- Bütün yollar `route_paths.dart`'ta. Yönlendirme kapısı (`redirect`) ve rol kontrolü: [../01-security/authorization.md](../01-security/authorization.md) §3.
- `refreshListenable: Listenable.merge([session, settings])`: oturum, rol, askı veya tanıtım bilgisi değişince yönlendirme yeniden çalışır.
- Alt menü `StatefulShellRoute` (Keşfet, Anlaşma, Mesajlar, Profil dalları); sadece görünen dal tutulur, sekme değişince sayfa en üstten açılır.

## 4. Klasörler ve dosyalar

Aşağıdaki liste koddaki `///` açıklamalarından üretildi (2027-01-01).

**`lib/`**

| Dosya | Görevi |
|---|---|
| `app.dart` | Kök widget. Router bir kez oluşturulur. |
| `main.dart` |  |

**`lib/core/constants/`**

| Dosya | Görevi |
|---|---|
| `app_constants.dart` | Uygulama genelindeki sabit değerler. |
| `app_enums.dart` | Kullanıcı rolleri. Firestore'da enum adıyla saklanır. |
| `category_icons.dart` | Kategori ikon anahtarı → Material ikon. Firestore'da anahtar saklanır. |
| `default_catalog.dart` | Admin panelindeki "Örnek kataloğu yükle" / "Kataloğu güncelle" |
| `firestore_collections.dart` | Firestore koleksiyon adları. String'i elle yazma, bunları kullan. |

**`lib/core/router/`**

| Dosya | Görevi |
|---|---|
| `app_router.dart` | Rol bazlı yönlendirme. Session her değiştiğinde redirect yeniden çalışır. |
| `route_paths.dart` | Tüm go_router yolları tek yerde. |

**`lib/core/theme/`**

| Dosya | Görevi |
|---|---|
| `app_theme.dart` | Boşluk ölçüleri. Sayıyı elle yazma, bunları kullan. |

**`lib/core/utils/`**

| Dosya | Görevi |
|---|---|
| `app_exception.dart` | Kullanıcıya gösterilecek Türkçe mesajlı hata. |
| `date_format.dart` | Türkçe tarih biçimleri. |
| `geo_utils.dart` | Konum yardımcıları (Aşama 11, 14. tur: GPS + uygulama içi harita). |
| `link_opener.dart` | Görüşme bağlantısını telefonda ilgili uygulamada (Meet, Zoom, tarayıcı) açar. |
| `listing_filter.dart` | Tüm açık ilanlar sayfasındaki hızlı filtreler (en fazla biri seçili). |
| `people_search.dart` | Kişi araması: ada göre süzer ve sıralar. |
| `text_search.dart` | Türkçe büyük/küçük harf duyarsız arama için metni sadeleştirir. |
| `validators.dart` | Form doğrulayıcıları. null dönerse alan geçerli. |

**`lib/models/`**

| Dosya | Görevi |
|---|---|
| `admin_log.dart` | admin_logs/{id}: moderatör/admin işlem kaydı. Değiştirilemez. |
| `agreement.dart` | agreements/{bidId}: kabul edilen teklifle oluşan anlaşma. |
| `app_notification.dart` | notifications/{id}: uygulama içi bildirim (FCM yok). |
| `app_user.dart` | users/{uid} belgesi. |
| `bid.dart` | bids/{id}: öğretenin ilanına verilen kapalı kredi teklifi (8. tur). |
| `chat_message.dart` | conversations/{id}/messages/{id}: tek mesaj. Gönderen 15 dakika içinde |
| `conversation.dart` | conversations/{a_b}: iki kullanıcı arasındaki birebir sohbet. |
| `credit_transaction.dart` | credit_transactions/{txId} belgesi. Değiştirilemez. |
| `dispute.dart` | disputes/{agreementId}: "Sorun var" ile açılan uyuşmazlık. |
| `favorite.dart` | favorites/{uid}_{listingId}: kullanıcının takip ettiği ilan. |
| `listing.dart` | listings/{id}: öğretenin ilanı ("Ne öğretiyorsun?"). Öğrenmek isteyenler |
| `report.dart` | reports/{id}: ilan, kullanıcı, hizmet ya da değerlendirme şikâyeti. |
| `review.dart` | reviews/{agreementId}_{reviewerId}: tamamlanan anlaşma sonrası |
| `skill.dart` | skills/{id}: bir kategoriye bağlı beceri (Flutter, Gitar...). |
| `skill_category.dart` | categories/{id}: beceri kategorisi. (Flutter'ın Category anotasyonuyla çakışmasın diye SkillCategory) |
| `wallet.dart` | wallets/{uid} belgesi. Kredi uygulamanın para birimidir (her ders 1 saat; |

**`lib/providers/`**

| Dosya | Görevi |
|---|---|
| `admin_provider.dart` | Admin paneli: kullanıcılar, istatistikler, işlem kayıtları. |
| `agreement_provider.dart` | Anlaşma işlemleri: kabul, görüşme planı, hazırım, bitir, iptal. |
| `auth_form_provider.dart` | Giriş, kayıt ve şifre sıfırlama formlarının iş mantığı. |
| `avatar_provider.dart` | Profil fotoğraflarının önbelleği. Her kullanıcının fotoğrafı bir kez |
| `bid_provider.dart` | Teklif işlemleri. Ekranlar akışları buradan alır, yazma işlemleri |
| `catalog_provider.dart` | Kategori + beceri önbelleği (canlı) ve admin katalog işlemleri. |
| `chat_provider.dart` | Sohbet listesi (canlı) + mesaj gönderme. Okunmamış sohbet sayısı alt |
| `favorite_provider.dart` | Giriş yapan kullanıcının favorileri (canlı). Kalp ikonları bunu dinler. |
| `listing_provider.dart` | İlan işlemleri: akış, oluştur, düzenle, iptal, sil, gizle. |
| `moderation_provider.dart` | Uyuşmazlık ve şikâyet işlemleri (taraflar + personel). |
| `notification_provider.dart` | Giriş yapan kullanıcının bildirimleri (canlı) ve okunmamış sayısı. |
| `review_provider.dart` | Değerlendirme yazma ve okuma. |
| `session_provider.dart` | Oturumun hangi aşamada olduğu. Router buna göre yönlendirir. |
| `settings_provider.dart` | Cihaza kaydedilen uygulama ayarları: tema ve ilk açılış tanıtımı. |
| `wallet_provider.dart` | Giriş yapan kullanıcının cüzdanını canlı dinler. |

**`lib/screens/`**

| Dosya | Görevi |
|---|---|
| `not_found_screen.dart` | Bilinmeyen yol. |
| `onboarding_screen.dart` | İlk açılış tanıtımı: 3 sayfa (öğret, kredi, sessiz müzayede). |
| `splash_screen.dart` | Açılış ve profil yükleme ekranı. Yönlendirmeyi router yapar. |

**`lib/screens/admin/`**

| Dosya | Görevi |
|---|---|
| `admin_catalog_screen.dart` | Admin: kategori ve beceri ekle / düzenle / aktif-pasif. Silme yok (pasif yapılır). |
| `admin_home_screen.dart` | Admin paneli menüsü. |
| `admin_logs_screen.dart` | Admin: son 100 moderatör/admin işlemi. Kayıtlar değiştirilemez. |
| `admin_stats_screen.dart` | Admin istatistikleri: sayılar sunucuda count()/sum() ile hesaplanır. |
| `admin_users_screen.dart` | Admin: kullanıcılar. Ara, rol değiştir, askıya al / askıyı kaldır. |

**`lib/screens/agreements/`**

| Dosya | Görevi |
|---|---|
| `agreement_detail_screen.dart` | Anlaşma detayı: taraflar, bloke kredi, görüşme planı, "Hazırım", |
| `agreements_screen.dart` | Anlaşmalar sekmesi: Süren / Biten. |
| `location_picker_screen.dart` | Konum seç (yüz yüze görüşme, sadece ilan sahibi; 14. tur). |
| `meeting_sheet.dart` | Görüşmeyi planla / düzenle (sadece ilan sahibi): Online (Meet bağlantısı) |

**`lib/screens/auth/`**

| Dosya | Görevi |
|---|---|
| `banned_screen.dart` | Admin tarafından askıya alınan kullanıcı buraya yönlenir. |
| `forgot_password_screen.dart` | Şifre sıfırlama bağlantısı gönderir. |
| `login_screen.dart` | E-posta + şifre ile giriş. |
| `register_screen.dart` | Yeni hesap: ad, e-posta, şifre, koşullar onayı. Kayıtta 3 hoş geldin |
| `terms_screen.dart` | Kullanım koşulları ve KVKK aydınlatma metni (kayıt ekranından ve |
| `verify_email_screen.dart` | Kayıttan sonra: e-postadaki doğrulama linkine tıklanana kadar uygulama |

**`lib/screens/bids/`**

| Dosya | Görevi |
|---|---|
| `listing_bids_screen.dart` | İlan sahibine gelen kredi teklifleri. Teklifleri sadece ilan |
| `my_bids_screen.dart` | Teklifler: "Gönderdiklerim" (başkalarının ilanlarına verdiğim teklifler) |

**`lib/screens/chats/`**

| Dosya | Görevi |
|---|---|
| `chat_list_screen.dart` | Mesajlar sekmesi: sohbetler, okunmamışlar kalın ve noktalı. |
| `chat_screen.dart` | Birebir sohbet: canlı mesajlar, gün ayraçları, okundu tikleri; mesaja |

**`lib/screens/home/`**

| Dosya | Görevi |
|---|---|
| `explore_screen.dart` | Keşfet: arama kutusu, altında "Tüm açık ilanlar" girişi ve kategoriler. |
| `home_shell.dart` | Alt gezinme çubuklu ana iskelet: Keşfet, Anlaşma, (+ İlan ver), |

**`lib/screens/listings/`**

| Dosya | Görevi |
|---|---|
| `all_listings_screen.dart` | Tüm açık ilanlar: arama, hızlı filtreler ve kategori seçimi. |
| `favorites_screen.dart` | Favorilerim: takip edilen ilanlar. Kaydırarak ya da kalbe basarak çıkarılır. |
| `listing_detail_screen.dart` | İlan detayı. Sahibine düzenle/iptal/sil/gelen teklifler, |
| `listing_form_screen.dart` | İlan ver ("Ne öğretiyorsun?") ya da açık ilanı düzenle. İlanı öğreten |
| `my_listings_screen.dart` | İlanlarım: Açık ve Geçmiş sekmeleri. Açılışta süresi geçenler |

**`lib/screens/moderation/`**

| Dosya | Görevi |
|---|---|
| `dispute_detail_screen.dart` | Uyuşmazlık detayı. Taraflar okur; moderatör incelemeye alır; |

**`lib/screens/moderator/`**

| Dosya | Görevi |
|---|---|
| `moderator_home_screen.dart` | Moderatör paneli: açık şikâyetler ve uyuşmazlıklar. |

**`lib/screens/notifications/`**

| Dosya | Görevi |
|---|---|
| `notifications_screen.dart` | Bildirimler: dokun → okundu + ilgili ekran; sağa ya da sola kaydır → sil. |

**`lib/screens/profile/`**

| Dosya | Görevi |
|---|---|
| `edit_profile_screen.dart` | Ad, şehir ve hakkımda alanlarını günceller. |
| `my_profile_screen.dart` | Profil sekmesi (tek profil ekranı): başkalarının gördüğü profil |
| `public_profile_screen.dart` | Başka bir kullanıcının profili (ilan, sohbet veya yorumdan açılır). |

**`lib/screens/settings/`**

| Dosya | Görevi |
|---|---|
| `change_password_screen.dart` | Şifreyi değiştir: mevcut şifre + yeni şifre (iki kez). Mevcut şifre |
| `delete_account_screen.dart` | Hesabı kalıcı olarak sil (Play Store ve KVKK gereği). Önce şifre ve süren |
| `settings_screen.dart` | Ayarlar: Görünüm (tema, cihaza kaydedilir), Hesap (e-posta, şifreyi |

**`lib/screens/wallet/`**

| Dosya | Görevi |
|---|---|
| `wallet_screen.dart` | Cüzdan: harcanabilir ve bloke kredi + tüm kredi hareketleri. |

**`lib/services/`**

| Dosya | Görevi |
|---|---|
| `admin_service.dart` | Admin: kullanıcı yönetimi, istatistikler, işlem kayıtları. |
| `agreement_service.dart` | agreements + kredi blokesi / iadesi. |
| `auth_service.dart` | FirebaseAuth işlemleri: giriş, kayıt, e-posta doğrulama, şifre sıfırlama, |
| `avatar_service.dart` | avatars/{uid}: profil fotoğrafı. Firebase Storage ücretsiz planda |
| `bid_service.dart` | bids koleksiyonu. Karşı teklif yok (9. tur): ilan sahibi kabul eder ya |
| `catalog_service.dart` | categories, skills ve katalog değişikliklerinin admin_logs kaydı. |
| `chat_service.dart` | conversations ve messages alt koleksiyonu. |
| `firebase_error_mapper.dart` | Firebase hatalarını Türkçe AppException'a çevirir. |
| `listing_service.dart` | listings ve favorites koleksiyonları. |
| `moderation_service.dart` | Uyuşmazlıklar (disputes) ve şikâyetler (reports). |
| `notification_service.dart` | notifications koleksiyonu. Bildirimi işlemi yapan kullanıcı yazar |
| `review_service.dart` | reviews koleksiyonu. |
| `user_service.dart` | users koleksiyonu ve kayıt anındaki profil + cüzdan oluşturma. |
| `wallet_service.dart` | wallets ve credit_transactions okuma. Yazma, anlaşma işlemlerinin |

**`lib/widgets/`**

| Dosya | Görevi |
|---|---|
| `agreement_card.dart` | Anlaşma listesindeki kart. |
| `app_logo.dart` | Limon yeşili çerçeveli kare içinde tokmak + uygulama adı. |
| `app_snackbar.dart` | Kısa bilgi/hata mesajı. |
| `auth_scaffold.dart` | Giriş/kayıt ekranlarının ortak iskeleti: logo, büyük başlık, gölgeli form kutusu. |
| `bid_tile.dart` | Tek teklif kartı. Bakan kişiye göre doğru butonları gösterir: |
| `camera_permission.dart` | Kamerayı açmadan önce izin ister (gerçek uygulamalardaki gibi). |
| `confirm_dialog.dart` | Evet/Hayır onay penceresi. Onaylanırsa true döner. |
| `credit_badge.dart` | AppBar'daki harcanabilir kredi rozeti (sarı, çerçeveli). |
| `credit_offer_sheet.dart` | Kredi teklif et / teklifi düzenle için ortak alt sayfa. |
| `credit_pill.dart` | Sarı kredi rozeti: "3 kredi" ya da ilanlarda "En az 3 kredi". |
| `credit_stepper.dart` | - / sayı / + ile kredi seçimi (varsayılan sınırlar 1–40). |
| `dispute_sheet.dart` | "Sorun var": sebep + açıklama → uyuşmazlık açılır. Açıldıysa true. |
| `empty_state.dart` | Liste boşken: çerçeveli limon kutu içinde ikon + başlık + yönlendiren metin. |
| `error_view.dart` | Hata mesajı + isteğe bağlı "Tekrar dene" butonu. |
| `listing_card.dart` | İlan kartı: kategori etiketi, kalan süre, başlık, sahibi, kredi tavanı, favori. |
| `loading_view.dart` | Ortalanmış yükleniyor göstergesi. |
| `location_permission.dart` | Telefonun GPS'inden şu anki konumu alır (gerçek uygulamalardaki gibi): |
| `meeting_location_view.dart` | Anlaşma ekranında yüz yüze görüşmenin yeri (14. tur): harita + benim |
| `meeting_map.dart` | Buluşma noktasını gösteren küçük harita (OpenStreetMap). |
| `neo_box.dart` | Tasarımın imzası: kalın mürekkep çerçeve + bulanıksız ofset gölge. |
| `notification_bell.dart` | AppBar'daki bildirim zili; okunmamış sayısı rozette. |
| `photo_viewer.dart` | Profil fotoğrafını tam ekran gösterir (iki parmakla yakınlaştırılır). |
| `primary_button.dart` | İşlem sürerken kendini kilitleyen ve dönen gösterge gösteren buton. |
| `profile_sections.dart` | İlanları: kullanıcının herkese açık, açık ilanları. |
| `report_sheet.dart` | Şikâyet et: sebep + isteğe bağlı açıklama. Gönderilince SnackBar. |
| `review_list.dart` | Yıldız satırı (1–5). |
| `review_sheet.dart` | Değerlendir: 1–5 yıldız + isteğe bağlı yorum. Kaydedilince true. |
| `search_field.dart` | Çerçeveli, gölgeli arama kutusu; sağda isteğe bağlı filtre butonu. |
| `section_title.dart` | Bölüm başlığı: isteğe bağlı ikon + kalın başlık + sağda aksiyon. |
| `session_countdown.dart` | Bitiş anına kadar her saniye geri sayar. Süre dolunca onFinished |
| `skill_picker_field.dart` | "Ne öğretiyorsun?" alanı: tek seçim, aramalı. Kategori seçilen beceriden |
| `square_icon_button.dart` | AppBar'daki çerçeveli kare ikon butonu (ayarlar, bildirim). |
| `status_chip.dart` | İlan durumu rozeti: Açık limon, Anlaşmada mavi, Tamamlandı nane, |
| `tag_chip.dart` | İnce çerçeveli etiket: beceri, kategori gibi kısa bilgiler. |
| `user_avatar.dart` | Çerçeveli yuvarlak avatar. uid verilirse ve kullanıcının profil |
