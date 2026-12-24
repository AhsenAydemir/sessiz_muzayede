import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/app_exception.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/auth_scaffold.dart';

/// Kayıttan sonra: e-postadaki doğrulama linkine tıklanana kadar uygulama
/// açılmaz. Birkaç saniyede bir kendiliğinden kontrol eder; "Doğruladım"
/// ile hemen kontrol edilir. Tekrar gönderme 60 saniyede bir.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const int _cooldownSeconds = 60;

  Timer? _poll;
  Timer? _cooldown;
  int _secondsLeft = _cooldownSeconds;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _startCooldown();
    // Link tıklanınca kendiliğinden geçsin
    _poll = Timer.periodic(const Duration(seconds: 5), (_) => _check(silent: true));
  }

  @override
  void dispose() {
    _poll?.cancel();
    _cooldown?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _cooldown?.cancel();
    setState(() => _secondsLeft = _cooldownSeconds);
    _cooldown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  Future<void> _check({bool silent = false}) async {
    if (_checking) return;
    _checking = true;
    try {
      final verified = await context.read<SessionProvider>().reloadUser();
      if (!verified && !silent && mounted) {
        showAppSnackBar(context,
            'Henüz doğrulanmamış. E-postadaki linke tıkladıktan sonra tekrar dene.');
      }
    } on AppException catch (e) {
      if (!silent && mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      _checking = false;
    }
  }

  Future<void> _resend() async {
    try {
      await context.read<SessionProvider>().resendVerification();
      if (!mounted) return;
      _startCooldown();
      showAppSnackBar(context, 'Doğrulama e-postası tekrar gönderildi.');
    } on AppException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    return AuthScaffold(
      title: 'E-postanı doğrula',
      subtitle: '${session.email ?? ''} adresine bir doğrulama linki gönderdik. '
          'Linke tıkla, sonra buraya dön.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: () => _check(),
            icon: const Icon(Icons.verified_outlined),
            label: const Text('Doğruladım'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _secondsLeft > 0 ? null : _resend,
            icon: const Icon(Icons.mail_outline),
            // Sayaç linkin süresi değil, tekrar gönderme beklemesi
            label: Text(_secondsLeft > 0
                ? '$_secondsLeft sn sonra tekrar gönderebilirsin'
                : 'Tekrar gönder'),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'E-posta gelmediyse istenmeyen (spam) klasörüne bak.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: () => session.signOut(),
            child: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
  }
}
