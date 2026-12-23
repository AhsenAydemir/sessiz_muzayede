import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/app_user.dart';
import '../../providers/chat_provider.dart';
import '../../providers/session_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/neo_box.dart';
import '../../widgets/photo_viewer.dart';
import '../../widgets/profile_sections.dart';
import '../../widgets/report_sheet.dart';
import '../../widgets/section_title.dart';
import '../../widgets/user_avatar.dart';

/// Başka bir kullanıcının profili (ilan, sohbet veya yorumdan açılır).
/// Kendi profilim Profil sekmesindedir; aynı bölümleri kullanır.
class PublicProfileScreen extends StatefulWidget {
  const PublicProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  late Future<AppUser?> _userFuture;

  @override
  void initState() {
    super.initState();
    // Tek seferlik okuma: servis doğrudan kullanılabilir (rule.txt A5)
    _userFuture = context.read<UserService>().fetchUser(widget.uid);
  }

  void _retry() {
    setState(() {
      _userFuture = context.read<UserService>().fetchUser(widget.uid);
    });
  }

  /// Bu kullanıcıyla sohbet aç (yoksa oluşturulur).
  Future<void> _message(AppUser user) async {
    final session = context.read<SessionProvider>();
    final chats = context.read<ChatProvider>();
    final id = await chats.open(
      myUid: session.uid!,
      myName: session.appUser?.displayName ?? '',
      otherUid: user.id,
      otherName: user.displayName,
    );
    if (!mounted) return;
    if (id == null) {
      showAppSnackBar(context, chats.errorMessage ?? 'Sohbet açılamadı.',
          isError: true);
      return;
    }
    context.push(RoutePaths.chatPath(id));
  }

  @override
  Widget build(BuildContext context) {
    final isMe = context.watch<SessionProvider>().uid == widget.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: FutureBuilder<AppUser?>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(message: '${snapshot.error}', onRetry: _retry);
          }
          final user = snapshot.data;
          if (user == null) {
            return const EmptyState(
              icon: Icons.person_off_outlined,
              title: 'Kullanıcı bulunamadı',
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
                children: [
                  _Header(user: user),
                  if (!isMe) ...[
                    const SizedBox(height: AppSpacing.md),
                    FilledButton.icon(
                      onPressed: () => _message(user),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Mesaj gönder'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  SectionTitle(
                    title: isMe ? 'İlanlarım' : 'İlanları',
                    icon: Icons.campaign_outlined,
                  ),
                  ProfileListingsSection(uid: widget.uid, isMe: isMe),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionTitle(
                    title: 'Değerlendirmeler',
                    icon: Icons.star_outline_rounded,
                  ),
                  ProfileReviewsSection(uid: widget.uid),
                  if (!isMe) ...[
                    const SizedBox(height: AppSpacing.md),
                    Align(
                      child: TextButton.icon(
                        onPressed: () => showReportSheet(
                          context,
                          targetType: ReportTarget.user,
                          targetId: user.id,
                          targetTitle: user.displayName,
                        ),
                        icon: const Icon(Icons.flag_outlined, size: 18),
                        label: const Text('Kullanıcıyı şikâyet et'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Renk geçişli üst alan: büyük avatar, ad, şehir, üyelik, hakkında.
class _Header extends StatelessWidget {
  const _Header({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const muted = AppColors.ink;

    return NeoBox(
      color: AppColors.blue,
      shadow: 5,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        children: [
          // Dokununca fotoğraf tam ekran (fotoğraf yoksa bir şey olmaz)
          GestureDetector(
            onTap: () => showPhotoViewer(context, uid: user.id, name: user.displayName),
            child: UserAvatar(name: user.displayName, uid: user.id, radius: 52),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  user.displayName,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(color: AppColors.ink),
                  textAlign: TextAlign.center,
                ),
              ),
              if (user.role != UserRole.user) ...[
                const SizedBox(width: 6),
                const Icon(Icons.verified_rounded, color: AppColors.ink),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.md,
            children: [
              if (user.city.isNotEmpty)
                Text(user.city, style: const TextStyle(color: muted)),
              Text('${formatDate(user.createdAt)} tarihinden beri üye',
                  style: const TextStyle(color: muted)),
            ],
          ),

          if (user.bio.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              user.bio,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(height: 1.45, color: AppColors.ink),
            ),
          ],
        ],
      ),
    );
  }
}
