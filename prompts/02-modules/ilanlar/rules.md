# İlanlar: iş kuralları

## Alanlar (`listings`)
`ownerId`, `ownerName`, `categoryId`, `skillId`, `title` (5–80), `description` (20–1000), `minCredits` (1–40),
`expiresAt` (1, 3, 7, 14 veya 30 gün; en fazla 30), `status`, `isHidden`, `agreementId`, `bidCount`, `createdAt`, `updatedAt`.
Kategori formda seçilmez; seçilen **beceriden** gelir.

## Durum makinesi (`listings.status`)
```
open → in_agreement   (ilan sahibi bir teklifi kabul edince)
open → cancelled      (ilan sahibi iptal eder)
open → expired        (expiresAt geçti; İlanlarım açılınca güncellenir)
in_agreement → completed   (bağlı anlaşma tamamlanınca)
in_agreement → open        (anlaşma görüşmeden önce iptal edilince)
in_agreement → cancelled   (yönetici uyuşmazlıkta iade kararı verince)
```
Bu geçişler dışında durum değişmez (rules).

## Kurallar
1. İlanı sadece **aktif** kullanıcı açar; `ownerId == uid`.
2. Sadece **açık** ilan düzenlenir ("Sadece açık ilanlar düzenlenebilir."). İptal veya süresi dolmuş, anlaşmasız ilan silinebilir; diğerleri silinmez.
3. **Teklif sayısı** (`bidCount`): miktarlar gizli kalır; bir kişi ilana ilk kez teklif verdiğinde aynı işlemde 1 artar. Geri çekilen teklif sayıdan düşmez.
4. **Gizleme:** personel `isHidden` yapar; gizli ilan akışta görünmez, sadece sahibi ve personel görür. Her gizle/göster `admin_logs`'a yazılır.
5. **Arama** istemcide yapılır (Firestore metin içi arama desteklemez): Türkçe büyük/küçük harf duyarsız (`text_search.dart`).
   - **Kişiler:** ada göre; sıralama: ad aramayla başlayan > bir kelimesi başlayan > içeren, sonra puan, değerlendirme sayısı, ad.
   - **İlanlar:** başlık, açıklama, beceri ve kategori adında; Keşfet'te en çok 5, "Tümünü gör" ile tamamı.
6. **Hızlı filtreler** (aynı anda en çok biri): Yeni (son eklenen), 3 krediden başlayan, Son 2 gün (bitişine 2 gün kalan) + kategori.
7. **Favori:** `favorites/{uid}_{listingId}`; kalp her yerde aynı bileşen (`FavoriteHeartButton`), kendi ilanında yok.
8. Kendi ilanında "Teklif ver" görünmez; sahibine Düzenle / İptal / Sil / Gelen teklifler görünür.
