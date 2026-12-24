# 8. tur notları (2026-12-23) — konuşuluyor, en son hepsi birlikte düzeltilecek

## Kullanıcının notları
1. İlan ver: hem kategori hem beceri seçiliyor, neredeyse aynı şey → tek alan.
2. Profil fotoğrafına basınca büyümeli (tam ekran görüntüleme).
3. Kamera/galeri: gerçek uygulama gibi izin istenmeli (Android sistem penceresi:
   "Uygulamayı kullanırken / Yalnızca bu sefer / İzin verme"); reddedilirse ne olacağı.
4. Kişi arama: kullanıcı adıyla arayınca aklındaki kişiye ulaşabilmeli; profiller sıralı listelenmeli.
5. Keşfet: kategorilerin altında açık ilanlar olmasın; arama kutusunun altında
   açık ilanlara giden bir giriş olsun.

## Claude'un eklediği eksikler (cevap bekleniyor)
6. Kredi 0 iken ilan formunda uyarı (engellemez).
7. E-posta doğrulama yok (kayıtta doğrulama maili).
8. Hesabı silme yok (gerçek uygulamalarda zorunlu, Play Store kuralı).
9. Kayıtta kullanım koşulları / KVKK aydınlatma onayı yok.
10. Telefon bildirimi (push) yok, sadece uygulama içi bildirim — Spark planı +
    Cloud Functions yok; sınırlama olarak kalacak (README'de yazılacak).

## Kararlar (2026-12-23 16:36, kullanıcı: "önerdiğin şekilde yaparsın")
1. İlan ver: tek alan "Ne öğrenmek istiyorsun?" — aramalı beceri seçici, kategori beceriden otomatik.
2. Fotoğrafa basınca tam ekran; kendi profilinde ayrıca "Fotoğrafı değiştir".
3. Kamera/galeri: Android çalışma zamanı izni (sistem penceresi); reddedilirse mesaj + Ayarlar'a götüren buton.
4. Arama sonuçları iki bölüm: Kişiler + İlanlar. Kişiler sırası: önce isme benzerlik (ile başlayan > içeren), eşitlikte puan.
5. Keşfet: arama → "Tüm açık ilanlar" girişi → kategoriler. Filtreler "Tüm açık ilanlar" sayfasına.
6. Kredi 0 uyarısı ilan formunda (engellemez).
7. E-posta doğrulama.
8. Hesabı silme.
9. Kayıtta kullanım koşulları / KVKK onay kutusu.
10. Push bildirim yok → README'de sınırlama.
Kullanıcı eksik bildirmeye devam ediyor.

11. (2026-12-23 19:01) İlan türü: "Öğrenmek istiyorum" / "Öğretmek istiyorum".
    Öğrenmek: teklif verenler öğretir, ilan sahibi öder, en uygun öğretmeni seçer.
    Öğretmek: teklif verenler öğrenir ve öder (teklifte kredi yetmeli), ilan sahibi en yüksek teklifi seçer.
    Teklifler iki türde de kapalı. Form başlığı türe göre; kartta "Öğrenmek istiyor"/"Öğretiyor" etiketi;
    Tüm açık ilanlar'da tür filtresi. Eski ilanlar = öğrenmek. Kullanıcı: "görmem lazım, yap bakarız".
YAYIN: geri alma yok; v1.1.0 yeni release, aynı latest linki, eskisinin üstüne güncelleme (aynı bilgisayarda derlenmeli: imza).

## SON MODEL (2026-12-23 19:10) — 11. madde iptal, bunun yerine:
- İlanı sadece ÖĞRETEN açar (ortadaki buton "İlan ver" kalır). Form başlığı "Ne öğretiyorsun?".
- Öğrenen: Keşfet'ten kategori/arama ya da profilden ilanı bulur, "Kredi teklif et".
- Kredi zorunlu: öğretmen "En az kredi" (≥1) girer; teklif bunun altında olamaz.
- Ödeyen = teklif veren öğrenci; teklifte kredisi yetmeli; öğretmen kabul edince bloke.
- Tek kazanan: kabul edilince ilan kapanır.
- Beceri etiketleri ve "Sana uygun" kaldırılır (6. ve beceri etiketi maddeleri iptal).
- Kimsenin sunmadığını isteme yolu yok → README sınırlama.
- Yayından önce Firebase'de listings/bids/counter_offers/agreements test verisi temizlenir.
- Kullanıcı: "7 maddeyi ve öncekileri yapalım."

## 8. tur testi (2026-12-23 20:29)
- İlk 5 test geçti (Keşfet düzeni, İlan ver tek alan, En az kredi, kişi araması, izin penceresi).
- Kullanıcı: "1 kredi = 1 saat yazıyor ama insanlar 1 saat için 2 kredi teklif ediyor; bu çelişki."
  → kavram kararı bekleniyor (kredi = saat mi, kredi = serbest puan mı; ilanda ders süresi alanı).
- Fotoğraf tam ekranda küçük ve bulanık → kayıt boyutu artırılacak (eski fotoğraflar 256 px).
- Not: compileSdk = 37 (permission_handler_android istedi), android/app/build.gradle(.kts).

## Bekleyen küçük düzeltmeler (bir sonraki zip'e, tek başına zip verme — kullanıcı isteği)
- Şifre soran ekranlarda (Şifreyi değiştir, Hesabı sil) yanlış şifrede "E-posta veya şifre hatalı" yerine "Şifre hatalı." (auth_service.reauthenticate) — sandbox'ta yapıldı.
- Alt sayfalarda klavye açılınca "BOTTOM OVERFLOWED" (sarı-siyah şerit): Görüşmeyi planla, Teklif ver, Değerlendir, Uyuşmazlık, Şikâyet sayfaları SingleChildScrollView ile sarıldı — sandbox'ta yapıldı.
- Öneri (kullanıcı cevabı bekleniyor): ilan detayında "{n} teklif var" (tutarlar gizli).
- Yüz yüze görüşme: elle yer yazmak yerine Google Haritalar bağlantısı ("Haritada seç" → Maps açılır → Paylaş > Bağlantıyı kopyala → yapıştır; kartta "Haritada aç"). Uygulama içi harita API anahtarı + kart ister → yok.
