# Fonksiyonel gereksinimler

> Roller: **Z** ziyaretçi, **U** kullanıcı, **M** moderatör, **A** yönetici (M ⊃ U, A ⊃ M).
> Her gereksinimin ayrıntısı ilgili modülün `base.md` / `rules.md` / `screens/` dosyasındadır.
> Test karşılıkları: `docs/test_senaryolari.md`.

## Kimlik — [modül](../02-modules/kimlik/base.md)
- **FR-1.1** Z; ad, e-posta, şifre ve koşullar onayıyla kayıt olur; 3 hoş geldin kredisi alır.
- **FR-1.2** Z e-posta/şifreyle giriş yapar; hatada Türkçe mesaj görür.
- **FR-1.3** Z şifre sıfırlama bağlantısı ister.
- **FR-1.4** Yeni hesap e-postasını doğrulamadan uygulamaya giremez.
- **FR-1.5** Uygulama oturumu hatırlar; rol ve askı değişikliği anında yansır.
- **FR-1.6** Askıya alınan kullanıcı sadece uyarı ekranını görür, hiçbir şey yazamaz.
- **FR-1.7** İlk açılışta 3 sayfalık tanıtım gösterilir.

## Profil — [modül](../02-modules/profil/base.md)
- **FR-2.1** U profilini (ad, şehir, hakkında) görür ve düzenler.
- **FR-2.2** U kamerayla ya da galeriden profil fotoğrafı ekler, değiştirir, kaldırır; fotoğrafa dokununca tam ekran açılır.
- **FR-2.3** U başkasının profilini (ilanları, değerlendirmeleri) görür, "Mesaj gönder" ile sohbet açar.
- **FR-2.4** U profilinde cüzdan özetini görür.

## İlanlar — [modül](../02-modules/ilanlar/base.md)
- **FR-3.1** U öğretmek için ilan verir: beceri (kategori beceriden gelir), başlık, açıklama, en az kredi, teklif süresi.
- **FR-3.2** U Keşfet'te beceri ya da kişi arar; sonuçlar Kişiler ve İlanlar olarak gelir.
- **FR-3.3** U "Tüm açık ilanlar"da kategori ve hızlı filtrelerle (Yeni, 3 krediden başlayan, Son 2 gün) süzer.
- **FR-3.4** U ilan detayını görür, favoriye ekler/çıkarır, ilanı şikâyet eder.
- **FR-3.5** U kendi ilanlarını listeler; açıkken düzenler/iptal eder; iptal ya da süresi dolmuş ilanını siler.
- **FR-3.6** M uygunsuz ilanı gizler / tekrar gösterir.

## Teklifler — [modül](../02-modules/teklifler/base.md)
- **FR-4.1** U başkasının açık ilanına kapalı teklif verir (≥ en az kredi, ≤ harcanabilir kredi, isteğe bağlı mesaj).
- **FR-4.2** Teklif miktarlarını sadece ilan sahibi ve teklif veren görür; ilanda sadece teklif veren kişi sayısı görünür.
- **FR-4.3** Teklif veren bekleyen teklifini düzenler, geri çeker, geri çektiğini yeniler.
- **FR-4.4** İlan sahibi teklifi reddeder ya da kabul eder. Karşı teklif yok.
- **FR-4.5** U gönderdiği ve aldığı teklifleri durumlarıyla görür.

## Anlaşma ve görüşme — [modül](../02-modules/anlasma/base.md)
- **FR-5.1** Kabulde anlaşma oluşur, teklif verenin kredisi bloke edilir, diğer teklifler reddedilir.
- **FR-5.2** Görüşmeyi sadece ilan sahibi planlar: Online (Meet bağlantısı, elle yapıştırılır) ya da Yüz yüze (uygulama içi haritadan GPS ile seçilen nokta + isteğe bağlı not) ve zorunlu tarih-saat.
- **FR-5.3** Yüz yüze görüşmede iki taraf da buluşma noktasını uygulama içi haritada, kendi konumlarını ve uzaklığı görür; "Yol tarifi" Google Haritalar'ı açar.
- **FR-5.4** İki taraf "Hazırım" deyince 1 saatlik sayaç başlar; süre dolunca ya da "Görüşmeyi bitir" ile görüşme biter.
- **FR-5.5** İki taraf da onaylayınca bloke kredi ilan sahibine aktarılır.
- **FR-5.6** Görüşme başlamadan iptalde (sebep zorunlu) kredi iade edilir, ilan tekrar açılır.

## Cüzdan — [modül](../02-modules/cuzdan/base.md)
- **FR-6.1** U harcanabilir ve bloke kredisini, bütün kredi hareketlerini görür.
- **FR-6.2** Kredi hareketleri değiştirilemez ve silinemez; bakiye negatif olamaz.

## Mesajlar — [modül](../02-modules/mesajlar/base.md)
- **FR-7.1** İki kullanıcı birebir ve canlı mesajlaşır; okunmamış sohbet sayısı alt menüde görünür.
- **FR-7.2** Mesaja basılı tutunca Kopyala; kendi mesajında Düzenle (gönderimden sonraki 15 dakika, "düzenlendi" etiketi) ve Sil (iki taraftan da "Bu mesaj silindi").
- **FR-7.3** Kendi mesajlarında ✓ gönderildi / ✓✓ okundu; mesajlar arasında gün ayraçları (Bugün, Dün, 28 Aralık).

## Bildirimler — [modül](../02-modules/bildirimler/base.md)
- **FR-8.1** U uygulama içi bildirimleri canlı alır (zil rozeti), okundu yapar, siler; bildirime dokununca ilgili ekrana gider.

## Değerlendirme — [modül](../02-modules/degerlendirme/base.md)
- **FR-9.1** Tamamlanan anlaşmada taraflar birbirini bir kez 1–5 yıldız ve isteğe bağlı yorumla değerlendirir; ortalama profilde görünür.

## Moderasyon — [modül](../02-modules/moderasyon/base.md)
- **FR-10.1** U anlaşmada uyuşmazlık açar ("Sorun var"); kredi bloke kalır.
- **FR-10.2** M uyuşmazlığı incelemeye alır ve not düşer; A iade ya da aktarım kararı verir.
- **FR-10.3** U ilan, kullanıcı ya da değerlendirmeyi şikâyet eder; M çözer ya da reddeder.

## Yönetim — [modül](../02-modules/yonetim/base.md)
- **FR-11.1** A kullanıcı arar, rolünü değiştirir, askıya alır/açar (kendisi hariç).
- **FR-11.2** A kategori ve beceri ekler, düzenler, pasif yapar (silme yok).
- **FR-11.3** A istatistikleri (kullanıcı, ilan, anlaşma, kredi, topluluk) görür.
- **FR-11.4** A personelin bütün yönetim işlemlerinin değiştirilemez kaydını görür.

## Ayarlar — [modül](../02-modules/ayarlar/base.md)
- **FR-12.1** U temayı (sistem / açık / koyu) seçer; seçim cihazda kalır.
- **FR-12.2** U şifresini değiştirir (mevcut şifreyle).
- **FR-12.3** U hesabını kalıcı olarak siler (şifreyle; bloke kredisi varsa engellenir).
- **FR-12.4** U tanıtımı tekrar açar, koşulları okur, sürümü görür.

## Fonksiyonel olmayan gereksinimler
- **NFR-1** Uygulama çökmez; her hata Türkçe mesajla gösterilir.
- **NFR-2** Bütün yetki kontrolleri Firestore Security Rules ile sunucuda da yapılır.
- **NFR-3** Kredi değiştiren her işlem tek transaction'dır.
- **NFR-4** Android gerçek cihaz / emülatörde çalışır; responsive düzen.
- **NFR-5** Ücretsiz Firebase Spark planı (Cloud Functions, Storage, FCM gönderimi yok).
- **NFR-6** Açık ve koyu tema; her listede yükleniyor / hata / boş durumu.
