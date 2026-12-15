import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../config/premium_theme.dart';
import '../services/release_download_service.dart';
import '../utils/platform_helper.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  late Future<ReleaseInfo> _releaseFuture;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadReleaseData();
  }

  void _loadReleaseData({bool forceRefresh = false}) {
    setState(() {
      _isRefreshing = forceRefresh;
      _releaseFuture = ReleaseDownloadService.getLatestRelease(
        forceRefresh: forceRefresh,
      );
    });
  }

  Future<void> _openDownloadUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open download link: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: PremiumColors.bg(isDark),
      appBar: Navigator.canPop(context)
          ? AppBar(
              title: const Text('Downloads'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  tooltip: 'Refresh releases',
                  onPressed: () => _loadReleaseData(forceRefresh: true),
                ),
              ],
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<ReleaseInfo>(
          future: _releaseFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !_isRefreshing) {
              return const Center(
                child: CircularProgressIndicator(color: PremiumColors.brandRed),
              );
            }

            final release = snapshot.data;
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 28,
                isMobile ? 16 : 24,
                isMobile ? 16 : 28,
                isMobile ? 84 : 36,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: PremiumSpacing.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(isDark, isMobile, release),
                      const SizedBox(height: 20),
                      if (release != null && release.isFallback) ...[
                        _buildFallbackNotice(isDark),
                        const SizedBox(height: 16),
                      ],
                      _buildRecommendedCard(isDark, isMobile, release),
                      const SizedBox(height: 28),
                      Text(
                        'All Platforms',
                        style: PremiumTypography.headlineMedium.copyWith(
                          color: PremiumColors.textPrimary(isDark),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Standalone native binaries and web builds with no tracking',
                        style: PremiumTypography.bodySmall.copyWith(
                          color: PremiumColors.textSecondary(isDark),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildPlatformGrid(isDark, width, release),
                      const SizedBox(height: 28),
                      _buildSecurityAndSigningCard(isDark),
                      const SizedBox(height: 20),
                      _buildGitHubReleaseFooter(isDark, release),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, bool isMobile, ReleaseInfo? release) {
    final dividerColor = PremiumColors.divider(isDark);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Download OpenPDF Tools',
                style: (isMobile
                        ? PremiumTypography.displaySmall
                        : PremiumTypography.displayMedium)
                    .copyWith(color: PremiumColors.textPrimary(isDark)),
              ),
              if (release != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: PremiumColors.surfaceSecondary(isDark),
                        borderRadius: BorderRadius.circular(
                          PremiumSpacing.radiusXs,
                        ),
                        border: Border.all(color: dividerColor),
                      ),
                      child: Text(
                        release.versionDisplay,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          fontFeatures: PremiumTypography.tabular,
                          color: PremiumColors.textPrimary(isDark),
                        ),
                      ),
                    ),
                    if (release.dateDisplay.isNotEmpty)
                      Text(
                        'Released ${release.dateDisplay}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontFeatures: PremiumTypography.tabular,
                          color: PremiumColors.textSecondary(isDark),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (!Navigator.canPop(context))
          IconButton(
            icon: Icon(
              Icons.refresh_rounded,
              size: 20,
              color: PremiumColors.textSecondary(isDark),
            ),
            tooltip: 'Check for updates',
            onPressed: () => _loadReleaseData(forceRefresh: true),
          ),
      ],
    );
  }

  Widget _buildFallbackNotice(bool isDark) {
    final warningColor = PremiumColors.semanticWarning(isDark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: warningColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
        border: Border.all(color: warningColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: warningColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Showing cached release builds. Refresh when online to verify the latest GitHub release assets.',
              style: TextStyle(
                fontSize: 12.5,
                color: PremiumColors.textPrimary(isDark),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedCard(
    bool isDark,
    bool isMobile,
    ReleaseInfo? release,
  ) {
    String currentPlatform = 'Web';
    if (!kIsWeb) {
      if (PlatformHelper.isAndroid) {
        currentPlatform = 'Android';
      } else if (PlatformHelper.isWindows) {
        currentPlatform = 'Windows';
      } else if (PlatformHelper.isLinux) {
        currentPlatform = 'Linux';
      } else if (PlatformHelper.isMacOS) {
        currentPlatform = 'macOS';
      } else if (PlatformHelper.isIOS) {
        currentPlatform = 'iOS';
      }
    }

    final recommendedBuild = release?.downloads.firstWhere(
      (d) => d.platform == currentPlatform,
      orElse: () => release.downloads.first,
    );
    final dividerColor = PremiumColors.divider(isDark);
    final accentColor = isDark
        ? PremiumColors.brandRedDarkMode
        : PremiumColors.brandRed;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: PremiumColors.surface(isDark),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusXl),
        border: Border.all(color: dividerColor),
        boxShadow: PremiumShadows.subtleCard(isDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: PremiumColors.brandRed.withValues(
                    alpha: isDark ? 0.18 : 0.10,
                  ),
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
                ),
                child: Icon(
                  recommendedBuild?.icon ?? Icons.download_rounded,
                  color: accentColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommended for $currentPlatform',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      recommendedBuild?.title ?? 'OpenPDF Tools',
                      style: PremiumTypography.headlineLarge.copyWith(
                        color: PremiumColors.textPrimary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              if (recommendedBuild?.sizeFormatted != null &&
                  recommendedBuild!.sizeFormatted!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: PremiumColors.surfaceSecondary(isDark),
                    borderRadius: BorderRadius.circular(
                      PremiumSpacing.radiusXs,
                    ),
                  ),
                  child: Text(
                    recommendedBuild.sizeFormatted!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      fontFeatures: PremiumTypography.tabular,
                      color: PremiumColors.textSecondary(isDark),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            recommendedBuild?.description ??
                'Offline PDF toolkit for viewing, editing, conversion, compression, and signing.',
            style: PremiumTypography.bodyMedium.copyWith(
              color: PremiumColors.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: recommendedBuild != null &&
                        recommendedBuild.isAvailable &&
                        recommendedBuild.downloadUrl != null
                    ? () => _openDownloadUrl(recommendedBuild.downloadUrl!)
                    : null,
                icon: const Icon(Icons.download_rounded, size: 17),
                label: Text(
                  recommendedBuild != null && recommendedBuild.isAvailable
                      ? 'Download ${recommendedBuild.packageFormat}'
                      : 'Unavailable',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    _openDownloadUrl(release?.htmlUrl ?? AppConfig.githubUrl),
                icon: const FaIcon(FontAwesomeIcons.github, size: 15),
                label: const Text('View on GitHub'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformGrid(
    bool isDark,
    double screenWidth,
    ReleaseInfo? release,
  ) {
    if (release == null || release.downloads.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No download assets found for this release',
            style: PremiumTypography.bodyMedium.copyWith(
              color: PremiumColors.textSecondary(isDark),
            ),
          ),
        ),
      );
    }

    int crossAxisCount = 1;
    if (screenWidth >= 1040) {
      crossAxisCount = 3;
    } else if (screenWidth >= 640) {
      crossAxisCount = 2;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth =
            (constraints.maxWidth - ((crossAxisCount - 1) * 14)) /
                crossAxisCount;

        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: release.downloads.map((item) {
            return SizedBox(
              width: itemWidth,
              child: _buildPlatformCard(item, isDark),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildPlatformCard(PlatformDownload item, bool isDark) {
    final dividerColor = PremiumColors.divider(isDark);
    final statusColor = item.isSigned
        ? PremiumColors.semanticSuccess(isDark)
        : PremiumColors.semanticWarning(isDark);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PremiumColors.surface(isDark),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        border: Border.all(color: dividerColor),
        boxShadow: PremiumShadows.subtleCard(isDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: PremiumColors.surfaceSecondary(isDark),
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                ),
                child: Icon(
                  item.icon,
                  size: 19,
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: PremiumTypography.headlineSmall.copyWith(
                        color: PremiumColors.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      item.packageFormat,
                      style: TextStyle(
                        fontSize: 12,
                        color: PremiumColors.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              if (item.sizeFormatted != null && item.sizeFormatted!.isNotEmpty)
                Text(
                  item.sizeFormatted!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFeatures: PremiumTypography.tabular,
                    color: PremiumColors.textTertiary(isDark),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.description,
            style: PremiumTypography.bodySmall.copyWith(
              color: PremiumColors.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                item.isSigned
                    ? Icons.verified_user_outlined
                    : Icons.info_outline_rounded,
                size: 14,
                color: statusColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.signingInfo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: item.isAvailable && item.downloadUrl != null
                ? OutlinedButton.icon(
                    onPressed: () => _openDownloadUrl(item.downloadUrl!),
                    icon: Icon(
                      item.platform == 'Web'
                          ? Icons.open_in_new_rounded
                          : Icons.download_rounded,
                      size: 16,
                    ),
                    label: Text(
                      item.platform == 'Web'
                          ? 'Open Web App'
                          : 'Download ${item.packageFormat}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                  )
                : OutlinedButton(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    child: const Text(
                      'Unavailable',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityAndSigningCard(bool isDark) {
    final dividerColor = PremiumColors.divider(isDark);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PremiumColors.surface(isDark),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        border: Border.all(color: dividerColor),
        boxShadow: PremiumShadows.subtleCard(isDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: PremiumColors.semanticSuccess(isDark),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Security & Signing Policy',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PremiumTypography.headlineSmall.copyWith(
                    color: PremiumColors.textPrimary(isDark),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '100% Client-Side: All PDF parsing, compression, merging, conversion, and signing happens locally on your device.\n'
            'Verifiable Binaries: Official releases are built in GitHub Actions from public source code.\n'
            'iOS Distribution: Unsigned IPAs require Apple Developer signing, AltStore, or TestFlight.\n'
            'Android Installation: Release APKs are ready for direct installation.',
            style: PremiumTypography.bodySmall.copyWith(
              height: 1.6,
              color: PremiumColors.textSecondary(isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGitHubReleaseFooter(bool isDark, ReleaseInfo? release) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Text(
          'OpenPDF Tools  \u00b7  Open Source PDF Suite',
          style: TextStyle(
            fontSize: 12,
            color: PremiumColors.textTertiary(isDark),
          ),
        ),
        TextButton.icon(
          onPressed: () => _openDownloadUrl(
            release?.htmlUrl ??
                'https://github.com/AHS-Mobile-Labs/openpdf_tools/releases',
          ),
          icon: const FaIcon(FontAwesomeIcons.github, size: 14),
          label: const Text('View All Releases'),
        ),
      ],
    );
  }
}
