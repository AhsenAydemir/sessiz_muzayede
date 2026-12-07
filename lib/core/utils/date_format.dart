import 'package:intl/intl.dart';

/// Türkçe tarih biçimleri.
String formatDate(DateTime? date) {
  if (date == null) return '-';
  return DateFormat('d MMM y', 'tr_TR').format(date);
}

String formatDateTime(DateTime? date) {
  if (date == null) return '-';
  return DateFormat('d MMM y HH:mm', 'tr_TR').format(date);
}

/// "3 gün kaldı", "5 saat kaldı", "Süresi doldu".
String formatTimeLeft(DateTime end) {
  final diff = end.difference(DateTime.now());
  if (diff.isNegative) return 'Süresi doldu';
  if (diff.inDays >= 1) return '${diff.inDays} gün kaldı';
  if (diff.inHours >= 1) return '${diff.inHours} saat kaldı';
  return '${diff.inMinutes.clamp(1, 59)} dakika kaldı';
}
