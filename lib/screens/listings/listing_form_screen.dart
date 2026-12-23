import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/listing.dart';
import '../../providers/listing_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/credit_stepper.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/skill_picker_field.dart';

/// İlan ver ("Ne öğretiyorsun?") ya da açık ilanı düzenle. İlanı öğreten
/// açar; öğrenmek isteyenler kredi teklif eder (8. tur).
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
  int _minCredits = 1;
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
    _minCredits = l.minCredits;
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
        minCredits: _minCredits,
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
      minCredits: _minCredits,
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
    final busy = context.watch<ListingProvider>().isBusy;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md + 4),
            children: [
              if (!_isEdit) ...[
                Text('Ne öğretiyorsun?', style: theme.textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Öğrenmek isteyenler gizli kredi teklifi verir; teklifleri sadece '
                  'sen görürsün ve birini seçersin.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              // Tek alan: beceri seçilince kategori de belli olur
              SkillPickerField(
                initialSkillId: _skillId,
                onChanged: (skill) => setState(() {
                  _skillId = skill.id;
                  _categoryId = skill.categoryId;
                }),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _titleController,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Başlık',
                  hintText: 'Örn. Denklemler: 1 saatte temel çözüm yolları',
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
                  hintText: 'Neyi, hangi seviyede anlatacaksın? Online mı, yüz yüze mi?',
                ),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 20 ? 'En az 20 karakter' : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              CreditStepper(
                title: 'En az kredi',
                hint: 'Görüşme 1 saat. Teklifler bunun altında olamaz; seçtiğin '
                    'teklifin kredisi görüşme bitince sana geçer.',
                value: _minCredits,
                onChanged: (v) => setState(() => _minCredits = v),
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
