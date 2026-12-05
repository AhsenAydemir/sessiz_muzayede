import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../models/service_offer.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/service_offer_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';

/// Hizmet oluştur (serviceId null) veya düzenle.
class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, this.serviceId});

  final String? serviceId;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _categoryId;
  String? _skillId;
  int _credits = 1;
  bool _isActive = true;

  late bool _loading;
  String? _loadError;

  bool get _isEdit => widget.serviceId != null;

  @override
  void initState() {
    super.initState();
    _loading = _isEdit;
    if (_isEdit) _load();
  }

  // Düzenleme modunda mevcut hizmeti doldur
  Future<void> _load() async {
    try {
      final service =
          await context.read<ServiceOfferProvider>().fetch(widget.serviceId!);
      if (!mounted) return;
      final uid = context.read<SessionProvider>().uid;
      if (service == null || service.ownerId != uid) {
        setState(() => _loadError = 'Hizmet bulunamadı.');
      } else {
        _fill(service);
      }
    } catch (e) {
      if (mounted) setState(() => _loadError = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _fill(ServiceOffer s) {
    _titleController.text = s.title;
    _descriptionController.text = s.description;
    _categoryId = s.categoryId;
    _skillId = s.skillId;
    _credits = s.credits;
    _isActive = s.isActive;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final session = context.read<SessionProvider>();
    final provider = context.read<ServiceOfferProvider>();
    final ownerName = session.appUser?.displayName ?? '';

    final ok = _isEdit
        ? await provider.update(
            id: widget.serviceId!,
            ownerName: ownerName,
            title: _titleController.text,
            description: _descriptionController.text,
            categoryId: _categoryId!,
            skillId: _skillId!,
            credits: _credits,
            isActive: _isActive,
          )
        : await provider.create(
            ownerId: session.uid!,
            ownerName: ownerName,
            title: _titleController.text,
            description: _descriptionController.text,
            categoryId: _categoryId!,
            skillId: _skillId!,
            credits: _credits,
          );
    if (!mounted) return;
    if (ok) {
      showAppSnackBar(context, _isEdit ? 'Hizmet güncellendi.' : 'Hizmet eklendi.');
      context.pop();
    } else {
      showAppSnackBar(context, provider.errorMessage ?? 'Kaydedilemedi.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEdit ? 'Hizmeti düzenle' : 'Yeni hizmet';
    Widget body;
    if (_loading) {
      body = const LoadingView();
    } else if (_loadError != null) {
      body = ErrorView(message: _loadError!);
    } else {
      body = _buildForm(context);
    }
    return Scaffold(appBar: AppBar(title: Text(title)), body: body);
  }

  Widget _buildForm(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final busy = context.watch<ServiceOfferProvider>().isBusy;
    final skills = catalog.skillsOf(_categoryId);
    // Pasife alınmış eski beceri seçiliyse listede kalsın
    final selectedSkill = _skillId == null ? null : catalog.skillById(_skillId!);
    if (selectedSkill != null && !skills.any((s) => s.id == selectedSkill.id)) {
      skills.add(selectedSkill);
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              TextFormField(
                controller: _titleController,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: 'Başlık',
                  hintText: 'Örn. Flutter ile ilk uygulamanı birlikte yapalım',
                ),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.length < 5) return 'En az 5 karakter';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  alignLabelWithHint: true,
                  hintText: 'Neyi, nasıl yapacağını kısaca anlat.',
                ),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.length < 10) return 'En az 10 karakter';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final c in catalog.activeCategories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                  // Pasif kategoriye bağlı eski hizmet düzenlenirken
                  if (_categoryId != null &&
                      !catalog.activeCategories.any((c) => c.id == _categoryId) &&
                      catalog.categoryById(_categoryId!) != null)
                    DropdownMenuItem(
                      value: _categoryId,
                      child: Text(catalog.categoryById(_categoryId!)!.name),
                    ),
                ],
                validator: (v) => v == null ? 'Kategori seç' : null,
                onChanged: (v) => setState(() {
                  _categoryId = v;
                  _skillId = null;
                }),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                key: ValueKey('skill_$_categoryId'),
                initialValue: _skillId,
                decoration: const InputDecoration(labelText: 'Beceri'),
                items: [
                  for (final s in skills)
                    DropdownMenuItem(value: s.id, child: Text(s.name)),
                ],
                validator: (v) => v == null ? 'Beceri seç' : null,
                onChanged: _categoryId == null
                    ? null
                    : (v) => setState(() => _skillId = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              _CreditStepper(
                value: _credits,
                onChanged: (v) => setState(() => _credits = v),
              ),
              if (_isEdit) ...[
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aktif'),
                  subtitle: const Text('Kapalıysa profilinde görünmez'),
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: _isEdit ? 'Kaydet' : 'Hizmeti ekle',
                icon: Icons.check,
                isLoading: busy,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// - / + ile 1–40 arası kredi (saat) seçimi.
class _CreditStepper extends StatelessWidget {
  const _CreditStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Süre / ücret', style: theme.textTheme.titleSmall),
              Text(
                '1 kredi = 1 saat',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: 'Azalt',
          onPressed: value > AppConstants.minCredits
              ? () => onChanged(value - 1)
              : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 88,
          child: Text(
            '$value kredi',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton.outlined(
          tooltip: 'Artır',
          onPressed: value < AppConstants.maxCredits
              ? () => onChanged(value + 1)
              : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
