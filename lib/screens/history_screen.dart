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
  late Future<List<String>> _favoritesFuture;
  Set<String> _favorites = {};
  final Map<String, bool> _existsCache = {};
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final historyFuture = FileHistoryService.getHistory();
    final favoritesFuture = FileHistoryService.getFavorites();
    _historyFuture = historyFuture;
    _favoritesFuture = favoritesFuture;

    Future.wait([historyFuture, favoritesFuture]).then((results) async {
      final history = results[0] as List<HistoryItem>;
      final favorites = results[1] as List<String>;
      final paths = <String>{
        ...history.map((item) => item.filePath),
        ...favorites,
      };
      final existsMap = <String, bool>{};
      if (!kIsWeb) {
        await Future.wait(
          paths.map((filePath) async {
            try {
              existsMap[filePath] = await File(filePath).exists();
            } catch (_) {
              existsMap[filePath] = false;
            }
          }),
        );
      }
      if (!mounted) return;
      setState(() {
        _favorites = Set.from(favorites);
        _existsCache
          ..clear()
          ..addAll(existsMap);
      });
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
      _favoritesFuture = Future.value(_favorites.toList());
    });
  }

  void _removeFromHistory(String filePath) async {
    await FileHistoryService.removeFromHistory(filePath);
    if (!mounted) return;
    setState(_loadData);
  }

  Future<void> _openFile(String filePath) async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File history is not available on web')),
      );
      return;
    }
    final file = File(filePath);
    if (await file.exists()) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PdfViewerScreen(externalFile: file)),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('File no longer exists')));
      _removeFromHistory(filePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: colors.bg,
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
                      color: colors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusMd,
                      ),
                    ),
                    child: Row(
                      children: [
                        _buildSegmentTab(
                          label: 'Recent',
                          index: 0,
                          colors: colors,
                        ),
                        _buildSegmentTab(
                          label: 'Favorites',
                          index: 1,
                          colors: colors,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _selectedTab == 0
                      ? _buildHistoryTab(colors, isMobile)
                      : _buildFavoritesTab(colors, isMobile),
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
    required AppColorTheme colors,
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
              color: selected ? colors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
              border: selected ? Border.all(color: colors.divider) : null,
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryTab(AppColorTheme colors, bool isMobile) {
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
            colors: colors,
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
              color: colors.surface,
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
              border: Border.all(color: colors.divider),
              boxShadow: PremiumShadows.subtleCard(colors.isDark),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, indent: 60, color: colors.divider),
              itemBuilder: (context, index) {
                final item = items[index];
                final exists = _existsCache[item.filePath] ?? true;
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
                      color: colors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusSm,
                      ),
                    ),
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      size: 18,
                      color: exists ? colors.accent : colors.textTertiary,
                    ),
                  ),
                  title: Text(
                    item.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: exists ? colors.textPrimary : colors.textTertiary,
                    ),
                  ),
                  subtitle: Text(
                    DateFormat('MMM d, yyyy \u00b7 h:mm a').format(item.date),
                    style: TextStyle(
                      fontSize: 12,
                      fontFeatures: PremiumTypography.tabular,
                      color: exists ? colors.textSecondary : colors.error,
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
                          color: isFav ? colors.warning : colors.textTertiary,
                        ),
                        onPressed: () => _toggleFavorite(item.filePath),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: colors.textTertiary,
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

  Widget _buildFavoritesTab(AppColorTheme colors, bool isMobile) {
    return FutureBuilder<List<String>>(
      future: _favoritesFuture,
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
            colors: colors,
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
              color: colors.surface,
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
              border: Border.all(color: colors.divider),
              boxShadow: PremiumShadows.subtleCard(colors.isDark),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: favorites.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, indent: 60, color: colors.divider),
              itemBuilder: (context, index) {
                final filePath = favorites[index];
                final exists = kIsWeb ? false : (_existsCache[filePath] ?? true);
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
                      color: colors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusSm,
                      ),
                    ),
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      size: 18,
                      color: exists ? colors.accent : colors.textTertiary,
                    ),
                  ),
                  title: Text(
                    fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: colors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    exists ? 'Available' : 'File not found',
                    style: TextStyle(
                      fontSize: 12,
                      color: exists ? colors.textSecondary : colors.error,
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.star_rounded,
                      size: 20,
                      color: colors.warning,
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
    required AppColorTheme colors,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: colors.textTertiary),
            const SizedBox(height: 12),
            Text(
              title,
              style: PremiumTypography.headlineSmall.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: PremiumTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
