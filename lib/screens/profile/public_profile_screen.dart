import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/app_user.dart';
import '../../models/listing.dart';
import '../../models/review.dart';
import '../../models/service_offer.dart';
import '../../models/user_skill.dart';
import '../../providers/bid_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/listing_provider.dart';
import '../../providers/review_provider.dart';
import '../../providers/service_offer_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/user_skill_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/credit_offer_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/level_chip.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/neo_box.dart';
import '../../widgets/report_sheet.dart';
import '../../widgets/review_list.dart';
import '../../widgets/section_title.dart';
import '../../widgets/service_card.dart';
import '../../widgets/tag_chip.dart';
import '../../widgets/user_avatar.dart';

/// Başka bir kullanıcının (veya kendimin) herkese açık profili.
class PublicProfileScreen extends StatefulWidget {
  const PublicProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  late Future<AppUser?> _userFuture;
  late final Stream<List<UserSkill>> _skills;
  late final Stream<List<ServiceOffer>> _services;
  late final Stream<List<Review>> _reviews;
  late final Stream<List<Listing>> _listings;

  @override
  void initState() {
    super.initState();
    // Tek seferlik okuma: servis doğrudan kullanılabilir (rule.txt A5)
    _userFuture = context.read<UserService>().fetchUser(widget.uid);
    _skills = context.read<UserSkillProvider>().watchSkillsOf(widget.uid);
    _services = context.read<ServiceOfferProvider>().watchServicesOf(widget.uid);
    _reviews = context.read<ReviewProvider>().watchReviewsOf(widget.uid);
    _listings = context.read<ListingProvider>().watchPublicListingsOf(widget.uid);
  }

  void _retry() {
    setState(() {
      _userFuture = context.read<UserService>().fetchUser(widget.uid);
    });
  }

  /// Doğrudan talep: hizmeti krediyle iste. Bakiye yeterli olmalı.
  Future<void> _request(ServiceOffer service) async {
    final session = context.read<SessionProvider>();
    final balance = context.read<WalletProvider>().wallet?.balance ?? 0;
    final provider = context.read<BidProvider>();
    if (balance < 1) {
      showAppSnackBar(context, 'Kullanılabilir kredin yok.', isError: true);
      return;
    }
    final ok = await showCreditOfferSheet(
      context,
      title: 'Krediyle talep et',
      subtitle: '"${service.title}" için ${service.ownerName} '
          '${service.credits} kredi istiyor. Kullanılabilir kredin: $balance.',
      submitLabel: 'Talebi gönder',
      initialCredits: service.credits,
      maxCredits: balance.clamp(1, AppConstants.maxCredits),
      messageHint: 'Ne zaman, online mı yüz yüze mi?',
      onSubmit: (credits, message) => provider.placeDirectRequest(
        service: service,
        requesterId: session.uid!,
        requesterName: session.appUser?.displayName ?? '',
        credits: credits,
        message: message,
      ),
    );
    if (ok && mounted) {
      showAppSnackBar(context, 'Talebin gönderildi. Teklifler > Gönderdiklerim\'de.');
    }
  }

  /// Hizmet sahibiyle sohbet aç (yoksa oluşturulur).
  Future<void> _message(ServiceOffer service) async {
    final session = context.read<SessionProvider>();
    final chats = context.read<ChatProvider>();
    final id = await chats.open(
      myUid: session.uid!,
      myName: session.appUser?.displayName ?? '',
      otherUid: service.ownerId,
      otherName: service.ownerName,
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
      appBar: AppBar(title: Text(isMe ? 'Herkese açık profilim' : 'Profil')),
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
                  const SizedBox(height: AppSpacing.lg),
                  // Takas mantığı: önce verebildikleri, sonra aradıkları
                  SectionTitle(
                    title: isMe ? 'Verebildiklerim' : 'Verebildikleri',
                    icon: Icons.sell_outlined,
                  ),
                  _SkillsSection(stream: _skills),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionTitle(
                    title: 'Sunduğu hizmetler',
                    icon: Icons.volunteer_activism_outlined,
                  ),
                  _ServicesSection(
                    stream: _services,
                    isMe: isMe,
                    onRequest: _request,
                    onMessage: _message,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SectionTitle(
                    title: isMe ? 'Aradıklarım' : 'Aradıkları',
                    icon: Icons.search,
                  ),
                  StreamBuilder<List<Listing>>(
                    stream: _listings,
                    builder: (context, snap) {
                      if (snap.hasError) {
                        return const ErrorView(message: 'İlanlar yüklenemedi.');
                      }
                      if (!snap.hasData) return const LoadingView();
                      final listings = snap.data!;
                      if (listings.isEmpty) {
                        return EmptyState(
                          icon: Icons.search_off_rounded,
                          title: isMe ? 'Açık ilanın yok' : 'Açık ilanı yok',
                          message: 'Açık ilanlar, öğrenmek ya da yaptırmak istenenleri gösterir.',
                        );
                      }
                      return Column(
                        children: [
                          for (final l in listings) ...[
                            ListingCard(
                              listing: l,
                              isMine: isMe,
                              onTap: () => context.push(RoutePaths.listingDetailPath(l.id)),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionTitle(
                    title: 'Değerlendirmeler',
                    icon: Icons.star_outline_rounded,
                  ),
                  StreamBuilder<List<Review>>(
                    stream: _reviews,
                    builder: (context, snap) {
                      if (snap.hasError) {
                        return const ErrorView(message: 'Değerlendirmeler yüklenemedi.');
                      }
                      if (!snap.hasData) return const LoadingView();
                      final reviews = snap.data!;
                      final summary = RatingSummary.of(reviews);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (summary.count > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: Row(
                                children: [
                                  StarRow(rating: summary.average, size: 22),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    '${summary.average.toStringAsFixed(1)} '
                                    '(${summary.count} değerlendirme)',
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ReviewList(reviews: reviews),
                        ],
                      );
                    },
                  ),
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
          UserAvatar(name: user.displayName, uid: user.id, radius: 52),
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

class _SkillsSection extends StatelessWidget {
  const _SkillsSection({required this.stream});

  final Stream<List<UserSkill>> stream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UserSkill>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('Beceriler yüklenemedi.');
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final skills = snapshot.data!;
        if (skills.isEmpty) return const Text('Henüz beceri eklenmemiş.');
        // Gri hap etiketler + seviye rozeti
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final s in skills)
              TagChip(label: s.skillName, trailing: LevelChip(level: s.level)),
          ],
        );
      },
    );
  }
}

class _ServicesSection extends StatelessWidget {
  const _ServicesSection({
    required this.stream,
    required this.isMe,
    required this.onRequest,
    required this.onMessage,
  });

  final Stream<List<ServiceOffer>> stream;
  final bool isMe;
  final ValueChanged<ServiceOffer> onRequest;
  final ValueChanged<ServiceOffer> onMessage;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ServiceOffer>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('Hizmetler yüklenemedi.');
        if (!snapshot.hasData) return const LinearProgressIndicator();
        // Pasif hizmetler başkalarına gösterilmez
        final services = snapshot.data!.where((s) => s.isActive).toList();
        if (services.isEmpty) return const Text('Şu an sunduğu bir hizmet yok.');
        return Column(
          children: [
            for (final s in services) ...[
              ServiceCard(
                service: s,
                footer: isMe
                    ? null
                    : Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              // Row içinde: sonsuz genişlik olmasın (E7)
                              style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 52)),
                              onPressed: () => onMessage(s),
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: const Text('Mesaj'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 52)),
                              onPressed: () => onRequest(s),
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('Krediyle talep et'),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.md - 4),
            ],
          ],
        );
      },
    );
  }
}
