import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_enums.dart';
import '../core/theme/app_theme.dart';
import '../models/agreement.dart';
import '../providers/moderation_provider.dart';
import 'primary_button.dart';

/// "Sorun var": sebep + açıklama → uyuşmazlık açılır. Açıldıysa true.
Future<bool> showDisputeSheet(
  BuildContext context, {
  required Agreement agreement,
  required String uid,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _DisputeSheet(agreement: agreement, uid: uid),
  );
  return result ?? false;
}

class _DisputeSheet extends StatefulWidget {
  const _DisputeSheet({required this.agreement, required this.uid});

  final Agreement agreement;
  final String uid;

  @override
  State<_DisputeSheet> createState() => _DisputeSheetState();
}

class _DisputeSheetState extends State<_DisputeSheet> {
  final _details = TextEditingController();
  DisputeReason? _reason;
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
    if (_details.text.trim().length < 20) {
      setState(() => _error = 'Ne olduğunu en az 20 karakterle anlat');
      return;
    }
    final provider = context.read<ModerationProvider>();
    final ok = await provider.openDispute(
      agreement: widget.agreement,
      uid: widget.uid,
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
          Text('Sorun bildir', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${widget.agreement.credits} kredi karar verilene kadar bloke kalır. '
            'Bir moderatör inceler, yönetici iade ya da aktarım kararı verir.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final r in DisputeReason.values)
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
            maxLines: 4,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Ne oldu?',
              alignLabelWithHint: true,
              hintText: 'Örn. Saatinde bağlantıya girmedi, mesajlara da cevap vermiyor.',
            ),
          ),
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.sm),
          ],
          PrimaryButton(
            label: 'Sorunu bildir',
            icon: Icons.report_gmailerrorred_outlined,
            isLoading: busy,
            onPressed: _submit,
          ),
        ],
      ),
    ),
    );
  }
}
