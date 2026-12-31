# Bildirimler: iş kuralları

1. Türler: `bid_new`, `bid_accepted`, `bid_rejected`, `agreement_cancelled`, `meeting_planned`, `agreement_completed`, `review_new`, `dispute_opened`, `dispute_resolved`, `system` (`message_new` tanımlı ama her mesaj için yazılmaz).
2. Bildirimi işlemi yapan kullanıcı yazar: `fromUid == uid`, `toUid != uid` (kendine bildirim yok).
3. Her bildirimde `route` vardır; dokununca o ekrana gidilir ve okundu yapılır.
4. Alıcı sadece `isRead = true` yapabilir ve silebilir; başkası okuyamaz.
5. Bildirim yazılamazsa asıl işlem geri alınmaz (bildirim yardımcı bilgidir).
