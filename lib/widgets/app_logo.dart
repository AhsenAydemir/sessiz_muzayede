import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';

/// Limon yeşili çerçeveli kare içinde tokmak + uygulama adı.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72, this.showName = true});

  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.lime,
            borderRadius: BorderRadius.circular(size * 0.28),
            border: Border.all(color: AppColors.ink, width: 2.5),
            boxShadow: AppShadows.hard(AppColors.ink, offset: size * 0.07),
          ),
          child: Icon(Icons.gavel_rounded, size: size * 0.5, color: AppColors.ink),
        ),
        if (showName) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ],
      ],
    );
  }
}
