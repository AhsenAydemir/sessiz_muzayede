# Cüzdan: kredi kuralları

1. Kredi tutarları **pozitif tam sayıdır** (1–40 arası teklif). Para birimi yoktur.
2. `wallets/{uid} = { balance, blocked, lastTxId, updatedAt }`; `balance ≥ 0`, `blocked ≥ 0` HER ZAMAN.
3. Cüzdan **yalnızca** aynı transaction'da oluşturulan bir `credit_transactions` belgesiyle değişir; `lastTxId` o belgenin id'sidir (rules `getAfter`/`existsAfter`).
4. Hareket türleri ve id'leri (deterministik, çift işlemi engeller):

| Tür | Id | Etki | Ne zaman |
|---|---|---|---|
| `welcome` | `{uid}_welcome` | alıcı `balance += 3` | Kayıt |
| `block` | `{agreementId}_block` | ödeyen `balance -= X`, `blocked += X` | Teklif kabulü |
| `refund` | `{agreementId}_refund` | ödeyen `blocked -= X`, `balance += X` | İptal / yönetici iade |
| `transfer` | `{agreementId}_transfer` | ödeyen `blocked -= X`, ilan sahibi `balance += X` | Çift onay / yönetici aktarım |

5. Bir anlaşma için `refund` ve `transfer`'den yalnızca biri olabilir.
6. `credit_transactions` **değiştirilemez ve silinemez**; tarafları ve yönetici okur.
7. Transaction içinde önce bütün okumalar, sonra bütün yazmalar.
