import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:openpdf_tools/config/premium_theme.dart';
import 'package:openpdf_tools/services/file_history_service.dart';
import 'pdf_viewer_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<HistoryItem>> _historyFuture;
  Set<String> _favorites = {};
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _historyFuture = FileHistoryService.getHistory();
    _loadData();
  }

  void _loadData() async {
    final favorites = await FileHistoryService.getFavorites();
    if (!mounted) return;
    setState(() {
      _favorites = Set.from(favorites);
      _historyFuture = FileHistoryService.getHistory();
    });
  }

  void _toggleFavorite(String filePath) async {
    final isFav = await FileHistoryService.toggleFavorite(filePath);
    if (!mounted) return;
    setState(() {
      if (isFav) {
        _favorites.add(filePath);
      } else {
        _favorites.remove(filePath);
      }
    });
  }

  void _removeFromHistory(String filePath) async {
    await FileHistoryService.removeFromHistory(filePath);
    _loadData();
  }

  void _openFile(String filePath) {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File history is not available on web')),
      );
      return;
    }
    final file = File(filePath);
    if (file.existsSync()) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PdfViewerScreen(externalFile: file)),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('File no longer exists')));
      _removeFromHistory(filePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;
    final dividerColor = PremiumColors.divider(isDark);

    return Scaffold(
      backgroundColor: PremiumColors.bg(isDark),
      appBar: AppBar(title: const Text('History & Favorites')),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: PremiumSpacing.maxFormWidth,
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isMobile ? 16 : 24,
                    16,
                    isMobile ? 16 : 24,
                    12,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: PremiumColors.surfaceSecondary(isDark),
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusMd,
                      ),
                    ),
                    child: Row(
                      children: [
                        _buildSegmentTab(
                          label: 'Recent',
                          index: 0,
                          isDark: isDark,
                          dividerColor: dividerColor,
                        ),
                        _buildSegmentTab(
                          label: 'Favorites',
                          index: 1,
                          isDark: isDark,
                          dividerColor: dividerColor,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _selectedTab == 0
                      ? _buildHistoryTab(isDark, isMobile, dividerColor)
                      : _buildFavoritesTab(isDark, isMobile, dividerColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentTab({
    required String label,
    required int index,
    required bool isDark,
    required Color dividerColor,
  }) {
    final selected = _selectedTab == index;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedTab = index),
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
          child: AnimatedContainer(
            duration: PremiumMotion.quick,
            curve: PremiumMotion.curve,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? PremiumColors.surface(isDark)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
              border: selected ? Border.all(color: dividerColor) : null,
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? PremiumColors.textPrimary(isDark)
                      : PremiumColors.textSecondary(isDark),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryTab(bool isDark, bool isMobile, Color dividerColor) {
    return FutureBuilder<List<HistoryItem>>(
      future: _historyFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState(
            icon: Icons.history_rounded,
            title: 'No recent documents',
            subtitle: 'Files you open will appear here',
            isDark: isDark,
          );
        }
        final items = snapshot.data!;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 24,
            4,
            isMobile ? 16 : 24,
            isMobile ? 84 : 28,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: PremiumColors.surface(isDark),
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
              border: Border.all(color: dividerColor),
              boxShadow: PremiumShadows.subtleCard(isDark),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, indent: 60, color: dividerColor),
              itemBuilder: (context, index) {
                final item = items[index];
                final exists = item.fileExists;
                final isFav = _favorites.contains(item.filePath);

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: PremiumColors.surfaceSecondary(isDark),
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusSm,
                      ),
                    ),
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      size: 18,
                      color: exists
                          ? (isDark
                              ? PremiumColors.brandRedDarkMode
                              : PremiumColors.brandRed)
                          : PremiumColors.textTertiary(isDark),
                    ),
                  ),
                  title: Text(
                    item.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: exists
                          ? PremiumColors.textPrimary(isDark)
                          : PremiumColors.textTertiary(isDark),
                    ),
                  ),
                  subtitle: Text(
                    DateFormat('MMM d, yyyy \u00b7 h:mm a').format(item.date),
                    style: TextStyle(
                      fontSize: 12,
                      fontFeatures: PremiumTypography.tabular,
                      color: exists
                          ? PremiumColors.textSecondary(isDark)
                          : PremiumColors.semanticError(isDark),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          isFav
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 20,
                          color: isFav
                              ? PremiumColors.semanticWarning(isDark)
                              : PremiumColors.textTertiary(isDark),
                        ),
                        onPressed: () => _toggleFavorite(item.filePath),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: PremiumColors.textTertiary(isDark),
                        ),
                        onPressed: () => _removeFromHistory(item.filePath),
                      ),
                    ],
                  ),
                  onTap: exists ? () => _openFile(item.filePath) : null,
                  enabled: exists,
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildFavoritesTab(bool isDark, bool isMobile, Color dividerColor) {
    return FutureBuilder<List<String>>(
      future: FileHistoryService.getFavorites(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final favorites = snapshot.data ?? [];
        if (favorites.isEmpty) {
          return _buildEmptyState(
            icon: Icons.star_outline_rounded,
            title: 'No favorites yet',
            subtitle: 'Star a recent PDF to pin it here',
            isDark: isDark,
          );
        }
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 24,
            4,
            isMobile ? 16 : 24,
            isMobile ? 84 : 28,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: PremiumColors.surface(isDark),
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
              border: Border.all(color: dividerColor),
              boxShadow: PremiumShadows.subtleCard(isDark),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: favorites.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, indent: 60, color: dividerColor),
              itemBuilder: (context, index) {
                final filePath = favorites[index];
                final exists = kIsWeb ? false : File(filePath).existsSync();
                final fileName = p.basename(filePath);
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: PremiumColors.surfaceSecondary(isDark),
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusSm,
                      ),
                    ),
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      size: 18,
                      color: exists
                          ? (isDark
                              ? PremiumColors.brandRedDarkMode
                              : PremiumColors.brandRed)
                          : PremiumColors.textTertiary(isDark),
                    ),
                  ),
                  title: Text(
                    fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: PremiumColors.textPrimary(isDark),
                    ),
                  ),
                  subtitle: Text(
                    exists ? 'Available' : 'File not found',
                    style: TextStyle(
                      fontSize: 12,
                      color: exists
                          ? PremiumColors.textSecondary(isDark)
                          : PremiumColors.semanticError(isDark),
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.star_rounded,
                      size: 20,
                      color: PremiumColors.semanticWarning(isDark),
                    ),
                    onPressed: () => _toggleFavorite(filePath),
                  ),
                  onTap: exists ? () => _openFile(filePath) : null,
                  enabled: exists,
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: PremiumColors.textTertiary(isDark)),
            const SizedBox(height: 12),
            Text(
              title,
              style: PremiumTypography.headlineSmall.copyWith(
                color: PremiumColors.textPrimary(isDark),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: PremiumTypography.bodySmall.copyWith(
                color: PremiumColors.textSecondary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
