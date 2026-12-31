# Ayarlar: iş kuralları

1. **Tema:** Sistem / Açık / Koyu; `SharedPreferences`'a yazılır, uygulama yeniden açılınca korunur.
2. **Şifreyi değiştir:** önce mevcut şifreyle `reauthenticate`, sonra `updatePassword`. Yeni şifre ≥ 6 karakter, eskisiyle aynı olamaz, iki kez aynı yazılır.
3. **Hesabı sil** sırası (değiştirilemez):
   1. Şifreyle yeniden doğrulama (yanlışsa "Şifre hatalı.", onay penceresi AÇILMAZ).
   2. `wallets.blocked > 0` ise (süren anlaşma) silme engellenir.
   3. Onay penceresi "Hesabın kalıcı olarak silinsin mi?".
   4. Tek batch: açık ilanlar iptal, bekleyen teklifler geri çekilir, favoriler / avatar / users silinir.
   5. `FirebaseAuth.currentUser.delete()`.
   Geçmiş anlaşma, mesaj, değerlendirme ve kredi hareketleri kayıt olarak kalır (silinemez koleksiyonlar).
4. Rules: `users` silme sadece kendisi ve `blocked == 0`.
5. Yönetici hesabı test amaçlı silinmez.
