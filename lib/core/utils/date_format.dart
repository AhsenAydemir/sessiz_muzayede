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

/// Bugünse "14:05", dünse "Dün", daha eskiyse "3 Ara".
String formatShortTime(DateTime? date) {
  if (date == null) return '';
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  if (day == today) return DateFormat('HH:mm', 'tr_TR').format(date);
  if (today.difference(day).inDays == 1) return 'Dün';
  return DateFormat('d MMM', 'tr_TR').format(date);
}
