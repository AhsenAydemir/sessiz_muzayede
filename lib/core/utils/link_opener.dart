import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/app_snackbar.dart';

/// Görüşme bağlantısını telefonda ilgili uygulamada (Meet, Zoom, tarayıcı) açar.
Future<void> openExternalLink(BuildContext context, String url) async {
  final uri = Uri.tryParse(url.trim());
  var opened = false;
  if (uri != null && uri.hasScheme) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
  }
  if (!opened && context.mounted) {
    showAppSnackBar(context, 'Bağlantı açılamadı. Kopyalayıp tarayıcıda dene.',
        isError: true);
  }
}

/// Bağlantıyı panoya kopyalar.
Future<void> copyToClipboard(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showAppSnackBar(context, 'Bağlantı kopyalandı.');
}

/// Görüşme bağlantısı geçerli mi? (https ile başlamalı)
bool isValidMeetingLink(String value) {
  final uri = Uri.tryParse(value.trim());
  return uri != null && uri.scheme == 'https' && uri.host.contains('.');
}

/// Yapıştırılan metinden bağlantıyı çıkarır (9. tur): Meet'in "paylaş"
/// metni bağlantının önüne yazı ekleyebiliyor ya da https:// olmadan
/// veriyor ("meet.google.com/abc-defg-hij"). İlk bağlantıyı bulur, https
/// ekler. Bulamazsa metni olduğu gibi (kırpılmış) döndürür.
String extractMeetingLink(String text) {
  final trimmed = text.trim();
  // Cümle sonundaki nokta/virgül bağlantıya dahil değil
  String clean(String url) => url.replaceFirst(RegExp(r'[).,;:!?]+$'), '');
  final withScheme = RegExp(r'https?://[^\s<>"]+').firstMatch(trimmed);
  if (withScheme != null) {
    return clean(withScheme.group(0)!.replaceFirst(RegExp(r'^http://'), 'https://'));
  }
  final bare = RegExp(r'(?:[a-z0-9-]+\.)+[a-z]{2,}/[^\s<>"]+', caseSensitive: false)
      .firstMatch(trimmed);
  if (bare != null) return clean('https://${bare.group(0)!}');
  return trimmed;
}


/// Google Meet'te yeni toplantı açar (Meet uygulaması ya da tarayıcı).
/// Oluşan bağlantı kopyalanıp anlaşmaya yapıştırılır; karşı taraf aynı
/// bağlantıyla aynı toplantıya girer. (Otomatik oluşturma Google API +
/// OAuth ister; kapsam dışı.)
const String newMeetUrl = 'https://meet.google.com/new';

/// Yüz yüze görüşmede konum seçmek için Google Haritalar'ı açar. Kullanıcı
/// yeri seçer → Paylaş → Bağlantıyı kopyala → buraya yapıştırır.
/// (Uygulama içi harita ücretli Maps API anahtarı ister; kapsam dışı.)
const String mapsUrl = 'https://www.google.com/maps';

/// Google Haritalar konum bağlantısı mı? (paylaş bağlantısı ya da tam adres)
bool isValidMapsLink(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null || uri.scheme != 'https') return false;
  final host = uri.host.toLowerCase();
  final path = uri.path.toLowerCase();
  return host == 'maps.app.goo.gl' ||
      host == 'maps.google.com' ||
      (host == 'goo.gl' && path.startsWith('/maps')) ||
      (host.endsWith('google.com') && path.startsWith('/maps')) ||
      (host.endsWith('google.com.tr') && path.startsWith('/maps'));
}
