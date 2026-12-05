import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/app_user.dart';
import '../../models/service_offer.dart';
import '../../models/user_skill.dart';
import '../../providers/service_offer_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/user_skill_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/level_chip.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/service_card.dart';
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

  @override
  void initState() {
    super.initState();
    // Tek seferlik okuma: servis doğrudan kullanılabilir (rule.txt A5)
    _userFuture = context.read<UserService>().fetchUser(widget.uid);
    _skills = context.read<UserSkillProvider>().watchSkillsOf(widget.uid);
    _services = context.read<ServiceOfferProvider>().watchServicesOf(widget.uid);
  }

  void _retry() {
    setState(() {
      _userFuture = context.read<UserService>().fetchUser(widget.uid);
    });
  }

  void _request(ServiceOffer service) {
    // Doğrudan talep (direct bid) Aşama 5'te bağlanır
    showAppSnackBar(context,
        '"${service.title}" için krediyle talep Aşama 5\'te açılacak.');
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
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  _Header(user: user),
                  const SizedBox(height: AppSpacing.lg),
                  const _SectionTitle('Beceriler'),
                  _SkillsSection(stream: _skills),
                  const SizedBox(height: AppSpacing.lg),
                  const _SectionTitle('Sunduğu hizmetler'),
                  _ServicesSection(
                    stream: _services,
                    isMe: isMe,
                    onRequest: _request,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      children: [
        UserAvatar(name: user.displayName, radius: 40),
        const SizedBox(height: AppSpacing.sm),
        Text(
          user.displayName,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
        if (user.city.isNotEmpty)
          Text(user.city, style: muted, textAlign: TextAlign.center),
        Text('Üyelik: ${formatDate(user.createdAt)}', style: muted),
        if (user.bio.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(user.bio, textAlign: TextAlign.center),
        ],
      ],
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
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final s in skills)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.skillName),
                    const SizedBox(width: AppSpacing.sm),
                    LevelChip(level: s.level),
                  ],
                ),
              ),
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
  });

  final Stream<List<ServiceOffer>> stream;
  final bool isMe;
  final ValueChanged<ServiceOffer> onRequest;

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
                    : FilledButton.icon(
                        onPressed: () => onRequest(s),
                        icon: const Icon(Icons.toll_rounded),
                        label: Text('Krediyle talep et (${s.credits} kredi)'),
                      ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        );
      },
    );
  }
}
