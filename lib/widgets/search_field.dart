import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'neo_box.dart';

/// Çerçeveli, gölgeli arama kutusu; sağda isteğe bağlı filtre butonu.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.hintText = 'Ne öğrenmek istiyorsun?',
    this.onChanged,
    this.onFilterTap,
    this.onTap,
    this.readOnly = false,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterTap;
  final VoidCallback? onTap;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      radius: AppRadius.md,
      padding: EdgeInsets.zero,
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(Icons.search_rounded),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          suffixIcon: onFilterTap == null
              ? null
              : IconButton(
                  tooltip: 'Filtrele',
                  onPressed: onFilterTap,
                  icon: const Icon(Icons.tune_rounded),
                ),
        ),
      ),
    );
  }
}
