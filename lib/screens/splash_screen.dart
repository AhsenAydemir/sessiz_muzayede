import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/app_exception.dart';
import '../providers/session_provider.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_snackbar.dart';

/// Açılış ve profil yükleme ekranı. Yönlendirmeyi router yapar.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _showActions = false;
  bool _repairing = false;

  @override
  void initState() {
    super.initState();
    // Profil 6 sn içinde gelmezse kullanıcıya çıkış yolu göster
    _timer = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _showActions = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _repair() async {
    setState(() => _repairing = true);
    try {
      await context.read<SessionProvider>().repairProfile();
    } on AppException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _repairing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final stuck = _showActions &&
        session.isLoggedIn &&
        session.status == SessionStatus.profileMissing;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(size: 96),
              const SizedBox(height: AppSpacing.xl),
              if (!stuck)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              if (session.isLoggedIn && !stuck) ...[
                const SizedBox(height: AppSpacing.md),
                const Text('Profilin hazırlanıyor...'),
              ],
              if (stuck) ...[
                const Text(
                  'Profilin yüklenemedi. Bağlantını kontrol edip tekrar dene.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton(
                        onPressed: _repairing ? null : _repair,
                        child: const Text('Tekrar dene'),
                      ),
                      TextButton(
                        onPressed: () => session.signOut(),
                        child: const Text('Çıkış yap'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
