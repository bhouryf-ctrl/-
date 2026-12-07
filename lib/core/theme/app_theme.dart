import 'package:material_ui/material_ui.dart';

/// Couleurs de la marque, tirées du logo.
abstract final class AppColors {
  static const ink = Color(0xFF16201B); // texte principal
  static const muted = Color(0xFF636D68); // texte secondaire (contraste AA sur blanc et sur les champs)
  static const line = Color(0xFFEDEFEE); // séparateurs
  static const field = Color(0xFFF4F6F5); // fond des champs
  static const background = Color(0xFFFFFFFF);

  static const green = Color(0xFF17A061);
  static const greenDark = Color(0xFF0E7A49);
  static const greenTint = Color(0xFFE8F6EE);
  static const coral = Color(0xFFFF3D5A);
  static const straw = Color(0xFFF5B83D);
  static const sky = Color(0xFF3D8BFF);
  static const carrot = Color(0xFFFF8A1F);
  static const plum = Color(0xFF8E5BD8);

  // Variantes lisibles (contraste WCAG AA ≥ 4,5:1) pour le texte et les fonds sous texte blanc.
  static const carrotText = Color(0xFFB45309); // texte orange sur blanc
  static const coralDark = Color(0xFFC42841); // fond rouge sous texte blanc
  static const error = Color(0xFFC62828);

  // Nuit.
  static const night = Color(0xFF101614);
  static const nightSurface = Color(0xFF1A2320);

  /// Couleurs des catégories, attribuées dans l'ordre.
  static const categoryPalette = [green, coral, straw, sky, carrot, plum];
}

abstract final class AppTheme {
  static const font = 'ReadexPro';

  /// Ombre douce des cartes.
  static const cardShadow = [
    BoxShadow(color: Color(0x0F0B1F14), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x0A0B1F14), blurRadius: 4, offset: Offset(0, 1)),
  ];

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final ink = isDark ? const Color(0xFFF1F4F2) : AppColors.ink;
    final muted = isDark ? const Color(0xFF9DA8A2) : AppColors.muted;
    final bg = isDark ? AppColors.night : AppColors.background;
    final surface = isDark ? AppColors.nightSurface : Colors.white;
    final field = isDark ? const Color(0xFF222D29) : AppColors.field;
    final line = isDark ? const Color(0xFF26312D) : AppColors.line;

    final scheme = ColorScheme(
      brightness: b,
      // Vert foncé pour les boutons et les liens : blanc dessus = 5,4:1.
      primary: AppColors.greenDark,
      onPrimary: Colors.white,
      primaryContainer: isDark ? const Color(0xFF173D2B) : AppColors.greenTint,
      onPrimaryContainer: isDark ? const Color(0xFF8FE0B5) : AppColors.greenDark,
      secondary: AppColors.coral,
      onSecondary: Colors.white,
      secondaryContainer: isDark ? const Color(0xFF173D2B) : AppColors.greenTint,
      onSecondaryContainer: isDark ? const Color(0xFF8FE0B5) : AppColors.greenDark,
      tertiary: AppColors.straw,
      onTertiary: AppColors.ink,
      error: AppColors.error,
      onError: Colors.white,
      surface: surface,
      onSurface: ink,
      surfaceContainerHighest: field,
      onSurfaceVariant: muted,
      outline: line,
      outlineVariant: line,
    );

    TextStyle t(double size, FontWeight w, {double height = 1.45, Color? color}) =>
        TextStyle(fontFamily: font, fontSize: size, fontWeight: w, height: height, color: color ?? ink);

    final textTheme = TextTheme(
      displaySmall: t(32, FontWeight.w700, height: 1.3),
      headlineMedium: t(26, FontWeight.w700, height: 1.3),
      headlineSmall: t(22, FontWeight.w700, height: 1.35),
      titleLarge: t(19, FontWeight.w700),
      titleMedium: t(16.5, FontWeight.w600),
      titleSmall: t(15, FontWeight.w600),
      bodyLarge: t(16, FontWeight.w400),
      bodyMedium: t(15, FontWeight.w400),
      bodySmall: t(13, FontWeight.w400, color: muted),
      labelLarge: t(16, FontWeight.w600),
      labelMedium: t(14, FontWeight.w500),
      labelSmall: t(12, FontWeight.w500, color: muted),
    );

    final radius = BorderRadius.circular(14);
    return ThemeData(
      colorScheme: scheme,
      fontFamily: font,
      textTheme: textTheme,
      scaffoldBackgroundColor: bg,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: .5,
        surfaceTintColor: Colors.transparent,
        shadowColor: line,
        centerTitle: false,
        titleTextStyle: t(20, FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: t(16, FontWeight.w600),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide(color: isDark ? line : const Color(0xFFDADFDC)),
          foregroundColor: ink,
          textStyle: t(15, FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? const Color(0xFF8FE0B5) : AppColors.greenDark,
          textStyle: t(15, FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.greenDark,
        foregroundColor: Colors.white,
        elevation: 2,
        highlightElevation: 4,
        shape: const StadiumBorder(),
        extendedTextStyle: t(16, FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: t(15, FontWeight.w400, color: muted),
        floatingLabelStyle: t(15, FontWeight.w500, color: AppColors.greenDark),
        hintStyle: t(15, FontWeight.w400, color: muted),
        errorMaxLines: 3,
        helperMaxLines: 3,
        border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: AppColors.greenDark, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide.none,
        backgroundColor: field,
        labelStyle: t(13, FontWeight.w500),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.onPrimaryContainer,
          side: BorderSide(color: isDark ? line : const Color(0xFFDADFDC)),
          textStyle: t(13.5, FontWeight.w500),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: t(19, FontWeight.w700),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1F2A25),
        contentTextStyle: t(15, FontWeight.w500, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: t(16, FontWeight.w600),
        subtitleTextStyle: t(13, FontWeight.w400, color: muted),
        iconColor: muted,
      ),
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.green),
    );
  }
}
