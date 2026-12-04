import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/app_logo.dart';

/// Geçici giriş ekranı. Form ve Firebase girişi Aşama 2'de eklenir.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Zamanını kredi yap, becerini takas et.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(Icons.construction, color: theme.colorScheme.tertiary),
                        const SizedBox(width: AppSpacing.md),
                        const Expanded(
                          child: Text('Giriş ve kayıt formu Aşama 2\'de eklenecek.'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
