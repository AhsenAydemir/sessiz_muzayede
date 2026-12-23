import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_form_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';

/// Tema seçimi (cihaza kaydedilir), şifre sıfırlama, çıkış, hesap silme,
/// tanıtım, koşullar, hakkında.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _sendReset(BuildContext context) async {
    final email = context.read<SessionProvider>().email;
    if (email == null) return;
    final ok = await showConfirmDialog(
      context,
      title: 'Şifre sıfırlama',
      message: '$email adresine şifre sıfırlama bağlantısı gönderilsin mi?',
      confirmLabel: 'Gönder',
    );
    if (!ok || !context.mounted) return;
    final auth = context.read<AuthFormProvider>();
    final sent = await auth.sendPasswordReset(email);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      sent ? 'Bağlantı gönderildi.' : (auth.errorMessage ?? 'Gönderilemedi.'),
      isError: !sent,
    );
  }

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
                      leading: const Icon(Icons.lock_reset_outlined),
                      title: const Text('Şifre sıfırlama bağlantısı gönder'),
                      onTap: () => _sendReset(context),
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Çıkış yap'),
                      onTap: () => confirmSignOut(context),
                    ),
                    ListTile(
                      leading: Icon(Icons.delete_forever_outlined,
                          color: Theme.of(context).colorScheme.error),
                      title: Text('Hesabımı sil',
                          style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      subtitle: const Text('Hesabını ve verilerini kalıcı olarak sil'),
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
                      subtitle: const Text('Tanıtımı tekrar göster'),
                      onTap: () => context.push(RoutePaths.onboarding),
                    ),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: const Text('Koşullar ve KVKK'),
                      onTap: () => context.push(RoutePaths.terms),
                    ),
                    const ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text(AppConstants.appName),
                      subtitle: Text(
                        'Sürüm ${AppConstants.appVersion}, yetenek takası uygulaması',
                      ),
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
