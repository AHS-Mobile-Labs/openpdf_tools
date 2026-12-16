import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../config/premium_theme.dart';
import '../widgets/workspace_components.dart';

class AllToolsScreen extends StatefulWidget {
  final Function(ToolItem tool)? onSelectTool;

  const AllToolsScreen({
    super.key,
    this.onSelectTool,
  });

  @override
  State<AllToolsScreen> createState() => _AllToolsScreenState();
}

class _AllToolsScreenState extends State<AllToolsScreen> {
  ToolCategory _selectedCategory = ToolCategory.all;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final next = _searchController.text.trim().toLowerCase();
      if (next != _searchQuery) {
        setState(() {
          _searchQuery = next;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleToolSelected(ToolItem tool) {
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
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    int columns = 3;
    if (width < 420) {
      columns = 1;
    } else if (width < 700) {
      columns = 2;
    } else if (width >= 1040) {
      columns = 4;
    }

    final cardHeight = (146 * textScale.clamp(1.0, 1.35)).toDouble();

    final tools = ToolItem.allTools.where((tool) {
      if (_selectedCategory != ToolCategory.all &&
          tool.category != _selectedCategory) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        return tool.title.toLowerCase().contains(_searchQuery) ||
            tool.description.toLowerCase().contains(_searchQuery) ||
            tool.category.label.toLowerCase().contains(_searchQuery);
      }
      return true;
    }).toList();

    final baseHorizontalPad = isMobile ? 16.0 : 28.0;
    final horizontalPad = math.max(
      baseHorizontalPad,
      (width - PremiumSpacing.maxContentWidth) / 2,
    );
    final topPad = isMobile ? 16.0 : 24.0;
    final bottomPad = isMobile ? 84.0 : 28.0;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: Navigator.canPop(context)
          ? AppBar(title: const Text('All Tools'))
          : null,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                topPad,
                horizontalPad,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'All Tools',
                      style: (isMobile
                              ? PremiumTypography.displaySmall
                              : PremiumTypography.displayMedium)
                          .copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'View, edit, convert, compress, and repair PDF documents locally',
                      style: PremiumTypography.bodyMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(
                          PremiumSpacing.radiusMd,
                        ),
                        border: Border.all(color: colors.divider),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 18,
                            color: colors.textTertiary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: TextStyle(
                                fontSize: 14,
                                color: colors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search tools',
                                hintStyle: TextStyle(
                                  color: colors.textTertiary,
                                ),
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
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              icon: Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: colors.textTertiary,
                              ),
                              onPressed: () => _searchController.clear(),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ToolCategory.values.map((cat) {
                          final isSelected = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              selected: isSelected,
                              label: Text(cat.label),
                              onSelected: (_) {
                                setState(() => _selectedCategory = cat);
                              },
                              backgroundColor: colors.surface,
                              selectedColor: colors.primary,
                              labelStyle: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: isSelected
                                    ? colors.onPrimary
                                    : colors.textPrimary,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  PremiumSpacing.radiusCircle,
                                ),
                                side: BorderSide(
                                  color: isSelected
                                      ? Colors.transparent
                                      : colors.divider,
                                ),
                              ),
                              showCheckmark: false,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            if (tools.isEmpty)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  0,
                  horizontalPad,
                  bottomPad,
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 64),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 40,
                            color: colors.textTertiary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No tools match "${_searchController.text}"',
                            style: PremiumTypography.headlineSmall.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try another keyword or clear the category filter',
                            style: PremiumTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  0,
                  horizontalPad,
                  bottomPad,
                ),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: cardHeight,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final tool = tools[index];
                      return ToolCard(
                        tool: tool,
                        onTap: () => _handleToolSelected(tool),
                      );
                    },
                    childCount: tools.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
