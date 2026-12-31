# Ekran: Kullanıcılar

| | |
|---|---|
| Dosya | `lib/screens/admin/admin_users_screen.dart` |
| Rota | `/admin/users` |
| Erişim | Yönetici |

## Amaç
Kullanıcıları arama, rol değiştirme, askıya alma.

## Gösterilenler
- Arama "Ad ya da e-posta ara"
- Kullanıcı satırı: avatar, ad, e-posta, rol, "Askıda" etiketi
- Düzenleme alt sayfası: Rol seçimi, Askıya al anahtarı, açıklama, Kaydet, Profili aç

## Kullanıcı işlemleri
- Rol değiştir / askıya al / askıyı kaldır → Kaydet (onaylı) → "Kullanıcı güncellendi."

## Doğrulama ve hata mesajları
- Kendi hesabında rol/askı değiştirilemez
- "Kaydedilemedi."

## Durumlar (yükleniyor / boş / hata)
- Boş arama: "Kullanıcı bulunamadı"
- Hata: "Kullanıcılar yüklenemedi."

## Veri ve yetki
- users update (rules: isAdmin, uid != userId, onlyChanged role/isBanned) + admin_logs

## Kabul ölçütleri
- Askıya alınan kullanıcının telefonu anında "Hesabın askıya alındı" ekranına geçer
