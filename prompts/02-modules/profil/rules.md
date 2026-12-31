# Profil: iş kuralları

1. Kullanıcı kendi belgesinde **sadece** `displayName` (2–40), `city` (0–40), `bio` (0–300) alanlarını değiştirir. `role`, `isBanned`, `email` değiştirilemez (rules `onlyChanged`).
2. **Profil fotoğrafı:** Firebase Storage Spark'ta kullanılmadığı için fotoğraf `image_picker` ile en fazla 800 px genişlik, kalite 65 alınır, küçültülüp **base64** olarak `avatars/{uid}.data` alanına yazılır. Sadece sahibi yazar/siler, giriş yapmış herkes okur.
3. **Kamera izni** (`permission_handler`): "Kamerayla çek"e basınca istenir. Reddedilirse uygulama çökmez; "Kamera izni kapalı" penceresi ve **Ayarları aç** gösterilir. Galeriden seçme izin istemez.
4. Fotoğrafa dokununca tam ekran görüntüleyici açılır (yakınlaştırılabilir).
5. Değerlendirme ortalaması ve sayısı `reviews` koleksiyonundan hesaplanır (revieweeId).
6. E-posta yalnızca kendi profilinde gösterilir; başkasının profilinde gösterilmez.
7. Kendi profilinde "Şikâyet et" ve "Mesaj gönder" yoktur.
