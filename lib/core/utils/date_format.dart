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
