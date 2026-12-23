import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/router/route_paths.dart';
import '../core/theme/app_theme.dart';
import '../providers/session_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/neo_box.dart';

/// İlk açılış tanıtımı: 3 sayfa (öğret, kredi, sessiz müzayede).
/// Bir kez görülür; Ayarlar > Nasıl çalışır? ile tekrar açılabilir.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    _PageData(
      icon: Icons.volunteer_activism_outlined,
      color: AppColors.yellow,
      title: 'Bildiğini öğret',
      text: 'Gitar, matematik, kod, yemek... Bildiğin bir şey için ilan ver; '
          'öğrenmek isteyenler sana teklif versin.',
    ),
    _PageData(
      icon: Icons.toll_rounded,
      color: AppColors.lime,
      title: 'Para yok, kredi var',
      text: 'Her görüşme 1 saat. Öğreterek kredi kazanır, öğrenmek için '
          'harcarsın; kaç kredi olduğunu teklifler belirler. Kayıt olunca '
          '${AppConstants.welcomeCredits} kredi hediye.',
    ),
    _PageData(
      icon: Icons.gavel_rounded,
      color: AppColors.pink,
      title: 'Sessiz müzayede',
      text: 'Öğrenmek istediğin şeyi Keşfet\'te bul, teklif ver. '
          'Teklifleri sadece ilan sahibi görür ve birini seçer. Kredin görüşme '
          'bitene kadar güvende bekler.',
    ),
  ];

  bool get _isLast => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final loggedIn = context.read<SessionProvider>().isLoggedIn;
    // Giriş yoksa router kaydı görünce giriş ekranına geçirir
    await context.read<SettingsProvider>().completeOnboarding();
    if (!mounted || !loggedIn) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.home);
    }
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _finish,
                    child: const Text('Geç'),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (context, i) => _OnboardingPage(data: _pages[i]),
                  ),
                ),
                _Dots(count: _pages.length, index: _page),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _next,
                      child: Text(_isLast ? 'Başla' : 'İleri'),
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

class _PageData {
  const _PageData({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String text;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _PageData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.lg),
          NeoBox(
            color: data.color,
            shadow: 6,
            radius: AppRadius.lg,
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Icon(data.icon, size: 96, color: AppColors.ink),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}

/// Sayfa göstergesi: seçili nokta uzun.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == index ? 28 : 10,
            height: 10,
            decoration: BoxDecoration(
              color: i == index ? AppColors.pink : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: ink, width: 2),
            ),
          ),
      ],
    );
  }
}
