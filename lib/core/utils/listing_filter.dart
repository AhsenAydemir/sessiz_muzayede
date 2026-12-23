import '../../models/listing.dart';
import '../../providers/catalog_provider.dart';
import 'text_search.dart';

/// Tüm açık ilanlar sayfasındaki hızlı filtreler (en fazla biri seçili).
enum ListingFilter {
  fresh('Yeni'),
  cheap('3 krediden başlayan'),
  // Teklif süresi 48 saatten az kalan açık ilanlar
  lastDays('Son 2 gün');

  const ListingFilter(this.label);
  final String label;
}

/// Arama + kategori + filtre uygulanmış açık ilanlar (süresi geçenler
/// hariç). Sıra: "Son 2 gün"de bitişe göre, diğerlerinde yeniden eskiye.
List<Listing> filterListings({
  required List<Listing> all,
  required CatalogProvider catalog,
  String query = '',
  String? categoryId,
  ListingFilter? filter,
}) {
  final now = DateTime.now();
  final result = all.where((l) {
    if (l.isPastDeadline) return false;
    if (categoryId != null && l.categoryId != categoryId) return false;
    switch (filter) {
      case ListingFilter.fresh:
        if (now.difference(l.createdAt ?? now).inDays >= 3) return false;
      case ListingFilter.cheap:
        if (l.minCredits > 3) return false;
      case ListingFilter.lastDays:
        if (l.expiresAt.difference(now).inHours > 48) return false;
      case null:
        break;
    }
    if (query.trim().isEmpty) return true;
    final text = [
      l.title,
      l.description,
      l.ownerName,
      catalog.categoryById(l.categoryId)?.name ?? '',
      catalog.skillById(l.skillId)?.name ?? '',
    ].join(' ');
    return matchesQuery(text, query);
  }).toList();
  result.sort((a, b) {
    if (filter == ListingFilter.lastDays) return a.expiresAt.compareTo(b.expiresAt);
    return (b.createdAt ?? now).compareTo(a.createdAt ?? now);
  });
  return result;
}
