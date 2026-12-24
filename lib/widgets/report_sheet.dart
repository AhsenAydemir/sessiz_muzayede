import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_enums.dart';
import '../core/theme/app_theme.dart';
import '../providers/moderation_provider.dart';
import '../providers/session_provider.dart';
import 'app_snackbar.dart';
import 'primary_button.dart';

/// Şikâyet et: sebep + isteğe bağlı açıklama. Gönderilince SnackBar.
Future<void> showReportSheet(
  BuildContext context, {
  required ReportTarget targetType,
  required String targetId,
  required String targetTitle,
}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReportSheet(
        targetType: targetType, targetId: targetId, targetTitle: targetTitle),
  );
  if ((ok ?? false) && context.mounted) {
    showAppSnackBar(context, 'Şikâyetin moderatörlere iletildi. Teşekkürler.');
  }
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({
    required this.targetType,
    required this.targetId,
    required this.targetTitle,
  });

  final ReportTarget targetType;
  final String targetId;
  final String targetTitle;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _details = TextEditingController();
  ReportReason? _reason;
  String? _error;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_reason == null) {
      setState(() => _error = 'Bir sebep seç');
      return;
    }
    final provider = context.read<ModerationProvider>();
    final ok = await provider.createReport(
      reporterId: context.read<SessionProvider>().uid ?? '',
      targetType: widget.targetType,
      targetId: widget.targetId,
      targetTitle: widget.targetTitle,
      reason: _reason!,
      details: _details.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = provider.errorMessage ?? 'Gönderilemedi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = context.watch<ModerationProvider>().isBusy;
    // Klavye açılınca taşmasın: içerik kaydırılabilir
    return SingleChildScrollView(
      child: Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${widget.targetType.label} şikâyet et', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.targetTitle,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final r in ReportReason.values)
                ChoiceChip(
                  label: Text(r.label),
                  selected: _reason == r,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _reason = r;
                    _error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _details,
            maxLines: 3,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Açıklama (isteğe bağlı)',
              alignLabelWithHint: true,
            ),
          ),
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.sm),
          ],
          PrimaryButton(
            label: 'Şikâyeti gönder',
            icon: Icons.flag_outlined,
            isLoading: busy,
            onPressed: _submit,
          ),
        ],
      ),
    ),
    );
  }
}
