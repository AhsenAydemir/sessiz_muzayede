import 'package:flutter/material.dart';

import '../../widgets/credit_badge.dart';
import '../../widgets/empty_state.dart';

/// Sohbet listesi. Aşama 7'de doldurulur.
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesajlar'),
        actions: const [CreditBadge()],
      ),
      body: const EmptyState(
        icon: Icons.chat_bubble_outline,
        title: 'Mesaj yok',
        message: 'Mesajlaşma Aşama 7\'de eklenecek.',
      ),
    );
  }
}
