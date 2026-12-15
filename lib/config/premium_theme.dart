import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PremiumColors {
  // Apple-style Light Palette (Paper & System Gray)
  static const Color lightBg = Color(0xFFF5F5F7);
  static const Color lightChrome = Color(0xFFF9F9FB);
  static const Color lightSurfacePrimary = Color(0xFFFFFFFF);
  static const Color lightSurfaceSecondary = Color(0xFFEEEEF2);
  static const Color lightText = Color(0xFF1D1D1F);
  static const Color lightTextSecondary = Color(0xFF52525B);
  static const Color lightTextTertiary = Color(0xFF6E6E73);
  static const Color lightDivider = Color(0x14000000);

  // Apple-style Dark Palette (Graphite)
  static const Color darkBg = Color(0xFF141416);
  static const Color darkChrome = Color(0xFF18181A);
  static const Color darkSurfacePrimary = Color(0xFF1C1C1E);
  static const Color darkSurfaceSecondary = Color(0xFF2C2C2E);
  static const Color darkText = Color(0xFFF5F5F7);
  static const Color darkTextSecondary = Color(0xFFA1A1A6);
  static const Color darkTextTertiary = Color(0xFF8E8E93);
  static const Color darkDivider = Color(0x14FFFFFF);

  // Brand & Semantic Colors (Single primary accent: OpenPDF Vermilion Red)
  static const Color brandRed = Color(0xFFE1251B);
  static const Color brandRedHover = Color(0xFFC71A11);
  static const Color brandRedDarkMode = Color(0xFFFF453A);
  static const Color luxuryRed = Color(0xFFE1251B);
  static const Color luxuryGold = Color(0xFFD97706);
  static const Color luxuryBlue = Color(0xFF007AFF);
  static const Color luxuryPurple = Color(0xFF5856D6);
  static const Color luxuryGreen = Color(0xFF16A34A);

  static const Color success = Color(0xFF16A34A);
  static const Color successDark = Color(0xFF30D158);
  static const Color warning = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFFF9F0A);
  static const Color error = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFFF453A);
  static const Color info = Color(0xFF007AFF);
  static const Color infoDark = Color(0xFF0A84FF);

  static Color bg(bool isDark, {bool trueBlack = false}) =>
      isDark ? (trueBlack ? Colors.black : darkBg) : lightBg;

  static Color chrome(bool isDark, {bool trueBlack = false}) =>
      isDark ? (trueBlack ? const Color(0xFF0A0A0C) : darkChrome) : lightChrome;

  static Color surface(bool isDark, {bool trueBlack = false}) => isDark
      ? (trueBlack ? const Color(0xFF121214) : darkSurfacePrimary)
      : lightSurfacePrimary;

  static Color surfaceSecondary(bool isDark, {bool trueBlack = false}) => isDark
      ? (trueBlack ? const Color(0xFF1C1C1E) : darkSurfaceSecondary)
      : lightSurfaceSecondary;

  static Color textPrimary(bool isDark) => isDark ? darkText : lightText;
  static Color textSecondary(bool isDark) =>
      isDark ? darkTextSecondary : lightTextSecondary;
  static Color textTertiary(bool isDark) =>
      isDark ? darkTextTertiary : lightTextTertiary;

  static Color divider(bool isDark, {bool highContrast = false}) {
    if (highContrast) {
      return isDark ? const Color(0x4DFFFFFF) : const Color(0x4D000000);
    }
    return isDark ? darkDivider : lightDivider;
  }

  static Color semanticSuccess(bool isDark) => isDark ? successDark : success;
  static Color semanticWarning(bool isDark) => isDark ? warningDark : warning;
  static Color semanticError(bool isDark) => isDark ? errorDark : error;
  static Color semanticInfo(bool isDark) => isDark ? infoDark : info;
}

class PremiumTypography {
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w600;

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle displayLarge = const TextStyle(
    fontSize: 32,
    height: 1.15,
    fontWeight: semibold,
    letterSpacing: -0.6,
  );
  static TextStyle displayMedium = const TextStyle(
    fontSize: 28,
    height: 1.18,
    fontWeight: semibold,
    letterSpacing: -0.5,
  );
  static TextStyle displaySmall = const TextStyle(
    fontSize: 24,
    height: 1.2,
    fontWeight: semibold,
    letterSpacing: -0.4,
  );
  static TextStyle headlineLarge = const TextStyle(
    fontSize: 20,
    height: 1.25,
    fontWeight: semibold,
    letterSpacing: -0.3,
  );
  static TextStyle headlineMedium = const TextStyle(
    fontSize: 17,
    height: 1.3,
    fontWeight: semibold,
    letterSpacing: -0.2,
  );
  static TextStyle headlineSmall = const TextStyle(
    fontSize: 15,
    height: 1.35,
    fontWeight: semibold,
    letterSpacing: -0.1,
  );
  static TextStyle bodyLarge = const TextStyle(
    fontSize: 15,
    height: 1.45,
    fontWeight: regular,
    letterSpacing: 0,
  );
  static TextStyle bodyMedium = const TextStyle(
    fontSize: 14,
    height: 1.45,
    fontWeight: regular,
    letterSpacing: 0,
  );
  static TextStyle bodySmall = const TextStyle(
    fontSize: 12.5,
    height: 1.4,
    fontWeight: regular,
    letterSpacing: 0.05,
  );
  static TextStyle labelLarge = const TextStyle(
    fontSize: 14,
    height: 1.3,
    fontWeight: medium,
    letterSpacing: 0,
  );
  static TextStyle labelMedium = const TextStyle(
    fontSize: 12.5,
    height: 1.3,
    fontWeight: medium,
    letterSpacing: 0.05,
  );
  static TextStyle labelSmall = const TextStyle(
    fontSize: 11.5,
    height: 1.25,
    fontWeight: medium,
    letterSpacing: 0.1,
  );
}

class PremiumSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  // Nested radius system (inner = outer - padding)
  static const double radiusXs = 6;
  static const double radiusSm = 8;
  static const double radiusMd = 10;
  static const double radiusLg = 14;
  static const double radiusXl = 16;
  static const double radiusCircle = 999;

  static const double iconSmall = 16;
  static const double iconMedium = 20;
  static const double iconLarge = 28;
  static const double iconXLarge = 44;

  static const double buttonHeight = 44;
  static const double compactButtonHeight = 36;
  static const double chipHeight = 32;
  static const double cardElevation = 0;

  static const double maxContentWidth = 1120;
  static const double maxFormWidth = 720;
}

class PremiumMotion {
  static const Curve curve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Duration quick = Duration(milliseconds: 150);
  static const Duration menu = Duration(milliseconds: 200);
  static const Duration sheet = Duration(milliseconds: 320);

  static Duration resolve(Duration base, {bool reduceMotion = false}) =>
      reduceMotion ? Duration.zero : base;
}

class PremiumShadows {
  static const BoxShadow shadowSm = BoxShadow(
    color: Color(0x0A000000),
    blurRadius: 2,
    offset: Offset(0, 1),
  );
  static const BoxShadow shadowMd = BoxShadow(
    color: Color(0x0F000000),
    blurRadius: 12,
    offset: Offset(0, 3),
  );
  static const BoxShadow shadowLg = BoxShadow(
    color: Color(0x14000000),
    blurRadius: 24,
    offset: Offset(0, 8),
  );
  static const BoxShadow shadowXl = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 32,
    offset: Offset(0, 12),
  );
  static List<BoxShadow> get shadowList => const [shadowSm];
  static List<BoxShadow> get elevatedShadow => const [shadowLg];

  static List<BoxShadow> subtleCard(bool isDark) =>
      isDark ? const [] : const [shadowSm];

  static List<BoxShadow> floating(bool isDark) => isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ];
}

class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      child;
}

ThemeData createLightTheme({
  bool highContrast = false,
  bool reduceMotion = false,
}) {
  final outlineColor = PremiumColors.divider(false, highContrast: highContrast);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: PremiumColors.brandRed,
    scaffoldBackgroundColor: PremiumColors.lightBg,
    splashFactory: InkSparkle.splashFactory,
    highlightColor: Colors.black.withValues(alpha: 0.04),
    hoverColor: Colors.black.withValues(alpha: 0.03),
    cupertinoOverrideTheme: const CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: PremiumColors.brandRed,
      scaffoldBackgroundColor: PremiumColors.lightBg,
      barBackgroundColor: PremiumColors.lightChrome,
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: reduceMotion
          ? const {
              TargetPlatform.android: _NoTransitionsBuilder(),
              TargetPlatform.iOS: _NoTransitionsBuilder(),
              TargetPlatform.macOS: _NoTransitionsBuilder(),
              TargetPlatform.windows: _NoTransitionsBuilder(),
              TargetPlatform.linux: _NoTransitionsBuilder(),
              TargetPlatform.fuchsia: _NoTransitionsBuilder(),
            }
          : const {
              TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.fuchsia: FadeUpwardsPageTransitionsBuilder(),
            },
    ),
    colorScheme: ColorScheme.light(
      primary: PremiumColors.brandRed,
      onPrimary: Colors.white,
      secondary: PremiumColors.lightText,
      onSecondary: Colors.white,
      surface: PremiumColors.lightSurfacePrimary,
      onSurface: PremiumColors.lightText,
      surfaceContainerHighest: PremiumColors.lightSurfaceSecondary,
      error: PremiumColors.error,
      onError: Colors.white,
      outline: outlineColor,
      outlineVariant: outlineColor,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: PremiumColors.lightChrome,
      foregroundColor: PremiumColors.lightText,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: PremiumTypography.headlineMedium.copyWith(
        color: PremiumColors.lightText,
      ),
      shape: Border(
        bottom: BorderSide(color: outlineColor, width: 1),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: PremiumColors.lightChrome,
      selectedItemColor: PremiumColors.brandRed,
      unselectedItemColor: PremiumColors.lightTextTertiary,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: PremiumColors.brandRed,
        foregroundColor: Colors.white,
        disabledBackgroundColor: PremiumColors.lightSurfaceSecondary,
        disabledForegroundColor: PremiumColors.lightTextTertiary,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size(0, PremiumSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        ),
        textStyle: PremiumTypography.labelLarge.copyWith(color: Colors.white),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: PremiumColors.brandRed,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, PremiumSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        ),
        textStyle: PremiumTypography.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: PremiumColors.brandRed,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
        ),
        textStyle: PremiumTypography.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: PremiumColors.lightText,
        backgroundColor: PremiumColors.lightSurfacePrimary,
        minimumSize: const Size(0, PremiumSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        ),
        side: BorderSide(color: outlineColor, width: 1),
        textStyle: PremiumTypography.labelLarge,
      ),
    ),
    cardTheme: CardThemeData(
      color: PremiumColors.lightSurfacePrimary,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        side: BorderSide(color: outlineColor, width: 1),
      ),
      shadowColor: Colors.transparent,
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: PremiumColors.lightSurfaceSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: BorderSide(color: outlineColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: BorderSide(color: outlineColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: const BorderSide(color: PremiumColors.brandRed, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: const BorderSide(color: PremiumColors.error),
      ),
      hintStyle: PremiumTypography.bodyMedium.copyWith(
        color: PremiumColors.lightTextTertiary,
      ),
      labelStyle: PremiumTypography.bodyMedium.copyWith(
        color: PremiumColors.lightText,
      ),
      floatingLabelStyle: PremiumTypography.labelMedium.copyWith(
        color: PremiumColors.brandRed,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: outlineColor,
      thickness: 1,
      space: 1,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.all(6),
      radius: const Radius.circular(999),
      thumbColor: WidgetStateProperty.all(Colors.black.withValues(alpha: 0.18)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: PremiumColors.lightText,
      contentTextStyle: PremiumTypography.bodyMedium.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
      ),
    ),
    textTheme: TextTheme(
      displayLarge: PremiumTypography.displayLarge.copyWith(color: PremiumColors.lightText),
      displayMedium: PremiumTypography.displayMedium.copyWith(color: PremiumColors.lightText),
      displaySmall: PremiumTypography.displaySmall.copyWith(color: PremiumColors.lightText),
      headlineLarge: PremiumTypography.headlineLarge.copyWith(color: PremiumColors.lightText),
      headlineMedium: PremiumTypography.headlineMedium.copyWith(color: PremiumColors.lightText),
      headlineSmall: PremiumTypography.headlineSmall.copyWith(color: PremiumColors.lightText),
      bodyLarge: PremiumTypography.bodyLarge.copyWith(color: PremiumColors.lightText),
      bodyMedium: PremiumTypography.bodyMedium.copyWith(color: PremiumColors.lightTextSecondary),
      bodySmall: PremiumTypography.bodySmall.copyWith(color: PremiumColors.lightTextTertiary),
      labelLarge: PremiumTypography.labelLarge.copyWith(color: PremiumColors.lightText),
      labelMedium: PremiumTypography.labelMedium.copyWith(color: PremiumColors.lightTextSecondary),
      labelSmall: PremiumTypography.labelSmall.copyWith(color: PremiumColors.lightTextTertiary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: PremiumColors.lightSurfacePrimary,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusXl),
        side: BorderSide(color: outlineColor),
      ),
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: PremiumColors.lightSurfacePrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
    ),
  );
}

ThemeData createDarkTheme({
  bool trueBlack = false,
  bool highContrast = false,
  bool reduceMotion = false,
}) {
  final bgColor = PremiumColors.bg(true, trueBlack: trueBlack);
  final chromeColor = PremiumColors.chrome(true, trueBlack: trueBlack);
  final surfacePrimary = PremiumColors.surface(true, trueBlack: trueBlack);
  final surfaceSecondary =
      PremiumColors.surfaceSecondary(true, trueBlack: trueBlack);
  final outlineColor = PremiumColors.divider(true, highContrast: highContrast);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: PremiumColors.brandRed,
    scaffoldBackgroundColor: bgColor,
    splashFactory: InkSparkle.splashFactory,
    highlightColor: Colors.white.withValues(alpha: 0.05),
    hoverColor: Colors.white.withValues(alpha: 0.04),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: PremiumColors.brandRed,
      scaffoldBackgroundColor: bgColor,
      barBackgroundColor: chromeColor,
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: reduceMotion
          ? const {
              TargetPlatform.android: _NoTransitionsBuilder(),
              TargetPlatform.iOS: _NoTransitionsBuilder(),
              TargetPlatform.macOS: _NoTransitionsBuilder(),
              TargetPlatform.windows: _NoTransitionsBuilder(),
              TargetPlatform.linux: _NoTransitionsBuilder(),
              TargetPlatform.fuchsia: _NoTransitionsBuilder(),
            }
          : const {
              TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.fuchsia: FadeUpwardsPageTransitionsBuilder(),
            },
    ),
    colorScheme: ColorScheme.dark(
      primary: PremiumColors.brandRed,
      onPrimary: Colors.white,
      secondary: PremiumColors.darkText,
      onSecondary: PremiumColors.darkBg,
      surface: surfacePrimary,
      onSurface: PremiumColors.darkText,
      surfaceContainerHighest: surfaceSecondary,
      error: PremiumColors.errorDark,
      onError: Colors.white,
      outline: outlineColor,
      outlineVariant: outlineColor,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: chromeColor,
      foregroundColor: PremiumColors.darkText,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: PremiumTypography.headlineMedium.copyWith(
        color: PremiumColors.darkText,
      ),
      shape: Border(
        bottom: BorderSide(color: outlineColor, width: 1),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: chromeColor,
      selectedItemColor: PremiumColors.brandRed,
      unselectedItemColor: PremiumColors.darkTextTertiary,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: PremiumColors.brandRed,
        foregroundColor: Colors.white,
        disabledBackgroundColor: surfaceSecondary,
        disabledForegroundColor: PremiumColors.darkTextTertiary,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size(0, PremiumSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        ),
        textStyle: PremiumTypography.labelLarge.copyWith(color: Colors.white),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: PremiumColors.brandRed,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, PremiumSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        ),
        textStyle: PremiumTypography.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: PremiumColors.brandRedDarkMode,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
        ),
        textStyle: PremiumTypography.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: PremiumColors.darkText,
        backgroundColor: surfaceSecondary,
        minimumSize: const Size(0, PremiumSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        ),
        side: BorderSide(color: outlineColor, width: 1),
        textStyle: PremiumTypography.labelLarge,
      ),
    ),
    cardTheme: CardThemeData(
      color: surfacePrimary,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        side: BorderSide(color: outlineColor, width: 1),
      ),
      shadowColor: Colors.transparent,
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: BorderSide(color: outlineColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: BorderSide(color: outlineColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: const BorderSide(color: PremiumColors.brandRed, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: const BorderSide(color: PremiumColors.errorDark),
      ),
      hintStyle: PremiumTypography.bodyMedium.copyWith(
        color: PremiumColors.darkTextTertiary,
      ),
      labelStyle: PremiumTypography.bodyMedium.copyWith(
        color: PremiumColors.darkText,
      ),
      floatingLabelStyle: PremiumTypography.labelMedium.copyWith(
        color: PremiumColors.brandRedDarkMode,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: outlineColor,
      thickness: 1,
      space: 1,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.all(6),
      radius: const Radius.circular(999),
      thumbColor: WidgetStateProperty.all(Colors.white.withValues(alpha: 0.2)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: surfaceSecondary,
      contentTextStyle: PremiumTypography.bodyMedium.copyWith(
        color: PremiumColors.darkText,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        side: BorderSide(color: outlineColor),
      ),
    ),
    textTheme: TextTheme(
      displayLarge: PremiumTypography.displayLarge.copyWith(color: PremiumColors.darkText),
      displayMedium: PremiumTypography.displayMedium.copyWith(color: PremiumColors.darkText),
      displaySmall: PremiumTypography.displaySmall.copyWith(color: PremiumColors.darkText),
      headlineLarge: PremiumTypography.headlineLarge.copyWith(color: PremiumColors.darkText),
      headlineMedium: PremiumTypography.headlineMedium.copyWith(color: PremiumColors.darkText),
      headlineSmall: PremiumTypography.headlineSmall.copyWith(color: PremiumColors.darkText),
      bodyLarge: PremiumTypography.bodyLarge.copyWith(color: PremiumColors.darkText),
      bodyMedium: PremiumTypography.bodyMedium.copyWith(color: PremiumColors.darkTextSecondary),
      bodySmall: PremiumTypography.bodySmall.copyWith(color: PremiumColors.darkTextTertiary),
      labelLarge: PremiumTypography.labelLarge.copyWith(color: PremiumColors.darkText),
      labelMedium: PremiumTypography.labelMedium.copyWith(color: PremiumColors.darkTextSecondary),
      labelSmall: PremiumTypography.labelSmall.copyWith(color: PremiumColors.darkTextTertiary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surfacePrimary,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusXl),
        side: BorderSide(color: outlineColor),
      ),
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surfacePrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
    ),
  );
}
