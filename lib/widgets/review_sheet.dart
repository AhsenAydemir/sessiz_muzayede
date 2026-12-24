import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../models/agreement.dart';
import '../providers/review_provider.dart';
import 'primary_button.dart';

/// Değerlendir: 1–5 yıldız + isteğe bağlı yorum. Kaydedilince true.
Future<bool> showReviewSheet(
  BuildContext context, {
  required Agreement agreement,
  required String reviewerId,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReviewSheet(agreement: agreement, reviewerId: reviewerId),
  );
  return result ?? false;
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.agreement, required this.reviewerId});

  final Agreement agreement;
  final String reviewerId;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final _comment = TextEditingController();
  int _rating = 0;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_rating == 0) {
      setState(() => _error = 'Yıldız seç');
      return;
    }
    final provider = context.read<ReviewProvider>();
    final ok = await provider.create(
      agreement: widget.agreement,
      reviewerId: widget.reviewerId,
      rating: _rating,
      comment: _comment.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = provider.errorMessage ?? 'Kaydedilemedi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = context.watch<ReviewProvider>().isBusy;
    final other = widget.agreement.otherName(widget.reviewerId);
    // Klavye açılınca taşmasın: içerik kaydırılabilir
    return SingleChildScrollView(
      child: Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('$other nasıldı?', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Değerlendirmen profilinde herkese görünür ve sonradan değiştirilemez.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: '$i yıldız',
                  iconSize: 40,
                  onPressed: () => setState(() {
                    _rating = i;
                    _error = null;
                  }),
                  icon: Icon(
                    i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: i <= _rating ? AppColors.orange : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _comment,
            maxLines: 3,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Yorum (isteğe bağlı)',
              alignLabelWithHint: true,
            ),
          ),
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.sm),
          ],
          PrimaryButton(
            label: 'Değerlendirmeyi gönder',
            icon: Icons.send_rounded,
            isLoading: busy,
            onPressed: _save,
          ),
        ],
      ),
    ),
    );
  }
}
