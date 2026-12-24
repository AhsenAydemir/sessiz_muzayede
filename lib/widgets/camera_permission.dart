import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/constants/app_constants.dart';
import 'app_snackbar.dart';

/// Kamerayı açmadan önce izin ister (gerçek uygulamalardaki gibi).
/// Android kendi penceresini gösterir: "Uygulamayı kullanırken /
/// Yalnızca bu sefer / İzin verme". Kalıcı olarak reddedildiyse Ayarlar'a
/// götüren bir pencere açılır. Galeri için izin gerekmez (Android fotoğraf
/// seçicisi sadece seçilen fotoğrafı verir).
Future<bool> ensureCameraPermission(BuildContext context) async {
  var status = await Permission.camera.status;
  if (status.isGranted) return true;
  if (!status.isPermanentlyDenied) {
    status = await Permission.camera.request();
    if (status.isGranted) return true;
  }
  if (!context.mounted) return false;
  if (status.isPermanentlyDenied) {
    final open = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kamera izni kapalı'),
        content: const Text(
            'Fotoğraf çekebilmek için kamera iznine ihtiyaç var. İzni '
            'Ayarlar > Uygulamalar > ${AppConstants.appName} > İzinler bölümünden açabilirsin.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Ayarları aç'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  } else {
    showAppSnackBar(context, 'Kamera izni verilmedi. Galeriden seçebilirsin.');
  }
  return false;
}
