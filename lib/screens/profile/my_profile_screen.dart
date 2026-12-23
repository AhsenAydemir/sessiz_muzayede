import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/app_user.dart';
import '../../providers/avatar_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/credit_badge.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/camera_permission.dart';
import '../../widgets/neo_box.dart';
import '../../widgets/photo_viewer.dart';
import '../../widgets/profile_sections.dart';
import '../../widgets/section_title.dart';
import '../../widgets/square_icon_button.dart';
import '../../widgets/user_avatar.dart';

/// Profil sekmesi (tek profil ekranı): başkalarının gördüğü profil
/// (fotoğraf, ad, hakkında, İlanlarım, Değerlendirmeler)
/// + sadece bana görünen: Profili düzenle, cüzdan, kısa menü (en altta Çıkış yap).
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.appUser;

    return Scaffold(
      body: NestedScrollView(
        // Üst çubuk sayfayla birlikte kayar (ana sekmelerde ortak davranış)
        floatHeaderSlivers: true,
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
        toolbarHeight: 72,
        title: const Text('Profil'),
        actions: [
          const CreditBadge(),
          const NotificationBell(),
          SquareIconButton(
            icon: Icons.settings_outlined,
            tooltip: 'Ayarlar',
            onPressed: () => context.push(RoutePaths.settings),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
          ),
        ],
        body: user == null
          ? const LoadingView()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
                  children: [
                    // Başkalarının gördüğü profil + sadece bana görünen kısımlar
                    _ProfileHero(user: user),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () => context.push(RoutePaths.editProfile),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Profili düzenle'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const _WalletCard(),
                    const SizedBox(height: AppSpacing.md),
                    _MenuCard(
                      isStaff: session.isStaff,
                      isAdmin: session.isAdmin,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SectionTitle(
                      title: 'İlanlarım',
                      icon: Icons.campaign_outlined,
                      action: TextButton(
                        onPressed: () => context.push(RoutePaths.myListings),
                        child: const Text('Tümü'),
                      ),
                    ),
                    ProfileListingsSection(uid: user.id, isMe: true),
                    const SizedBox(height: AppSpacing.lg),
                    const SectionTitle(
                      title: 'Değerlendirmeler',
                      icon: Icons.star_outline_rounded,
                    ),
                    ProfileReviewsSection(uid: user.id),
                  ],
                ),
              ),
            ),
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const ink = AppColors.ink;

    return NeoBox(
      color: AppColors.pink,
      shadow: 5,
      padding: const EdgeInsets.all(AppSpacing.lg - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _EditableAvatar(name: user.displayName, uid: user.id),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.displayName,
                            style: theme.textTheme.titleLarge?.copyWith(color: ink),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (user.role != UserRole.user) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded, size: 20, color: ink),
                        ],
                      ],
                    ),
                    Text(user.email,
                        style: const TextStyle(color: ink),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _Meta(icon: Icons.workspace_premium_outlined, text: user.role.label),
              if (user.city.isNotEmpty)
                _Meta(icon: Icons.near_me_outlined, text: user.city),
              _Meta(
                icon: Icons.calendar_today_outlined,
                text: '${formatDate(user.createdAt)} tarihinden beri',
              ),
            ],
          ),
          if (user.bio.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(user.bio,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45, color: ink)),
          ],
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.ink),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(
                  color: AppColors.ink, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

/// Limon yeşili cüzdan kartı: harcanabilir + blokede kredi.
class _WalletCard extends StatelessWidget {
  const _WalletCard();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WalletProvider>();
    final wallet = provider.wallet;
    const ink = AppColors.ink;

    Widget content;
    if (provider.errorMessage != null) {
      content = Text(provider.errorMessage!, style: const TextStyle(color: ink));
    } else if (wallet == null) {
      content = const SizedBox(
        height: 56,
        child: Center(
          child: CircularProgressIndicator(color: ink, strokeWidth: 2.5),
        ),
      );
    } else {
      content = Row(
        children: [
          Expanded(child: _Stat(label: 'Harcanabilir', value: wallet.balance)),
          Container(width: 2, height: 48, color: ink),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: _Stat(label: 'Blokede', value: wallet.blocked)),
        ],
      );
    }

    return NeoBox(
      onTap: () => context.push(RoutePaths.wallet),
      color: AppColors.lime,
      shadow: 5,
      padding: const EdgeInsets.all(AppSpacing.lg - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, color: ink),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Cüzdanım',
                  style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
              Text('Hareketler', style: TextStyle(color: ink, fontWeight: FontWeight.w600)),
              Icon(Icons.chevron_right, color: ink),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          content,
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Her görüşme 1 saat. Blokede kredi, devam eden anlaşmalarda bekler.',
            style: TextStyle(color: ink, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 40,
            fontWeight: FontWeight.w700,
            height: 1.0,
            letterSpacing: -1,
          ),
        ),
        Text(label, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

/// Kısa menü: sadece bana ait sayfalar. İlanlar aşağıdaki bölümden,
/// beceriler Profili düzenle'den yönetilir.
class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.isStaff, required this.isAdmin});

  final bool isStaff;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          children: [
            _MenuTile(
              icon: Icons.gavel_rounded,
              title: 'Teklifler',
              onTap: () => context.push(RoutePaths.myBids),
            ),
            _MenuTile(
              icon: Icons.favorite_border,
              title: 'Favorilerim',
              onTap: () => context.push(RoutePaths.favorites),
            ),
            // Rol bazlı menü: sadece yetkili roller görür
            if (isStaff)
              _MenuTile(
                icon: Icons.shield_outlined,
                title: 'Moderatör paneli',
                onTap: () => context.push(RoutePaths.moderator),
              ),
            if (isAdmin)
              _MenuTile(
                icon: Icons.admin_panel_settings_outlined,
                title: 'Admin paneli',
                onTap: () => context.push(RoutePaths.admin),
              ),
            // Herkeste menünün en altında (sayfanın sonuna kaydırmak gerekmesin)
            _MenuTile(
              icon: Icons.logout,
              title: 'Çıkış yap',
              onTap: () => confirmSignOut(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: scheme.onSurface, width: 1.5),
        ),
        child: Icon(icon, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
      onTap: onTap,
    );
  }
}

/// Profil fotoğrafı: dokununca galeriden seç ya da kaldır.
class _EditableAvatar extends StatelessWidget {
  const _EditableAvatar({required this.name, required this.uid});

  final String name;
  final String uid;

  Future<void> _openSheet(BuildContext context) async {
    final avatars = context.read<AvatarProvider>();
    final hasPhoto = avatars.photoOf(uid) != null;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.fullscreen),
                title: const Text('Fotoğrafı görüntüle'),
                onTap: () => Navigator.of(sheetContext).pop('view'),
              ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Kamerayla çek'),
              onTap: () => Navigator.of(sheetContext).pop('camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Galeriden seç'),
              onTap: () => Navigator.of(sheetContext).pop('gallery'),
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Fotoğrafı kaldır'),
                onTap: () => Navigator.of(sheetContext).pop('remove'),
              ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    if (action == 'view') {
      await showPhotoViewer(context, uid: uid, name: name);
      return;
    }
    // Kamera: önce Android izin penceresi
    if (action == 'camera' && !await ensureCameraPermission(context)) return;
    if (!context.mounted) return;
    final error = action == 'remove'
        ? await avatars.remove(uid)
        : await avatars.pickAndSave(uid, fromCamera: action == 'camera');
    if (!context.mounted) return;
    if (error != null) {
      showAppSnackBar(context, error, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AvatarProvider>().isBusy;
    // Fotoğrafa dokun: varsa tam ekran, yoksa değiştirme menüsü.
    // Kamera rozeti her zaman değiştirme menüsünü açar.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Semantics(
          button: true,
          label: 'Profil fotoğrafı',
          child: GestureDetector(
            onTap: busy
                ? null
                : () async {
                    final shown = await showPhotoViewer(context, uid: uid, name: name);
                    if (!shown && context.mounted) await _openSheet(context);
                  },
            child: UserAvatar(name: name, uid: uid, radius: 34),
          ),
        ),
        Positioned(
          right: -4,
          bottom: -4,
          child: Semantics(
            button: true,
            label: 'Profil fotoğrafını değiştir',
            child: GestureDetector(
              onTap: busy ? null : () => _openSheet(context),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.yellow,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                child: busy
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.ink),
                      )
                    : const Icon(Icons.photo_camera, size: 14, color: AppColors.ink),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
