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


/// Google Meet'te yeni toplantı açar (Meet uygulaması ya da tarayıcı).
/// Oluşan bağlantı kopyalanıp anlaşmaya yapıştırılır; karşı taraf aynı
/// bağlantıyla aynı toplantıya girer. (Otomatik oluşturma Google API +
/// OAuth ister; kapsam dışı.)
const String newMeetUrl = 'https://meet.google.com/new';
