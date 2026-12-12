import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_search.dart';
import '../../models/app_user.dart';
import '../../providers/admin_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/user_avatar.dart';

/// Admin: kullanıcılar. Ara, rol değiştir, askıya al / askıyı kaldır.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late final Stream<List<AppUser>> _users;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _users = context.read<AdminProvider>().watchUsers();
  }

  @override
  Widget build(BuildContext context) {
    final myUid = context.watch<SessionProvider>().uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Kullanıcılar')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Ad ya da e-posta ara',
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<AppUser>>(
                  stream: _users,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const ErrorView(message: 'Kullanıcılar yüklenemedi.');
                    }
                    if (!snapshot.hasData) return const LoadingView();
                    final users = snapshot.data!
                        .where((u) => matchesQuery('${u.displayName} ${u.email}', _query))
                        .toList();
                    if (users.isEmpty) {
                      return const EmptyState(
                        icon: Icons.person_search_outlined,
                        title: 'Kullanıcı bulunamadı',
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                      itemCount: users.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final u = users[index];
                        final isMe = u.id == myUid;
                        return ListTile(
                          leading: UserAvatar(name: u.displayName, uid: u.id),
                          title: Text(isMe ? '${u.displayName} (sen)' : u.displayName,
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(u.email),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(u.role.label),
                              if (u.isBanned)
                                Text('Askıda',
                                    style: TextStyle(
                                        color: Theme.of(context).colorScheme.error,
                                        fontWeight: FontWeight.w700)),
                            ],
                          ),
                          // Kendi rolünü/askını değiştiremez (rules da izin vermez)
                          onTap: isMe ? null : () => _showEditor(context, u),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditor(BuildContext context, AppUser user) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _UserEditor(user: user),
    );
  }
}

class _UserEditor extends StatefulWidget {
  const _UserEditor({required this.user});

  final AppUser user;

  @override
  State<_UserEditor> createState() => _UserEditorState();
}

class _UserEditorState extends State<_UserEditor> {
  late UserRole _role = widget.user.role;
  late bool _banned = widget.user.isBanned;

  Future<void> _save() async {
    final provider = context.read<AdminProvider>();
    final ok = await provider.updateUser(
      user: widget.user,
      role: _role,
      isBanned: _banned,
      adminId: context.read<SessionProvider>().uid!,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    showAppSnackBar(context,
        ok ? 'Kullanıcı güncellendi.' : (provider.errorMessage ?? 'Kaydedilemedi.'),
        isError: !ok);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = context.watch<AdminProvider>().isBusy;
    final changed = _role != widget.user.role || _banned != widget.user.isBanned;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.user.displayName, style: theme.textTheme.titleLarge),
          Text(widget.user.email, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Text('Rol', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<UserRole>(
            segments: [
              for (final r in UserRole.values)
                ButtonSegment(value: r, label: Text(r.label)),
            ],
            selected: {_role},
            onSelectionChanged: (s) => setState(() => _role = s.first),
          ),
          const SizedBox(height: AppSpacing.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Askıya al'),
            subtitle: const Text('Askıdaki kullanıcı giriş yapınca bilgilendirme '
                'ekranını görür, işlem yapamaz.'),
            value: _banned,
            onChanged: (v) => setState(() => _banned = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.push(RoutePaths.publicProfilePath(widget.user.id));
            },
            child: const Text('Profili aç'),
          ),
          PrimaryButton(
            label: 'Kaydet',
            icon: Icons.check,
            isLoading: busy,
            onPressed: changed ? _save : null,
          ),
        ],
      ),
    );
  }
}
