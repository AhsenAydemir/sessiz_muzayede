# Authorization (Yetkilendirme)

> Bu dosya, giriş yapmış bir kullanıcının **neyi görüp neyi yapabileceğini** tanımlar.
> Kimlik doğrulama için: [authentication.md](authentication.md). Kuralların kendisi: `firestore.rules`.

## 1. Temel ilke

- **Arayüzde buton gizlemek güvenlik değildir.** Her yetki iki katmanda uygulanır:
  1. **İstemci:** go_router `redirect` (ekrana giriş) + ekranda butonun gösterilmemesi (kullanıcı deneyimi).
  2. **Sunucu:** `firestore.rules` (asıl güvenlik). İstemci atlatılsa bile kural isteği reddeder.
- Varsayılan **her şey kapalı**. Rules'ta açıkça izin verilmeyen her okuma/yazma reddedilir (en sonda `allow read, write: if false`).
- Askıya alınmış kullanıcı (`isBanned == true`) okuyabilir ama **hiçbir şey yazamaz** (`isActiveUser()` şartı).

## 2. Roller

Rol, `users/{uid}.role` alanında tutulur. Roller kümülatiftir: moderatör kullanıcının, yönetici moderatörün her şeyini yapar.

| Rol | Kod değeri | Kim olur? |
|---|---|---|
| Ziyaretçi | (giriş yok) | Uygulamayı açan herkes |
| Kullanıcı | `user` | Kayıt olan herkes (kayıtta HER ZAMAN `user` yazılır) |
| Moderatör | `moderator` | Yöneticinin atadığı kullanıcı |
| Yönetici | `admin` | İlk yönetici Firebase Console'dan elle atanır; sonrakileri yönetici atar |

- Rolü **sadece yönetici** değiştirebilir; yönetici **kendi** rolünü ve askısını değiştiremez (`uid() != userId`).
- Rules'taki yardımcılar: `signedIn()`, `isActiveUser()`, `isStaff()` (moderatör veya yönetici), `isAdmin()`.

## 3. Ekran erişimi (istemci, `lib/core/router/app_router.dart`)

Router her geçişte sırayla kontrol eder:

1. Oturum durumu bilinmiyor → Açılış (splash)
2. Giriş yok → ilk açılışta Tanıtım, sonra Giriş / Kayıt / Şifremi unuttum / Koşullar
3. Profil yükleniyor → Açılış
4. E-posta doğrulanmamış yeni hesap → sadece E-posta doğrulama
5. Askıya alınmış → sadece "Hesabın askıya alındı"
6. `/admin/...` → sadece `admin`; `/moderator` → `moderator` veya `admin`

| Ekran grubu | Ziyaretçi | Kullanıcı | Moderatör | Yönetici |
|---|:--:|:--:|:--:|:--:|
| Tanıtım, Giriş, Kayıt, Şifremi unuttum, Koşullar | ✅ | – | – | – |
| Keşfet, İlanlar, Teklifler, Anlaşmalar, Mesajlar, Bildirimler, Cüzdan, Profil, Ayarlar | – | ✅ | ✅ | ✅ |
| Moderatör paneli, Uyuşmazlık incelemeye alma | – | – | ✅ | ✅ |
| Yönetici paneli: Kullanıcılar, Katalog, İstatistik, İşlem kaydı; uyuşmazlık kararı | – | – | – | ✅ |

## 4. İşlem bazında yetki (CRUD, sunucu: `firestore.rules`)

"Taraf" = belgenin `participants` listesindeki kullanıcı. "Sahip" = belgenin sahibi.

| Koleksiyon | Create | Read | Update | Delete |
|---|---|---|---|---|
| `users` | Kendisi (rol `user`, ban `false`) | Giriş yapmış herkes | Kendisi: ad, şehir, hakkında. Yönetici: rol, askı (kendisi hariç) | Kendisi, bloke kredisi yoksa |
| `wallets` | Kendisi (kayıtta) | Kendisi, yönetici | Sadece aynı işlemde yazılan kredi hareketiyle | ❌ |
| `credit_transactions` | Deterministik id ile (hoş geldin / bloke / iade / aktarım) | Tarafları, yönetici | ❌ | ❌ |
| `categories`, `skills` | Yönetici | Giriş yapmış herkes | Yönetici | ❌ (pasif yapılır) |
| `listings` | Aktif kullanıcı | Gizli değilse herkes; gizliyse sahibi ve personel | Sahibi (açıkken); personel: gizle/göster; teklif sayacı (teklif verirken) | Sahibi, iptal/süresi dolmuş ve anlaşmasız ilan |
| `favorites` | Kendisi | Kendisi | ❌ | Kendisi |
| `bids` | Aktif kullanıcı, kendi ilanı değil, kredi ≥ en az ve ≤ bakiye | Teklif veren, ilan sahibi, personel | Teklif veren: düzenle / geri çek / yenile. İlan sahibi: reddet / kabul | ❌ |
| `agreements` | İlan sahibi, teklifi kabul ederken | Tarafları, personel | Tarafları (durum geçişine göre); planı sadece ilan sahibi; yönetici kararı | ❌ |
| `conversations` / `messages` | Aktif taraf | Tarafları | Taraf: son mesaj ve okundu bilgisi / mesaj: sadece gönderen, 15 dk içinde düzenler ya da "silindi" işaretler | ❌ (silme işaretlemedir, belge kalır) |
| `notifications` | Aktif kullanıcı (başkasına) | Alıcısı | Alıcısı (okundu) | Alıcısı |
| `reviews` | Tamamlanan anlaşmanın tarafı, bir kez | Giriş yapmış herkes | ❌ | ❌ |
| `disputes` | Anlaşmanın tarafı | Tarafları, personel | Moderatör: incelemeye al + not. Yönetici: iade / aktarım kararı | ❌ |
| `reports` | Aktif kullanıcı | Şikâyet eden, personel | Personel: çöz / reddet | Şikâyet eden, açıkken |
| `avatars` | Kendisi | Giriş yapmış herkes | Kendisi | Kendisi |
| `admin_logs` | Personel | Yönetici | ❌ | ❌ |

## 5. Önemli kural örnekleri (sunumda gösterilebilir)

- **Kendi ilanına teklif verilemez:** `bids` create'te `listing.ownerId != uid()`.
- **Teklif sınırı:** `credits >= listing.minCredits` ve `canAfford(uid(), credits)` (bakiye yetmeli).
- **Kredi sahtekârlığı engeli:** Cüzdan sadece aynı işlemde oluşturulan bir `credit_transactions` belgesiyle değişebilir (`existsAfter` / `getAfter`). Hareket id'leri deterministiktir (`{agreementId}_transfer`), bu yüzden aynı aktarım iki kez yapılamaz.
- **Değiştirilemez kayıtlar:** `credit_transactions`, `admin_logs`, `reviews` için `allow update, delete: if false`. Mesajlar yalnızca gönderen tarafından, 15 dakika içinde düzenlenir ya da silindi olarak işaretlenir (`duration.value(15, 'm')`); belge hiçbir zaman silinmez.
- **Alan beyaz listesi:** Create'te `hasExactly(...)`, update'te `onlyChanged([...])`; fazladan alan (örneğin kendine `role: "admin"` yazmak) reddedilir.
- **Zaman sahteciliği engeli:** `updatedAt == request.time` (istemci saati kullanılamaz).

## 6. Bilinen sınırlamalar

- `users` belgeleri giriş yapmış herkese okunabilir; e-posta da bu belgede. Gerçek yayında e-posta yalnızca sahibine açık ayrı bir belgeye taşınmalı.
- E-posta doğrulaması istemci kapısıdır; rules `email_verified` şartı aramaz.
- Görüşme süresinin dolması istemci tarafından güncellenir (sunucu fonksiyonu yok); rules geçişin zamanını (`sessionEndsAt`) kontrol eder.

## 7. Yapay zekâya talimat

- Yeni bir koleksiyon ya da işlem eklerken **önce** bu dosyadaki tabloya satır ekle, **sonra** `firestore.rules`'a kuralı yaz, **en son** kodu yaz.
- Rules'ta `allow write: if true` ya da rol kontrolü olmayan genel izin YAZMA.
- Bir butonu gizlemek yetki kontrolü sayılmaz; kuralı da yaz.
