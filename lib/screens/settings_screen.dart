import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../config/premium_theme.dart';
import '../services/theme_service.dart' as theme_service;
import '../services/pdf_opener_service.dart';
import '../utils/platform_helper.dart';
import 'downloads_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PDFOpenerService _pdfOpenerService = PDFOpenerService();
  bool _isRegisteringOpener = false;

  Future<void> _handleRegisterOpener(BuildContext context) async {
    setState(() => _isRegisteringOpener = true);
    try {
      final success = await _pdfOpenerService.registerAsPdfOpener();
      if (!mounted || !context.mounted) return;
      final info = _pdfOpenerService.getPlatformOpenerDetails();
      final isDark = Theme.of(context).brightness == Brightness.dark;

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              Icon(
                success
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: success
                    ? PremiumColors.semanticSuccess(isDark)
                    : PremiumColors.semanticWarning(isDark),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('${info.platformName} PDF Association')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.status,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(
                info.instructions,
                style: const TextStyle(fontSize: 13.5, height: 1.45),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not register PDF opener: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRegisteringOpener = false);
      }
    }
  }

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

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<theme_service.ThemeService>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;
    final trueBlack = themeService.trueBlack;
    final highContrast = themeService.highContrast;
    final dividerColor = PremiumColors.divider(
      isDark,
      highContrast: highContrast,
    );

    return Scaffold(
      backgroundColor: PremiumColors.bg(isDark, trueBlack: trueBlack),
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: PremiumColors.chrome(isDark, trueBlack: trueBlack),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 28,
            isMobile ? 16 : 24,
            isMobile ? 16 : 28,
            isMobile ? 84 : 32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PremiumSpacing.maxFormWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel('Appearance', isDark),
                  _buildGroupedCard(
                    isDark: isDark,
                    trueBlack: trueBlack,
                    dividerColor: dividerColor,
                    children: [
                      _buildThemeSelectorRow(themeService, isDark, dividerColor),
                      Divider(height: 1, indent: 56, color: dividerColor),
                      _buildSwitchRow(
                        title: 'True Black (OLED)',
                        subtitle: 'Use pure black surfaces in dark appearance',
                        icon: Icons.contrast_rounded,
                        value: themeService.trueBlack,
                        enabled: themeService.isDarkMode,
                        isDark: isDark,
                        onChanged: (val) => themeService.setTrueBlack(val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildSectionLabel('Accessibility', isDark),
                  _buildGroupedCard(
                    isDark: isDark,
                    trueBlack: trueBlack,
                    dividerColor: dividerColor,
                    children: [
                      _buildSwitchRow(
                        title: 'High Contrast',
                        subtitle: 'Strengthen hairline borders and dividers',
                        icon: Icons.filter_b_and_w_rounded,
                        value: themeService.highContrast,
                        isDark: isDark,
                        onChanged: (val) => themeService.setHighContrast(val),
                      ),
                      Divider(height: 1, indent: 56, color: dividerColor),
                      _buildTextScaleRow(themeService, isDark, dividerColor),
                      Divider(height: 1, indent: 56, color: dividerColor),
                      _buildSwitchRow(
                        title: 'Reduce Motion',
                        subtitle: 'Minimize screen transitions and layout animations',
                        icon: Icons.motion_photos_off_rounded,
                        value: themeService.reduceMotion,
                        isDark: isDark,
                        onChanged: (val) => themeService.setReduceMotion(val),
                      ),
                      if (PlatformHelper.isMobile) ...[
                        Divider(height: 1, indent: 56, color: dividerColor),
                        _buildSwitchRow(
                          title: 'Haptic Feedback',
                          subtitle: 'Subtle tactile taps on controls',
                          icon: Icons.vibration_rounded,
                          value: themeService.hapticFeedback,
                          isDark: isDark,
                          onChanged: (val) {
                            HapticFeedback.lightImpact();
                            themeService.setHapticFeedback(val);
                          },
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildSectionLabel('PDF Viewer', isDark),
                  _buildGroupedCard(
                    isDark: isDark,
                    trueBlack: trueBlack,
                    dividerColor: dividerColor,
                    children: [
                      _buildPageLayoutRow(themeService, isDark, dividerColor),
                      Divider(height: 1, indent: 56, color: dividerColor),
                      _buildSwitchRow(
                        title: 'Default Night Mode',
                        subtitle: 'Invert PDF pages when opening documents',
                        icon: Icons.nightlight_round,
                        value: themeService.defaultNightMode,
                        isDark: isDark,
                        onChanged: (val) =>
                            themeService.setDefaultNightMode(val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildSectionLabel('System Integration', isDark),
                  _buildOpenerCard(
                    context,
                    isDark,
                    trueBlack: trueBlack,
                    dividerColor: dividerColor,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionLabel('History & Storage', isDark),
                  _buildGroupedCard(
                    isDark: isDark,
                    trueBlack: trueBlack,
                    dividerColor: dividerColor,
                    children: [
                      _buildSwitchRow(
                        title: 'Record Recent Files',
                        subtitle: 'Save recently opened PDF paths locally',
                        icon: Icons.history_rounded,
                        value: themeService.recordRecentFiles,
                        isDark: isDark,
                        onChanged: (val) =>
                            themeService.setRecordRecentFiles(val),
                      ),
                      Divider(height: 1, indent: 56, color: dividerColor),
                      _buildActionRow(
                        title: 'Clear Recent History',
                        subtitle: 'Remove all document shortcuts from history',
                        icon: Icons.delete_outline_rounded,
                        actionLabel: 'Clear',
                        isDestructive: true,
                        isDark: isDark,
                        onTap: () => _confirmClearHistory(context, themeService),
                      ),
                      Divider(height: 1, indent: 56, color: dividerColor),
                      _buildActionRow(
                        title: 'Clear Temporary Cache',
                        subtitle: 'Delete temporary export and scratch files',
                        icon: Icons.cleaning_services_outlined,
                        actionLabel: 'Clear',
                        isDestructive: false,
                        isDark: isDark,
                        onTap: () => _handleClearCache(context, themeService),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildSectionLabel('About', isDark),
                  _buildGroupedCard(
                    isDark: isDark,
                    trueBlack: trueBlack,
                    dividerColor: dividerColor,
                    children: [
                      _buildLinkRow(
                        title: 'Native Downloads & Releases',
                        subtitle: 'Android, iOS, macOS, Windows, Linux, and Web',
                        icon: Icons.download_rounded,
                        isDark: isDark,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DownloadsScreen(),
                          ),
                        ),
                      ),
                      Divider(height: 1, indent: 56, color: dividerColor),
                      _buildLinkRow(
                        title: 'GitHub Repository',
                        subtitle: 'View source code and release notes',
                        iconWidget: FaIcon(
                          FontAwesomeIcons.github,
                          size: 18,
                          color: PremiumColors.textPrimary(isDark),
                        ),
                        isDark: isDark,
                        onTap: _launchGitHub,
                      ),
                      Divider(height: 1, indent: 56, color: dividerColor),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Text(
                              AppConfig.appTitle,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: PremiumColors.textPrimary(isDark),
                              ),
                            ),
                            Text(
                              'v${AppConfig.appVersion}  \u00b7  AHS Mobile Labs',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontFeatures: PremiumTypography.tabular,
                                color: PremiumColors.textTertiary(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: PremiumTypography.labelMedium.copyWith(
          color: PremiumColors.textSecondary(isDark),
        ),
      ),
    );
  }

  Widget _buildGroupedCard({
    required bool isDark,
    required bool trueBlack,
    required Color dividerColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: PremiumColors.surface(isDark, trueBlack: trueBlack),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        border: Border.all(color: dividerColor),
        boxShadow: PremiumShadows.subtleCard(isDark),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildThemeSelectorRow(
    theme_service.ThemeService themeService,
    bool isDark,
    Color dividerColor,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theme Mode',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: PremiumColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: PremiumColors.surfaceSecondary(isDark),
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
            ),
            child: Row(
              children: [
                _buildSegmentedOption(
                  label: 'System',
                  icon: Icons.brightness_auto_rounded,
                  selected:
                      themeService.themeMode == theme_service.ThemeMode.system,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  onTap: () =>
                      themeService.setThemeMode(theme_service.ThemeMode.system),
                ),
                _buildSegmentedOption(
                  label: 'Light',
                  icon: Icons.light_mode_rounded,
                  selected:
                      themeService.themeMode == theme_service.ThemeMode.light,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  onTap: () =>
                      themeService.setThemeMode(theme_service.ThemeMode.light),
                ),
                _buildSegmentedOption(
                  label: 'Dark',
                  icon: Icons.dark_mode_rounded,
                  selected:
                      themeService.themeMode == theme_service.ThemeMode.dark,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  onTap: () =>
                      themeService.setThemeMode(theme_service.ThemeMode.dark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedOption({
    required String label,
    IconData? icon,
    required bool selected,
    required bool isDark,
    required Color dividerColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
          child: AnimatedContainer(
            duration: PremiumMotion.quick,
            curve: PremiumMotion.curve,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              color: selected
                  ? PremiumColors.surface(isDark)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
              border: selected ? Border.all(color: dividerColor) : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 15,
                    color: selected
                        ? PremiumColors.textPrimary(isDark)
                        : PremiumColors.textSecondary(isDark),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      fontFeatures: PremiumTypography.tabular,
                      color: selected
                          ? PremiumColors.textPrimary(isDark)
                          : PremiumColors.textSecondary(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required bool isDark,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: PremiumColors.surfaceSecondary(isDark),
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
            ),
            child: Icon(
              icon,
              size: 17,
              color: enabled
                  ? PremiumColors.textPrimary(isDark)
                  : PremiumColors.textTertiary(isDark),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: enabled
                        ? PremiumColors.textPrimary(isDark)
                        : PremiumColors.textTertiary(isDark),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: PremiumColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: enabled ? onChanged : null,
            activeTrackColor: PremiumColors.brandRed,
          ),
        ],
      ),
    );
  }

  Widget _buildTextScaleRow(
    theme_service.ThemeService themeService,
    bool isDark,
    Color dividerColor,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: PremiumColors.surfaceSecondary(isDark),
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                ),
                child: Icon(
                  Icons.format_size_rounded,
                  size: 17,
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Text Size',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: PremiumColors.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      'Adjust interface typography scale',
                      style: TextStyle(
                        fontSize: 12,
                        color: PremiumColors.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: PremiumColors.surfaceSecondary(isDark),
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
            ),
            child: Row(
              children: [
                _buildSegmentedOption(
                  label: '100%',
                  selected: (themeService.textScaleFactor - 1.0).abs() < 0.05,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  onTap: () => themeService.setTextScaleFactor(1.0),
                ),
                _buildSegmentedOption(
                  label: '115%',
                  selected: (themeService.textScaleFactor - 1.15).abs() < 0.05,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  onTap: () => themeService.setTextScaleFactor(1.15),
                ),
                _buildSegmentedOption(
                  label: '130%',
                  selected: (themeService.textScaleFactor - 1.30).abs() < 0.05,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  onTap: () => themeService.setTextScaleFactor(1.30),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageLayoutRow(
    theme_service.ThemeService themeService,
    bool isDark,
    Color dividerColor,
  ) {
    final isFitPage = themeService.defaultPageLayout == 'single';
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: PremiumColors.surfaceSecondary(isDark),
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  size: 17,
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Default View Mode',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: PremiumColors.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      'How pages are laid out when a PDF opens',
                      style: TextStyle(
                        fontSize: 12,
                        color: PremiumColors.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: PremiumColors.surfaceSecondary(isDark),
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
            ),
            child: Row(
              children: [
                _buildSegmentedOption(
                  label: 'Fit Page',
                  selected: isFitPage,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  onTap: () => themeService.setDefaultPageLayout('single'),
                ),
                _buildSegmentedOption(
                  label: 'Continuous',
                  selected: !isFitPage,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  onTap: () => themeService.setDefaultPageLayout('continuous'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpenerCard(
    BuildContext context,
    bool isDark, {
    required bool trueBlack,
    required Color dividerColor,
  }) {
    final info = _pdfOpenerService.getPlatformOpenerDetails();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PremiumColors.surface(isDark, trueBlack: trueBlack),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        border: Border.all(color: dividerColor),
        boxShadow: PremiumShadows.subtleCard(isDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: PremiumColors.brandRed.withValues(
                    alpha: isDark ? 0.18 : 0.10,
                  ),
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                ),
                child: Icon(
                  Icons.picture_as_pdf_rounded,
                  size: 18,
                  color: isDark
                      ? PremiumColors.brandRedDarkMode
                      : PremiumColors.brandRed,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Default PDF Opener',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: PremiumColors.textPrimary(isDark),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            info.platformName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: PremiumColors.semanticSuccess(isDark),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.status,
                      style: TextStyle(
                        fontSize: 12,
                        color: PremiumColors.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            info.instructions,
            style: PremiumTypography.bodySmall.copyWith(
              color: PremiumColors.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isRegisteringOpener
                  ? null
                  : () => _handleRegisterOpener(context),
              icon: _isRegisteringOpener
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.link_rounded, size: 16),
              label: Text(
                _isRegisteringOpener
                    ? 'Configuring...'
                    : 'Set as Default PDF Opener',
              ),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required String actionLabel,
    required bool isDestructive,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final actionColor = isDestructive
        ? PremiumColors.semanticError(isDark)
        : (isDark ? PremiumColors.brandRedDarkMode : PremiumColors.brandRed);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: PremiumColors.surfaceSecondary(isDark),
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
            ),
            child: Icon(
              icon,
              size: 17,
              color: isDestructive
                  ? actionColor
                  : PremiumColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: PremiumColors.textPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: PremiumColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: actionColor,
              minimumSize: const Size(0, 36),
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkRow({
    required String title,
    required String subtitle,
    IconData? icon,
    Widget? iconWidget,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: PremiumColors.surfaceSecondary(isDark),
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                ),
                child: Center(
                  child: iconWidget ??
                      Icon(
                        icon,
                        size: 17,
                        color: PremiumColors.textPrimary(isDark),
                      ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: PremiumColors.textPrimary(isDark),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: PremiumColors.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: PremiumColors.textTertiary(isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmClearHistory(
    BuildContext context,
    theme_service.ThemeService themeService,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Recent History'),
        content: const Text(
          'This removes all recent file entries. Your PDF files on disk will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: PremiumColors.semanticError(
                Theme.of(ctx).brightness == Brightness.dark,
              ),
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await themeService.clearRecentHistory();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recent file history cleared')),
        );
      }
    }
  }

  Future<void> _handleClearCache(
    BuildContext context,
    theme_service.ThemeService themeService,
  ) async {
    final deletedCount = await themeService.clearAppCache();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deletedCount > 0
                ? 'Cleared $deletedCount temporary file(s)'
                : 'Temporary cache is already clean',
          ),
        ),
      );
    }
  }
}
