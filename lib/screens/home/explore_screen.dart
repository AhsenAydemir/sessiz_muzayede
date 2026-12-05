import 'package:flutter/material.dart';

import '../../widgets/credit_badge.dart';
import '../../widgets/empty_state.dart';

/// İlan akışı. Aşama 4'te doldurulur.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keşfet'),
        actions: const [CreditBadge()],
      ),
      body: const EmptyState(
        icon: Icons.travel_explore,
        title: 'İlanlar yakında burada',
        message: 'İlan akışı, arama ve filtre Aşama 4\'te eklenecek.',
      ),
    );
  }
}
