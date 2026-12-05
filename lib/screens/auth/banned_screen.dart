import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/session_provider.dart';
import '../../widgets/empty_state.dart';

/// Admin tarafından askıya alınan kullanıcı buraya yönlenir.
class BannedScreen extends StatelessWidget {
  const BannedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: EmptyState(
          icon: Icons.block,
          title: 'Hesabın askıya alındı',
          message: 'Topluluk kurallarına aykırı davranış nedeniyle hesabın bir '
              'yönetici tarafından askıya alındı. Bu sürede işlem yapamazsın.',
          action: OutlinedButton.icon(
            onPressed: () => context.read<SessionProvider>().signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Çıkış yap'),
          ),
        ),
      ),
    );
  }
}
