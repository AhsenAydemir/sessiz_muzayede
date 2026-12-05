import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/app_user.dart';
import '../../providers/session_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/credit_badge.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/user_avatar.dart';

/// Kendi profilim: bilgiler, cüzdan özeti, menü.
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.appUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: const [CreditBadge()],
      ),
      body: user == null
          ? const LoadingView()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    _ProfileHeader(user: user),
                    const SizedBox(height: AppSpacing.md),
                    const _WalletCard(),
                    const SizedBox(height: AppSpacing.md),
                    _MenuCard(
                      uid: user.id,
                      isStaff: session.isStaff,
                      isAdmin: session.isAdmin,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    OutlinedButton.icon(
                      onPressed: () => confirmSignOut(context),
                      icon: const Icon(Icons.logout),
                      label: const Text('Çıkış yap'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            UserAvatar(name: user.displayName, radius: 32),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(user.email, style: muted),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _RoleChip(role: user.role),
                      if (user.city.isNotEmpty)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.place_outlined,
                                size: 16, color: theme.colorScheme.outline),
                            const SizedBox(width: 2),
                            Text(user.city, style: muted),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (user.bio.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(user.bio, style: theme.textTheme.bodyLarge),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text('Üyelik: ${formatDate(user.createdAt)}', style: muted),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: role == UserRole.user
            ? scheme.surfaceContainerHighest
            : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        role.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: role == UserRole.user
              ? scheme.onSurfaceVariant
              : scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  const _WalletCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final provider = context.watch<WalletProvider>();
    final wallet = provider.wallet;
    final onColor = scheme.onPrimaryContainer;

    Widget content;
    if (provider.errorMessage != null) {
      content = Text(provider.errorMessage!, style: TextStyle(color: onColor));
    } else if (wallet == null) {
      content = const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    } else {
      content = Row(
        children: [
          Expanded(
            child: _Stat(
              label: 'Harcanabilir',
              value: wallet.balance,
              color: onColor,
            ),
          ),
          Expanded(
            child: _Stat(
              label: 'Blokede',
              value: wallet.blocked,
              color: onColor,
            ),
          ),
        ],
      );
    }

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance_wallet_outlined, color: onColor),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Cüzdanım',
                  style: TextStyle(
                    color: onColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            content,
            const SizedBox(height: AppSpacing.sm),
            Text(
              '1 kredi = 1 saatlik yardım. Blokede kredi, devam eden anlaşmalarda tutulur.',
              style: TextStyle(color: onColor.withValues(alpha: 0.8), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: TextStyle(
            color: color,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(label, style: TextStyle(color: color)),
      ],
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.uid,
    required this.isStaff,
    required this.isAdmin,
  });

  final String uid;
  final bool isStaff;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Profili düzenle'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(RoutePaths.editProfile),
          ),
          ListTile(
            leading: const Icon(Icons.psychology_outlined),
            title: const Text('Becerilerim'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(RoutePaths.mySkills),
          ),
          ListTile(
            leading: const Icon(Icons.volunteer_activism_outlined),
            title: const Text('Hizmetlerim'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(RoutePaths.myServices),
          ),
          ListTile(
            leading: const Icon(Icons.visibility_outlined),
            title: const Text('Herkese açık profilim'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(RoutePaths.publicProfilePath(uid)),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Ayarlar'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(RoutePaths.settings),
          ),
          // Rol bazlı menü: sadece yetkili roller görür
          if (isStaff)
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Moderatör paneli'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(RoutePaths.moderator),
            ),
          if (isAdmin)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('Admin paneli'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(RoutePaths.admin),
            ),
        ],
      ),
    );
  }
}
