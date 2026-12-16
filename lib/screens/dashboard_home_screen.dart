import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../config/premium_theme.dart';
import '../services/file_history_service.dart';
import '../utils/platform_file_handler.dart';
import '../widgets/workspace_components.dart';
import 'all_tools_screen.dart';
import 'downloads_screen.dart';
import 'pdf_viewer_screen.dart';

class DashboardHomeScreen extends StatefulWidget {
  final Function(ToolItem tool)? onSelectTool;
  final Function(String path)? onOpenPdfPath;

  const DashboardHomeScreen({super.key, this.onSelectTool, this.onOpenPdfPath});

  @override
  State<DashboardHomeScreen> createState() => _DashboardHomeScreenState();
}

class _DashboardHomeScreenState extends State<DashboardHomeScreen> {
  Future<void> _launchGitHub() async {
    try {
      final uri = Uri.parse(AppConfig.githubUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not open GitHub: $e')));
      }
    }
  }

  void _openDownloadsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DownloadsScreen()),
    );
  }

  Future<void> _handlePickPdf() async {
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
        ).showSnackBar(SnackBar(content: Text('Error opening file: $e')));
      }
    }
  }

  Future<void> _openPdfFile(String path) async {
    if (widget.onOpenPdfPath != null) {
      widget.onOpenPdfPath!(path);
    } else {
      final file = File(path);
      if (kIsWeb || await file.exists()) {
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PdfViewerScreen(externalFile: file),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('File does not exist')));
      }
    }
  }

  void _navigateToTool(ToolItem tool) {
    if (widget.onSelectTool != null) {
      widget.onSelectTool!(tool);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => tool.screenBuilder()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;
    final horizontalPad = isMobile ? 16.0 : (width < 1024 ? 24.0 : 32.0);
    final bottomExtra = isMobile ? 84.0 : 28.0;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              isMobile ? 16 : 24,
              horizontalPad,
              bottomExtra,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: PremiumSpacing.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(colors, isMobile),
                    const SizedBox(height: 20),
                    HeroDropZone(
                      onFileSelected: _handlePickPdf,
                      isCompact: isMobile,
                    ),
                    if (kIsWeb && isMobile) ...[
                      const SizedBox(height: 16),
                      _buildMobileDownloadsRow(colors),
                    ],
                    const SizedBox(height: 28),
                    _buildSpotlightSection(colors, width),
                    const SizedBox(height: 28),
                    _buildCategorizedToolsSection(colors, width),
                    if (!kIsWeb) ...[
                      const SizedBox(height: 28),
                      RecentFilesSection(
                        onOpenFile: _openPdfFile,
                        onViewAll: () {
                          final historyTool = ToolItem.allTools.firstWhere(
                            (t) => t.id == 'history',
                          );
                          _navigateToTool(historyTool);
                        },
                      ),
                    ],
                    const SizedBox(height: 24),
                    _buildSecurityNote(colors),
                    const SizedBox(height: 24),
                    _buildFooter(colors),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppColorTheme colors, bool isMobile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isMobile) ...[
          AppBrandLogo(size: 32, showText: false, isDark: colors.isDark),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      AppConfig.appTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (isMobile
                              ? PremiumTypography.displaySmall
                              : PremiumTypography.displayMedium)
                          .copyWith(color: colors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusXs,
                      ),
                      border: Border.all(color: colors.divider),
                    ),
                    child: Text(
                      'v${AppConfig.appVersion}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        fontFeatures: PremiumTypography.tabular,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Offline PDF workspace for reading, editing, compressing, and conversion',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: PremiumTypography.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileDownloadsRow(AppColorTheme colors) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openDownloadsScreen,
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
            border: Border.all(color: colors.divider),
            boxShadow: PremiumShadows.subtleCard(colors.isDark),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                ),
                child: Icon(
                  Icons.download_rounded,
                  size: 18,
                  color: colors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Native Apps & Releases',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      'Android, iOS, macOS, Windows, and Linux builds',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpotlightSection(AppColorTheme colors, double width) {
    final spotlight = ToolItem.spotlightTools;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    int cols = 2;
    if (width >= 1040) {
      cols = 3;
    } else if (width >= 600) {
      cols = 2;
    }

    final cardHeight = (164 * textScale.clamp(1.0, 1.35)).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Common Workflows',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PremiumTypography.headlineMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {
                if (widget.onSelectTool != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AllToolsScreen(
                        onSelectTool: widget.onSelectTool,
                      ),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AllToolsScreen()),
                  );
                }
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 32),
              ),
              child: Text(
                'All Tools',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: colors.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: spotlight.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: cardHeight,
          ),
          itemBuilder: (context, index) {
            final tool = spotlight[index];
            return ToolCard(tool: tool, onTap: () => _navigateToTool(tool));
          },
        ),
      ],
    );
  }

  Widget _buildCategorizedToolsSection(AppColorTheme colors, double width) {
    final categories = [
      ToolCategory.viewAnnotate,
      ToolCategory.combineOrganize,
      ToolCategory.convertExport,
      ToolCategory.optimizeFix,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All PDF Tools',
          style: PremiumTypography.headlineMedium.copyWith(
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < categories.length; i++) ...[
          _buildCategoryGroup(
            category: categories[i],
            colors: colors,
            width: width,
          ),
          if (i < categories.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildCategoryGroup({
    required ToolCategory category,
    required AppColorTheme colors,
    required double width,
  }) {
    final tools = ToolItem.allTools
        .where((t) => t.category == category)
        .toList();
    final isWide = width >= 760;

    return Container(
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PremiumTypography.headlineSmall.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${tools.length}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFeatures: PremiumTypography.tabular,
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.divider),
          if (!isWide)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tools.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                indent: 58,
                color: colors.divider,
              ),
              itemBuilder: (context, index) =>
                  _buildToolRow(tools[index], colors),
            )
          else
            Padding(
              padding: const EdgeInsets.all(12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 820 ? 3 : 2;
                  final itemWidth =
                      (constraints.maxWidth - (cols - 1) * 10) / cols;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: tools
                        .map(
                          (tool) => SizedBox(
                            width: itemWidth,
                            child: _buildToolGridTile(tool, colors),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildToolRow(ToolItem tool, AppColorTheme colors) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _navigateToTool(tool),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                ),
                child: Icon(
                  tool.icon,
                  size: 17,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            tool.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        if (tool.badge != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            tool.badge!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              fontFeatures: PremiumTypography.tabular,
                              color: colors.textTertiary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tool.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolGridTile(ToolItem tool, AppColorTheme colors) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _navigateToTool(tool),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: colors.surfaceSecondary.withValues(
              alpha: colors.isDark ? 0.55 : 0.65,
            ),
            borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
            border: Border.all(color: colors.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                  border: Border.all(color: colors.divider),
                ),
                child: Icon(
                  tool.icon,
                  size: 17,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tool.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        if (tool.badge != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            tool.badge!,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontFeatures: PremiumTypography.tabular,
                              color: colors.textTertiary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tool.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: colors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityNote(AppColorTheme colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        border: Border.all(color: colors.divider),
        boxShadow: PremiumShadows.subtleCard(colors.isDark),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colors.successSoft,
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              color: colors.success,
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Local Privacy by Default',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'All PDF processing runs locally on your device. Documents are never uploaded to external servers.',
                  style: PremiumTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(AppColorTheme colors) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Text(
          'OpenPDF Tools v${AppConfig.appVersion}  \u00b7  AHS Mobile Labs',
          style: TextStyle(
            fontSize: 12,
            fontFeatures: PremiumTypography.tabular,
            color: colors.textTertiary,
          ),
        ),
        InkWell(
          onTap: _launchGitHub,
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusXs),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FaIcon(
                  FontAwesomeIcons.github,
                  size: 14,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'GitHub',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
