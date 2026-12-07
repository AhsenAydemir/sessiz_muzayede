import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/listing.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/listing_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';

/// İlan aç (listingId null) ya da açık ilanı düzenle.
class ListingFormScreen extends StatefulWidget {
  const ListingFormScreen({super.key, this.listingId});

  final String? listingId;

  @override
  State<ListingFormScreen> createState() => _ListingFormScreenState();
}

class _ListingFormScreenState extends State<ListingFormScreen> {
  // Seçilebilir yayın süreleri (gün)
  static const List<int> _durations = [1, 3, 7, 14, 30];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _categoryId;
  String? _skillId;
  int _maxCredits = 2;
  // Yeni ilanda 7 gün; düzenlemede null = bitiş tarihine dokunma
  int? _durationDays = 7;
  DateTime? _currentExpiresAt;

  late bool _loading;
  String? _loadError;

  bool get _isEdit => widget.listingId != null;

  @override
  void initState() {
    super.initState();
    _loading = _isEdit;
    if (_isEdit) {
      _durationDays = null;
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final listing =
          await context.read<ListingProvider>().watchListing(widget.listingId!).first;
      if (!mounted) return;
      final uid = context.read<SessionProvider>().uid;
      if (listing == null || listing.ownerId != uid) {
        setState(() => _loadError = 'İlan bulunamadı.');
      } else if (listing.status != ListingStatus.open || listing.isPastDeadline) {
        setState(() => _loadError = 'Sadece açık ilanlar düzenlenebilir.');
      } else {
        _fill(listing);
      }
    } catch (e) {
      if (mounted) setState(() => _loadError = 'İlan yüklenemedi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _fill(Listing l) {
    _titleController.text = l.title;
    _descriptionController.text = l.description;
    _categoryId = l.categoryId;
    _skillId = l.skillId;
    _maxCredits = l.maxCredits;
    _currentExpiresAt = l.expiresAt;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  DateTime get _expiresAt => _durationDays == null
      ? _currentExpiresAt!
      : DateTime.now().add(Duration(days: _durationDays!));

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final session = context.read<SessionProvider>();
    final provider = context.read<ListingProvider>();
    final ownerName = session.appUser?.displayName ?? '';

    if (_isEdit) {
      final ok = await provider.update(
        id: widget.listingId!,
        ownerName: ownerName,
        title: _titleController.text,
        description: _descriptionController.text,
        categoryId: _categoryId!,
        skillId: _skillId!,
        maxCredits: _maxCredits,
        expiresAt: _expiresAt,
      );
      if (!mounted) return;
      if (ok) {
        showAppSnackBar(context, 'İlan güncellendi.');
        context.pop();
      } else {
        showAppSnackBar(context, provider.errorMessage ?? 'Kaydedilemedi.', isError: true);
      }
      return;
    }

    final id = await provider.create(
      ownerId: session.uid!,
      ownerName: ownerName,
      title: _titleController.text,
      description: _descriptionController.text,
      categoryId: _categoryId!,
      skillId: _skillId!,
      maxCredits: _maxCredits,
      expiresAt: _expiresAt,
    );
    if (!mounted) return;
    if (id != null) {
      showAppSnackBar(context, 'İlan yayınlandı.');
      // Formu kapatıp yeni ilanın detayına git
      context.pushReplacement(RoutePaths.listingDetailPath(id));
    } else {
      showAppSnackBar(context, provider.errorMessage ?? 'Yayınlanamadı.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loading) {
      body = const LoadingView();
    } else if (_loadError != null) {
      body = ErrorView(message: _loadError!);
    } else {
      body = _buildForm(context);
    }
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'İlanı düzenle' : 'İlan ver')),
      body: body,
    );
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = context.watch<CatalogProvider>();
    final busy = context.watch<ListingProvider>().isBusy;
    final skills = catalog.skillsOf(_categoryId);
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
            padding: const EdgeInsets.all(AppSpacing.md + 4),
            children: [
              if (!_isEdit) ...[
                Text('Neye ihtiyacın var?', style: theme.textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Yardım edebilecek kişiler gizli teklif verir; teklifleri sadece sen görürsün.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              TextFormField(
                controller: _titleController,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Başlık',
                  hintText: 'Örn. Python ödevimde 2 saat yardım',
                ),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 5 ? 'En az 5 karakter' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  alignLabelWithHint: true,
                  hintText: 'Ne yapılmasını istiyorsun, ne zaman, nerede ya da online mı?',
                ),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 20 ? 'En az 20 karakter' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final c in catalog.activeCategories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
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
                value: _maxCredits,
                onChanged: (v) => setState(() => _maxCredits = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Teklif süresi', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (_isEdit)
                    ChoiceChip(
                      label: const Text('Değiştirme'),
                      selected: _durationDays == null,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _durationDays = null),
                    ),
                  for (final d in _durations)
                    ChoiceChip(
                      label: Text('$d gün'),
                      selected: _durationDays == d,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _durationDays = d),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Teklifler ${formatDateTime(_expiresAt)} tarihine kadar açık kalır.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: _isEdit ? 'Değişiklikleri kaydet' : 'İlanı yayınla',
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

/// - / + ile 1–40 arası en fazla kredi.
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
              Text('En fazla ödeyeceğin kredi', style: theme.textTheme.titleSmall),
              Text(
                '1 kredi 1 saat demek. Kredi, anlaşma olunca bloke edilir.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: 'Azalt',
          onPressed: value > AppConstants.minCredits ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 72,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        IconButton.outlined(
          tooltip: 'Artır',
          onPressed: value < AppConstants.maxCredits ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
