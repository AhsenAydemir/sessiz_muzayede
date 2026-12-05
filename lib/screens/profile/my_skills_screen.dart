import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_skill.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/user_skill_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/level_chip.dart';
import '../../widgets/loading_view.dart';

/// Becerilerim: ekle (alt sayfa), seviye değiştir, sil.
class MySkillsScreen extends StatefulWidget {
  const MySkillsScreen({super.key});

  @override
  State<MySkillsScreen> createState() => _MySkillsScreenState();
}

class _MySkillsScreenState extends State<MySkillsScreen> {
  late final Stream<List<UserSkill>> _stream;

  @override
  void initState() {
    super.initState();
    // Stream build içinde değil, burada bir kez oluşturulur
    final uid = context.read<SessionProvider>().uid ?? '';
    _stream = context.read<UserSkillProvider>().watchSkillsOf(uid);
  }

  Future<void> _openAddSheet(List<UserSkill> current) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddSkillSheet(
        ownedSkillIds: current.map((s) => s.skillId).toSet(),
      ),
    );
  }

  Future<void> _remove(UserSkill skill) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Beceriyi sil',
      message: '"${skill.skillName}" becerilerinden kaldırılsın mı?',
      confirmLabel: 'Sil',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final provider = context.read<UserSkillProvider>();
    final done = await provider.remove(skill.id);
    if (!mounted) return;
    showAppSnackBar(
      context,
      done ? 'Beceri silindi.' : (provider.errorMessage ?? 'Silinemedi.'),
      isError: !done,
    );
  }

  Future<void> _changeLevel(UserSkill skill, int level) async {
    final provider = context.read<UserSkillProvider>();
    final done = await provider.updateLevel(skill.id, level);
    if (!done && mounted) {
      showAppSnackBar(context, provider.errorMessage ?? 'Güncellenemedi.',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UserSkill>>(
      stream: _stream,
      builder: (context, snapshot) {
        final skills = snapshot.data ?? const <UserSkill>[];
        return Scaffold(
          appBar: AppBar(title: const Text('Becerilerim')),
          floatingActionButton: snapshot.hasData
              ? FloatingActionButton.extended(
                  onPressed: () => _openAddSheet(skills),
                  icon: const Icon(Icons.add),
                  label: const Text('Beceri ekle'),
                )
              : null,
          body: _buildBody(snapshot, skills),
        );
      },
    );
  }

  Widget _buildBody(AsyncSnapshot<List<UserSkill>> snapshot, List<UserSkill> skills) {
    if (snapshot.hasError) {
      return const ErrorView(message: 'Beceriler yüklenemedi.');
    }
    if (!snapshot.hasData) return const LoadingView();
    if (skills.isEmpty) {
      return const EmptyState(
        icon: Icons.psychology_outlined,
        title: 'Henüz beceri eklemedin',
        message: 'Neleri iyi yaptığını ekle; profilinde görünsün, '
            'ilanlara teklif verirken işine yarasın.',
      );
    }
    final catalog = context.watch<CatalogProvider>();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
          itemCount: skills.length,
          separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final skill = skills[index];
            final category = catalog.categoryById(skill.categoryId);
            return Card(
              child: ListTile(
                leading: Icon(CategoryIcons.of(category?.icon ?? 'other')),
                title: Text(skill.skillName),
                subtitle: Text(category?.name ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PopupMenuButton<int>(
                      tooltip: 'Seviyeyi değiştir',
                      onSelected: (level) => _changeLevel(skill, level),
                      itemBuilder: (_) => [
                        for (final entry in UserSkill.levelLabels.entries)
                          PopupMenuItem(value: entry.key, child: Text(entry.value)),
                      ],
                      child: LevelChip(level: skill.level),
                    ),
                    IconButton(
                      tooltip: 'Sil',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _remove(skill),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Alt sayfa: kategori → beceri → seviye seç, ekle.
class _AddSkillSheet extends StatefulWidget {
  const _AddSkillSheet({required this.ownedSkillIds});

  final Set<String> ownedSkillIds;

  @override
  State<_AddSkillSheet> createState() => _AddSkillSheetState();
}

class _AddSkillSheetState extends State<_AddSkillSheet> {
  String? _categoryId;
  String? _skillId;
  int _level = 2;

  Future<void> _save() async {
    final skill =
        _skillId == null ? null : context.read<CatalogProvider>().skillById(_skillId!);
    final uid = context.read<SessionProvider>().uid;
    if (skill == null || uid == null) return;
    final provider = context.read<UserSkillProvider>();
    final ok = await provider.add(uid, skill, _level);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      showAppSnackBar(context, provider.errorMessage ?? 'Eklenemedi.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final busy = context.watch<UserSkillProvider>().isBusy;
    // Zaten eklenmiş beceriler listede çıkmaz
    final skills = catalog
        .skillsOf(_categoryId)
        .where((s) => !widget.ownedSkillIds.contains(s.id))
        .toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Beceri ekle', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (catalog.activeCategories.isEmpty)
            const Text('Henüz kategori yok. Admin panelinden katalog eklenmeli.')
          else ...[
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                for (final c in catalog.activeCategories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() {
                _categoryId = v;
                _skillId = null;
              }),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              key: ValueKey(_categoryId),
              initialValue: _skillId,
              decoration: const InputDecoration(labelText: 'Beceri'),
              items: [
                for (final s in skills)
                  DropdownMenuItem(value: s.id, child: Text(s.name)),
              ],
              onChanged: _categoryId == null
                  ? null
                  : (v) => setState(() => _skillId = v),
            ),
            if (_categoryId != null && skills.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: Text('Bu kategorideki tüm becerileri zaten eklemişsin.'),
              ),
            const SizedBox(height: AppSpacing.md),
            const Text('Seviye'),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<int>(
              segments: [
                for (final entry in UserSkill.levelLabels.entries)
                  ButtonSegment(value: entry.key, label: Text(entry.value)),
              ],
              selected: {_level},
              onSelectionChanged: (s) => setState(() => _level = s.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: (_skillId == null || busy) ? null : _save,
              child: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Text('Ekle'),
            ),
          ],
        ],
      ),
    );
  }
}
