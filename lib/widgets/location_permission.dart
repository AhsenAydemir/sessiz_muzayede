import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../core/constants/app_constants.dart';
import 'app_snackbar.dart';

/// Telefonun GPS'inden şu anki konumu alır (gerçek uygulamalardaki gibi):
/// 1) Konum servisi kapalıysa "Konum kapalı" penceresi → Konum ayarları.
/// 2) İzin yoksa Android'in kendi izin penceresi.
/// 3) Kalıcı olarak reddedildiyse Ayarlar'a götüren pencere.
/// Alınamazsa null döner; ekran haritayı yine de açar (elle seçilir).
Future<LatLng?> getCurrentLocation(BuildContext context) async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    if (!context.mounted) return null;
    final open = await _askDialog(
      context,
      title: 'Konum kapalı',
      message: 'Konumunu bulabilmek için telefonun konum servisini aç.',
      action: 'Konumu aç',
    );
    if (open == true) await Geolocator.openLocationSettings();
    return null;
  }

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (!context.mounted) return null;
  if (permission == LocationPermission.deniedForever) {
    final open = await _askDialog(
      context,
      title: 'Konum izni kapalı',
      message: 'Konumunu haritada gösterebilmek için konum iznine ihtiyaç var. '
          'İzni Ayarlar > Uygulamalar > ${AppConstants.appName} > İzinler '
          'bölümünden açabilirsin.',
      action: 'Ayarları aç',
    );
    if (open == true) await Geolocator.openAppSettings();
    return null;
  }
  if (permission == LocationPermission.denied) {
    showAppSnackBar(context, 'Konum izni verilmedi. Yeri haritadan elle seçebilirsin.');
    return null;
  }
  return _readPosition(context);
}

/// İzin zaten verildiyse konumu sessizce alır; pencere göstermez.
/// Anlaşma ekranında mesafeyi kendiliğinden göstermek için.
Future<LatLng?> getCurrentLocationIfAllowed() async {
  if (!await Geolocator.isLocationServiceEnabled()) return null;
  final permission = await Geolocator.checkPermission();
  if (permission != LocationPermission.whileInUse &&
      permission != LocationPermission.always) {
    return null;
  }
  return _readPosition(null);
}

Future<LatLng?> _readPosition(BuildContext? context) async {
  try {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LatLng(position.latitude, position.longitude);
  } catch (_) {
    if (context != null && context.mounted) {
      showAppSnackBar(context, 'Konum bulunamadı. Açık bir alanda tekrar dene.',
          isError: true);
    }
    return null;
  }
}

Future<bool?> _askDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
}
