import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';

/// - / sayı / + ile kredi seçimi (varsayılan sınırlar 1–40).
class CreditStepper extends StatelessWidget {
  const CreditStepper({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.hint,
    this.min = AppConstants.minCredits,
    this.max = AppConstants.maxCredits,
  });

  final String title;
  final String? hint;
  final int value;
  final int min;
  final int max;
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
              Text(title, style: theme.textTheme.titleSmall),
              if (hint != null)
                Text(
                  hint!,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: 'Azalt',
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 64,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        IconButton.outlined(
          tooltip: 'Artır',
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
