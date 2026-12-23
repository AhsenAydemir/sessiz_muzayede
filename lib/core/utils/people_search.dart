import '../../models/app_user.dart';
import '../../models/review.dart';
import 'text_search.dart';

/// Kişi araması: ada göre süzer ve sıralar.
/// Sıra: 1) ad sorguyla başlıyor, 2) adın bir kelimesi sorguyla başlıyor,
/// 3) ad sorguyu içeriyor; aynı gruptakiler puan ortalaması, sonra
/// değerlendirme sayısı, sonra ada göre.
class PersonResult {
  const PersonResult(this.user, this.rating);

  final AppUser user;
  final RatingSummary rating;
}

List<PersonResult> searchPeople({
  required List<AppUser> users,
  required List<Review> reviews,
  required String query,
  String? excludeUid,
}) {
  final q = normalizeForSearch(query);
  if (q.isEmpty) return const [];

  final byUser = <String, List<Review>>{};
  for (final r in reviews) {
    byUser.putIfAbsent(r.revieweeId, () => []).add(r);
  }

  final scored = <(int, PersonResult)>[];
  for (final u in users) {
    if (u.id == excludeUid) continue;
    final name = normalizeForSearch(u.displayName);
    int? group;
    if (name.startsWith(q)) {
      group = 0;
    } else if (name.split(RegExp(r'\s+')).any((w) => w.startsWith(q))) {
      group = 1;
    } else if (name.contains(q)) {
      group = 2;
    }
    if (group == null) continue;
    scored.add((group, PersonResult(u, RatingSummary.of(byUser[u.id] ?? const []))));
  }

  scored.sort((a, b) {
    if (a.$1 != b.$1) return a.$1.compareTo(b.$1);
    final ra = a.$2.rating, rb = b.$2.rating;
    if (ra.average != rb.average) return rb.average.compareTo(ra.average);
    if (ra.count != rb.count) return rb.count.compareTo(ra.count);
    return normalizeForSearch(a.$2.user.displayName)
        .compareTo(normalizeForSearch(b.$2.user.displayName));
  });
  return [for (final s in scored) s.$2];
}
