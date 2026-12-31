# Yönetim: iş kuralları

1. **Rol ve askı:** yönetici başka bir kullanıcının `role` (`user` | `moderator` | `admin`) ve `isBanned` alanlarını değiştirir; **kendi** hesabında değiştiremez (rules `uid() != userId`). Değişiklik kullanıcının telefonuna anında yansır.
2. **Katalog:** kategori (ad, ikon, sıra) ve beceri (ad, kategori) ekle / düzenle / aktif-pasif. **Silme yok**: kullanılan beceriler ilanlarda kaldığı için pasif yapılır. Aynı isimde kategori ya da aynı kategoride aynı isimde beceri eklenemez.
3. "Örnek kataloğu yükle" / "Kataloğu güncelle": `default_catalog.dart`'taki kategori ve becerileri ekler, eskileri silmez. Her kategoride "Diğer …" becerisi vardır.
4. **İstatistik** sunucuda toplu sorguyla (`count()`, `sum()`) hesaplanır; belgeler tek tek indirilmez. Alınamayan sayı ayrı gösterilir.
5. **İşlem kayıtları:** son 100 kayıt; kim, ne yaptı, hedef, tarih. Değiştirilemez, silinemez; sadece yönetici okur.
6. Her yönetim işlemi `admin_logs`'a yazılır.
