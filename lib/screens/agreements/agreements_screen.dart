import 'package:flutter/material.dart';

import '../../widgets/credit_badge.dart';
import '../../widgets/empty_state.dart';

/// Anlaşmalarım. Aşama 6'da doldurulur.
class AgreementsScreen extends StatelessWidget {
  const AgreementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Anlaşmalar'),
        actions: const [CreditBadge()],
      ),
      body: const EmptyState(
        icon: Icons.handshake_outlined,
        title: 'Henüz anlaşman yok',
        message: 'Anlaşmalar Aşama 6\'da eklenecek.',
      ),
    );
  }
}
