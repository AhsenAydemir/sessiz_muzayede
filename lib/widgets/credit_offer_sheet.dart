import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../providers/bid_provider.dart';
import 'credit_stepper.dart';
import 'primary_button.dart';

/// Kredi teklif et / teklifi düzenle için ortak alt sayfa.
/// onSubmit başarılıysa sayfa kapanır ve true döner.
Future<bool> showCreditOfferSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String submitLabel,
  required Future<bool> Function(int credits, String message) onSubmit,
  int initialCredits = 1,
  int minCredits = AppConstants.minCredits,
  int maxCredits = AppConstants.maxCredits,
  String initialMessage = '',
  String messageHint = 'Kısa bir not ekle (isteğe bağlı)',
  String? Function(int credits)? validator,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CreditOfferSheet(
      title: title,
      subtitle: subtitle,
      submitLabel: submitLabel,
      onSubmit: onSubmit,
      initialCredits: initialCredits.clamp(minCredits, maxCredits),
      minCredits: minCredits,
      maxCredits: maxCredits,
      initialMessage: initialMessage,
      messageHint: messageHint,
      validator: validator,
    ),
  );
  return result ?? false;
}

class _CreditOfferSheet extends StatefulWidget {
  const _CreditOfferSheet({
    required this.title,
    required this.subtitle,
    required this.submitLabel,
    required this.onSubmit,
    required this.initialCredits,
    required this.minCredits,
    required this.maxCredits,
    required this.initialMessage,
    required this.messageHint,
    this.validator,
  });

  final String title;
  final String subtitle;
  final String submitLabel;
  final Future<bool> Function(int credits, String message) onSubmit;
  final int initialCredits;
  final int minCredits;
  final int maxCredits;
  final String initialMessage;
  final String messageHint;
  final String? Function(int credits)? validator;

  @override
  State<_CreditOfferSheet> createState() => _CreditOfferSheetState();
}

class _CreditOfferSheetState extends State<_CreditOfferSheet> {
  late int _credits = widget.initialCredits;
  late final TextEditingController _message =
      TextEditingController(text: widget.initialMessage);
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final invalid = widget.validator?.call(_credits);
    setState(() => _error = invalid);
    if (invalid != null) return;
    final ok = await widget.onSubmit(_credits, _message.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      // Alt sayfanın içinde göster; SnackBar sayfanın arkasında kalır
      setState(() => _error =
          context.read<BidProvider>().errorMessage ?? 'Gönderilemedi. Tekrar dene.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = context.watch<BidProvider>().isBusy;
    // Klavye açılınca taşmasın: içerik kaydırılabilir
    return SingleChildScrollView(
      child: Padding(
      // Klavye açılınca içerik yukarı kalksın
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.subtitle,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.lg),
          CreditStepper(
            title: 'Kredi',
            hint: '1 saatlik görüşme için $_credits kredi.',
            value: _credits,
            min: widget.minCredits,
            max: widget.maxCredits,
            onChanged: (v) => setState(() => _credits = v),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _message,
            maxLines: 3,
            maxLength: AppConstants.maxBidMessageLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Mesaj',
              hintText: widget.messageHint,
              alignLabelWithHint: true,
            ),
          ),
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: widget.submitLabel,
            icon: Icons.send_rounded,
            isLoading: busy,
            onPressed: _submit,
          ),
        ],
      ),
    ),
    );
  }
}
