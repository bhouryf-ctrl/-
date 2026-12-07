import 'package:material_ui/material_ui.dart';

/// Couleurs de la marque, tirées du logo « Sticker pop ».
abstract final class AppColors {
  static const ink = Color(0xFF1B2A22);
  static const cream = Color(0xFFFFF8EF);
  static const green = Color(0xFF1FA866);
  static const greenLight = Color(0xFFD8F5C2);
  static const coral = Color(0xFFFF3D5A);
  static const straw = Color(0xFFFFD77A);
  static const sun = Color(0xFFFFC93C);
  static const sky = Color(0xFF4DA3FF);
  static const carrot = Color(0xFFFF9A1F);
  static const mint = Color(0xFF5BE08A);

  // Nuit : la même idée, sur un vert profond.
  static const night = Color(0xFF0F2A20);
  static const nightSurface = Color(0xFF173A2C);

  /// Couleurs des pastilles de catégorie, attribuées dans l'ordre.
  static const categoryPalette = [green, coral, sun, sky, carrot, mint, straw];
}

abstract final class AppTheme {
  static const body = 'Baloo';
  static const display = 'Lemonada';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final ink = isDark ? AppColors.cream : AppColors.ink;
    final bg = isDark ? AppColors.night : AppColors.cream;
    final surface = isDark ? AppColors.nightSurface : Colors.white;

    final scheme = ColorScheme(
      brightness: b,
      primary: AppColors.green,
      onPrimary: Colors.white,
      primaryContainer: AppColors.greenLight,
      onPrimaryContainer: AppColors.ink,
      secondary: AppColors.coral,
      onSecondary: Colors.white,
      tertiary: AppColors.sun,
      onTertiary: AppColors.ink,
      error: const Color(0xFFD7263D),
      onError: Colors.white,
      surface: surface,
      onSurface: ink,
      surfaceContainerHighest: isDark ? const Color(0xFF214A39) : const Color(0xFFF6EEDF),
      onSurfaceVariant: ink.withValues(alpha: .7),
      outline: ink,
      outlineVariant: ink.withValues(alpha: .15),
    );

    final border = BorderSide(color: ink, width: 2);
    final stadium = StadiumBorder(side: border);
    TextStyle display(double size) =>
        TextStyle(fontFamily: AppTheme.display, fontWeight: FontWeight.w700, fontSize: size, height: 1.5, color: ink);
    TextStyle text(double size, [FontWeight w = FontWeight.w400]) =>
        TextStyle(fontFamily: body, fontWeight: w, fontSize: size, height: 1.4, color: ink);

    final textTheme = TextTheme(
      displaySmall: display(34),
      headlineMedium: display(28),
      headlineSmall: display(24),
      titleLarge: display(20),
      titleMedium: text(18, FontWeight.w800),
      titleSmall: text(16, FontWeight.w800),
      bodyLarge: text(17),
      bodyMedium: text(16),
      bodySmall: text(14),
      labelLarge: text(17, FontWeight.w800),
      labelMedium: text(15, FontWeight.w600),
      labelSmall: text(13, FontWeight.w600),
    );

    final buttonText = text(17, FontWeight.w800);
    return ThemeData(
      colorScheme: scheme,
      fontFamily: body,
      textTheme: textTheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display(22),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: border),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: stadium,
          textStyle: buttonText,
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          side: border,
          backgroundColor: surface,
          foregroundColor: ink,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? AppColors.mint : AppColors.green,
          textStyle: text(16, FontWeight.w800),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.coral,
        foregroundColor: Colors.white,
        elevation: 0,
        highlightElevation: 0,
        shape: StadiumBorder(side: BorderSide(color: AppColors.ink, width: 2.5)),
        extendedTextStyle: text(18, FontWeight.w800),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        labelStyle: text(16, FontWeight.w600).copyWith(color: ink.withValues(alpha: .7)),
        floatingLabelStyle: text(16, FontWeight.w800).copyWith(color: ink),
        hintStyle: text(16).copyWith(color: ink.withValues(alpha: .4)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: border),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: ink, width: 1.6)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.green, width: 2.6)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: scheme.error, width: 2)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: scheme.error, width: 2.6)),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: ink, width: 1.6)),
        labelStyle: text(14, FontWeight.w800).copyWith(color: AppColors.ink),
        side: BorderSide(color: ink, width: 1.6),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: AppColors.sun,
          selectedForegroundColor: AppColors.ink,
          side: BorderSide(color: ink, width: 1.6),
          textStyle: text(14, FontWeight.w800),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28), side: border),
        titleTextStyle: display(20),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: text(16, FontWeight.w600).copyWith(color: AppColors.cream),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: text(18, FontWeight.w800),
        subtitleTextStyle: text(14).copyWith(color: ink.withValues(alpha: .65)),
        iconColor: ink,
      ),
      dividerTheme: DividerThemeData(color: ink.withValues(alpha: .12), thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.green),
    );
  }
}
