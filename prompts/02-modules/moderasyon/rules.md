# Moderasyon: iş kuralları

## Şikâyet (`reports`)
- Hedef: `listing` | `user` | `review`. Sebep: `spam`, `abuse` (hakaret/taciz), `fraud` (dolandırıcılık), `inappropriate`, `other`; açıklama isteğe bağlı.
- Durum: `open → resolved | dismissed` (personel). Şikâyet eden, açıkken kendi şikâyetini silebilir.
- Şikâyet eden ve personel okur; diğer kullanıcılar göremez.

## Uyuşmazlık (`disputes/{agreementId}`)
- Açan: anlaşmanın tarafı; anlaşma `active | in_session | delivered` iken. Sebep: `not_delivered` (görüşme yapılmadı), `poor_quality`, `no_response`, `other`; açıklama ≥ 20 karakter.
- Aynı transaction'da anlaşma `disputed` olur; **kredi bloke kalır**.
- Durum: `open → in_review` (moderatör, not ile) `→ resolved_refund | resolved_transfer` (yönetici).
- Yönetici kararı tek transaction: iade → ödeyen `blocked -= X, balance += X`, anlaşma `cancelled`, ilan `cancelled`, `{agreementId}_refund`;
  aktarım → ödeyen `blocked -= X`, ilan sahibi `balance += X`, anlaşma `completed`, `{agreementId}_transfer`. Karar notu zorunlu.
- Taraflara bildirim gider.

## İlan gizleme
- Personel ilanı gizler / tekrar gösterir; gizli ilan akışta görünmez. Moderatör panelinde "Gizli ilanlar" listesi.

## Kayıt
Her personel işlemi (`hide_listing`, `resolve_report`, `review_dispute`, kararlar, rol/askı) `admin_logs`'a yazılır; değiştirilemez.
