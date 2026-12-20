import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/category_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_exception.dart';
import '../../core/utils/validators.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/primary_button.dart';

/// Ad, şehir, hakkımda ve beceri etiketlerini günceller.
/// Beceriler katalogdan seçilir (kategori → beceri); profilde etiket olur.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _cityController;
  late final TextEditingController _bioController;
  late List<String> _skillIds;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Mevcut değerlerle doldur
    final user = context.read<SessionProvider>().appUser;
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _cityController = TextEditingController(text: user?.city ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _skillIds = [...?user?.skillIds];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      await context.read<SessionProvider>().updateProfile(
            displayName: _nameController.text,
            city: _cityController.text,
            bio: _bioController.text,
            skillIds: _skillIds,
          );
      if (!mounted) return;
      showAppSnackBar(context, 'Profil güncellendi.');
      context.pop();
    } on AppException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addSkill() async {
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _SkillPickerSheet(selected: _skillIds),
    );
    if (id != null && mounted) setState(() => _skillIds = [..._skillIds, id]);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final canAdd = _skillIds.length < AppConstants.maxProfileSkills;
    return Scaffold(
      appBar: AppBar(title: const Text('Profili düzenle')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: 'Ad Soyad',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: Validators.displayName,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _cityController,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: 'Şehir (isteğe bağlı)',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                  validator: (v) => Validators.optionalMax(v, 40),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _bioController,
                  maxLines: 4,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    labelText: 'Hakkımda (isteğe bağlı)',
                    alignLabelWithHint: true,
                    hintText: 'Neleri iyi yaparsın, neyi öğrenmek istersin?',
                  ),
                  validator: (v) => Validators.optionalMax(v, 300),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Becerilerim', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Bildiğin şeyler profilinde etiket olarak görünür. '
                  'Keşfet\'teki "Sana uygun" ilanlar bunlara göre seçilir.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final id in _skillIds)
                      InputChip(
                        label: Text(catalog.skillById(id)?.name ?? 'Kaldırılmış beceri'),
                        onDeleted: () => setState(
                            () => _skillIds = _skillIds.where((s) => s != id).toList()),
                        deleteButtonTooltipMessage: 'Kaldır',
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: const Text('Beceri ekle'),
                      onPressed: canAdd ? _addSkill : null,
                    ),
                  ],
                ),
                if (!canAdd)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      'En çok ${AppConstants.maxProfileSkills} beceri ekleyebilirsin.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Kaydet',
                  icon: Icons.check,
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Beceri seçimi: önce kategori, sonra beceri. Seçilen beceri id'si döner.
/// 'Diğer ...' becerileri ve zaten ekli olanlar listelenmez.
class _SkillPickerSheet extends StatefulWidget {
  const _SkillPickerSheet({required this.selected});

  final List<String> selected;

  @override
  State<_SkillPickerSheet> createState() => _SkillPickerSheetState();
}

class _SkillPickerSheetState extends State<_SkillPickerSheet> {
  String? _categoryId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final category = _categoryId == null ? null : catalog.categoryById(_categoryId!);

    final List<Widget> tiles;
    if (category == null) {
      tiles = [
        for (final c in catalog.activeCategories)
          ListTile(
            leading: Icon(CategoryIcons.of(c.icon)),
            title: Text(c.name),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => setState(() => _categoryId = c.id),
          ),
      ];
    } else {
      final skills = catalog
          .skillsOf(category.id)
          .where((s) => !s.name.startsWith('Diğer') && !widget.selected.contains(s.id))
          .toList();
      tiles = [
        ListTile(
          leading: const Icon(Icons.arrow_back),
          title: Text(category.name,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          onTap: () => setState(() => _categoryId = null),
        ),
        if (skills.isEmpty)
          const ListTile(title: Text('Bu kategorideki becerilerin hepsi ekli.')),
        for (final s in skills)
          ListTile(
            title: Text(s.name),
            trailing: const Icon(Icons.add),
            onTap: () => Navigator.of(context).pop(s.id),
          ),
      ];
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
              child: Text(
                category == null ? 'Kategori seç' : 'Beceri seç',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Flexible(child: ListView(shrinkWrap: true, children: tiles)),
          ],
        ),
      ),
    );
  }
}
