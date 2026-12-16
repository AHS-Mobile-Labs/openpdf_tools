import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:openpdf_tools/config/premium_theme.dart';
import 'package:openpdf_tools/services/theme_service.dart' as theme_service;
import 'package:openpdf_tools/screens/all_tools_screen.dart';
import 'package:openpdf_tools/screens/compress_pdf_screen.dart';
import 'package:openpdf_tools/screens/convert_from_pdf_screen.dart';
import 'package:openpdf_tools/screens/convert_to_pdf_screen.dart';
import 'package:openpdf_tools/screens/dashboard_home_screen.dart';
import 'package:openpdf_tools/screens/downloads_screen.dart';
import 'package:openpdf_tools/screens/edit_pdf_screen.dart';
import 'package:openpdf_tools/screens/history_screen.dart';
import 'package:openpdf_tools/screens/merge_pdf_screen.dart';
import 'package:openpdf_tools/screens/pdf_from_images_screen.dart';
import 'package:openpdf_tools/screens/pdf_viewer_screen.dart';
import 'package:openpdf_tools/screens/repair_pdf_screen.dart';
import 'package:openpdf_tools/screens/settings_screen.dart';
import 'package:openpdf_tools/screens/sign_pdf_screen_refactored.dart';
import 'package:openpdf_tools/screens/split_pdf_screen.dart';
import 'package:openpdf_tools/screens/splash_screen.dart';

void main() {
  group('Global AppColorTheme Tests', () {
    test('Light theme exposes consistent neutral and brand tokens', () {
      final light = AppColorTheme.light();
      expect(light.isDark, isFalse);
      expect(light.bg, AppPaletteTokens.lightBg);
      expect(light.chrome, AppPaletteTokens.lightChrome);
      expect(light.surface, AppPaletteTokens.lightSurface);
      expect(light.surfaceHover, AppPaletteTokens.lightSurfaceHover);
      expect(light.surfaceSecondary, AppPaletteTokens.lightSurfaceSecondary);
      expect(light.textPrimary, AppPaletteTokens.lightText);
      expect(light.textSecondary, AppPaletteTokens.lightTextSecondary);
      expect(light.textTertiary, AppPaletteTokens.lightTextTertiary);
      expect(light.divider, AppPaletteTokens.lightDivider);
      expect(light.primary, AppPaletteTokens.brandRed);
      expect(light.accent, AppPaletteTokens.brandRed);
    });

    test('Dark Graphite and True Black OLED expose consistent shades', () {
      final graphite = AppColorTheme.dark();
      expect(graphite.isDark, isTrue);
      expect(graphite.trueBlack, isFalse);
      expect(graphite.bg, AppPaletteTokens.darkBg);
      expect(graphite.chrome, AppPaletteTokens.darkChrome);
      expect(graphite.surface, AppPaletteTokens.darkSurface);
      expect(graphite.surfaceHover, AppPaletteTokens.darkSurfaceHover);
      expect(graphite.surfaceSecondary, AppPaletteTokens.darkSurfaceSecondary);
      expect(graphite.divider, AppPaletteTokens.darkDivider);
      expect(graphite.primary, AppPaletteTokens.brandRed);
      expect(graphite.accent, AppPaletteTokens.brandRedDarkMode);

      final oled = AppColorTheme.dark(trueBlack: true);
      expect(oled.trueBlack, isTrue);
      expect(oled.bg, AppPaletteTokens.trueBlackBg);
      expect(oled.chrome, AppPaletteTokens.trueBlackChrome);
      expect(oled.surface, AppPaletteTokens.trueBlackSurface);
      expect(oled.surfaceHover, AppPaletteTokens.trueBlackSurfaceHover);
      expect(oled.surfaceSecondary, AppPaletteTokens.trueBlackSurfaceSecondary);
      expect(oled.divider, AppPaletteTokens.trueBlackDivider);
    });

    test('High contrast strengthens dividers in light and dark themes', () {
      final lightHc = AppColorTheme.light(highContrast: true);
      final darkHc = AppColorTheme.dark(highContrast: true);
      expect(lightHc.divider, AppPaletteTokens.lightDividerHighContrast);
      expect(darkHc.divider, AppPaletteTokens.darkDividerHighContrast);
    });

    test('ThemeData attaches AppColorTheme extension and maps scaffold/buttons', () {
      final lightTheme = createLightTheme();
      final lightExt = lightTheme.extension<AppColorTheme>();
      expect(lightExt, isNotNull);
      expect(lightTheme.scaffoldBackgroundColor, lightExt!.bg);
      expect(lightTheme.appBarTheme.backgroundColor, lightExt.chrome);

      final darkOledTheme = createDarkTheme(trueBlack: true, highContrast: true);
      final darkExt = darkOledTheme.extension<AppColorTheme>();
      expect(darkExt, isNotNull);
      expect(darkExt!.trueBlack, isTrue);
      expect(darkExt.highContrast, isTrue);
      expect(darkOledTheme.scaffoldBackgroundColor, AppPaletteTokens.trueBlackBg);
      expect(
        darkOledTheme.appBarTheme.backgroundColor,
        AppPaletteTokens.trueBlackChrome,
      );
      expect(
        darkOledTheme.colorScheme.surface,
        AppPaletteTokens.trueBlackSurface,
      );
      expect(
        darkOledTheme.colorScheme.outline,
        AppPaletteTokens.darkDividerHighContrast,
      );
    });

    testWidgets(
      'All screens share identical Scaffold backgroundColor across light, dark, and true-black modes',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final themeService = theme_service.ThemeService();
        await themeService.initialize();

        final screens = <Widget>[
          const SplashScreen(),
          const DashboardHomeScreen(),
          const AllToolsScreen(),
          const SettingsScreen(),
          const DownloadsScreen(),
          const HistoryScreen(),
          const MergePdfScreen(),
          const SplitPdfScreen(),
          const CompressPdfScreen(),
          const RepairPdfScreen(),
          const ConvertToPdfScreen(),
          const ConvertFromPdfScreen(),
          const PdfFromImagesScreen(),
          const SignPdfScreenRefactored(),
          const EditPdfScreen(),
          const PdfViewerScreen(),
        ];

        Future<void> verifyMode({
          required ThemeMode mode,
          required bool trueBlack,
          required Color expectedBg,
        }) async {
          await themeService.setThemeMode(
            mode == ThemeMode.dark
                ? theme_service.ThemeMode.dark
                : theme_service.ThemeMode.light,
          );
          await themeService.setTrueBlack(trueBlack);

          for (final screen in screens) {
            await tester.pumpWidget(
              ChangeNotifierProvider<theme_service.ThemeService>.value(
                value: themeService,
                child: MaterialApp(
                  theme: createLightTheme(),
                  darkTheme: createDarkTheme(trueBlack: trueBlack),
                  themeMode: mode,
                  home: screen,
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 300));

            final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
            expect(
              scaffold.backgroundColor,
              expectedBg,
              reason:
                  '${screen.runtimeType} had mismatched backgroundColor for mode=$mode trueBlack=$trueBlack',
            );
          }
        }

        await verifyMode(
          mode: ThemeMode.light,
          trueBlack: false,
          expectedBg: AppPaletteTokens.lightBg,
        );
        await verifyMode(
          mode: ThemeMode.dark,
          trueBlack: false,
          expectedBg: AppPaletteTokens.darkBg,
        );
        await verifyMode(
          mode: ThemeMode.dark,
          trueBlack: true,
          expectedBg: AppPaletteTokens.trueBlackBg,
        );
      },
    );
  });
}
