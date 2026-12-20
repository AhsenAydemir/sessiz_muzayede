import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Boşluk ölçüleri. Sayıyı elle yazma, bunları kullan.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Köşe yarıçapları.
class AppRadius {
  AppRadius._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double pill = 100;
}

/// "Canlı ve Cesur" paleti (ui_ux.txt ile aynı).
class AppColors {
  AppColors._();

  // Mürekkep: metin, kalın çerçeve, sert gölge (lila zemine uyan koyu mor)
  static const Color ink = Color(0xFF17131F);
  static const Color background = Color(0xFFF3EEFF); // lila zemin
  static const Color surface = Colors.white;
  static const Color muted = Color(0xFF5D566B);

  // Vurgu renkleri: kategoriler, kartlar, rozetler sırayla bunları kullanır
  static const Color lime = Color(0xFFC6F432);
  static const Color pink = Color(0xFFFF9FD0);
  // Favori kalbi: açık pembe beyaz kartta seçilmez, koyu tonu
  static const Color heart = Color(0xFFE0367A);
  static const Color blue = Color(0xFF8FB0FF);
  static const Color yellow = Color(0xFFFFD23F);
  static const Color mint = Color(0xFF7BE0B5);
  static const Color orange = Color(0xFFFFA463);

  static const List<Color> accents = [pink, blue, yellow, lime, mint, orange];

  /// Sıraya göre vurgu rengi (kategori ızgarası, avatar vb.).
  static Color accentAt(int index) => accents[index % accents.length];

  // Koyu tema
  static const Color darkBackground = Color(0xFF16121E);
  static const Color darkSurface = Color(0xFF221D2E);
  static const Color darkInk = Color(0xFFF3EEFF);
  static const Color darkMuted = Color(0xFFB3ABC4);
}

/// Sert (bulanıksız) ofset gölge: tasarımın imzası.
class AppShadows {
  AppShadows._();

  static List<BoxShadow> hard(Color color, {double offset = 4}) => [
        BoxShadow(color: color, offset: Offset(offset, offset)),
      ];
}

/// Açık ve koyu Material 3 temaları. Yazı tipi: Space Grotesk.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  // Her stile Space Grotesk uygula (google_fonts TextTheme türü
  // Flutter'ınkiyle uyuşmayabildiği için TextTheme'i kendimiz kuruyoruz)
  static TextStyle? _font(TextStyle? style) =>
      style == null ? null : GoogleFonts.spaceGrotesk(textStyle: style);

  static TextTheme _withFont(TextTheme t) {
    return TextTheme(
      displayLarge: _font(t.displayLarge),
      displayMedium: _font(t.displayMedium),
      displaySmall: _font(t.displaySmall),
      headlineLarge: _font(t.headlineLarge),
      headlineMedium: _font(t.headlineMedium),
      headlineSmall: _font(t.headlineSmall),
      titleLarge: _font(t.titleLarge),
      titleMedium: _font(t.titleMedium),
      titleSmall: _font(t.titleSmall),
      bodyLarge: _font(t.bodyLarge),
      bodyMedium: _font(t.bodyMedium),
      bodySmall: _font(t.bodySmall),
      labelLarge: _font(t.labelLarge),
      labelMedium: _font(t.labelMedium),
      labelSmall: _font(t.labelSmall),
    );
  }

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final ink = isDark ? AppColors.darkInk : AppColors.ink;
    final background = isDark ? AppColors.darkBackground : AppColors.background;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final muted = isDark ? AppColors.darkMuted : AppColors.muted;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: brightness,
    ).copyWith(
      // Ana aksiyon: mürekkep zemin, açık yazı
      primary: ink,
      onPrimary: isDark ? AppColors.ink : Colors.white,
      secondary: AppColors.lime,
      onSecondary: AppColors.ink,
      secondaryContainer: AppColors.yellow,
      onSecondaryContainer: AppColors.ink,
      tertiary: AppColors.pink,
      onTertiary: AppColors.ink,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: muted,
      surfaceContainerLowest: surface,
      surfaceContainerLow: surface,
      surfaceContainer: background,
      surfaceContainerHighest: background,
      outline: ink,
      outlineVariant: ink.withValues(alpha: 0.2),
    );

    final baseText = _withFont(ThemeData(brightness: brightness).textTheme)
        .apply(bodyColor: ink, displayColor: ink);
    final textTheme = baseText.copyWith(
      headlineLarge: baseText.headlineLarge
          ?.copyWith(fontWeight: FontWeight.w700, height: 1.0, letterSpacing: -1.2),
      headlineMedium: baseText.headlineMedium
          ?.copyWith(fontWeight: FontWeight.w700, height: 1.05, letterSpacing: -0.9),
      headlineSmall: baseText.headlineSmall
          ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.6),
      titleLarge: baseText.titleLarge
          ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4),
      titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      titleSmall: baseText.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );

    final border2 = BorderSide(color: ink, width: 2);
    final radiusMd = BorderRadius.circular(AppRadius.md);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 22, color: ink),
      ),
      // Düz kartlar: kalın çerçeve, gölgesiz (gölgeli olanlar NeoBox)
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: border2,
        ),
      ),
      listTileTheme: ListTileThemeData(iconColor: ink),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 16,
        ),
        border: OutlineInputBorder(borderRadius: radiusMd, borderSide: border2),
        enabledBorder: OutlineInputBorder(borderRadius: radiusMd, borderSide: border2),
        focusedBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: ink, width: 3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: isDark ? AppColors.ink : Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: radiusMd),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: surface,
          foregroundColor: ink,
          minimumSize: const Size.fromHeight(54),
          side: border2,
          shape: RoundedRectangleBorder(borderRadius: radiusMd),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          textStyle: textTheme.labelLarge?.copyWith(
            decoration: TextDecoration.underline,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.pink,
        foregroundColor: AppColors.ink,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radiusMd,
          side: const BorderSide(color: AppColors.ink, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: ink,
        side: border2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        // Seçili çipte zemin koyu → yazı açık (Aşama 3 hatası düzeltildi)
        labelStyle: textTheme.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? (isDark ? AppColors.ink : Colors.white)
                : ink,
          ),
        ),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: isDark ? AppColors.ink : Colors.white,
        ),
        checkmarkColor: isDark ? AppColors.ink : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        // Seçili sekme: çerçeveli limon yeşili kutu
        indicatorColor: AppColors.lime,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: const BorderSide(color: AppColors.ink, width: 2),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color: states.contains(WidgetState.selected) ? AppColors.ink : ink,
              size: 24,
            )),
        labelTextStyle: WidgetStateProperty.resolveWith((states) =>
            textTheme.labelMedium?.copyWith(
              color: ink,
              // Harf aralığı 0: etiketler dar ekranda tek satır kalsın
              letterSpacing: 0,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            )),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: ink,
        unselectedLabelColor: muted,
        indicatorColor: ink,
        dividerColor: ink.withValues(alpha: 0.2),
        labelStyle: textTheme.labelLarge,
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStatePropertyAll(ink),
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? AppColors.ink : ink),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? AppColors.lime : surface),
      ),
      dividerTheme: DividerThemeData(color: ink.withValues(alpha: 0.2), space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
          side: border2,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: border2,
        ),
      ),
    );
  }
}
