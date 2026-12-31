# Ekran: Profili düzenle

| | |
|---|---|
| Dosya | `lib/screens/profile/edit_profile_screen.dart` |
| Rota | `/profile/edit` |
| Erişim | Profil sahibi |

## Amaç
Ad, şehir ve hakkında alanlarını günceller.

## Gösterilenler
- Ad Soyad
- Şehir (isteğe bağlı)
- Hakkımda (isteğe bağlı, ipucu: "Neleri iyi yaparsın, neyi öğrenmek istersin?")
- Kaydet

## Kullanıcı işlemleri
- Kaydet → users güncellenir, "Profil güncellendi."

## Doğrulama ve hata mesajları
- Ad en az 2 karakter
- Uzunluk sınırları (karakter sayacı)

## Durumlar (yükleniyor / boş / hata)
- Kaydederken yükleniyor
- Hata: SnackBar

## Veri ve yetki
- users/{uid}: sadece displayName, city, bio, updatedAt (rules onlyChanged)

## Kabul ölçütleri
- Değişiklik profilde ve ilan kartlarında hemen görünür
