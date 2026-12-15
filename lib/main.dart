import 'dart:io' show File;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'screens/splash_screen.dart';
import 'screens/pdf_viewer_screen.dart';
import 'screens/compress_pdf_screen.dart';
import 'screens/convert_to_pdf_screen.dart';
import 'screens/convert_from_pdf_screen.dart';
import 'screens/history_screen.dart';
import 'screens/edit_pdf_screen.dart';
import 'screens/pdf_from_images_screen.dart';
import 'screens/dashboard_home_screen.dart';
import 'screens/repair_pdf_screen.dart';
import 'screens/merge_pdf_screen.dart';
import 'screens/split_pdf_screen.dart';
import 'screens/sign_pdf_screen_refactored.dart';
import 'screens/all_tools_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/downloads_screen.dart';
import 'widgets/modern_navigation.dart';
import 'widgets/workspace_components.dart';
import 'config/app_config.dart';
import 'config/premium_theme.dart';
import 'utils/platform_helper.dart';
import 'utils/platform_file_handler.dart';
import 'utils/responsive_helper.dart';
import 'utils/uri_to_file.dart';
import 'services/pdf_opener_service.dart';
import 'services/file_history_service.dart';
import 'services/theme_service.dart' as theme_service;

const String _appTitle = AppConfig.appTitle;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('[main] Flutter binding initialized, starting app initialization');
  if (PlatformHelper.isMobile) {
    try {
      debugPrint(
        '[main] Requesting file permissions for ${PlatformHelper.platformName}',
      );
      final granted = await PlatformFileHandler.requestFilePermissions();
      if (granted) {
        debugPrint('[main] File permissions granted successfully');
      } else {
        debugPrint(
          '[main] File permissions denied - app will attempt limited functionality',
        );
      }
    } catch (e) {
      debugPrint('[main] Error requesting permissions: $e');
    }
  }
  final themeService = theme_service.ThemeService();
  try {
    await themeService.initialize();
    debugPrint('[main] Theme service initialized');
  } catch (e) {
    debugPrint('[main] Error initializing theme service: $e');
  }
  debugPrint('[main] Starting app with safe initialization');
  runApp(
    ChangeNotifierProvider<theme_service.ThemeService>.value(
      value: themeService,
      child: const OpenPDFToolsApp(),
    ),
  );
}

class OpenPDFToolsApp extends StatefulWidget {
  const OpenPDFToolsApp({super.key});
  @override
  State<OpenPDFToolsApp> createState() => _OpenPDFToolsAppState();
}

class _OpenPDFToolsAppState extends State<OpenPDFToolsApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<List<SharedMediaFile>>? _intentSub;
  late PDFOpenerService _pdfOpenerService;
  bool _pdfOpenerServiceInitialized = false;

  @override
  void initState() {
    super.initState();
    debugPrint('[_OpenPDFToolsAppState] initState called');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('[_OpenPDFToolsAppState] addPostFrameCallback triggered');
      Future.delayed(const Duration(milliseconds: 100), () {
        _initializePlatformServices();
      });
    });
    if (!kIsWeb && PlatformHelper.isAndroid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 150), () {
          _initAndroidShareHandling();
        });
      });
    }
  }

  Future<void> _initializePlatformServices() async {
    try {
      debugPrint('[_OpenPDFToolsAppState] Initializing platform services');
      if (!kIsWeb && (PlatformHelper.isIOS || PlatformHelper.isAndroid)) {
        try {
          debugPrint(
            '[_OpenPDFToolsAppState] Initializing PDF opener service (mobile)',
          );
          _pdfOpenerService = PDFOpenerService();
          await _pdfOpenerService.initialize(
            onPdfFileReceived: _handlePdfFileFromSystem,
          );
          _pdfOpenerServiceInitialized = true;
          debugPrint(
            '[_OpenPDFToolsAppState] PDF opener service initialized (mobile)',
          );
        } catch (e) {
          _pdfOpenerServiceInitialized = false;
          debugPrint(
            '[_OpenPDFToolsAppState] Failed to initialize PDF opener (mobile): $e',
          );
        }
      }
    } catch (e) {
      debugPrint(
        '[_OpenPDFToolsAppState] Error in platform initialization: $e',
      );
    }
  }

  void _handlePdfFileFromSystem(String filePath) {
    _openPdfFileFromSystem(filePath);
  }

  Future<void> _openPdfFileFromSystem(String filePath) async {
    debugPrint('PDF file received from system: $filePath');
    final resolvedPath = await resolveToRealPath(filePath);
    final file = File(resolvedPath);
    if (file.existsSync() && resolvedPath.toLowerCase().endsWith('.pdf')) {
      _navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => PdfViewerScreen(externalFile: file)),
      );
    } else {
      debugPrint('File does not exist or is not a PDF: $resolvedPath');
    }
  }

  void _initAndroidShareHandling() {
    ReceiveSharingIntent.instance.getInitialMedia().then(_handleIncomingFiles);
    _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen(
      _handleIncomingFiles,
    );
  }

  void _handleIncomingFiles(List<SharedMediaFile> files) {
    if (files.isEmpty) return;
    final file = files.first;
    _openPdfFileFromSystem(file.path);
  }

  @override
  void dispose() {
    try {
      if (!kIsWeb && PlatformHelper.isAndroid) {
        _intentSub?.cancel();
        ReceiveSharingIntent.instance.reset();
      }
      if (_pdfOpenerServiceInitialized) {
        _pdfOpenerService.dispose();
      }
    } catch (e) {
      debugPrint('[_OpenPDFToolsAppState] Error during dispose: $e');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<theme_service.ThemeService>(
      builder: (context, themeService, _) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: _appTitle,
          debugShowCheckedModeBanner: false,
          theme: createLightTheme(
            highContrast: themeService.highContrast,
            reduceMotion: themeService.reduceMotion,
          ),
          darkTheme: createDarkTheme(
            trueBlack: themeService.trueBlack,
            highContrast: themeService.highContrast,
            reduceMotion: themeService.reduceMotion,
          ),
          themeMode: _convertThemeMode(themeService),
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(themeService.textScaleFactor),
              ),
              child: child!,
            );
          },
          home: const _SplashAndHomeWrapper(),
        );
      },
    );
  }

  ThemeMode _convertThemeMode(theme_service.ThemeService themeService) {
    switch (themeService.themeMode) {
      case theme_service.ThemeMode.light:
        return ThemeMode.light;
      case theme_service.ThemeMode.dark:
        return ThemeMode.dark;
      case theme_service.ThemeMode.system:
        return ThemeMode.system;
    }
  }
}

class _SplashAndHomeWrapper extends StatefulWidget {
  const _SplashAndHomeWrapper();
  @override
  State<_SplashAndHomeWrapper> createState() => _SplashAndHomeWrapperState();
}

class _SplashAndHomeWrapperState extends State<_SplashAndHomeWrapper> {
  bool _showSplash = !kIsWeb;
  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) {
          setState(() {
            _showSplash = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const SplashScreen();
    }
    return const ResponsiveHomeScreen();
  }
}

class ResponsiveHomeScreen extends StatefulWidget {
  const ResponsiveHomeScreen({super.key});
  @override
  State<ResponsiveHomeScreen> createState() => _ResponsiveHomeScreenState();
}

class _ResponsiveHomeScreenState extends State<ResponsiveHomeScreen> {
  int _selectedIndex = 0;
  bool? _userSidebarExpanded;
  late List<ModernNavigationItem> _navigationItems;
  late List<ModernNavigationItem> _mobileNavItems;
  late Map<String, int> _toolIdToIndex;

  @override
  void initState() {
    super.initState();

    _toolIdToIndex = {
      'home': 0,
      'all_tools': 1,
      'viewer': 2,
      'edit': 3,
      'merge': 4,
      'split': 5,
      'compress': 6,
      'convert_to': 7,
      'convert_from': 8,
      'images_to_pdf': 9,
      'sign': 10,
      'repair': 11,
      'downloads': 12,
      if (!kIsWeb) 'history': 13,
      'settings': kIsWeb ? 13 : 14,
    };

    _mobileNavItems = [
      ModernNavigationItem(
        icon: Icons.home_rounded,
        label: 'Home',
        screen: DashboardHomeScreen(
          onSelectTool: _handleToolSelected,
          onOpenPdfPath: _openPdfFile,
        ),
      ),
      ModernNavigationItem(
        icon: Icons.grid_view_rounded,
        label: 'Tools',
        screen: AllToolsScreen(onSelectTool: _handleToolSelected),
      ),
      ModernNavigationItem(
        icon: Icons.picture_as_pdf_rounded,
        label: 'Viewer',
        screen: const PdfViewerScreen(),
      ),
      if (!kIsWeb)
        ModernNavigationItem(
          icon: Icons.history_rounded,
          label: 'History',
          screen: const HistoryScreen(),
        )
      else
        ModernNavigationItem(
          icon: Icons.download_rounded,
          label: 'Downloads',
          screen: const DownloadsScreen(),
        ),
      ModernNavigationItem(
        icon: Icons.settings_rounded,
        label: 'Settings',
        screen: const SettingsScreen(),
      ),
    ];

    _navigationItems = [
      ModernNavigationItem(
        icon: Icons.home_rounded,
        label: 'Home',
        section: 'Workspace',
        screen: DashboardHomeScreen(
          onSelectTool: _handleToolSelected,
          onOpenPdfPath: _openPdfFile,
        ),
      ),
      ModernNavigationItem(
        icon: Icons.grid_view_rounded,
        label: 'All Tools',
        section: 'Workspace',
        screen: AllToolsScreen(onSelectTool: _handleToolSelected),
      ),
      ModernNavigationItem(
        icon: Icons.picture_as_pdf_rounded,
        label: 'View PDF',
        section: 'Workspace',
        screen: const PdfViewerScreen(),
      ),
      ModernNavigationItem(
        icon: Icons.edit_note_rounded,
        label: 'Edit PDF',
        section: 'Document Tools',
        screen: const EditPdfScreen(),
      ),
      ModernNavigationItem(
        icon: Icons.call_merge_rounded,
        label: 'Merge PDFs',
        section: 'Document Tools',
        screen: const MergePdfScreen(),
      ),
      ModernNavigationItem(
        icon: Icons.content_cut_rounded,
        label: 'Split PDF',
        section: 'Document Tools',
        screen: const SplitPdfScreen(),
      ),
      ModernNavigationItem(
        icon: Icons.compress_rounded,
        label: 'Compress PDF',
        section: 'Document Tools',
        screen: const CompressPdfScreen(),
      ),
      ModernNavigationItem(
        icon: Icons.file_upload_outlined,
        label: 'Convert to PDF',
        section: 'Document Tools',
        screen: const ConvertToPdfScreen(),
      ),
      ModernNavigationItem(
        icon: Icons.transform_rounded,
        label: 'Export from PDF',
        section: 'Document Tools',
        screen: const ConvertFromPdfScreen(),
      ),
      ModernNavigationItem(
        icon: Icons.photo_library_rounded,
        label: 'PDF from Images',
        section: 'Document Tools',
        screen: const PdfFromImagesScreen(),
      ),
      ModernNavigationItem(
        icon: Icons.draw_rounded,
        label: 'Fill & Sign',
        section: 'Document Tools',
        badge: 'PKCS#7',
        screen: const SignPdfScreenRefactored(),
      ),
      ModernNavigationItem(
        icon: Icons.healing_rounded,
        label: 'Repair PDF',
        section: 'Document Tools',
        screen: const RepairPdfScreen(),
      ),
      ModernNavigationItem(
        icon: Icons.download_rounded,
        label: 'Downloads',
        section: 'App & Library',
        screen: const DownloadsScreen(),
      ),
      if (!kIsWeb)
        ModernNavigationItem(
          icon: Icons.history_rounded,
          label: 'History & Favorites',
          section: 'App & Library',
          screen: const HistoryScreen(),
        ),
      ModernNavigationItem(
        icon: Icons.settings_rounded,
        label: 'Settings',
        section: 'App & Library',
        screen: const SettingsScreen(),
      ),
    ];
  }

  void _handleToolSelected(ToolItem tool) {
    final targetIndex = _toolIdToIndex[tool.id];
    if (context.isMobile || targetIndex == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => tool.screenBuilder()),
      );
    } else {
      setState(() {
        _selectedIndex = targetIndex;
      });
    }
  }

  void _openPdfFile(String filePath) {
    final file = File(filePath);
    if (kIsWeb || file.existsSync()) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PdfViewerScreen(externalFile: file)),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('File does not exist')));
    }
  }

  Future<void> _handleGlobalOpenPdf() async {
    try {
      final picked = await PlatformFileHandler.pickPlatformFile(
        dialogTitle: 'Select PDF Document',
      );
      if (!mounted || picked == null) return;
      if (kIsWeb) {
        if (picked.bytes != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PdfViewerScreen(
                externalBytes: picked.bytes,
                externalFileName: picked.name,
              ),
            ),
          );
        }
        return;
      }
      if (picked.ioFile != null) {
        await FileHistoryService.addToHistory(picked.ioFile!.path);
        _openPdfFile(picked.ioFile!.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error selecting PDF: $e')));
      }
    }
  }

  void _openToolSearch() {
    showDialog(
      context: context,
      builder: (ctx) => ToolSearchDialog(onSelectTool: _handleToolSelected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _openToolSearch,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _openToolSearch,
      },
      child: Focus(
        autofocus: true,
        child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    final effectiveIndex = _selectedIndex.clamp(0, _mobileNavItems.length - 1);

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: effectiveIndex,
        children: _mobileNavItems.map((item) => item.screen).toList(),
      ),
      bottomNavigationBar: ModernBottomNavigation(
        selectedIndex: effectiveIndex,
        onIndexChanged: (index) => setState(() => _selectedIndex = index),
        items: _mobileNavItems,
      ),
    );
  }

  Widget _buildDesktopLayout() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final effectiveIndex = _selectedIndex.clamp(0, _navigationItems.length - 1);
    final currentItem = _navigationItems[effectiveIndex];
    final isExpanded = _userSidebarExpanded ?? (width >= 960);

    return Scaffold(
      backgroundColor: PremiumColors.bg(isDark),
      body: Column(
        children: [
          _buildDesktopTopBar(isDark, currentItem, width),
          Expanded(
            child: Row(
              children: [
                ModernNavigationRail(
                  selectedIndex: effectiveIndex,
                  onIndexChanged: (index) =>
                      setState(() => _selectedIndex = index),
                  items: _navigationItems,
                  isExpanded: isExpanded,
                  onToggleExpanded: () {
                    setState(() => _userSidebarExpanded = !isExpanded);
                  },
                ),
                Expanded(
                  child: IndexedStack(
                    index: effectiveIndex,
                    children: _navigationItems
                        .map((item) => item.screen)
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTopBar(
    bool isDark,
    ModernNavigationItem currentItem,
    double width,
  ) {
    final isHome = _selectedIndex == 0;
    final dividerColor = PremiumColors.divider(isDark);
    final shortcutLabel =
        (PlatformHelper.isMacOS || PlatformHelper.isIOS) ? '\u2318K' : 'Ctrl+K';

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: PremiumColors.chrome(isDark).withValues(alpha: 0.92),
            border: Border(bottom: BorderSide(color: dividerColor, width: 1)),
          ),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                AppBrandLogo(
                  size: 26,
                  showText: width >= 720,
                  isDark: isDark,
                ),
                const SizedBox(width: 12),
                Container(height: 18, width: 1, color: dividerColor),
                const SizedBox(width: 12),
                Expanded(
                  child: isHome
                      ? Text(
                          'Home',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PremiumTypography.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            color: PremiumColors.textPrimary(isDark),
                          ),
                        )
                      : Row(
                          children: [
                            InkWell(
                              onTap: () => setState(() => _selectedIndex = 0),
                              borderRadius: BorderRadius.circular(
                                PremiumSpacing.radiusXs,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4,
                                ),
                                child: Text(
                                  'Home',
                                  style: PremiumTypography.labelMedium.copyWith(
                                    color: PremiumColors.textSecondary(isDark),
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              '/',
                              style: PremiumTypography.labelMedium.copyWith(
                                color: PremiumColors.textTertiary(isDark),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                currentItem.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PremiumTypography.labelLarge.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: PremiumColors.textPrimary(isDark),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(width: 8),
                if (width >= 900)
                  InkWell(
                    onTap: _openToolSearch,
                    borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                    child: Container(
                      height: 32,
                      width: width >= 1120 ? 236 : 176,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: PremiumColors.surfaceSecondary(isDark),
                        borderRadius: BorderRadius.circular(
                          PremiumSpacing.radiusSm,
                        ),
                        border: Border.all(color: dividerColor),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 15,
                            color: PremiumColors.textTertiary(isDark),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Search tools',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: PremiumColors.textTertiary(isDark),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: PremiumColors.surface(isDark),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: dividerColor),
                            ),
                            child: Text(
                              shortcutLabel,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                fontFeatures: PremiumTypography.tabular,
                                color: PremiumColors.textTertiary(isDark),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  IconButton(
                    icon: Icon(
                      Icons.search_rounded,
                      size: 19,
                      color: PremiumColors.textSecondary(isDark),
                    ),
                    tooltip: 'Search tools ($shortcutLabel)',
                    onPressed: _openToolSearch,
                  ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _handleGlobalOpenPdf,
                  icon: const Icon(Icons.folder_open_rounded, size: 15),
                  label: const Text('Open PDF'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PremiumColors.textPrimary(isDark),
                    backgroundColor: PremiumColors.surface(isDark),
                    side: BorderSide(color: dividerColor),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusSm,
                      ),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: Icon(
                    Icons.download_outlined,
                    size: 19,
                    color: _selectedIndex == _toolIdToIndex['downloads']
                        ? PremiumColors.brandRed
                        : PremiumColors.textSecondary(isDark),
                  ),
                  tooltip: 'Downloads',
                  onPressed: () {
                    final downloadsIdx = _toolIdToIndex['downloads'];
                    if (downloadsIdx != null) {
                      setState(() => _selectedIndex = downloadsIdx);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DownloadsScreen(),
                        ),
                      );
                    }
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.settings_outlined,
                    size: 19,
                    color: _selectedIndex == _toolIdToIndex['settings']
                        ? PremiumColors.brandRed
                        : PremiumColors.textSecondary(isDark),
                  ),
                  tooltip: 'Settings',
                  onPressed: () {
                    final settingsIdx = _toolIdToIndex['settings'];
                    if (settingsIdx != null) {
                      setState(() => _selectedIndex = settingsIdx);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
