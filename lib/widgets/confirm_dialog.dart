import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';

/// Evet/Hayır onay penceresi. Onaylanırsa true döner.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Onayla',
  bool destructive = false,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final result = await showDialog<bool>(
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
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                  minimumSize: const Size(88, 40),
                )
              : FilledButton.styleFrom(minimumSize: const Size(88, 40)),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Onay alıp çıkış yapar. Yönlendirmeyi router yapar.
Future<void> confirmSignOut(BuildContext context) async {
  final ok = await showConfirmDialog(
    context,
    title: 'Çıkış yap',
    message: 'Hesabından çıkmak istediğine emin misin?',
    confirmLabel: 'Çıkış yap',
  );
  if (!ok || !context.mounted) return;
  await context.read<SessionProvider>().signOut();
}
