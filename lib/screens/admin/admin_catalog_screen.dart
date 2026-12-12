import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../models/skill.dart';
import '../../models/skill_category.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

/// Admin: kategori ve beceri ekle / düzenle / aktif-pasif. Silme yok (pasif yapılır).
class AdminCatalogScreen extends StatelessWidget {
  const AdminCatalogScreen({super.key});

  /// Geniş kataloğu mevcut kayıtların üstüne ekler (silmeden).
  Future<void> _upgrade(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Kataloğu güncelle',
      message: 'Yeni kategoriler ve beceriler eklenir, eski adlar yenilenir, '
          'listede olmayan eski kategoriler pasif olur. Hiçbir kayıt silinmez.',
      confirmLabel: 'Güncelle',
    );
    if (!ok || !context.mounted) return;
    final catalog = context.read<CatalogProvider>();
    final result = await catalog.upgradeCatalog(context.read<SessionProvider>().uid!);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      result == null
          ? (catalog.errorMessage ?? 'Güncellenemedi.')
          : 'Katalog güncellendi: ${result.$1} yeni kategori, ${result.$2} yeni beceri.',
      isError: result == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Katalog yönetimi'),
          actions: [
            IconButton(
              tooltip: 'Kataloğu güncelle',
              icon: const Icon(Icons.sync),
              onPressed: () => _upgrade(context),
            ),
          ],
          bottom: const TabBar(
            tabs: [Tab(text: 'Kategoriler'), Tab(text: 'Beceriler')],
          ),
        ),
        body: const TabBarView(
          children: [_CategoriesTab(), _SkillsTab()],
        ),
      ),
    );
  }
}

// ---------------- Kategoriler ----------------

class _CategoriesTab extends StatelessWidget {
  const _CategoriesTab();

  Future<void> _seed(BuildContext context) async {
    final catalog = context.read<CatalogProvider>();
    final uid = context.read<SessionProvider>().uid!;
    final ok = await catalog.seedDefaults(uid);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      ok ? 'Örnek katalog yüklendi.' : (catalog.errorMessage ?? 'Yüklenemedi.'),
      isError: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    if (catalog.isLoading) return const LoadingView();
    if (catalog.errorMessage != null && catalog.categories.isEmpty) {
      return ErrorView(message: catalog.errorMessage!);
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_category',
        onPressed: () => showCategoryDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Kategori'),
      ),
      body: catalog.categories.isEmpty
          ? EmptyState(
              icon: Icons.category_outlined,
              title: 'Henüz kategori yok',
              message: 'Tek tek ekleyebilir ya da 8 kategori ve 25 beceriden '
                  'oluşan örnek kataloğu yükleyebilirsin.',
              action: FilledButton.icon(
                onPressed: catalog.isBusy ? null : () => _seed(context),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('Örnek kataloğu yükle'),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
                  itemCount: catalog.categories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final c = catalog.categories[index];
                    final skillCount =
                        catalog.skillsOf(c.id, onlyActive: false).length;
                    return Card(
                      child: ListTile(
                        leading: Icon(CategoryIcons.of(c.icon)),
                        title: Text(c.name),
                        subtitle: Text(
                            'Sıra ${c.order} · $skillCount beceri'
                            '${c.isActive ? '' : ' · Pasif'}'),
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () => showCategoryDialog(context, category: c),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}

/// Kategori ekle/düzenle penceresi.
Future<void> showCategoryDialog(BuildContext context, {SkillCategory? category}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _CategoryDialog(category: category),
  );
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.category});

  final SkillCategory? category;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _order;
  late String _icon;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final c = widget.category;
    final nextOrder = context.read<CatalogProvider>().categories.length + 1;
    _name = TextEditingController(text: c?.name ?? '');
    _order = TextEditingController(text: '${c?.order ?? nextOrder}');
    _icon = c?.icon ?? 'other';
    _isActive = c?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _order.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final catalog = context.read<CatalogProvider>();
    final name = _name.text.trim();
    // Aynı isimde başka kategori olmasın
    final duplicate = catalog.categories.any((c) =>
        c.id != widget.category?.id &&
        c.name.toLowerCase() == name.toLowerCase());
    if (duplicate) {
      showAppSnackBar(context, 'Bu isimde bir kategori zaten var.', isError: true);
      return;
    }
    final ok = await catalog.saveCategory(
      id: widget.category?.id,
      name: name,
      icon: _icon,
      order: int.parse(_order.text.trim()),
      isActive: _isActive,
      actorId: context.read<SessionProvider>().uid!,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      showAppSnackBar(context, catalog.errorMessage ?? 'Kaydedilemedi.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<CatalogProvider>().isBusy;
    return AlertDialog(
      title: Text(widget.category == null ? 'Yeni kategori' : 'Kategoriyi düzenle'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'Ad'),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 2 ? 'En az 2 karakter' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: _icon,
                decoration: const InputDecoration(labelText: 'İkon'),
                items: [
                  for (final e in CategoryIcons.icons.entries)
                    DropdownMenuItem(
                      value: e.key,
                      child: Row(
                        children: [
                          Icon(e.value, size: 20),
                          const SizedBox(width: AppSpacing.sm),
                          Text(CategoryIcons.labels[e.key] ?? e.key),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _icon = v ?? 'other'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _order,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Sıra'),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n < 0 || n > 999) return '0–999 arası sayı';
                  return null;
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aktif'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
          onPressed: busy ? null : _save,
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}

// ---------------- Beceriler ----------------

class _SkillsTab extends StatefulWidget {
  const _SkillsTab();

  @override
  State<_SkillsTab> createState() => _SkillsTabState();
}

class _SkillsTabState extends State<_SkillsTab> {
  String? _categoryId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    if (catalog.isLoading) return const LoadingView();
    if (catalog.categories.isEmpty) {
      return const EmptyState(
        icon: Icons.psychology_outlined,
        title: 'Önce kategori ekle',
        message: 'Beceriler bir kategoriye bağlıdır.',
      );
    }
    // İlk açılışta ilk kategori seçili
    final categoryId = _categoryId ?? catalog.categories.first.id;
    final skills = catalog.skillsOf(categoryId, onlyActive: false);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_skill',
        onPressed: () => _openDialog(context, categoryId: categoryId),
        icon: const Icon(Icons.add),
        label: const Text('Beceri'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: DropdownButtonFormField<String>(
                  initialValue: categoryId,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    for (final c in catalog.categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
              ),
              Expanded(
                child: skills.isEmpty
                    ? const EmptyState(
                        icon: Icons.psychology_outlined,
                        title: 'Bu kategoride beceri yok',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md, 0, AppSpacing.md, 96),
                        itemCount: skills.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final s = skills[index];
                          return Card(
                            child: ListTile(
                              title: Text(s.name),
                              subtitle: s.isActive ? null : const Text('Pasif'),
                              trailing: const Icon(Icons.edit_outlined),
                              onTap: () => _openDialog(context,
                                  categoryId: s.categoryId, skill: s),
                            ),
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

  Future<void> _openDialog(BuildContext context,
      {required String categoryId, Skill? skill}) {
    return showDialog<void>(
      context: context,
      builder: (_) => _SkillDialog(categoryId: categoryId, skill: skill),
    );
  }
}

class _SkillDialog extends StatefulWidget {
  const _SkillDialog({required this.categoryId, this.skill});

  final String categoryId;
  final Skill? skill;

  @override
  State<_SkillDialog> createState() => _SkillDialogState();
}

class _SkillDialogState extends State<_SkillDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late String _categoryId;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.skill?.name ?? '');
    _categoryId = widget.skill?.categoryId ?? widget.categoryId;
    _isActive = widget.skill?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final catalog = context.read<CatalogProvider>();
    final name = _name.text.trim();
    final duplicate = catalog.skillsOf(_categoryId, onlyActive: false).any((s) =>
        s.id != widget.skill?.id && s.name.toLowerCase() == name.toLowerCase());
    if (duplicate) {
      showAppSnackBar(context, 'Bu kategoride aynı isimde beceri var.', isError: true);
      return;
    }
    final ok = await catalog.saveSkill(
      id: widget.skill?.id,
      name: name,
      categoryId: _categoryId,
      isActive: _isActive,
      actorId: context.read<SessionProvider>().uid!,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      showAppSnackBar(context, catalog.errorMessage ?? 'Kaydedilemedi.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    return AlertDialog(
      title: Text(widget.skill == null ? 'Yeni beceri' : 'Beceriyi düzenle'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'Ad'),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 2 ? 'En az 2 karakter' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final c in catalog.categories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _categoryId = v ?? _categoryId),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aktif'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
          onPressed: catalog.isBusy ? null : _save,
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}
