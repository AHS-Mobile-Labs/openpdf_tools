import 'package:flutter/material.dart';

/// Raw palette constants for the OpenPDF Tools global color system.
///
/// Light mode uses an Apple-inspired Paper & System Gray neutral ramp.
/// Dark mode uses Graphite (and optional Pure Black OLED) neutral steps.
/// OpenPDF Vermilion Red is the single primary accent across the application.
abstract final class AppPaletteTokens {
  // Light neutrals
  static const Color lightBg = Color(0xFFF5F5F7);
  static const Color lightChrome = Color(0xFFF9F9FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceHover = Color(0xFFFAFAFC);
  static const Color lightSurfaceSecondary = Color(0xFFEEEEF2);
  static const Color lightReaderBg = Color(0xFFEFF1F5);
  static const Color lightText = Color(0xFF1D1D1F);
  static const Color lightTextSecondary = Color(0xFF52525B);
  static const Color lightTextTertiary = Color(0xFF6E6E73);
  static const Color lightDivider = Color(0x14000000);
  static const Color lightDividerHighContrast = Color(0x4D000000);

  // Dark Graphite neutrals
  static const Color darkBg = Color(0xFF141416);
  static const Color darkChrome = Color(0xFF18181A);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceHover = Color(0xFF222225);
  static const Color darkSurfaceSecondary = Color(0xFF2C2C2E);
  static const Color darkReaderBg = Color(0xFF141416);
  static const Color darkText = Color(0xFFF5F5F7);
  static const Color darkTextSecondary = Color(0xFFA1A1A6);
  static const Color darkTextTertiary = Color(0xFF8E8E93);
  static const Color darkDivider = Color(0x14FFFFFF);
  static const Color darkDividerHighContrast = Color(0x4DFFFFFF);

  // True Black (OLED) neutrals
  static const Color trueBlackBg = Color(0xFF000000);
  static const Color trueBlackChrome = Color(0xFF0A0A0C);
  static const Color trueBlackSurface = Color(0xFF121214);
  static const Color trueBlackSurfaceHover = Color(0xFF18181B);
  static const Color trueBlackSurfaceSecondary = Color(0xFF1C1C1E);
  static const Color trueBlackDivider = Color(0x1FFFFFFF);

  // Brand Accent (OpenPDF Vermilion Red)
  static const Color brandRed = Color(0xFFE1251B);
  static const Color brandRedHover = Color(0xFFC71A11);
  static const Color brandRedDarkMode = Color(0xFFFF453A);
  static const Color onBrand = Color(0xFFFFFFFF);

  // Semantic Colors
  static const Color successLight = Color(0xFF16A34A);
  static const Color successDark = Color(0xFF30D158);
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFFF9F0A);
  static const Color errorLight = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFFF453A);
  static const Color infoLight = Color(0xFF007AFF);
  static const Color infoDark = Color(0xFF0A84FF);
  static const Color purpleAccent = Color(0xFF5856D6);

  // Reader Night Mode & Floating Overlay Surfaces
  static const Color nightBg = Color(0xFF0A0A0A);
  static const Color nightCanvasBg = Color(0xFF050505);
  static const Color nightChrome = Color(0xFF121212);
  static const Color scrim = Color(0xBF000000);
  static const Color floatingToolbarBg = Color(0xD9141416);
  static const Color floatingToolbarBgNight = Color(0xEB0A0A0C);
  static const Color floatingToolbarBorder = Color(0x1FFFFFFF);
  static const Color floatingToolbarChip = Color(0x24FFFFFF);
  static const Color floatingToolbarText = Color(0xFFFFFFFF);
  static const Color floatingToolbarTextMuted = Color(0xB3FFFFFF);
}

/// PDF content ink, paper, highlight, and stamp colors (document-space colors
/// rendered onto white PDF sheets rather than app UI chrome).
abstract final class PdfInkColors {
  static const Color paperWhite = Color(0xFFFFFFFF);
  static const Color inkBlack = Color(0xFF000000);
  static const Color inkBlue = Color(0xFF0D47A1);
  static const Color inkRoyalBlue = Color(0xFF1565C0);
  static const Color inkRed = Color(0xFFC62828);
  static const Color inkGreen = Color(0xFF2E7D32);
  static const Color inkPurple = Color(0xFF6A1B9A);
  static const Color inkOrange = Color(0xFFE65100);

  static const Color highlightYellow = Color(0x66FFEB3B);
  static const Color highlightGreen = Color(0x6600E676);
  static const Color highlightPink = Color(0x66FF4081);
  static const Color highlightBlue = Color(0x6600B0FF);
  static const Color highlightOrange = Color(0x66FF9100);

  static const Color searchCurrentMatch = Color(0xFFFFC107);
  static const Color searchOtherMatch = Color(0xFFFFFF00);

  static const List<Color> textPalette = [
    inkBlack,
    inkRoyalBlue,
    inkRed,
    inkGreen,
    inkPurple,
    inkOrange,
  ];

  static const List<Color> penPalette = [
    inkBlack,
    inkRoyalBlue,
    inkRed,
    inkGreen,
    inkPurple,
    paperWhite,
  ];

  static const List<Color> highlighterPalette = [
    highlightYellow,
    highlightGreen,
    highlightPink,
    highlightBlue,
    highlightOrange,
  ];

  static const Color stampApproved = Color(0xFF2E7D32);
  static const Color stampConfidential = Color(0xFFC62828);
  static const Color stampDraft = Color(0xFFEF6C00);
  static const Color stampPaid = Color(0xFF1565C0);
  static const Color stampUrgent = Color(0xFFD84315);
  static const Color stampFinal = Color(0xFF00695C);
}

/// Global semantic color theme attached to [ThemeData] via [ThemeExtension].
///
/// Every page, scaffold, chrome bar, card, button, dialog, chip, and text
/// element should read its colors from `context.appColors` so light, dark,
/// true-black OLED, and high-contrast modes stay 100% consistent everywhere.
@immutable
class AppColorTheme extends ThemeExtension<AppColorTheme> {
  final bool isDark;
  final bool trueBlack;
  final bool highContrast;

  // Surfaces & Backgrounds
  final Color bg;
  final Color chrome;
  final Color surface;
  final Color surfaceHover;
  final Color surfaceSecondary;
  final Color readerBg;

  // Text & Borders
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color divider;

  // Primary Brand & Accent
  final Color primary;
  final Color primaryHover;
  final Color onPrimary;
  final Color accent;
  final Color accentSoft;

  // Semantic States
  final Color success;
  final Color successSoft;
  final Color onSuccess;
  final Color warning;
  final Color warningSoft;
  final Color error;
  final Color errorSoft;
  final Color onError;
  final Color info;
  final Color infoSoft;

  // Interactive & Overlay Tokens
  final Color hoverOverlay;
  final Color highlightOverlay;
  final Color scrollbarThumb;
  final Color snackBarBg;
  final Color snackBarText;
  final Color scrim;
  final Color shadowColor;

  const AppColorTheme({
    required this.isDark,
    required this.trueBlack,
    required this.highContrast,
    required this.bg,
    required this.chrome,
    required this.surface,
    required this.surfaceHover,
    required this.surfaceSecondary,
    required this.readerBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.divider,
    required this.primary,
    required this.primaryHover,
    required this.onPrimary,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.successSoft,
    required this.onSuccess,
    required this.warning,
    required this.warningSoft,
    required this.error,
    required this.errorSoft,
    required this.onError,
    required this.info,
    required this.infoSoft,
    required this.hoverOverlay,
    required this.highlightOverlay,
    required this.scrollbarThumb,
    required this.snackBarBg,
    required this.snackBarText,
    required this.scrim,
    required this.shadowColor,
  });

  factory AppColorTheme.light({bool highContrast = false}) {
    return AppColorTheme(
      isDark: false,
      trueBlack: false,
      highContrast: highContrast,
      bg: AppPaletteTokens.lightBg,
      chrome: AppPaletteTokens.lightChrome,
      surface: AppPaletteTokens.lightSurface,
      surfaceHover: AppPaletteTokens.lightSurfaceHover,
      surfaceSecondary: AppPaletteTokens.lightSurfaceSecondary,
      readerBg: AppPaletteTokens.lightReaderBg,
      textPrimary: AppPaletteTokens.lightText,
      textSecondary: AppPaletteTokens.lightTextSecondary,
      textTertiary: AppPaletteTokens.lightTextTertiary,
      divider: highContrast
          ? AppPaletteTokens.lightDividerHighContrast
          : AppPaletteTokens.lightDivider,
      primary: AppPaletteTokens.brandRed,
      primaryHover: AppPaletteTokens.brandRedHover,
      onPrimary: AppPaletteTokens.onBrand,
      accent: AppPaletteTokens.brandRed,
      accentSoft: AppPaletteTokens.brandRed.withValues(alpha: 0.10),
      success: AppPaletteTokens.successLight,
      successSoft: AppPaletteTokens.successLight.withValues(alpha: 0.10),
      onSuccess: AppPaletteTokens.onBrand,
      warning: AppPaletteTokens.warningLight,
      warningSoft: AppPaletteTokens.warningLight.withValues(alpha: 0.10),
      error: AppPaletteTokens.errorLight,
      errorSoft: AppPaletteTokens.errorLight.withValues(alpha: 0.08),
      onError: AppPaletteTokens.onBrand,
      info: AppPaletteTokens.infoLight,
      infoSoft: AppPaletteTokens.infoLight.withValues(alpha: 0.10),
      hoverOverlay: const Color(0x08000000),
      highlightOverlay: const Color(0x0A000000),
      scrollbarThumb: const Color(0x2E000000),
      snackBarBg: AppPaletteTokens.lightText,
      snackBarText: AppPaletteTokens.onBrand,
      scrim: AppPaletteTokens.scrim,
      shadowColor: const Color(0x0A000000),
    );
  }

  factory AppColorTheme.dark({
    bool trueBlack = false,
    bool highContrast = false,
  }) {
    final bgColor = trueBlack
        ? AppPaletteTokens.trueBlackBg
        : AppPaletteTokens.darkBg;
    final chromeColor = trueBlack
        ? AppPaletteTokens.trueBlackChrome
        : AppPaletteTokens.darkChrome;
    final surfaceColor = trueBlack
        ? AppPaletteTokens.trueBlackSurface
        : AppPaletteTokens.darkSurface;
    final surfaceHoverColor = trueBlack
        ? AppPaletteTokens.trueBlackSurfaceHover
        : AppPaletteTokens.darkSurfaceHover;
    final surfaceSecondaryColor = trueBlack
        ? AppPaletteTokens.trueBlackSurfaceSecondary
        : AppPaletteTokens.darkSurfaceSecondary;
    final dividerColor = highContrast
        ? AppPaletteTokens.darkDividerHighContrast
        : (trueBlack
            ? AppPaletteTokens.trueBlackDivider
            : AppPaletteTokens.darkDivider);

    return AppColorTheme(
      isDark: true,
      trueBlack: trueBlack,
      highContrast: highContrast,
      bg: bgColor,
      chrome: chromeColor,
      surface: surfaceColor,
      surfaceHover: surfaceHoverColor,
      surfaceSecondary: surfaceSecondaryColor,
      readerBg: bgColor,
      textPrimary: AppPaletteTokens.darkText,
      textSecondary: AppPaletteTokens.darkTextSecondary,
      textTertiary: AppPaletteTokens.darkTextTertiary,
      divider: dividerColor,
      primary: AppPaletteTokens.brandRed,
      primaryHover: AppPaletteTokens.brandRedHover,
      onPrimary: AppPaletteTokens.onBrand,
      accent: AppPaletteTokens.brandRedDarkMode,
      accentSoft: AppPaletteTokens.brandRed.withValues(alpha: 0.18),
      success: AppPaletteTokens.successDark,
      successSoft: AppPaletteTokens.successDark.withValues(alpha: 0.18),
      onSuccess: AppPaletteTokens.onBrand,
      warning: AppPaletteTokens.warningDark,
      warningSoft: AppPaletteTokens.warningDark.withValues(alpha: 0.18),
      error: AppPaletteTokens.errorDark,
      errorSoft: AppPaletteTokens.errorDark.withValues(alpha: 0.16),
      onError: AppPaletteTokens.onBrand,
      info: AppPaletteTokens.infoDark,
      infoSoft: AppPaletteTokens.infoDark.withValues(alpha: 0.18),
      hoverOverlay: const Color(0x0AFFFFFF),
      highlightOverlay: const Color(0x0DFFFFFF),
      scrollbarThumb: const Color(0x33FFFFFF),
      snackBarBg: surfaceSecondaryColor,
      snackBarText: AppPaletteTokens.darkText,
      scrim: AppPaletteTokens.scrim,
      shadowColor: Colors.transparent,
    );
  }

  /// Resolves the active [AppColorTheme] from the nearest [Theme], falling back
  /// cleanly to [AppColorTheme.light] or [AppColorTheme.dark] if a widget is
  /// rendered in a bare [MaterialApp] (e.g. isolated widget tests).
  static AppColorTheme of(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorTheme>();
    if (ext != null) return ext;
    return theme.brightness == Brightness.dark
        ? AppColorTheme.dark()
        : AppColorTheme.light();
  }

  @override
  AppColorTheme copyWith({
    bool? isDark,
    bool? trueBlack,
    bool? highContrast,
    Color? bg,
    Color? chrome,
    Color? surface,
    Color? surfaceHover,
    Color? surfaceSecondary,
    Color? readerBg,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? divider,
    Color? primary,
    Color? primaryHover,
    Color? onPrimary,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? successSoft,
    Color? onSuccess,
    Color? warning,
    Color? warningSoft,
    Color? error,
    Color? errorSoft,
    Color? onError,
    Color? info,
    Color? infoSoft,
    Color? hoverOverlay,
    Color? highlightOverlay,
    Color? scrollbarThumb,
    Color? snackBarBg,
    Color? snackBarText,
    Color? scrim,
    Color? shadowColor,
  }) {
    return AppColorTheme(
      isDark: isDark ?? this.isDark,
      trueBlack: trueBlack ?? this.trueBlack,
      highContrast: highContrast ?? this.highContrast,
      bg: bg ?? this.bg,
      chrome: chrome ?? this.chrome,
      surface: surface ?? this.surface,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      readerBg: readerBg ?? this.readerBg,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      divider: divider ?? this.divider,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
      onError: onError ?? this.onError,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      hoverOverlay: hoverOverlay ?? this.hoverOverlay,
      highlightOverlay: highlightOverlay ?? this.highlightOverlay,
      scrollbarThumb: scrollbarThumb ?? this.scrollbarThumb,
      snackBarBg: snackBarBg ?? this.snackBarBg,
      snackBarText: snackBarText ?? this.snackBarText,
      scrim: scrim ?? this.scrim,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  AppColorTheme lerp(ThemeExtension<AppColorTheme>? other, double t) {
    if (other is! AppColorTheme) return this;
    return AppColorTheme(
      isDark: t < 0.5 ? isDark : other.isDark,
      trueBlack: t < 0.5 ? trueBlack : other.trueBlack,
      highContrast: t < 0.5 ? highContrast : other.highContrast,
      bg: Color.lerp(bg, other.bg, t)!,
      chrome: Color.lerp(chrome, other.chrome, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      surfaceSecondary: Color.lerp(surfaceSecondary, other.surfaceSecondary, t)!,
      readerBg: Color.lerp(readerBg, other.readerBg, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      hoverOverlay: Color.lerp(hoverOverlay, other.hoverOverlay, t)!,
      highlightOverlay: Color.lerp(highlightOverlay, other.highlightOverlay, t)!,
      scrollbarThumb: Color.lerp(scrollbarThumb, other.scrollbarThumb, t)!,
      snackBarBg: Color.lerp(snackBarBg, other.snackBarBg, t)!,
      snackBarText: Color.lerp(snackBarText, other.snackBarText, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

/// Shorthand extension to access [AppColorTheme] directly from any [BuildContext].
extension AppColorThemeContext on BuildContext {
  AppColorTheme get appColors => AppColorTheme.of(this);
}
