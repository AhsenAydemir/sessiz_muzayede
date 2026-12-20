# Test senaryoları

Sessiz Müzayede'nin elle test senaryoları. Kaynak: her modülün `prompts/modules/<modül>/screens.txt` dosyası. Testler gerçek Android cihazda (G510) ve iki hesapla (A ve B) yapılır; admin işlemleri için admin rolündeki hesap kullanılır.

Sonuç sütunu: ✅ geçti, ❌ hata (not düşülür), ⏳ henüz denenmedi.

Test turları: 12 Aralık 2026 (teklif, anlaşma, görüşme, aktarım, değerlendirme, uyuşmazlık, askı, istatistik, katalog, profil fotoğrafı) ve 20 Aralık 2026 (ayarlar, hesap, katalog, hizmetler, ilanlar, favori, gizleme, bildirimler, teklif geri çekme/ret, rol değiştirme, istatistik tutarlılığı). Cihaz: Android telefon (G510).
Toplam 95 senaryo.

## Kurulum

| No | Senaryo | Sonuç |
|---|---|---|
| T1.1 | flutter analyze → 'No issues found!'. | ✅ |
| T1.2 | Uygulama açılır: Splash → oturum yoksa Giriş ekranı (7. turdan sonra ilk kez açılışta önce tanıtım, bkz. T11.17). | ✅ |
| T1.3 | Ayarlar'da tema Açık / Koyu / Sistem seçilince anında değişir. | ✅ |
| T1.4 | Var olmayan bir yol → 'Sayfa bulunamadı' ekranı, 'Ana sayfaya dön'. | ⏳ telefonda adres çubuğu yok; kodda errorBuilder |
| T1.5 | Firestore kuralları yayınlıyken giriş yapmadan veri okunamaz. | ⏳ Rules Playground ile denenecek |

## Kimlik ve profil

| No | Senaryo | Sonuç |
|---|---|---|
| T2.1 | Kayıt (ad, e-posta, şifre ≥ 6) → Keşfet açılır; cüzdanda 3 kredi, hareketlerde 'Hoş geldin kredisi +3'. | ✅ |
| T2.2 | Aynı e-postayla ikinci kayıt → 'Bu e-posta ile zaten bir hesap var.' | ✅ |
| T2.3 | Yanlış şifreyle giriş → Türkçe hata mesajı, uygulama çökmez. | ✅ |
| T2.4 | 'Şifremi unuttum' → e-posta gönderildi mesajı. | ✅ |
| T2.5 | Profili düzenle (ad, şehir, hakkında) → profil ve herkese açık profilde güncel. | ✅ |
| T2.6 | Çıkış yap → onay diyaloğu → Giriş ekranı; geri tuşu uygulamaya döndürmez. | ✅ |
| T2.7 | Askıya alınmış kullanıcı giriş yapınca askı ekranını görür. | ✅ |

## Katalog

| No | Senaryo | Sonuç |
|---|---|---|
| T3.1 | Admin, katalog boşken 'Örnek kataloğu yükle' → kategoriler Keşfet'te. | ✅ |
| T3.2 | Admin yeni kategori ekler, pasif yapar → Keşfet'ten kalkar, silinmez. | ⏳ denenecek |
| T3.3 | Aynı adla ikinci kategori → 'Bu isimde bir kategori zaten var.' | ✅ |
| T3.4 | (Kaldırıldı: beceriler 7. turda profil etiketine dönüştü, bkz. T11.10.) | — |
| T3.5 | (Kaldırıldı: hizmetler 7. turda kaldırıldı; her iş ilanla başlar.) | — |
| T3.6 | (Kaldırıldı: başkasının profilinde beceri etiketleri ve 'Mesaj gönder', bkz. T11.11.) | — |
| T3.7 | Admin olmayan kullanıcı /admin yoluna gidemez (yönlendirilir). | ⏳ denenecek |

## Tasarım

| No | Senaryo | Sonuç |
|---|---|---|
| T3b.1 | Tüm ekranlarda lila zemin, 2 px çerçeveli kutular, bulanıksız gölge, Space Grotesk yazı tipi. | ✅ |
| T3b.2 | Koyu temada yazılar okunur (çerçeveli renkli kutularda yazı koyu). | ✅ |
| T3b.3 | Seçili filtre çipinin yazısı okunur (koyu zeminde açık yazı). | ✅ |
| T3b.4 | Geniş ekranda (tablet/yatay) içerik 720 px'te ortalanır. | ✅ |

## İlanlar

| No | Senaryo | Sonuç |
|---|---|---|
| T4.1 | Yeni ilan: geçerli form → 'İlan yayınlandı.', detay açılır, Keşfet'te en üstte görünür. | ✅ |
| T4.2 | Doğrulama: 4 karakterlik başlık → 'En az 5 karakter'; kategori seçmeden → 'Kategori seç'. | ✅ |
| T4.3 | Arama: 'python' ve 'PYTHON' aynı sonucu verir; 'ıstanbul' ↔ 'Istanbul'. | ✅ |
| T4.4 | Filtre: '3 krediye kadar' seçilince 5 kredilik ilan kaybolur; tekrar basınca geri gelir. Seçili çip yazısı okunur (beyaz). | ✅ |
| T4.5 | Kategori kartı → sadece o kategori; InputChip x ile kalkar. | ✅ |
| T4.6 | Favori: kalbe bas → Favorilerim'de görünür; tekrar bas → kalkar. | ✅ |
| T4.7 | Düzenle: başlığı değiştir → detayda yeni başlık. | ✅ |
| T4.8 | İptal → Keşfet'ten kalkar, İlanlarım > Geçmiş'te 'İptal edildi'; 'İlanı sil' görünür, silince listeden gider. | ✅ |
| T4.9 | Başka kullanıcı: kendi olmayan ilanda düzenle/sil yok; 'Teklif ver' var. | ✅ |
| T4.10 | Moderatör gizler → normal kullanıcının Keşfet'inden kalkar, detay linki 'Bu ilan artık yayında değil'; sahibi hâlâ görür; admin_logs'ta hide_listing kaydı. | ✅ |
| T4.11 | Rules: Console Rules Playground'da başka uid ile listings update → reddedilir. | ⏳ Rules Playground ile denenecek |

## Teklifler
*iki hesap gerekir: A ilan sahibi, B teklif veren*

| No | Senaryo | Sonuç |
|---|---|---|
| T5.1 | B, A'nın ilanına 2 kredi teklif verir → B detayda 'Teklifin' kartını, A 'Gelen teklifler'de teklifi görür. | ✅ |
| T5.2 | Üçüncü kullanıcı C aynı ilana teklif verir; B, C'nin teklifini hiçbir ekranda göremez (kapalı teklif). | ⏳ üçüncü hesap gerekir |
| T5.3 | B tavandan yüksek teklif veremez (stepper izin vermez). | ✅ |
| T5.4 | A karşı teklif: aynı tutarı yazarsa 'Karşı teklif, gelen tekliften farklı olmalı.'; farklı tutar → B'de turuncu kutu. | ✅ |
| T5.5 | B karşı teklifi kabul eder → teklif yeni tutarla 'Bekliyor'. | ✅ |
| T5.6 | B geri çeker → detayda tekrar 'Teklif ver'; yeniden verebilir. | ✅ |
| T5.7 | A reddeder → B'de 'Reddedildi', yeniden teklif butonu yok. | ✅ |
| T5.8 | (Kaldırıldı: doğrudan talep 7. turda kaldırıldı.) | — |
| T5.9 | Bakiyesi 0 olan kullanıcı talep edemez. | ⏳ denenecek |
| T5.10 | A kendi ilanında 'Teklif ver' görmez. | ✅ |

## Anlaşma ve görüşme
*A ilan sahibi, B teklif veren*

| No | Senaryo | Sonuç |
|---|---|---|
| T6.1 | A, B'nin teklifini kabul eder → A'nın cüzdanında kullanılabilir kredi düşer, bloke artar; ilan Keşfet'ten kalkar ('Anlaşmada'). | ✅ |
| T6.2 | Aynı ilana C'nin teklifi varsa otomatik 'Reddedildi' olur. | ⏳ iki teklif gerekir |
| T6.3 | A'nın kredisi yetmezse 'Kredin yetmiyor...' ve kabul olmaz. | ✅ |
| T6.4 | Görüşmeyi planla: 'meet.google.com' (https yok) → hata; doğru bağlantı → kart; 'Bağlantıyı aç' Meet/tarayıcıyı açar. | ✅ |
| T6.5 | A 'Hazırım' → B'de A 'Hazır'; B 'Hazırım' → ikisinde de sayaç. | ✅ |
| T6.6 | 'Görüşmeyi erken bitir' → 'Görüşme bitti'. | ✅ |
| T6.7 | Yeni anlaşmada iptal (sebep yaz) → kredi iade, ilan tekrar açık. | ✅ |
| T6.8 | Görüşme başladıktan sonra iptal butonu görünmez. | ⏳ denenecek |
| T6.9 | (Kaldırıldı: doğrudan talep 7. turda kaldırıldı.) | — |

## Mesajlaşma ve bildirimler
*A ve B hesapları*

| No | Senaryo | Sonuç |
|---|---|---|
| T7.1 | B, A'nın profilinde 'Mesaj' → sohbet açılır; 'Merhaba' gönder. | ✅ |
| T7.2 | A'da Mesajlar sekmesinde rozet 1; sohbet kalın; açınca rozet kalkar. | ✅ |
| T7.3 | A cevap yazar → B'de canlı görünür (sayfa yenilemeden). | ✅ |
| T7.4 | B, A'nın ilanına teklif verir → A'da zilde rozet; bildirime dokununca 'Gelen teklifler' açılır, rozet azalır. | ✅ |
| T7.5 | A karşı teklif / ret / kabul → B'de ilgili bildirim. | ✅ |
| T7.6 | 'Tümünü okundu yap' → rozet 0. Bildirimi sola kaydır → silinir. | ✅ |
| T7.7 | Anlaşma detayında 'mesajlaş' → aynı sohbet açılır (yeni sohbet değil). | ⏳ denenecek |

## Cüzdan

| No | Senaryo | Sonuç |
|---|---|---|
| T8.1 | Yeni kullanıcı: tek satır 'Hoş geldin kredisi +3'. | ✅ |
| T8.2 | Teklif kabulünden sonra ödeyende 'Bloke edildi −X'. | ✅ |
| T8.3 | İptal sonrası 'İade edildi +X', harcanabilir kredi geri gelir. | ✅ |
| T8.4 | Kredi rozetine ve profil kartına dokununca cüzdan açılır. | ✅ |

## Onay, aktarım ve değerlendirme
*A ödeyen, B hizmet veren; görüşmesi bitmiş anlaşma*

| No | Senaryo | Sonuç |
|---|---|---|
| T9.1 | B onaylar → A'da 'B: onayladı'; A'ya bildirim. | ✅ |
| T9.2 | A onaylar → 'Anlaşma tamamlandı'; A'nın blokesi −X, B'nin harcanabilir kredisi +X; iki cüzdanda da aktarım satırı. | ✅ |
| T9.3 | İlan 'Tamamlandı' olur (İlanlarım > Geçmiş). | ✅ |
| T9.4 | A değerlendirir (4 yıldız) → B'nin profilinde görünür, B'ye bildirim. | ✅ |
| T9.5 | Aynı anlaşmada ikinci değerlendirme butonu görünmez. | ✅ |

## Uyuşmazlık, şikâyet ve yönetim
*A ödeyen, B hizmet veren, Ahsen admin*

| No | Senaryo | Sonuç |
|---|---|---|
| T10.1 | Görüşmesi bitmiş anlaşmada B 'Sorun var' → anlaşma 'Uyuşmazlık', A'ya bildirim; cüzdanda kredi hâlâ bloke. | ✅ |
| T10.2 | Moderatör/admin panelinde uyuşmazlık görünür; 'İncelemeye al' → durum 'İnceleniyor'; İşlem kayıtlarında görünür. | ✅ |
| T10.3 | Admin 'iade et' → A'nın kredisi geri gelir, anlaşma iptal; iki tarafa bildirim. (Ayrı denemede 'aktar' → B'ye geçer.) | ⏳ iade denendi ✅; aktarım denenecek |
| T10.4 | B, A'nın ilanını şikâyet eder → Şikâyetler sekmesinde; 'İncele' ilanı açar; 'Çözüldü' → listeden kalkar, kayıt düşer. | ✅ |
| T10.5 | Admin Deneme'yi askıya alır → Deneme giriş yapınca askı ekranı; askı kaldırılınca normal. | ✅ |
| T10.6 | Admin bir kullanıcıyı moderatör yapar → o kullanıcıda profilde 'Moderatör paneli' görünür, kredi karar butonları görünmez. | ✅ |
| T10.7 | İstatistikler sayıları mantıklı (ör. toplam anlaşma = süren + tamamlanan + iptal + uyuşmazlık). | ✅ |

## Test ve cila

| No | Senaryo | Sonuç |
|---|---|---|
| T11.1 | Alt menüde 'Anlaşma' tek satır, ikon hizalı. | ✅ |
| T11.2 | Admin 'Kataloğu güncelle' → Keşfet'te Matematik, Fizik... görünür; eski 'Eğitim & Ders' görünmez; eski ilanlar açılır. | ✅ |
| T11.3 | Profil fotoğrafı seç → profil, ilan kartı, teklif, sohbet listesinde fotoğraf görünür; kaldır → baş harfler. | ✅ |
| T11.4 | Başkasının profilinde açık ilanları 'İlanları' altında. | ✅ |
| T11.5 | 'Son 2 gün' sadece 48 saatten az kalan açık ilanları gösterir. | ✅ |
| T11.6 | Giriş ekranında sadece 'Hoş geldin'; profil menüsünde 'Ayarlar' yok, sağ üst dişli Ayarlar'ı açar; Keşfet'te slogan yok. | ✅ |
| T11.7 | Hizmet/ilan formunda kategori seçilince beceri listesinin sonunda 'Diğer {kategori}' var (Kataloğu güncelle sonrası). | ✅ |
| T11.8 | Favori kalbi koyu pembe; bildirim sağa ve sola kaydırınca silinir. | ✅ |
| T11.9 | Moderatör paneli > Gizli ilanlar: gizlenen ilan listede, 'Tekrar göster' ile Keşfet'e döner. | ✅ |
| T11.10 | Profili düzenle > Becerilerim > 'Beceri ekle' → kategori → beceri; etiket eklenir, çarpıyla silinir; Kaydet → profilin pembe alanında konum ve tarihin yanında limon etiket olarak görünür. | ✅ |
| T11.11 | Başkasının profilinde: üstte beceri etiketleri, altında 'Mesaj gönder' (sohbet açılır), İlanları, Değerlendirmeler; 'Krediyle talep et' yok. | ✅ |
| T11.12 | 'Sana uygun' filtresi profildeki beceri etiketleri ve onların kategorileriyle eşleşen ilanları gösterir; etiket yoksa 'Profili düzenle'den ekle' yazar. | ✅ |
| T11.13 | Profil menüsünde sadece Teklifler, Favorilerim (+ yetkiliye panel); 'Yeteneklerim' ve 'Herkese açık profilim' yok. | ✅ |
| T11.14 | Profil sekmesi: 'Profili düzenle', cüzdan, menü, İlanlarım ('Tümü' İlanlarım ekranını açar), Değerlendirmeler. | ✅ |
| T11.15 | Keşfet'te İlanlar / Yetenekler seçicisi yok; arama, filtreler, kategoriler ve açık ilanlar. | ✅ |
| T11.16 | Ayarlar > Koyu seç, uygulamayı tamamen kapatıp aç → koyu kalır. | ✅ |
| T11.17 | Ayarlar > 'Nasıl çalışır?' → 3 sayfalık tanıtım; 'Başla' geri döner. Tanıtım cihazda bir kez gösterilir (ilk açılış); görüldükten sonra çıkışta tekrar çıkmaz. | ✅ |
| T11.18 | Keşfet'te aşağı kaydır → Profil → Keşfet: sayfa en üstten açılır (Profil için de aynı). | ✅ |
| T11.19 | Profil menüsünün en altında 'Çıkış yap' (her rolde) → onay → giriş. | ✅ |

