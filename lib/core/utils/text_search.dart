/// Türkçe büyük/küçük harf duyarsız arama için metni sadeleştirir.
/// Dart'ın toLowerCase'i "I"yı "i" yapar; Türkçede "ı" olmalı.
String normalizeForSearch(String text) {
  return text
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .trim();
}

/// Sorgunun tüm kelimeleri metinde geçiyor mu?
bool matchesQuery(String haystack, String query) {
  final q = normalizeForSearch(query);
  if (q.isEmpty) return true;
  final h = normalizeForSearch(haystack);
  return q.split(RegExp(r'\s+')).every(h.contains);
}
