# Veritabanı tasarımı (Cloud Firestore)

> 17 koleksiyon (`messages`, `conversations`'ın alt koleksiyonu). Alan adları `camelCase`, koleksiyon adları `snake_case`.
> Koleksiyon adları kodda `lib/core/constants/firestore_collections.dart`'tan okunur, elle yazılmaz.
> Yetkiler: [../01-security/authorization.md](../01-security/authorization.md). Bu şema değişirse önce bu dosya, sonra rules, sonra kod.

## İlişkiler (özet)

```
users 1─1 wallets                     users 1─1 avatars
users 1─N credit_transactions         categories 1─N skills
users 1─N listings ──N─1 skills       listings 1─N bids (bid id: {listingId}_{bidderUid})
bids 1─1 agreements (agreement id = bidId)
agreements 1─N credit_transactions ({agreementId}_block / _refund / _transfer)
agreements 1─2 reviews ({agreementId}_{reviewerId})   agreements 1─1 disputes (id = agreementId)
users N─N users: conversations ({uidA}_{uidB}) 1─N messages
users 1─N notifications (toUid)       users 1─N favorites ({uid}_{listingId}) N─1 listings
users 1─N reports (reporterId → ilan / kullanıcı / değerlendirme)
admin_logs: personelin her yönetim işlemi (değiştirilemez)
```

Firestore ilişkisel değildir; ilişkiler **id alanlarıyla** kurulur ve sık gösterilen adlar
(ör. `providerName`) okuma sayısını azaltmak için belgeye kopyalanır (denormalizasyon).
Deterministik id'ler (ör. `{listingId}_{bidderUid}`) aynı kaydın iki kez oluşmasını engeller.

## 1. Koleksiyonlar

### 1) users/{uid}                         (id = Firebase Auth uid)
```text
  displayName  str   2–40 karakter
  email        str   Auth e-postası (küçük harf)
  bio          str   0–300 karakter, varsayılan ""
  city         str   0–40 karakter, varsayılan ""
  role         str   "user" | "moderator" | "admin"   (kayıtta "user")
  isBanned     bool  varsayılan false
  termsAcceptedAt ts?  (8. tur) kayıtta koşullar/KVKK onayı = request.time;
               eksik kayıt onarımında null
  createdAt    ts
  updatedAt    ts
  (skillIds 7. turda eklendi, 8. turda kaldırıldı.)
  Okuma: giriş yapmış herkes (profil, kişi araması). Oluşturma: sadece
  kendisi, role="user", isBanned=false. Güncelleme: kendisi sadece
  displayName, bio, city, updatedAt; admin sadece role, isBanned, updatedAt.
  Silme (8. tur, hesap silme): sadece kendisi ve wallets/{uid}.blocked == 0.
```

### 2) wallets/{uid}                       (id = uid)
```text
  balance      int   >= 0, harcanabilir kredi
  blocked      int   >= 0, anlaşmalarda tutulan kredi
  lastTxId     str   bu güncellemeyi yapan credit_transactions id'si
  updatedAt    ts
  Okuma: sahibi ve admin. Yazma: SADECE cuzdan/rules.md kurallarına uyan transaction.
  Oluşturma: kayıtta {balance:3, blocked:0, lastTxId:"{uid}_welcome"}.
```

### 3) credit_transactions/{txId}          (id deterministik, cuzdan/rules.md)
```text
  type         str   "welcome" | "block" | "refund" | "transfer"
  amount       int   > 0
  fromUid      str?  krediyi veren/bloke edilen (welcome'da null)
  toUid        str?  krediyi alan (block'ta null)
  agreementId  str?  welcome'da null
  participants list<str>  fromUid ve toUid'den null olmayanlar
  description  str   Türkçe açıklama ("Hoş geldin kredisi", "Anlaşma blokesi: <başlık>")
  createdBy    str   işlemi yapan uid (taraf veya admin)
  createdAt    ts
  Okuma: participants içindekiler ve admin. Oluşturma: rules doğrular.
  GÜNCELLEME/SİLME: ASLA.
```

### 4) categories/{categoryId}             (otomatik id)
```text
  name         str   2–40, benzersiz (istemci kontrol eder)
  icon         str   Material ikon anahtarı: "code","school","translate",
                     "home_repair","palette","fitness","music","other"
  order        int   sıralama
  isActive     bool
  createdAt    ts
  Okuma: giriş yapmış herkes. Oluşturma/güncelleme: admin. Silme yok (isActive=false).
```

### 5) skills/{skillId}                    (otomatik id)
```text
  name         str   2–40
  categoryId   str   categories id
  isActive     bool
  createdAt    ts
  Okuma: giriş yapmış herkes. Yazma: admin.
```

### 6) listings/{listingId}                (otomatik id) — öğretenin ilanları
```text
  (8. tur: ilanı ÖĞRETEN açar; öğrenmek isteyenler kredi teklif eder)
  ownerId      str   ilan sahibi (öğreten)
  ownerName    str
  title        str   5–80
  description  str   20–1000
  categoryId   str
  skillId      str
  minCredits   int   1–40, kabul edilecek en az kredi (8. tur; eski maxCredits)
  expiresAt    ts    oluşturmadan 1–30 gün sonra (rules: en fazla 31 gün)
  status       str   "open" | "in_agreement" | "completed" | "cancelled" | "expired"
  isHidden     bool  moderatör gizlediyse true
  agreementId  str?  in_agreement olunca dolu
  bidCount     int?  kaç kişi teklif verdi (yoksa 0); ilk teklifle aynı batch'te +1 (13. tur)
  createdAt    ts
  updatedAt    ts
  Okuma: giriş yapmış herkes (isHidden olanları sadece sahibi ve personel görür;
  sorgular isHidden==false filtresi kullanır). Yazma: sahibi (durum makinesi),
  personel sadece isHidden. Silme: sahibi, status cancelled/expired ve
  agreementId null iken.
```

### 7) bids/{bidId}                        — ilanlara verilen teklifler
```text
  id kuralı: "{listingId}_{teklif veren uid}" (ilan başına kişi başı 1)
  type         str   her zaman "listing" (7. turda "direct" kaldırıldı; alan
                     eski kayıtları sorguda ayırmak için durur)
  listingId    str
  serviceId    str?  her zaman null (eski kayıtlarla uyum)
  title        str   ilan başlığı kopyası
  requesterId  str   ÖDEYEN taraf = teklifi veren (8. tur)
  providerId   str   ÖĞRETEN taraf = ilan sahibi
  requesterName str
  providerName str
  createdBy    str   = requesterId (teklif veren)
  credits      int   1–40, >= listing.minCredits; teklifte ödeyenin
                     balance'ı yetmeli (rules canAfford)
  message      str   0–500
  status       str   "pending" | "accepted" | "rejected" | "withdrawn"
  (counterCredits / counterMessage ve "countered" 9. turda kaldırıldı.)
  createdAt    ts
  updatedAt    ts
  Okuma (SESSİZ): sadece requesterId, providerId ve personel. Başka teklif
  verenler okuyamaz.
```

### 8) agreements/{agreementId}           (id = bidId)
```text
  type         str   "listing" (teklifin kopyası)
  bidId        str
  listingId    str?
  serviceId    str?  her zaman null (eski şemadan kalan alan, kullanılmaz)
  title        str
  requesterId  str   ödeyen
  providerId   str   ilan sahibi (öğreten)
  requesterName str
  providerName str
  participants list<str>  [requesterId, providerId]
  credits      int   bloke edilen tutar
  status       str   "active" | "in_session" | "delivered" | "completed" | "cancelled" | "disputed"
  requesterApproved bool
  providerApproved  bool
  cancelledBy  str?
  cancelReason str?
  createdAt    ts
  updatedAt    ts
  deliveredAt  ts?   (görüşme bittiği an)
  completedAt  ts?
  --- Görüşme (karar 2026-12-07) ---
  meetingType  str   "online" | "in_person"
  meetingLink  str?  online: Meet bağlantısı (https, ≤300). Yüz yüze yeni
                     görüşmelerde null (v1.1.0'da Haritalar bağlantısıydı)
  meetingPlace str?  yüz yüze: isteğe bağlı not (≤120), online'da null
  meetingGeo   geo?  yüz yüze: haritada seçilen buluşma noktası (GeoPoint, rules'ta
                     latlng; 14. tur). Varsa meetingLink null. v1.1.0 ile
                     planlanmış eski görüşmelerde yerine Haritalar bağlantısı.
  meetingAt    ts?   planlanan tarih/saat
  requesterReady bool  "Hazırım"
  providerReady  bool
  sessionStartedAt ts?  ikisi de hazır olunca (sunucu saati)
  (Bitiş saklanmaz: sessionStartedAt + 1 saat (Agreement.lessonLength), uygulamada
  hesaplanır; 9. tur.) meetingType/link/place/meetingAt'i sadece ilan sahibi
  (providerId) yazar; meetingAt zorunlu (rules).
  Okuma: participants ve personel. Yazma: rules durum makinesi (anlasma/rules.md).
```

### 9) reviews/{agreementId}_{reviewerId}
```text
  agreementId  str
  reviewerId   str
  reviewerName str
  revieweeId   str
  rating       int   1–5
  comment      str   0–500
  createdAt    ts
  Okuma: giriş yapmış herkes. Oluşturma: anlaşma completed ve reviewer taraf.
  Değişmez.
```

### 10) conversations/{convId}             (id = iki uid alfabetik sıralı "a_b")
```text
  participants list<str>  [a, b]
  participantNames map<str,str>  {uid: displayName}
  lastMessage  str
  lastSenderId str?
  unreadBy     list<str>  son mesajı okumamış katılımcı (gönderince [karşı taraf],
                          açınca kendini çıkarır) → Mesajlar rozeti
  updatedAt    ts
  Okuma/yazma: sadece participants. Mesajı olmayan sohbet listede gösterilmez.
```

### 11) conversations/{convId}/messages/{messageId}   (alt koleksiyon)
```text
  senderId     str
  text         str   1–1000
  createdAt    ts
  editedAt     ts?   düzenlendiyse (15. tur)
  deleted      bool? true ise "Bu mesaj silindi" gösterilir; metin saklanır (15. tur)
  deletedAt    ts?
  Okuma: üst konuşmanın participants'ı. Oluşturma: senderId==auth.uid ve katılımcı.
  Güncelleme: sadece gönderen; düzenleme createdAt + 15 dk içinde (text, editedAt)
  ya da silme işareti (deleted, deletedAt). Belge silinmez.
```

### 12) notifications/{id}                 (otomatik id)
```text
  toUid        str
  fromUid      str
  type         str   "bid_new" | "bid_accepted" | "bid_rejected" |
                     "agreement_cancelled" | "meeting_planned" | "message_new" |
                     "agreement_completed" | "review_new" | "dispute_opened" |
                     "dispute_resolved" | "system"
  title        str
  body         str
  route        str   açılınca gidilecek go_router yolu ("/agreement/xyz")
  isRead       bool
  createdAt    ts
  Okuma: toUid. Oluşturma: fromUid==auth.uid, toUid != auth.uid. Güncelleme:
  toUid sadece isRead=true. (Her mesaj için bildirim YAZILMAZ; Mesajlar rozeti yeter.)
  Silme: toUid.
```

### 13) disputes/{agreementId}             (id = agreementId)
```text
  agreementId  str
  title        str   anlaşma başlığı kopyası
  openedBy     str
  againstUid   str
  participants list<str>
  credits      int
  reason       str   "not_delivered" | "poor_quality" | "no_response" | "other"
  details      str   20–1000
  status       str   "open" | "in_review" | "resolved_refund" | "resolved_transfer"
  moderatorNote str?
  reviewedBy   str?
  resolvedBy   str?
  resolutionNote str?
  createdAt    ts
  updatedAt    ts
  Okuma: participants ve personel. Oluşturma: taraflardan biri, anlaşma
  in_session ya da delivered iken, aynı transaction'da anlaşma "disputed".
  Güncelleme: personel (open → in_review + not), admin (resolved_* + karar
  notu; aynı transaction'da T5).
```

### 14) reports/{id}                       (otomatik id) — şikâyetler
```text
  reporterId   str
  targetType   str   "listing" | "user" | "review"
  targetId     str
  targetTitle  str   ≤120, listede gösterilecek ilan başlığı / kullanıcı adı
  reason       str   "spam" | "abuse" | "fraud" | "inappropriate" | "other"
  details      str   0–500
  status       str   "open" | "resolved" | "dismissed"
  handledBy    str?
  createdAt    ts
  updatedAt    ts
  Okuma: reporter ve personel. Oluşturma: herkes (kendi adına). Güncelleme: personel.
  Silme: reporter, status "open" iken (şikâyeti geri çekme).
```

### 15) admin_logs/{id}                    (otomatik id) — denetim kaydı
```text
  actorId      str
  actorRole    str   "moderator" | "admin"
  action       str   "role_change" | "ban" | "unban" | "hide_listing" |
                     "unhide_listing" | "report_resolve" | "report_dismiss" |
                     "dispute_review" | "dispute_refund" | "dispute_transfer" |
                     "category_save" | "skill_save" | "catalog_seed"
  targetType   str
  targetId     str
  details      str
  createdAt    ts
  Okuma: admin. Oluşturma: personel (actorId==auth.uid). GÜNCELLEME/SİLME: ASLA.
```

### 16) favorites/{uid}_{listingId}
```text
  uid          str
  listingId    str
  listingTitle str
  createdAt    ts
  Okuma/oluşturma/silme: sahibi.
```

### 17) avatars/{uid}                      (Aşama 11) — profil fotoğrafı
```text
  data         str   base64 JPEG (galeriden 256x256'ya küçültülmüş, kalite 70;
                     ≤ 150 KB ham, ≤ 210000 karakter)
  updatedAt    ts
  Okuma: giriş yapmış herkes. Oluşturma/güncelleme/silme: sadece sahibi.
  Neden Firestore: Firebase Storage Spark planında açılmıyor (Blaze ister).
  Ayrı koleksiyon: users belgesi küçük kalsın, listeler fotoğrafı indirmesin.
```

## 2. Atomik işlemler (runTransaction)
```text
T1 Kayıt (Aşama 2): users/{uid} create + wallets/{uid} create
   {balance:3, blocked:0, lastTxId:"{uid}_welcome"} + credit_transactions/{uid}_welcome
   {type:"welcome", amount:3, fromUid:null, toUid:uid, agreementId:null,
    participants:[uid]}.
T2 Teklif kabulü (Aşama 6): bids/{id}.status=accepted + agreements/{bidId} create
   (status active) + listings.status=in_agreement, agreementId (listing tipi) +
   credit_transactions/{agreementId}_block + wallets/{requesterId}
   (balance-=X, blocked+=X, lastTxId). Aynı ilanın diğer açık teklifleri
   transaction SONRASI ayrı batch ile rejected yapılır.
   Cüzdan FieldValue.increment ile güncellenir (karşı tarafın cüzdanı
   okunamaz); rules hareket tutarını ve bakiyenin ≥ 0 kaldığını doğrular.
T3 İptal (Aşama 6): agreements.status=cancelled (sadece active iken) +
   credit_transactions/{id}_refund + wallets/{requesterId} (blocked-=X, balance+=X)
   + listing in_agreement→open (listing tipi).
T4 Tamamlama (Aşama 9): delivered iken taraflar sırayla onaylar. İkinci onay
   veren tek transaction'da: kendi onayı + agreements.status=completed,
   completedAt + credit_transactions/{id}_transfer (from requester, to
   provider) + wallets/{requesterId} (blocked-=X) + wallets/{providerId}
   (balance+=X) + listings.status=completed (listing tipi). İki cüzdanın
   lastTxId'si = aktarım id'si.
T5 Admin kararı (Aşama 10): anlaşma disputed iken tek transaction:
   disputes.status=resolved_refund|resolved_transfer (+resolvedBy, resolutionNote)
   + iade: agreements cancelled (cancelledBy=admin) + {id}_refund + ödeyen
     cüzdanı balance+=X, blocked-=X + ilan cancelled
   + aktarım: agreements completed + {id}_transfer + ödeyen blocked-=X,
     ilan sahibi (öğreten) balance+=X + ilan completed
   + admin_logs (dispute_refund | dispute_transfer).
T6 Uyuşmazlık açma (Aşama 10): agreements in_session|delivered → disputed +
   disputes/{agreementId} create (tek transaction). Kredi bloke kalır.
```

## 3. Sorgular
```text
  İlan akışı: listings where status=="open" && isHidden==false
              (kategori, arama ve sıralama istemcide; indeks gerekmez)
  İlanlarım:  listings where ownerId==uid (sıralama istemcide)
  Favoriler:  favorites where uid==uid (sıralama istemcide)
  Tekliflerim: bids where createdBy==uid orderBy updatedAt desc
  İlana gelen: bids where listingId==X && providerId==uid (en yüksek kredi
              üstte, istemcide)
  Bana gelen: bids where providerId==uid && type=="listing" (sıralama istemcide)
  Anlaşmalar: agreements where participants array-contains uid orderBy updatedAt desc
  Hareketler: credit_transactions where participants array-contains uid
              (sıralama istemcide; from/to ben olmayanlar ayıklanır)
  Sohbetler:  conversations where participants array-contains uid orderBy updatedAt desc
  Mesajlar:   conversations/{id}/messages orderBy createdAt desc limit 50
  Bildirimler: notifications where toUid==uid orderBy createdAt desc limit 50
  Kişi araması: users (tümü; askıdakiler hariç) + reviews (tümü), istemcide
              ada göre süzülüp sıralanır (küçük topluluk; README sınırlama)
  Hesap silme: listings where ownerId==uid && status=="open" → cancelled;
              bids where createdBy==uid (bekleyenler withdrawn); favorites
              where uid==uid sil; avatars/{uid} ve users/{uid} sil (tek batch)
  Değerlendirmeler: reviews where revieweeId==X (sıralama ve ortalama istemcide)
  Şikâyetler: reports where status=="open" (sıralama istemcide)
  İstatistik: count() aggregate (admin; belge indirilmez); kredi toplamı
              wallets okunup istemcide toplanır
  Uyuşmazlıklar: disputes where status in ["open","in_review"] (sıralama istemcide)
  Loglar:     admin_logs orderBy createdAt desc limit 100
  Kategoriler: categories orderBy order ; Beceriler: skills (tamamı okunur,
              kategoriye göre istemcide süzülür; küçük tablo)

Not: Security Rules sorguları filtrelemez; sorgunun where koşulları rules
koşulunu garanti etmelidir (ör. bids sorgusu her zaman createdBy/requesterId/
providerId == uid filtresi içerir).
```

## 4. Bileşik indeksler (firestore.indexes.json veya hata mesajındaki link)
```text
  (Aşama 4: listings sorguları sadece eşitlik filtresi kullanır, sıralama
  istemcide yapılır; bu yüzden listings için bileşik indeks GEREKMEZ.)
  bids: createdBy ASC, updatedAt DESC
  bids: listingId ASC, requesterId ASC, credits ASC
  bids: type ASC, providerId ASC, createdAt DESC
  agreements: participants CONTAINS, updatedAt DESC
  credit_transactions: participants CONTAINS, createdAt DESC
  conversations: participants CONTAINS, updatedAt DESC
  notifications: toUid ASC, createdAt DESC
  reviews: revieweeId ASC, createdAt DESC
  reports: status ASC, createdAt DESC
  disputes: status ASC, createdAt DESC

NOT (2026-12-20): Her kategoride 'Diğer {kategori adı küçük harf}' becerisi
  bulunur (default_catalog.dart otherSkillName). Formlarda listenin sonunda.
```
