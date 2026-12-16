import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/premium_theme.dart';
import '../services/file_history_service.dart';
import '../screens/pdf_viewer_screen.dart';
import '../screens/edit_pdf_screen.dart';
import '../screens/merge_pdf_screen.dart';
import '../screens/split_pdf_screen.dart';
import '../screens/compress_pdf_screen.dart';
import '../screens/convert_to_pdf_screen.dart';
import '../screens/convert_from_pdf_screen.dart';
import '../screens/pdf_from_images_screen.dart';
import '../screens/repair_pdf_screen.dart';
import '../screens/history_screen.dart';
import '../screens/downloads_screen.dart';

enum ToolCategory {
  all('All Tools', Icons.grid_view_rounded, PremiumColors.brandRed),
  viewAnnotate('View & Annotate', Icons.menu_book_rounded, PremiumColors.brandRed),
  combineOrganize('Combine & Organize', Icons.layers_rounded, PremiumColors.brandRed),
  convertExport('Convert & Export', Icons.swap_horiz_rounded, PremiumColors.brandRed),
  optimizeFix('Optimize & Protect', Icons.tune_rounded, PremiumColors.brandRed);

  final String label;
  final IconData icon;
  final Color color;
  const ToolCategory(this.label, this.icon, this.color);
}

class ToolItem {
  final String id;
  final String title;
  final String shortTitle;
  final ToolCategory category;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String? badge;
  final Widget Function() screenBuilder;

  const ToolItem({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.category,
    required this.description,
    required this.icon,
    required this.accentColor,
    this.badge,
    required this.screenBuilder,
  });

  static List<ToolItem> get allTools => [
    ToolItem(
      id: 'viewer',
      title: 'View PDF',
      shortTitle: 'View',
      category: ToolCategory.viewAnnotate,
      description: 'Offline reader with search, zoom, bookmarks, and night mode',
      icon: Icons.picture_as_pdf_rounded,
      accentColor: PremiumColors.brandRed,
      screenBuilder: () => const PdfViewerScreen(),
    ),
    ToolItem(
      id: 'edit',
      title: 'Edit PDF',
      shortTitle: 'Edit',
      category: ToolCategory.viewAnnotate,
      description: 'Add text annotations, watermarks, stamps, and rotate pages',
      icon: Icons.edit_note_rounded,
      accentColor: PremiumColors.brandRed,
      screenBuilder: () => const EditPdfScreen(),
    ),
    ToolItem(
      id: 'merge',
      title: 'Merge PDFs',
      shortTitle: 'Merge',
      category: ToolCategory.combineOrganize,
      description: 'Combine multiple PDF documents in custom order',
      icon: Icons.call_merge_rounded,
      accentColor: PremiumColors.brandRed,
      screenBuilder: () => const MergePdfScreen(),
    ),
    ToolItem(
      id: 'split',
      title: 'Split PDF',
      shortTitle: 'Split',
      category: ToolCategory.combineOrganize,
      description: 'Extract individual pages or split into custom page ranges',
      icon: Icons.content_cut_rounded,
      accentColor: PremiumColors.brandRed,
      screenBuilder: () => const SplitPdfScreen(),
    ),
    ToolItem(
      id: 'compress',
      title: 'Compress PDF',
      shortTitle: 'Compress',
      category: ToolCategory.optimizeFix,
      description: 'Reduce PDF file size with Screen, eBook, or Print presets',
      icon: Icons.compress_rounded,
      accentColor: PremiumColors.brandRed,
      screenBuilder: () => const CompressPdfScreen(),
    ),
    ToolItem(
      id: 'repair',
      title: 'Repair PDF',
      shortTitle: 'Repair',
      category: ToolCategory.optimizeFix,
      description: 'Fix damaged xref tables and recover unreadable PDF files',
      icon: Icons.healing_rounded,
      accentColor: PremiumColors.brandRed,
      screenBuilder: () => const RepairPdfScreen(),
    ),
    ToolItem(
      id: 'convert_to',
      title: 'Convert to PDF',
      shortTitle: 'To PDF',
      category: ToolCategory.convertExport,
      description: 'Convert DOCX, images, text, and HTML documents into PDF',
      icon: Icons.file_upload_outlined,
      accentColor: PremiumColors.brandRed,
      screenBuilder: () => const ConvertToPdfScreen(),
    ),
    ToolItem(
      id: 'convert_from',
      title: 'Export from PDF',
      shortTitle: 'Export',
      category: ToolCategory.convertExport,
      description: 'Export pages to PNG, JPEG, SVG, TXT, and other formats',
      icon: Icons.transform_rounded,
      accentColor: PremiumColors.brandRed,
      screenBuilder: () => const ConvertFromPdfScreen(),
    ),
    ToolItem(
      id: 'images_to_pdf',
      title: 'PDF from Images',
      shortTitle: 'From Images',
      category: ToolCategory.convertExport,
      description: 'Assemble photos and scans into multi-page PDF documents',
      icon: Icons.photo_library_rounded,
      accentColor: PremiumColors.brandRed,
      screenBuilder: () => const PdfFromImagesScreen(),
    ),
    if (kIsWeb)
      ToolItem(
        id: 'downloads',
        title: 'Download OpenPDF Tools',
        shortTitle: 'Downloads',
        category: ToolCategory.viewAnnotate,
        description: 'Native builds for Android, Windows, Linux, macOS, iOS, and Web',
        icon: Icons.download_rounded,
        accentColor: PremiumColors.brandRed,
        screenBuilder: () => const DownloadsScreen(),
      ),
    if (!kIsWeb)
      ToolItem(
        id: 'history',
        title: 'History & Favorites',
        shortTitle: 'Recent',
        category: ToolCategory.all,
        description: 'Quickly access recent documents and starred files',
        icon: Icons.history_rounded,
        accentColor: PremiumColors.brandRed,
        screenBuilder: () => const HistoryScreen(),
      ),
  ];

  static List<ToolItem> get spotlightTools => [
    allTools.firstWhere((t) => t.id == 'viewer'),
    allTools.firstWhere((t) => t.id == 'edit'),
    allTools.firstWhere((t) => t.id == 'merge'),
    allTools.firstWhere((t) => t.id == 'compress'),
    allTools.firstWhere((t) => t.id == 'split'),
    allTools.firstWhere((t) => t.id == 'convert_from'),
  ];
}

class AppBrandLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool? isDark;

  const AppBrandLogo({
    super.key,
    this.size = 32,
    this.showText = true,
    this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(size * 0.25),
            border: Border.all(color: colors.divider, width: 1),
          ),
          padding: EdgeInsets.all(size * 0.14),
          child: Image.asset(
            'asset/app_img/OpenPDF Tools.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.picture_as_pdf_rounded,
              color: colors.primary,
              size: size * 0.56,
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'OpenPDF',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                ' Tools',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.2,
                  color: colors.accent,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class HeroDropZone extends StatefulWidget {
  final VoidCallback onFileSelected;
  final bool isCompact;

  const HeroDropZone({
    super.key,
    required this.onFileSelected,
    this.isCompact = false,
  });

  @override
  State<HeroDropZone> createState() => _HeroDropZoneState();
}

class _HeroDropZoneState extends State<HeroDropZone> {
  final ValueNotifier<bool> _hovered = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return MouseRegion(
      onEnter: (_) => _hovered.value = true,
      onExit: (_) => _hovered.value = false,
      child: ValueListenableBuilder<bool>(
        valueListenable: _hovered,
        builder: (context, isHovered, child) {
          return AnimatedContainer(
            duration: PremiumMotion.quick,
            curve: PremiumMotion.curve,
            width: double.infinity,
            padding: EdgeInsets.all(widget.isCompact ? 16 : 24),
            decoration: BoxDecoration(
              color: isHovered ? colors.surfaceHover : colors.surface,
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
              border: Border.all(
                color: isHovered
                    ? colors.primary.withValues(alpha: 0.55)
                    : colors.divider,
                width: 1,
              ),
              boxShadow: PremiumShadows.subtleCard(colors.isDark),
            ),
            child: child,
          );
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stackAction = constraints.maxWidth < 480;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.accentSoft,
                        borderRadius: BorderRadius.circular(
                          PremiumSpacing.radiusMd,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.description_outlined,
                          size: 22,
                          color: colors.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Open a PDF Document',
                            style: PremiumTypography.headlineMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Select a local PDF to view, edit, sign, or compress',
                            style: PremiumTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!stackAction) ...[
                      const SizedBox(width: 16),
                      _buildSelectButton(colors),
                    ],
                  ],
                ),
                if (stackAction) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: _buildSelectButton(colors),
                  ),
                ],
                const SizedBox(height: 16),
                Divider(height: 1, color: colors.divider),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _buildMetaItem(
                      icon: Icons.lock_outline_rounded,
                      label: '100% Offline & Private',
                      colors: colors,
                    ),
                    _buildMetaItem(
                      icon: Icons.cloud_off_rounded,
                      label: 'Zero Cloud Upload',
                      colors: colors,
                    ),
                    if (!widget.isCompact)
                      _buildMetaItem(
                        icon: Icons.verified_user_outlined,
                        label: 'Local Processing',
                        colors: colors,
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSelectButton(AppColorTheme colors) {
    return ElevatedButton.icon(
      onPressed: widget.onFileSelected,
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 0,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        ),
      ),
      icon: const Icon(Icons.folder_open_rounded, size: 17),
      label: const Text(
        'Select PDF',
        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildMetaItem({
    required IconData icon,
    required String label,
    required AppColorTheme colors,
  }) {
    final mutedColor = colors.textTertiary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: mutedColor),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: mutedColor,
            ),
          ),
        ),
      ],
    );
  }
}

class ToolCard extends StatefulWidget {
  final ToolItem tool;
  final VoidCallback onTap;
  final bool isCompact;

  const ToolCard({
    super.key,
    required this.tool,
    required this.onTap,
    this.isCompact = false,
  });

  @override
  State<ToolCard> createState() => _ToolCardState();
}

class _ToolCardState extends State<ToolCard> {
  final ValueNotifier<bool> _hovered = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return MouseRegion(
      onEnter: (_) => _hovered.value = true,
      onExit: (_) => _hovered.value = false,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
          child: ValueListenableBuilder<bool>(
            valueListenable: _hovered,
            builder: (context, isHovered, _) {
              return AnimatedContainer(
                duration: PremiumMotion.quick,
                curve: PremiumMotion.curve,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isHovered ? colors.surfaceHover : colors.surface,
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
                  border: Border.all(
                    color: isHovered
                        ? colors.accent.withValues(alpha: 0.45)
                        : colors.divider,
                    width: 1,
                  ),
                  boxShadow: PremiumShadows.subtleCard(colors.isDark),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: isHovered
                                ? colors.accentSoft
                                : colors.surfaceSecondary,
                            borderRadius: BorderRadius.circular(
                              PremiumSpacing.radiusSm,
                            ),
                          ),
                          child: Icon(
                            widget.tool.icon,
                            size: 18,
                            color: isHovered
                                ? colors.accent
                                : colors.textSecondary,
                          ),
                        ),
                        if (widget.tool.badge != null) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surfaceSecondary,
                                  borderRadius: BorderRadius.circular(
                                    PremiumSpacing.radiusXs,
                                  ),
                                ),
                                child: Text(
                                  widget.tool.badge!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    fontFeatures: PremiumTypography.tabular,
                                    color: colors.textTertiary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.tool.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          widget.tool.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.3,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'Launch',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isHovered
                                ? colors.accent
                                : colors.textTertiary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: isHovered
                              ? colors.accent
                              : colors.textTertiary,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class RecentFilesSection extends StatefulWidget {
  final Function(String path) onOpenFile;
  final VoidCallback onViewAll;

  const RecentFilesSection({
    super.key,
    required this.onOpenFile,
    required this.onViewAll,
  });

  @override
  State<RecentFilesSection> createState() => _RecentFilesSectionState();
}

class _RecentFilesSectionState extends State<RecentFilesSection> {
  List<HistoryItem> _allItems = [];
  Set<String> _favorites = {};
  final Map<String, String> _sizeCache = {};

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final results = await Future.wait([
      FileHistoryService.getHistory(),
      FileHistoryService.getFavorites(),
    ]);
    final items = results[0] as List<HistoryItem>;
    final favs = results[1] as List<String>;
    final visibleItems = items.take(4).toList();
    final sizes = <String, String>{};
    if (!kIsWeb) {
      await Future.wait(
        visibleItems.map((item) async {
          sizes[item.filePath] = await _computeItemSize(item.filePath);
        }),
      );
    }
    if (!mounted) return;
    setState(() {
      _allItems = items;
      _favorites = Set.from(favs);
      _sizeCache
        ..clear()
        ..addAll(sizes);
    });
  }

  Future<String> _computeItemSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final sizeInBytes = await file.length();
        if (sizeInBytes < 1024) return '$sizeInBytes B';
        if (sizeInBytes < 1024 * 1024) {
          return '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
        }
        return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      }
    } catch (_) {}
    return '';
  }

  void _toggleFavorite(String path) async {
    final isFav = await FileHistoryService.toggleFavorite(path);
    if (mounted) {
      setState(() {
        if (isFav) {
          _favorites.add(path);
        } else {
          _favorites.remove(path);
        }
      });
    }
  }

  void _removeItem(String path) async {
    setState(() {
      _allItems.removeWhere((item) => item.filePath == path);
      _sizeCache.remove(path);
    });
    await FileHistoryService.removeFromHistory(path);
    final nextVisible = _allItems.take(4).toList();
    if (!kIsWeb) {
      for (final item in nextVisible) {
        if (!_sizeCache.containsKey(item.filePath)) {
          final size = await _computeItemSize(item.filePath);
          if (mounted) {
            setState(() => _sizeCache[item.filePath] = size);
          }
        }
      }
    }
  }

  String _formatItemSize(String filePath) => _sizeCache[filePath] ?? '';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final displayItems = _allItems.take(4).toList();

    return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
            border: Border.all(color: colors.divider),
            boxShadow: PremiumShadows.subtleCard(colors.isDark),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent Documents',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PremiumTypography.headlineSmall.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: widget.onViewAll,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 32),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View All',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: colors.accent,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: colors.accent,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.divider),
              if (displayItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                    horizontal: 16,
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.folder_open_outlined,
                          size: 32,
                          color: colors.textTertiary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No recent documents',
                          style: PremiumTypography.labelLarge.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Opened PDFs appear here for quick access',
                          style: PremiumTypography.bodySmall.copyWith(
                            color: colors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayItems.length,
                  findItemIndexCallback: (Key key) {
                    if (key is ValueKey<String>) {
                      final idx = displayItems.indexWhere(
                        (item) => item.filePath == key.value,
                      );
                      return idx >= 0 ? idx : null;
                    }
                    return null;
                  },
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    indent: 60,
                    color: colors.divider,
                  ),
                  itemBuilder: (context, index) {
                    final item = displayItems[index];
                    final isFav = _favorites.contains(item.filePath);
                    final dateFormatted = item.timestamp > 0
                        ? DateFormat('MMM d, yyyy \u00b7 h:mm a').format(
                            DateTime.fromMillisecondsSinceEpoch(item.timestamp),
                          )
                        : '';
                    final sizeStr = _formatItemSize(item.filePath);

                    return Material(
                      key: ValueKey<String>(item.filePath),
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => widget.onOpenFile(item.filePath),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: colors.accentSoft,
                                  borderRadius: BorderRadius.circular(
                                    PremiumSpacing.radiusSm,
                                  ),
                                ),
                                child: Icon(
                                  Icons.picture_as_pdf_rounded,
                                  size: 17,
                                  color: colors.accent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.fileName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      sizeStr.isNotEmpty
                                          ? '$sizeStr \u00b7 $dateFormatted'
                                          : dateFormatted,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFeatures:
                                            PremiumTypography.tabular,
                                        color: colors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  isFav
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 19,
                                  color: isFav
                                      ? colors.warning
                                      : colors.textTertiary,
                                ),
                                tooltip: isFav
                                    ? 'Remove from favorites'
                                    : 'Add to favorites',
                                onPressed: () => _toggleFavorite(item.filePath),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: colors.textTertiary,
                                ),
                                tooltip: 'Remove from recent',
                                onPressed: () => _removeItem(item.filePath),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
  }
}

class ToolSearchDialog extends StatefulWidget {
  final Function(ToolItem tool) onSelectTool;

  const ToolSearchDialog({
    super.key,
    required this.onSelectTool,
  });

  @override
  State<ToolSearchDialog> createState() => _ToolSearchDialogState();
}

class _ToolSearchDialogState extends State<ToolSearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<ToolItem> _filteredTools = ToolItem.allTools;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredTools = ToolItem.allTools;
      } else {
        _filteredTools = ToolItem.allTools.where((t) {
          return t.title.toLowerCase().contains(query) ||
              t.description.toLowerCase().contains(query) ||
              t.category.label.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Dialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusXl),
        side: BorderSide(color: colors.divider),
      ),
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 480),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: colors.textTertiary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      style: TextStyle(
                        fontSize: 15,
                        color: colors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search tools',
                        hintStyle: TextStyle(color: colors.textTertiary),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        filled: false,
                      ),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: colors.textTertiary,
                      ),
                      onPressed: () => _searchController.clear(),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: colors.divider),
                    ),
                    child: Text(
                      'ESC',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        fontFeatures: PremiumTypography.tabular,
                        color: colors.textTertiary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.divider),
            Expanded(
              child: _filteredTools.isEmpty
                  ? Center(
                      child: Text(
                        'No tools match "${_searchController.text}"',
                        style: PremiumTypography.bodyMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: _filteredTools.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        indent: 62,
                        color: colors.divider,
                      ),
                      itemBuilder: (context, index) {
                        final tool = _filteredTools[index];
                        return ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: colors.surfaceSecondary,
                              borderRadius: BorderRadius.circular(
                                PremiumSpacing.radiusSm,
                              ),
                            ),
                            child: Icon(
                              tool.icon,
                              size: 18,
                              color: colors.textPrimary,
                            ),
                          ),
                          title: Text(
                            tool.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: colors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            tool.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                          ),
                          trailing: Text(
                            tool.category.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: colors.textTertiary,
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            widget.onSelectTool(tool);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
