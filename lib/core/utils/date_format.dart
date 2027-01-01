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

/// Mesaj balonundaki saat: "14:05".
String formatClock(DateTime? date) {
  if (date == null) return '';
  return DateFormat('HH:mm', 'tr_TR').format(date);
}

/// Sohbetteki gün ayracı: "Bugün", "Dün", "28 Aralık", başka yılsa "28 Aralık 2025".
String formatDayHeader(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Bugün';
  if (diff == 1) return 'Dün';
  final pattern = date.year == now.year ? 'd MMMM' : 'd MMMM y';
  return DateFormat(pattern, 'tr_TR').format(date);
}

/// İki tarih aynı günde mi?
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
