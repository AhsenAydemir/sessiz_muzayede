# Modül: Yönetim (yönetici paneli)

## Amaç ve kapsam
Yöneticinin sistemi yönetmesi: kullanıcılar (rol, askı), kategori ve beceri kataloğu, istatistikler, işlem kayıtları.
Uyuşmazlık kararı [moderasyon](../moderasyon/base.md) modülündedir.

## Gereksinimler
FR-11.1 – FR-11.4.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Admin paneli | [screens/admin-paneli.md](screens/admin-paneli.md) |
| Kullanıcılar | [screens/kullanicilar.md](screens/kullanicilar.md) |
| Katalog yönetimi | [screens/katalog.md](screens/katalog.md) |
| İstatistikler | [screens/istatistikler.md](screens/istatistikler.md) |
| İşlem kayıtları | [screens/islem-kayitlari.md](screens/islem-kayitlari.md) |

## Kod
`services/admin_service.dart` (`updateUser`, `fetchStats`: sunucuda `count()` / `sum()`), `services/catalog_service.dart`,
`providers/admin_provider.dart`, `providers/catalog_provider.dart`, `core/constants/default_catalog.dart`.

## Koleksiyonlar
`users`, `categories`, `skills`, `admin_logs`; istatistik için sayım: `users`, `listings`, `agreements`, `wallets`, `reviews`, `reports`.

## Yetki
Sadece `admin` (router `/admin/...` + rules `isAdmin()`).
