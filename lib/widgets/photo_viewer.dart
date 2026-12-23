import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/avatar_provider.dart';

/// Profil fotoğrafını tam ekran gösterir (iki parmakla yakınlaştırılır).
/// Fotoğraf yoksa hiçbir şey yapmaz ve false döner.
Future<bool> showPhotoViewer(BuildContext context,
    {required String uid, required String name}) async {
  final photo = context.read<AvatarProvider>().photoOf(uid);
  if (photo == null) return false;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          Center(
            child: InteractiveViewer(
              maxScale: 4,
              child: Image.memory(photo, fit: BoxFit.contain, semanticLabel: name),
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Kapat',
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
                Expanded(
                  child: Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  return true;
}
