import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'app_logo.dart';
import 'neo_box.dart';

/// Giriş/kayıt ekranlarının ortak iskeleti: logo, büyük başlık, gölgeli form kutusu.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.showAppBar = false,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: showAppBar ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            // Geniş ekranda form 440 px'i geçmez (responsive)
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppLogo(size: 56, showName: false),
                  const SizedBox(height: AppSpacing.lg),
                  Text(title, style: theme.textTheme.headlineLarge),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  NeoBox(
                    shadow: 5,
                    padding: const EdgeInsets.all(AppSpacing.lg - 4),
                    child: child,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
