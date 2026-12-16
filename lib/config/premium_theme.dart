import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'app_color_theme.dart';

export 'app_color_theme.dart';

class PremiumColors {
  // Apple-style Light Palette (Paper & System Gray)
  static const Color lightBg = AppPaletteTokens.lightBg;
  static const Color lightChrome = AppPaletteTokens.lightChrome;
  static const Color lightSurfacePrimary = AppPaletteTokens.lightSurface;
  static const Color lightSurfaceSecondary =
      AppPaletteTokens.lightSurfaceSecondary;
  static const Color lightText = AppPaletteTokens.lightText;
  static const Color lightTextSecondary = AppPaletteTokens.lightTextSecondary;
  static const Color lightTextTertiary = AppPaletteTokens.lightTextTertiary;
  static const Color lightDivider = AppPaletteTokens.lightDivider;

  // Apple-style Dark Palette (Graphite)
  static const Color darkBg = AppPaletteTokens.darkBg;
  static const Color darkChrome = AppPaletteTokens.darkChrome;
  static const Color darkSurfacePrimary = AppPaletteTokens.darkSurface;
  static const Color darkSurfaceSecondary =
      AppPaletteTokens.darkSurfaceSecondary;
  static const Color darkText = AppPaletteTokens.darkText;
  static const Color darkTextSecondary = AppPaletteTokens.darkTextSecondary;
  static const Color darkTextTertiary = AppPaletteTokens.darkTextTertiary;
  static const Color darkDivider = AppPaletteTokens.darkDivider;

  // Brand & Semantic Colors (Single primary accent: OpenPDF Vermilion Red)
  static const Color brandRed = AppPaletteTokens.brandRed;
  static const Color brandRedHover = AppPaletteTokens.brandRedHover;
  static const Color brandRedDarkMode = AppPaletteTokens.brandRedDarkMode;
  static const Color luxuryRed = AppPaletteTokens.brandRed;
  static const Color luxuryGold = AppPaletteTokens.warningLight;
  static const Color luxuryBlue = AppPaletteTokens.infoLight;
  static const Color luxuryPurple = AppPaletteTokens.purpleAccent;
  static const Color luxuryGreen = AppPaletteTokens.successLight;

  static const Color success = AppPaletteTokens.successLight;
  static const Color successDark = AppPaletteTokens.successDark;
  static const Color warning = AppPaletteTokens.warningLight;
  static const Color warningDark = AppPaletteTokens.warningDark;
  static const Color error = AppPaletteTokens.errorLight;
  static const Color errorDark = AppPaletteTokens.errorDark;
  static const Color info = AppPaletteTokens.infoLight;
  static const Color infoDark = AppPaletteTokens.infoDark;

  static Color bg(bool isDark, {bool trueBlack = false}) => isDark
      ? (trueBlack ? AppPaletteTokens.trueBlackBg : darkBg)
      : lightBg;

  static Color chrome(bool isDark, {bool trueBlack = false}) => isDark
      ? (trueBlack ? AppPaletteTokens.trueBlackChrome : darkChrome)
      : lightChrome;

  static Color surface(bool isDark, {bool trueBlack = false}) => isDark
      ? (trueBlack ? AppPaletteTokens.trueBlackSurface : darkSurfacePrimary)
      : lightSurfacePrimary;

  static Color surfaceSecondary(bool isDark, {bool trueBlack = false}) => isDark
      ? (trueBlack
            ? AppPaletteTokens.trueBlackSurfaceSecondary
            : darkSurfaceSecondary)
      : lightSurfaceSecondary;

  static Color textPrimary(bool isDark) => isDark ? darkText : lightText;
  static Color textSecondary(bool isDark) =>
      isDark ? darkTextSecondary : lightTextSecondary;
  static Color textTertiary(bool isDark) =>
      isDark ? darkTextTertiary : lightTextTertiary;

  static Color divider(bool isDark, {bool highContrast = false}) {
    if (highContrast) {
      return isDark
          ? AppPaletteTokens.darkDividerHighContrast
          : AppPaletteTokens.lightDividerHighContrast;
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

ThemeData _buildThemeFromColors(
  AppColorTheme colors, {
  required bool reduceMotion,
}) {
  final isDark = colors.isDark;
  final brightness = isDark ? Brightness.dark : Brightness.light;
  final colorScheme = isDark
      ? ColorScheme.dark(
          primary: colors.primary,
          onPrimary: colors.onPrimary,
          secondary: colors.textPrimary,
          onSecondary: colors.bg,
          surface: colors.surface,
          onSurface: colors.textPrimary,
          surfaceContainerLow: colors.chrome,
          surfaceContainerHighest: colors.surfaceSecondary,
          error: colors.error,
          onError: colors.onError,
          outline: colors.divider,
          outlineVariant: colors.divider,
        )
      : ColorScheme.light(
          primary: colors.primary,
          onPrimary: colors.onPrimary,
          secondary: colors.textPrimary,
          onSecondary: colors.onPrimary,
          surface: colors.surface,
          onSurface: colors.textPrimary,
          surfaceContainerLow: colors.chrome,
          surfaceContainerHighest: colors.surfaceSecondary,
          error: colors.error,
          onError: colors.onError,
          outline: colors.divider,
          outlineVariant: colors.divider,
        );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    primaryColor: colors.primary,
    scaffoldBackgroundColor: colors.bg,
    canvasColor: colors.surface,
    cardColor: colors.surface,
    dividerColor: colors.divider,
    splashFactory: InkSparkle.splashFactory,
    highlightColor: colors.highlightOverlay,
    hoverColor: colors.hoverOverlay,
    extensions: <ThemeExtension<dynamic>>[colors],
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: brightness,
      primaryColor: colors.primary,
      scaffoldBackgroundColor: colors.bg,
      barBackgroundColor: colors.chrome,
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
    colorScheme: colorScheme,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.chrome,
      foregroundColor: colors.textPrimary,
      iconTheme: IconThemeData(color: colors.textPrimary),
      actionsIconTheme: IconThemeData(color: colors.textSecondary),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: PremiumTypography.headlineMedium.copyWith(
        color: colors.textPrimary,
      ),
      shape: Border(
        bottom: BorderSide(color: colors.divider, width: 1),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: colors.chrome,
      selectedItemColor: colors.accent,
      unselectedItemColor: colors.textTertiary,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    iconTheme: IconThemeData(color: colors.textPrimary),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: colors.textSecondary,
        disabledForegroundColor: colors.textTertiary,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        disabledBackgroundColor: colors.surfaceSecondary,
        disabledForegroundColor: colors.textTertiary,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size(0, PremiumSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        ),
        textStyle: PremiumTypography.labelLarge.copyWith(
          color: colors.onPrimary,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        disabledBackgroundColor: colors.surfaceSecondary,
        disabledForegroundColor: colors.textTertiary,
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
        foregroundColor: colors.accent,
        disabledForegroundColor: colors.textTertiary,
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
        foregroundColor: colors.textPrimary,
        backgroundColor: isDark ? colors.surfaceSecondary : colors.surface,
        disabledForegroundColor: colors.textTertiary,
        minimumSize: const Size(0, PremiumSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        ),
        side: BorderSide(color: colors.divider, width: 1),
        textStyle: PremiumTypography.labelLarge,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.primary;
          return colors.surfaceSecondary;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.onPrimary;
          return colors.textPrimary;
        }),
        side: WidgetStateProperty.all(BorderSide(color: colors.divider)),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
          ),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surface,
      selectedColor: colors.primary,
      disabledColor: colors.surfaceSecondary,
      secondarySelectedColor: colors.accentSoft,
      labelStyle: PremiumTypography.labelMedium.copyWith(
        color: colors.textPrimary,
      ),
      secondaryLabelStyle: PremiumTypography.labelMedium.copyWith(
        color: colors.onPrimary,
      ),
      side: BorderSide(color: colors.divider),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusCircle),
      ),
      showCheckmark: false,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.textTertiary;
        return colors.onPrimary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.primary;
        return colors.surfaceSecondary;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.transparent;
        return colors.divider;
      }),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.primary;
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(colors.onPrimary),
      side: BorderSide(color: colors.textTertiary, width: 1.5),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: colors.primary,
      inactiveTrackColor: colors.surfaceSecondary,
      thumbColor: colors.primary,
      overlayColor: colors.accentSoft,
      valueIndicatorColor: colors.snackBarBg,
      valueIndicatorTextStyle: PremiumTypography.labelSmall.copyWith(
        color: colors.snackBarText,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.surfaceSecondary,
      circularTrackColor: colors.surfaceSecondary,
    ),
    cardTheme: CardThemeData(
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        side: BorderSide(color: colors.divider, width: 1),
      ),
      shadowColor: Colors.transparent,
      margin: EdgeInsets.zero,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: colors.textSecondary,
      textColor: colors.textPrimary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: BorderSide(color: colors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: BorderSide(color: colors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: BorderSide(color: colors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        borderSide: BorderSide(color: colors.error),
      ),
      hintStyle: PremiumTypography.bodyMedium.copyWith(
        color: colors.textTertiary,
      ),
      labelStyle: PremiumTypography.bodyMedium.copyWith(
        color: colors.textPrimary,
      ),
      floatingLabelStyle: PremiumTypography.labelMedium.copyWith(
        color: colors.accent,
      ),
      prefixIconColor: colors.textSecondary,
      suffixIconColor: colors.textSecondary,
    ),
    dividerTheme: DividerThemeData(
      color: colors.divider,
      thickness: 1,
      space: 1,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.all(6),
      radius: const Radius.circular(999),
      thumbColor: WidgetStateProperty.all(colors.scrollbarThumb),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.snackBarBg,
      contentTextStyle: PremiumTypography.bodyMedium.copyWith(
        color: colors.snackBarText,
      ),
      actionTextColor: colors.accent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        side: isDark ? BorderSide(color: colors.divider) : BorderSide.none,
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colors.snackBarBg,
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusXs),
        border: isDark ? Border.all(color: colors.divider) : null,
      ),
      textStyle: PremiumTypography.labelSmall.copyWith(
        color: colors.snackBarText,
      ),
    ),
    textTheme: TextTheme(
      displayLarge: PremiumTypography.displayLarge.copyWith(
        color: colors.textPrimary,
      ),
      displayMedium: PremiumTypography.displayMedium.copyWith(
        color: colors.textPrimary,
      ),
      displaySmall: PremiumTypography.displaySmall.copyWith(
        color: colors.textPrimary,
      ),
      headlineLarge: PremiumTypography.headlineLarge.copyWith(
        color: colors.textPrimary,
      ),
      headlineMedium: PremiumTypography.headlineMedium.copyWith(
        color: colors.textPrimary,
      ),
      headlineSmall: PremiumTypography.headlineSmall.copyWith(
        color: colors.textPrimary,
      ),
      bodyLarge: PremiumTypography.bodyLarge.copyWith(
        color: colors.textPrimary,
      ),
      bodyMedium: PremiumTypography.bodyMedium.copyWith(
        color: colors.textSecondary,
      ),
      bodySmall: PremiumTypography.bodySmall.copyWith(
        color: colors.textTertiary,
      ),
      labelLarge: PremiumTypography.labelLarge.copyWith(
        color: colors.textPrimary,
      ),
      labelMedium: PremiumTypography.labelMedium.copyWith(
        color: colors.textSecondary,
      ),
      labelSmall: PremiumTypography.labelSmall.copyWith(
        color: colors.textTertiary,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      titleTextStyle: PremiumTypography.headlineMedium.copyWith(
        color: colors.textPrimary,
      ),
      contentTextStyle: PremiumTypography.bodyMedium.copyWith(
        color: colors.textSecondary,
      ),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusXl),
        side: BorderSide(color: colors.divider),
      ),
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: colors.textTertiary,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        side: BorderSide(color: colors.divider),
      ),
      textStyle: PremiumTypography.bodyMedium.copyWith(
        color: colors.textPrimary,
      ),
    ),
  );
}

ThemeData createLightTheme({
  bool highContrast = false,
  bool reduceMotion = false,
}) {
  return _buildThemeFromColors(
    AppColorTheme.light(highContrast: highContrast),
    reduceMotion: reduceMotion,
  );
}

ThemeData createDarkTheme({
  bool trueBlack = false,
  bool highContrast = false,
  bool reduceMotion = false,
}) {
  return _buildThemeFromColors(
    AppColorTheme.dark(trueBlack: trueBlack, highContrast: highContrast),
    reduceMotion: reduceMotion,
  );
}
