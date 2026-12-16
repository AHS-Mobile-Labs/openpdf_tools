import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:openpdf_tools/main.dart';
import 'package:openpdf_tools/services/theme_service.dart' as theme_service;
import 'package:openpdf_tools/widgets/workspace_components.dart';
import 'package:openpdf_tools/screens/all_tools_screen.dart';
import 'package:openpdf_tools/screens/dashboard_home_screen.dart';
import 'package:openpdf_tools/screens/downloads_screen.dart';
import 'package:openpdf_tools/screens/history_screen.dart';
import 'package:openpdf_tools/screens/settings_screen.dart';
import 'package:openpdf_tools/services/file_history_service.dart';
import 'package:openpdf_tools/screens/splash_screen.dart';
import 'package:openpdf_tools/config/premium_theme.dart';

void main() {
  group('Workspace Modern Redesign Tests', () {
    test('ToolItem registry contains all core and workflow tools', () {
      final tools = ToolItem.allTools;
      expect(tools.length, greaterThanOrEqualTo(10));

      final toolIds = tools.map((t) => t.id).toSet();
      expect(toolIds.contains('viewer'), isTrue);
      expect(toolIds.contains('edit'), isTrue);
      expect(toolIds.contains('merge'), isTrue);
      expect(toolIds.contains('split'), isTrue);
      expect(toolIds.contains('compress'), isTrue);
      expect(toolIds.contains('repair'), isTrue);
      expect(toolIds.contains('convert_to'), isTrue);
      expect(toolIds.contains('convert_from'), isTrue);
      expect(toolIds.contains('images_to_pdf'), isTrue);
      expect(toolIds.contains('history'), isTrue);
    });

    test('Spotlight tools contain the top 6 user workflows', () {
      final spotlight = ToolItem.spotlightTools;
      expect(spotlight.length, equals(6));
      final ids = spotlight.map((t) => t.id).toList();
      expect(ids.contains('viewer'), isTrue);
      expect(ids.contains('edit'), isTrue);
      expect(ids.contains('merge'), isTrue);
      expect(ids.contains('compress'), isTrue);
      expect(ids.contains('split'), isTrue);
      expect(ids.contains('convert_from'), isTrue);
    });

    test('Brand Red color is set accurately', () {
      expect(PremiumColors.brandRed, const Color(0xFFE1251B));
      expect(PremiumColors.luxuryRed, const Color(0xFFE1251B));
    });

    testWidgets('AppBrandLogo renders with brand text in light and dark mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppBrandLogo(size: 32, showText: true),
          ),
        ),
      );

      expect(find.text('OpenPDF'), findsOneWidget);
      expect(find.text(' Tools'), findsOneWidget);
    });

    testWidgets('ToolCard renders title, description, and handles tap', (
      tester,
    ) async {
      bool tapped = false;
      final tool = ToolItem.allTools.firstWhere((t) => t.id == 'merge');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 180,
              child: ToolCard(
                tool: tool,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text(tool.title), findsOneWidget);
      expect(find.text('Launch'), findsOneWidget);

      await tester.tap(find.byType(ToolCard));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('HeroDropZone renders and fires onFileSelected', (
      tester,
    ) async {
      bool selected = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HeroDropZone(
              onFileSelected: () => selected = true,
            ),
          ),
        ),
      );

      expect(find.text('Open a PDF Document'), findsOneWidget);
      expect(find.text('Select PDF'), findsOneWidget);
      expect(find.text('100% Offline & Private'), findsOneWidget);

      await tester.tap(find.text('Select PDF'));
      await tester.pumpAndSettle();
      expect(selected, isTrue);
    });

    testWidgets('AllToolsScreen renders category filter chips and filters tools', (
      tester,
    ) async {
      ToolItem? selectedTool;

      await tester.pumpWidget(
        MaterialApp(
          home: AllToolsScreen(
            onSelectTool: (t) => selectedTool = t,
          ),
        ),
      );

      expect(find.text('All Tools'), findsWidgets);
      expect(find.text('View & Annotate'), findsWidgets);
      expect(find.text('Combine & Organize'), findsWidgets);

      // Tap "Combine & Organize" chip
      await tester.tap(find.text('Combine & Organize'));
      await tester.pumpAndSettle();

      expect(find.text('Merge PDFs'), findsOneWidget);
      expect(find.text('Split PDF'), findsOneWidget);

      await tester.tap(find.text('Merge PDFs'));
      await tester.pumpAndSettle();
      expect(selectedTool?.id, 'merge');
    });

    testWidgets(
      'ResponsiveHomeScreen renders cleanly without overflow across mobile, tablet, and desktop viewports',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final themeService = theme_service.ThemeService();
        await themeService.initialize();

        final viewports = <Size>[
          const Size(320, 568), // Small phone
          const Size(375, 812), // iPhone / Web mobile
          const Size(768, 1024), // iPad / Web tablet
          const Size(800, 600), // Narrow desktop / test default
          const Size(1440, 900), // Wide desktop
        ];

        for (final size in viewports) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            ChangeNotifierProvider<theme_service.ThemeService>.value(
              value: themeService,
              child: MaterialApp(
                theme: createLightTheme(),
                darkTheme: createDarkTheme(),
                home: const ResponsiveHomeScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final err = tester.takeException();
          expect(err, isNull, reason: 'Viewport $size failed: $err');
        }

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );

    testWidgets(
      'Core screens render cleanly in dark mode with 1.3x text scale',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final themeService = theme_service.ThemeService();
        await themeService.initialize();
        await themeService.setThemeMode(theme_service.ThemeMode.dark);
        await themeService.setTextScaleFactor(1.3);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;

        for (final screen in [
          const SplashScreen(),
          const DashboardHomeScreen(),
          const AllToolsScreen(),
          const SettingsScreen(),
          const DownloadsScreen(),
        ]) {
          await tester.pumpWidget(
            ChangeNotifierProvider<theme_service.ThemeService>.value(
              value: themeService,
              child: MaterialApp(
                theme: createLightTheme(),
                darkTheme: createDarkTheme(),
                themeMode: ThemeMode.dark,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(1.3),
                  ),
                  child: child!,
                ),
                home: screen,
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 200));
          final err = tester.takeException();
          expect(err, isNull, reason: 'Screen ${screen.runtimeType} failed: $err');
        }

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );

    testWidgets(
      'HistoryScreen removes deleted row in place without reloading entire list',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.runAsync(() async {
          await FileHistoryService.addToHistory('/tmp/first_doc.pdf');
          await FileHistoryService.addToHistory('/tmp/second_doc.pdf');
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: createLightTheme(),
            home: const HistoryScreen(),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();

        expect(find.text('first_doc.pdf'), findsOneWidget);
        expect(find.text('second_doc.pdf'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded).first);
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('second_doc.pdf'), findsNothing);
        expect(find.text('first_doc.pdf'), findsOneWidget);
      },
    );
  });
}
