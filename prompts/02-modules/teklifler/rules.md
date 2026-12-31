# Teklifler: iş kuralları

## Alanlar (`bids`)
`type: "listing"`, `listingId`, `title`, `requesterId` (= teklif veren = ödeyen), `providerId` (= ilan sahibi),
`createdBy` (= teklif veren), `credits`, `message` (0–500), `status`, `createdAt`, `updatedAt`.

## Durum makinesi
```
pending → pending     (teklif veren tutarı/mesajı düzenler)
pending → withdrawn   (teklif veren geri çeker)
withdrawn → pending   (teklif veren yeniler; ilan hâlâ açık olmalı)
pending → rejected    (ilan sahibi reddeder)
pending → accepted    (ilan sahibi kabul eder → anlaşma; aynı ilanın diğer bekleyen teklifleri rejected)
```
Teklifler silinmez. Reddedilen teklif yenilenemez. **Karşı teklif yok.**

## Kurallar
1. Kendi ilanına teklif verilemez.
2. `credits ≥ listing.minCredits` ve `credits ≤ harcanabilir bakiye` (istemci: "Kredin yetmiyor"; rules: `canAfford`, `listingAccepts`).
3. İlan açık, gizli değil ve süresi geçmemiş olmalı.
4. **Kişi başı tek teklif:** id deterministik (`{listingId}_{uid}`).
5. **Teklif verme tek transaction'dır:** veritabanındaki teklif okunur; varsa (bekleyen/geri çekilmiş) yenilenir, yoksa teklif oluşturulur ve aynı işlemde `listings.bidCount` 1 artar. Ekrandaki eski bilgiye güvenilmez.
6. Teklif miktarını sadece teklif veren, ilan sahibi ve personel okur (rules).
7. Teklif verirken kredi bloke **edilmez**; bloke kabulde olur.
8. Bildirim: yeni teklif → ilan sahibine; kabul / ret → teklif verene.
