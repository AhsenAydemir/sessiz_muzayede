# Test senaryoları

Müzayede'nin elle test senaryoları. Kaynak: her ekranın `prompts/02-modules/<modül>/screens/<ekran>.md` dosyasındaki kabul ölçütleri (31 Aralık öncesi satırlar `prompts/arsiv/asama-modulleri/` dosyalarından). Testler gerçek Android cihazda (G510) ve iki hesapla (A ve B) yapılır; admin işlemleri için admin rolündeki hesap kullanılır.

Sonuç sütunu: ✅ geçti, ❌ hata (not düşülür), ⏳ henüz denenmedi.

Test turları: 12 Aralık 2026 (teklif, anlaşma, görüşme, aktarım, değerlendirme, uyuşmazlık, askı, istatistik, katalog, profil fotoğrafı) ve 20 Aralık 2026 (ayarlar, hesap, katalog, hizmetler, ilanlar, favori, gizleme, bildirimler, teklif geri çekme/ret, rol değiştirme, istatistik tutarlılığı). Cihaz: Android telefon (G510).
Toplam 120 senaryo.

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
| T4.1 | Yeni ilan (öğreten): 'Ne öğretiyorsun?' formu → 'İlan yayınlandı.', detay açılır, Tüm açık ilanlar'da en üstte. | ✅ |
| T4.2 | Doğrulama: 4 karakterlik başlık → 'En az 5 karakter'; ders/beceri seçmeden → 'Ne öğrettiğini seç'. | ⏳ 8. tur |
| T4.3 | Arama: 'python' ve 'PYTHON' aynı sonucu verir; 'ıstanbul' ↔ 'Istanbul'. | ✅ |
| T4.4 | Tüm açık ilanlar > '3 krediden başlayan': en az 5 kredilik ilan kaybolur; tekrar basınca geri gelir. | ⏳ 8. tur |
| T4.5 | Keşfet'te kategori kartı → o kategorinin ilanları açılır; 'Tüm kategoriler' çipiyle hepsi. | ⏳ 8. tur |
| T4.6 | Favori: kalbe bas → Favorilerim'de görünür; tekrar bas → kalkar. | ✅ |
| T4.7 | Düzenle: başlığı değiştir → detayda yeni başlık. | ✅ |
| T4.8 | İptal → Keşfet'ten kalkar, İlanlarım > Geçmiş'te 'İptal edildi'; 'İlanı sil' görünür, silince listeden gider. | ✅ |
| T4.9 | Başka kullanıcı: kendi olmayan ilanda düzenle/sil yok; 'Teklif ver' var. | ✅ |
| T4.10 | Moderatör gizler → normal kullanıcının Keşfet'inden kalkar, detay linki 'Bu ilan artık yayında değil'; sahibi hâlâ görür; admin_logs'ta hide_listing kaydı. | ✅ |
| T4.11 | Rules: Console Rules Playground'da başka uid ile listings update → reddedilir. | ⏳ Rules Playground ile denenecek |

## Teklifler
*iki hesap gerekir: A ilan sahibi (öğretmen), B teklif veren (öğrenmek isteyen, öder) — 8. tur modeli*

| No | Senaryo | Sonuç |
|---|---|---|
| T5.1 | B (öğrenmek isteyen), A'nın (öğretmen) ilanına 2 kredi teklif eder → B detayda 'Teklifin' kartını, A 'Gelen teklifler'de teklifi görür. | ✅ |
| T5.2 | Üçüncü kullanıcı C aynı ilana teklif verir; B, C'nin teklifini hiçbir ekranda göremez (kapalı teklif). | ⏳ üçüncü hesap gerekir |
| T5.3 | B ilanın en az kredisinin altında teklif veremez (stepper izin vermez); kullanılabilir kredisinden fazlasını yazarsa 'Kredin yetmiyor'. | ✅ |
| T5.4 | (Kaldırıldı: karşı teklif 9. turda kaldırıldı.) | — |
| T5.5 | (Kaldırıldı: karşı teklif 9. turda kaldırıldı.) | — |
| T5.6 | B geri çeker → detayda tekrar 'Teklif ver'; yeniden verebilir. | ✅ |
| T5.7 | A reddeder → B'de 'Reddedildi', yeniden teklif butonu yok. | ✅ |
| T5.8 | (Kaldırıldı: doğrudan talep 7. turda kaldırıldı.) | — |
| T5.9 | Kredisi ilanın en az kredisine yetmeyen kullanıcıda buton 'Kredin yetmiyor' (kapalı) ve açıklama görünür. | ✅ (0 kredide "Kredin yetmiyor" görüldü) |
| T5.10 | A kendi ilanında 'Teklif ver' görmez. | ✅ |

## Anlaşma ve görüşme
*A ilan sahibi, B teklif veren*

| No | Senaryo | Sonuç |
|---|---|---|
| T6.1 | A, B'nin teklifini kabul eder → A'nın cüzdanında kullanılabilir kredi düşer, bloke artar; ilan Keşfet'ten kalkar ('Anlaşmada'). | ✅ |
| T6.2 | Aynı ilana C'nin teklifi varsa otomatik 'Reddedildi' olur. | ⏳ iki teklif gerekir |
| T6.3 | A'nın kredisi yetmezse 'Kredin yetmiyor...' ve kabul olmaz. | ✅ |
| T6.4 | Öğretmen 'Görüşmeyi planla': 'Meet'te toplantı oluştur' Meet'i açar; 'meet.google.com' (https yok) → hata; tarih-saat seçmeden → 'Görüşmenin tarihini ve saatini seç.'; doğru bilgi → kart 'Görüşme zamanı: ... (1 saat)'; 'Bağlantıyı aç' Meet'i açar. | ✅ |
| T6.5 | A 'Hazırım' → B'de A 'Hazır'; B 'Hazırım' → ikisinde de sayaç. | ✅ 8.–12. tur modeliyle |
| T6.6 | 'Görüşmeyi bitir' → 'Görüşme bitti'; iki onaydan sonra kredi ilan sahibine geçer, teklif verenin blokesi düşer. | ✅ 8.–12. tur modeliyle |
| T6.7 | Yeni anlaşmada iptal (sebep yaz) → kredi iade, ilan tekrar açık. | ⏳ yeni modelde denenmedi |
| T6.8 | Görüşme başladıktan sonra iptal butonu görünmez. | ⏳ yeni modelde denenmedi |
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
| T11.10 | (Kaldırıldı: beceri etiketleri 8. turda kaldırıldı.) | — |
| T11.11 | Başkasının profilinde: 'Mesaj gönder' (sohbet açılır), İlanları, Değerlendirmeler; 'Krediyle talep et' yok. | ✅ |
| T11.12 | (Kaldırıldı: 'Sana uygun' 8. turda kaldırıldı.) | — |
| T11.13 | Profil menüsünde sadece Teklifler, Favorilerim (+ yetkiliye panel); 'Yeteneklerim' ve 'Herkese açık profilim' yok. | ✅ |
| T11.14 | Profil sekmesi: 'Profili düzenle', cüzdan, menü, İlanlarım ('Tümü' İlanlarım ekranını açar), Değerlendirmeler. | ✅ |
| T11.15 | Keşfet'te İlanlar / Yetenekler seçicisi yok; arama, filtreler, kategoriler ve açık ilanlar. | ✅ |
| T11.16 | Ayarlar > Koyu seç, uygulamayı tamamen kapatıp aç → koyu kalır. | ✅ |
| T11.17 | Ayarlar > 'Nasıl çalışır?' → 3 sayfalık tanıtım; 'Başla' geri döner. Tanıtım cihazda bir kez gösterilir (ilk açılış; release APK kurulumunda görüldü); görüldükten sonra çıkışta tekrar çıkmaz. | ✅ |
| T11.18 | Keşfet'te aşağı kaydır → Profil → Keşfet: sayfa en üstten açılır (Profil için de aynı). | ✅ |
| T11.19 | Profil menüsünün en altında 'Çıkış yap' (her rolde) → onay → giriş. | ✅ |

## 8. tur: ilanı öğreten açar, arama ve hesap
*A öğretmen (ilanı açan), B öğrenmek isteyen (teklif veren, öder)*

| No | Senaryo | Sonuç |
|---|---|---|
| T12.1 | Kabul: A (öğretmen) B'nin teklifini kabul eder → anlaşma başlar, B'nin kredisi bloke, A'nın kredisi değişmez; ilanın diğer teklifleri 'Reddedildi'. | ✅ 8.–12. tur modeliyle |
| T12.2 | Gelen teklifler en yüksek kredi üstte sıralı; ilan kartında ve detayda 'En az X kredi'. | ✅ 8.–12. tur modeliyle |
| T12.3 | İlan ver: ders/beceri alanına 'gitar' yaz → 'Gitar · Müzik' çıkar, seçilince kategori kendiliğinden gelir. | ✅ |
| T12.4 | Keşfet: arama kutusu, altında 'Tüm açık ilanlar' (sayıyla), sonra kategoriler; Keşfet'te ilan listesi yok. | ✅ |
| T12.5 | Keşfet araması 'şey' → Kişiler'de Şeyma en üstte (puanı ve şehri yazar), İlanlar bölümünde eşleşen ilanlar; kişiye dokununca profili. | ✅ |
| T12.6 | Profil fotoğrafına dokun → tam ekran açılır, iki parmakla yakınlaşır, X ile kapanır; yeni yüklenen fotoğraf net (800 px). | ✅ |
| T12.7 | Profil > kamera rozeti > Kamerayla çek → Android izin penceresi (Uygulamayı kullanırken / Yalnızca bu sefer / İzin verme); izin verince kamera açılır. | ✅ |
| T12.8 | Kamera iznini reddet (iki kez) → 'Kamera izni kapalı' penceresi, 'Ayarları aç' uygulama ayarlarını açar. | ✅ |
| T12.9 | Kayıt: koşullar kutusu işaretlenmeden 'Kayıt ol' → 'Kayıt olmak için onaylamalısın.'; 'Metni oku' koşullar ekranını açar. | ✅ |
| T12.10 | Yeni hesap: kayıttan sonra 'E-postanı doğrula' ekranı; maildeki linke tıkla → birkaç saniyede uygulama açılır. | ✅ |
| T12.11 | Ayarlar > Hesabımı sil: yanlış şifre → onay penceresi AÇILMADAN şifre hatası; süren anlaşması (bloke kredisi) olan hesapta → 'Süren bir anlaşman var'. | ✅ |
| T12.12 | Test hesabıyla Hesabımı sil → giriş ekranına döner; o kişinin profili 'bulunamadı', açık ilanları Keşfet'te yok. | ✅ |
| T12.13 | Öğrenci anlaşma detayında 'Görüşmeyi planla' butonunu görmez; '... dersin bağlantısını ve zamanını ekleyince burada görünür' yazar; plan sonrası 'Düzenle' sadece öğretmende. | ✅ |
| T12.14 | İkisi 'Hazırım' deyince sayaç 1:00:00'dan başlar (kredi 3 olsa da). | ✅ 8.–12. tur modeliyle |
| T12.15 | '1 kredi = 1 saat' yazısı hiçbir ekranda yok (tanıtım, kayıt, cüzdan, profil, ilan formu, teklif sayfası). | ✅ |
| T12.16 | İlan detayında '1 saatlik görüşme' çipi; anlaşmada '1 saatlik görüşme', taraflar 'Teklifi veren' / 'İlanın sahibi'; öğrenci/öğretmen kelimesi yok. | ✅ |
| T12.17 | Teklif kartında 'Karşı teklif' butonu yok; ilan sahibinde sadece Reddet / Kabul et. | ✅ |
| T12.18 | Meet'te 'Toplantı bağlantısını paylaş' ile kopyalanan metni yapıştır → kutuda sadece https://meet.google.com/... kalır, kayıt olur; 'meet.google.com/abc-defg-hij' (https'siz) da kabul edilir. | ✅ |
| T12.19 | Anlaşmada kredi metni bakana göre: teklif verende 'kredin bloke ... X adlı kişiye aktarılır', ilan sahibinde '... senin hesabına aktarılır'. | ✅ |
| T12.20 | Uygulama açılırken 'Profilin hazırlanıyor' yazısı yok (sadece logo ve gösterge). | ✅ |
| T12.21 | Buton ve alt sayfa başlığı 'Teklif ver'; arayüzde 'ders' kelimesi yok ('1 saatlik görüşme', 'Görüşmeyi planla', 'Görüşme zamanı'). | ✅ |
| T12.22 | Uygulama adı her yerde 'Müzayede' (simge altı, tanıtım, ayarlar > hakkında, koşullar, doğrulama maili gönderen adı). | ✅ |
| T12.23 | Ayarlar: Görünüm / Hesap / Hakkında; 'Şifre sıfırlama bağlantısı gönder' yok; Hakkında'da 'Sürüm 1.1.0'. | ✅ |
| T12.24 | Ayarlar > Şifreyi değiştir: yanlış mevcut şifre → 'Şifre hatalı.' (e-posta geçmez); yeni şifreler farklı → 'Şifreler aynı değil'; doğru → 'Şifren değiştirildi.' ve yeni şifreyle giriş olur. | ✅ (hata metni sonraki sürümde) |
| T12.25 | Butonlar kısa: anlaşmada 'Mesaj gönder', 'Görüşmeyi onayla', 'Değerlendir'; profilde 'Şikâyet et'; doğrulama ekranında 'Çıkış yap' ve '45 sn sonra tekrar gönderebilirsin'. | ✅ |
| T13.1 | Görüşmeyi planla > Yüz yüze: 'Haritada seç' Google Haritalar'ı açar; yer seçilip Paylaş > Bağlantıyı kopyala → yapıştır; konum bağlantısı olmadan Kaydet → 'Google Haritalar konum bağlantısı yapıştır'. | ✅ |
| T13.2 | Kaydedilen yüz yüze görüşmede iki tarafta da not + 'Haritada aç' görünür; buton haritada doğru yeri açar. | ✅ |
| T13.3 | Bağlantı yazarken klavye açılınca alt sayfada sarı-siyah taşma şeridi yok; içerik kaydırılabiliyor. | ✅ |
| T13.4 | Şifreyi değiştir'de yanlış mevcut şifre → 'Şifre hatalı.' | ✅ |
| T13.5 | Yeni ilanda 'Henüz teklif yok'; başka hesap teklif verince '1 kişi teklif verdi'; aynı kişi teklifi düzenleyince sayı artmaz; miktar görünmez. | ✅ |
| T13.6 | İlan detayında favori, kartlardaki gibi kutunun sağında kalp; altta tek, tam genişlikte 'Teklif ver'. | ✅ |
| T13.7 | Teklif ver → Geri çek → tekrar Teklif ver: yetki hatası yok, teklif yenilenir, sayı artmaz. | ✅ |
| T14.1 | Görüşmeyi planla > Yüz yüze > 'Konum seç': konum izni penceresi; izin verilince harita GPS konumunda (mavi nokta) açılır. | ✅ |
| T14.2 | Haritada bir yere dokun → iğne düşer; 'Bu konumu kullan' → formda küçük harita; konum seçmeden Kaydet → 'Buluşma yerini haritada seç.' | ✅ |
| T14.3 | Kaydedilen yüz yüze görüşmede iki taraf da haritayı ve iğneyi görür; izin varsa mavi nokta + 'x km uzakta'. | ✅ |
| T14.4 | 'Yol tarifi' Google Haritalar'ı yol tarifiyle açar. | ✅ (Haritalar açıldı; test telefonunda Google hesabı yok) |
| T14.5 | Konum izni reddedilince harita yine açılır (Türkiye), yer elle seçilebilir; kalıcı retten sonra 'Ayarları aç' penceresi. | ⏳ |
| T14.6 | (15. turda kaldırıldı) Meet pano önerisi. | — |
| T15.1 | Görüşmeyi planla > Online > Meet'te toplantı oluştur → geri dön: sarı öneri kutusu çıkmaz; bağlantı yapıştır simgesiyle eklenir. | ⏳ |
| T15.2 | Sohbette kendi mesajına basılı tut → Kopyala / Düzenle / Sil; karşı tarafın mesajında sadece Kopyala. | ⏳ |
| T15.3 | Düzenle → metin kutuya gelir, ✓ ile kaydedilir; iki tarafta "düzenlendi". 15 dakikadan eski mesajda Düzenle görünmez. | ⏳ |
| T15.4 | Sil → onay → iki tarafta "Bu mesaj silindi"; son mesajsa sohbet listesindeki önizleme de değişir. | ⏳ |
| T15.5 | Gönderince ✓; karşı taraf sohbeti açınca ✓✓ mavi. Mesajlar arasında "Bugün" / "Dün" ayracı. | ⏳ |
