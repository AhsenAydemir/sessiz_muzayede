import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/confirm_dialog.dart';

/// Ayarlar: Görünüm (tema, cihaza kaydedilir), Hesap (e-posta, şifreyi
/// değiştir, çıkış, hesabı sil), Hakkında (tanıtım, koşullar, sürüm).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final email = context.watch<SessionProvider>().email ?? '-';

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const _SectionTitle('Görünüm'),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_outlined),
                    label: Text('Sistem'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('Açık'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('Koyu'),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (selection) =>
                    settings.setThemeMode(selection.first),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SectionTitle('Hesap'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.mail_outline),
                      title: const Text('E-posta'),
                      subtitle: Text(email),
                    ),
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: const Text('Şifreyi değiştir'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(RoutePaths.changePassword),
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Çıkış yap'),
                      onTap: () => confirmSignOut(context),
                    ),
                    ListTile(
                      leading: Icon(Icons.delete_outline,
                          color: Theme.of(context).colorScheme.error),
                      title: Text('Hesabı sil',
                          style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      onTap: () => context.push(RoutePaths.deleteAccount),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SectionTitle('Hakkında'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('Nasıl çalışır?'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(RoutePaths.onboarding),
                    ),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: const Text('Kullanım koşulları ve gizlilik'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(RoutePaths.terms),
                    ),
                    const ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('Sürüm'),
                      trailing: Text(AppConstants.appVersion),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
