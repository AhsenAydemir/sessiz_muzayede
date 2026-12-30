# Prompt Driven Development — Kullanım Kılavuzu

Bu klasör, Müzayede uygulamasını (repo adı: sessiz_muzayede) bir yapay zeka asistanına baştan
ürettirmek için gereken tüm promptları içerir. Proje kodu bu promptlardan
adım adım üretilmiştir.

## Okuma sırası

1. `global/base.txt` — amaç, teknoloji, paketler ve sürümleri, kurulum komutları
2. `global/rule.txt` — kodlama kuralları (A), silme (B), kredi (C), durum makineleri (D), arayüz (E)
3. `global/architecture.txt` — katmanlar, klasör ağacı, rotalar, ekran listesi
4. `global/database.txt` — 17 Firestore koleksiyonu, alanlar, transaction'lar, sorgular
5. `global/functional.txt` — fonksiyonel ve fonksiyonel olmayan gereksinimler
6. `global/ui_ux.txt` — tasarım dili ("Canlı ve Cesur"): renkler, yazı tipi, bileşenler
7. `modules/` — aşamalar SIRAYLA uygulanır:
   01_kurulum → 02_kimlik_profil → 03_katalog_hizmet → 03b_tasarim →
   04_ilanlar → 05_teklifler → 06_anlasma → 07_mesaj_bildirim →
   08_cuzdan → 09_onay_degerlendirme → 10_uyusmazlik_yonetim → 11_test_cila
   Uygulamanın son hali (8.–13. tur kararları) `modules/11_test_cila/base.txt`
   dosyasında özetlenir; önceki modüllerin başındaki [NOT ...] satırları
   sonradan değişen kararları gösterir.

## Her modülde 5 dosya

| Dosya | İçerik |
|---|---|
| `base.txt` | Modülün amacı, kapsamı, yeni ve değişen dosyalar, paketler |
| `rule.txt` | Modüle özel iş kuralları |
| `logic.txt` | Model, servis ve provider mantığı; transaction adımları |
| `screens.txt` | Ekranlar, widget'lar, tüm metinler, boş/yükleniyor/hata durumları, test senaryoları |
| `authorization.txt` | Firestore Security Rules ve rol tablosu |

## Uygulama yöntemi

Her modül için asistana şu sırayla verilir: global dosyalar (bir kez) →
modülün `base`, `rule`, `logic`, `screens`, `authorization` dosyaları.
Her modülden sonra:

```
flutter analyze        (No issues found olmalı)
flutter run            (screens.txt'deki test senaryoları denenir)
```

Firestore kuralları her modülde `authorization.txt`'ye göre
`firestore.rules` dosyasına eklenir ve Firebase Console'da yayınlanır.

## Hangisi esas alınır?

- **Modül ve global dosyalar son halidir.** Sonradan alınan kararlar
  (ör. Google Meet ile görüşme, "Bana gelen" sekmesinin birleşmesi, demo
  modunun kaldırılması) bu dosyalara işlenmiştir.
- **`log.txt` geçmiştir.** Hangi promptun ne zaman, neden yazıldığını ve
  değiştirildiğini tarih sırasıyla gösterir. Eski bir kayıt ile modül
  dosyası çelişirse modül dosyası geçerlidir.
- Paket sürümleri `global/base.txt` içindedir; `tools/surumleri_yaz.ps1`
  bunları `pubspec.lock`'tan yazar.

## Gizli dosyalar

`lib/firebase_options.dart` ve `android/app/google-services.json` repoda
yoktur. Kendi Firebase projenizle `flutterfire configure` çalıştırılarak
üretilir (bkz. `global/base.txt`).
