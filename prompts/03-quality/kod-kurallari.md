# Kod yazım kuralları (Quality)

> **Yapay zekâya talimat:** Bu projede yazacağın veya değiştireceğin HER kod bu kurallara uyar.
> Bu kuralların dışına çıkma. Bir kuralı çiğnemen gerekiyorsa önce sor, kural değişirse önce bu dosyayı güncelle.
> İstenmeyen dosyaya dokunma, istenmeyen özelliği ekleme, çalışan kodu "iyileştirme" bahanesiyle değiştirme.

## 1. Dil ve sürüm

- **Dart 3**, null safety, **Material 3**. Flutter stable kanal.
- Deprecated API kullanılmaz: `withOpacity` yerine `withValues(alpha: x)`; `WillPopScope` yerine `PopScope`; `MaterialStateProperty` yerine `WidgetStateProperty`.
- `print` kullanılmaz; gerekirse `debugPrint`.
- Her değişiklikten sonra `flutter analyze` **sıfır uyarı** vermelidir (`analysis_options.yaml`: `flutter_lints`).

## 2. İsimlendirme

| Öğe | Kural | Örnek |
|---|---|---|
| Dosya ve klasör | `snake_case` | `listing_detail_screen.dart` |
| Sınıf, enum, typedef | `PascalCase` | `ListingDetailScreen`, `BidStatus` |
| Değişken, metot, parametre | `camelCase` | `minCredits`, `placeListingBid()` |
| Sabit | `camelCase`, `static const` | `AppConstants.welcomeCredits` |
| Private | `_` ile başlar | `_MeetingSheetState`, `_pickLocation()` |
| Ekran dosyası | `*_screen.dart`, sınıf `*Screen` | `wallet_screen.dart` → `WalletScreen` |
| Alt sayfa (bottom sheet) | `*_sheet.dart`, `show...Sheet()` fonksiyonu | `showMeetingSheet()` |
| Firestore koleksiyonu | `snake_case`, çoğul | `credit_transactions` |
| Firestore alanı | `camelCase` | `meetingAt`, `bidCount` |
| Enum'un Firestore değeri | `snake_case` metin, `.value` ile | `MeetingType.inPerson.value == 'in_person'` |

**Metot adları fiille başlar ve ne yaptığını söyler.** Servis sınıfının adı nesneyi zaten söylüyorsa metot adında tekrarlanmaz (`ListingService.create()`, `createListing()` değil):

| Önek | Anlamı | Örnek |
|---|---|---|
| `watch...` | Canlı dinler, `Stream` döner | `watchMyListingBid()` |
| `fetch...` / `get...` | Bir kez okur, `Future` döner | `fetchStats()` |
| `create...` / `add...` / `place...` | Yeni belge | `create()`, `addFavorite()`, `placeListingBid()` |
| `update...` / `save...` | Var olanı değiştirir | `saveMeeting()` |
| `delete...` / `cancel...` / `withdraw...` | Kaldırır ya da durumunu kapatır | `cancel(id)`, `withdraw(bid)` |
| `is...` / `has...` / `can...` | `bool` döner | `isOpenNow`, `canAfford` |
| `show...` | Pencere / alt sayfa açar | `showConfirmDialog()` |
| `_on...` | Olay işleyicisi | `_onAuthChanged()` |

Tek harfli ve anlamsız adlar (`a`, `data2`, `temp`) yalnızca kısa döngü ve lambda içinde kullanılabilir. Arayüz metinleri Türkçe; **kod (değişken, sınıf, dosya adı) İngilizce**.

## 3. Uzunluk sınırları

- Bir **metot en fazla 40 satır**. Uzarsa yardımcı private metotlara bölünür.
- Bir `build` metodu **80 satırı geçerse** parçalar ayrı private widget sınıflarına ayrılır (`_SectionHeader`). `Widget _buildX()` fonksiyonu yerine widget sınıfı tercih edilir.
- Bir dosya **400 satırı** geçiyorsa bölünmesi düşünülür (ör. ekranın kartları `widgets/` altına).
- Satır uzunluğu en fazla 100 karakter.

## 4. Klasör ve katman kuralları

```
Ekran (screens/)  →  Provider (providers/)  →  Service (services/)  →  Firebase
```

| Klasör | İçerik | Kural |
|---|---|---|
| `lib/core/constants/` | Koleksiyon adları, enum'lar, sabitler | Koleksiyon adı ve durum metni ASLA elle yazılmaz |
| `lib/core/router/` | Rotalar ve yönlendirme | Yeni ekran önce `route_paths.dart`'a eklenir |
| `lib/core/theme/` | Renk, boşluk, köşe | Renk/boşluk sabitleri buradan (`AppColors`, `AppSpacing`, `AppRadius`) |
| `lib/core/utils/` | Saf yardımcı fonksiyonlar | Firebase ve widget içermez |
| `lib/models/` | Veri sınıfları | `final` alanlar, `fromMap(id, map)`, `toMap()`; Timestamp↔DateTime dönüşümü burada |
| `lib/services/` | Firebase erişimi | `FirebaseFirestore`/`FirebaseAuth` **yalnızca burada** import edilir |
| `lib/providers/` | Ekran durumu (`ChangeNotifier`) | `isLoading`, `errorMessage`; stream aboneliği `dispose()`'da iptal |
| `lib/screens/<özellik>/` | Ekranlar, özelliğe göre klasörlenir | Firebase'e doğrudan erişmez |
| `lib/widgets/` | Birden çok ekranda kullanılan bileşen | Tek ekranda kullanılan parça o ekranın dosyasında private kalır |

Ekran klasörleri **özelliğe ve yetkiye göre** ayrılır: `auth`, `home`, `listings`, `bids`, `agreements`, `chats`, `notifications`, `wallet`, `profile`, `settings`, `moderation`, `moderator` (moderatör), `admin` (yönetici).

## 5. Durum, hata ve asenkron kod

- Service, `FirebaseException`'ı yakalar ve `mapFirebaseError()` ile **Türkçe mesajlı `AppException`** fırlatır.
- Provider hatayı yakalar, `errorMessage`'a koyar, `notifyListeners()` çağırır. Ekran `showAppSnackBar(..., isError: true)` ile gösterir.
- Her `await`'ten sonra `context` kullanmadan önce: State içinde `if (!mounted) return;`, dışarıda `if (!context.mounted) return;`.
- Stream, `build` içinde oluşturulmaz; `initState`'te bir kez oluşturulur.
- Kredi değiştiren her işlem **tek transaction** (`runTransaction`): önce bütün okumalar, sonra bütün yazmalar.
- Oluşturma/güncelleme zamanı `FieldValue.serverTimestamp()`; istemci saati yazılmaz.
- Her listede **yükleniyor** (`LoadingView`), **hata** (`ErrorView` + Tekrar dene) ve **boş** (`EmptyState`) durumu ayrı ayrı ele alınır.

## 6. Arayüz kodu

- Mümkün olan her yerde `const` constructor ve `const` widget.
- Sabit piksel genişlik yok. Form ekranları `ConstrainedBox(maxWidth: 480)`, liste/detay `maxWidth: 720` ile ortalanır (responsive).
- Uzun içerik her zaman kaydırılabilir; klavye açılan alt sayfalar `SingleChildScrollView` içindedir.
- Silme, iptal, çıkış gibi geri alınamaz işlemlerden önce `showConfirmDialog`.
- Navigasyon **go_router** ile (`context.go/push/pop`). İstisna: diyalog, alt sayfa ve **sonuç döndüren tam ekran seçici** (Konum seç: `Navigator.push<LatLng>`).
- Görsel kurallar: [../00-proje/05-arayuz.md](../00-proje/05-arayuz.md).

## 7. Yorumlar

- Yorumlar **Türkçe ve kısa**. Her public sınıfın üstünde `///` ile tek satırlık açıklama.
- Yorum **neden**i anlatır, **ne**yi değil (kod zaten ne yaptığını söyler). Örnek: `// Pano sadece Meet açıldıktan sonra okunur (Android uyarı gösterir)`.
- Bir karar sonradan değiştiyse yorumda tur bilgisi verilir: `(14. tur)`.

## 8. Paketler ve güvenlik

- **Listede olmayan paket eklenmez.** Eklenmesi gerekiyorsa önce [paketler-ve-surumler.md](paketler-ve-surumler.md)'ye adı, amacı ve sürümü yazılır.
- Paket adı **pub.dev'deki resmi adıyla** birebir kontrol edilir (benzer adlı sahte paketlere dikkat: `firebase_auth` ≠ `firebase-auth`, `flutter_maps` ≠ `flutter_map`). Yayıncısı (verified publisher) ve son güncelleme tarihi kontrol edilir.
- Eklendikten sonra `pubspec.lock`'taki sürüm, dokümandaki sürümle karşılaştırılır (`tools/surumleri_yaz.ps1`).
- Gizli dosyalar repoya girmez: `lib/firebase_options.dart`, `android/app/google-services.json`, `.firebaserc`.
- Anahtar, şifre, token koda yazılmaz.

## 9. Git

- Her anlamlı değişiklik ayrı commit; mesaj Türkçe ve ne değiştiğini söyler: `Aşama 11 (14. tur): Konum seç ekranı ...`.
- Sıra: `prompts` ve `docs` → `firestore.rules` → kod. Böylece prompt değişikliği koddan önce kayda geçer.
- Haftada en az bir commit.

## 10. Değişiklik akışı (PDD)

1. İlgili modülün `base.md` / `rules.md` / `screens/*.md` dosyası güncellenir (önce gereksinim).
2. Yetki değişiyorsa [../01-security/authorization.md](../01-security/authorization.md) ve `firestore.rules`.
3. Kod yazılır, `flutter analyze` temiz.
4. [../log.md](../log.md)'ye tarihli kayıt, `docs/test_senaryolari.md`'ye test satırı.
