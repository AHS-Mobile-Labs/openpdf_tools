import 'dart:ui';
import 'package:flutter/material.dart';
import '../config/premium_theme.dart';

class ModernNavigationItem {
  final IconData icon;
  final String label;
  final Widget screen;
  final String? badge;
  final String? section;

  ModernNavigationItem({
    required this.icon,
    required this.label,
    required this.screen,
    this.badge,
    this.section,
  });
}

class ModernNavigationRail extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onIndexChanged;
  final List<ModernNavigationItem> items;
  final Widget? header;
  final Widget? footer;
  final bool isExpanded;
  final VoidCallback? onToggleExpanded;

  const ModernNavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onIndexChanged,
    required this.items,
    this.header,
    this.footer,
    this.isExpanded = true,
    this.onToggleExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = PremiumColors.divider(isDark);
    final width = isExpanded ? 248.0 : 68.0;

    return AnimatedContainer(
      duration: PremiumMotion.menu,
      curve: PremiumMotion.curve,
      width: width,
      decoration: BoxDecoration(
        color: PremiumColors.chrome(isDark),
        border: Border(right: BorderSide(color: dividerColor, width: 1)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showExpanded = isExpanded && constraints.maxWidth >= 150;
          return Column(
            children: [
              if (header != null) ...[
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: showExpanded ? 16 : 8,
                    vertical: 12,
                  ),
                  child: header!,
                ),
                Divider(color: dividerColor, height: 1),
              ],
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final isSelected = selectedIndex == index;
                    final item = items[index];
                    final showSectionHeader = showExpanded &&
                        item.section != null &&
                        (index == 0 ||
                            items[index - 1].section != item.section);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showSectionHeader)
                          Padding(
                            padding: EdgeInsets.only(
                              left: 16,
                              right: 16,
                              top: index == 0 ? 4 : 20,
                              bottom: 6,
                            ),
                            child: Text(
                              item.section!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.1,
                                color: PremiumColors.textTertiary(isDark),
                              ),
                            ),
                          ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: showExpanded ? 10 : 8,
                            vertical: 1.5,
                          ),
                          child: Tooltip(
                            message: showExpanded ? '' : item.label,
                            preferBelow: false,
                            waitDuration: const Duration(milliseconds: 350),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => onIndexChanged(index),
                                borderRadius: BorderRadius.circular(
                                  PremiumSpacing.radiusSm,
                                ),
                                child: AnimatedContainer(
                                  duration: PremiumMotion.quick,
                                  curve: PremiumMotion.curve,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      PremiumSpacing.radiusSm,
                                    ),
                                    color: isSelected
                                        ? PremiumColors.brandRed.withValues(
                                            alpha: isDark ? 0.18 : 0.10,
                                          )
                                        : Colors.transparent,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: showExpanded ? 10 : 0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: showExpanded
                                        ? MainAxisAlignment.start
                                        : MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        child: Icon(
                                          item.icon,
                                          size: 17,
                                          color: isSelected
                                              ? (isDark
                                                    ? PremiumColors
                                                          .brandRedDarkMode
                                                    : PremiumColors.brandRed)
                                              : PremiumColors.textSecondary(
                                                  isDark,
                                                ),
                                        ),
                                      ),
                                      if (showExpanded) ...[
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            item.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? (isDark
                                                        ? PremiumColors.darkText
                                                        : PremiumColors
                                                              .brandRed)
                                                  : PremiumColors.textPrimary(
                                                      isDark,
                                                    ),
                                            ),
                                          ),
                                        ),
                                        if (item.badge != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? PremiumColors.brandRed
                                                        .withValues(alpha: 0.14)
                                                  : PremiumColors
                                                        .surfaceSecondary(
                                                          isDark,
                                                        ),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    PremiumSpacing.radiusXs,
                                                  ),
                                            ),
                                            child: Text(
                                              item.badge!,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w500,
                                                fontFeatures:
                                                    PremiumTypography.tabular,
                                                color: isSelected
                                                    ? (isDark
                                                          ? PremiumColors
                                                                .brandRedDarkMode
                                                          : PremiumColors
                                                                .brandRed)
                                                    : PremiumColors
                                                          .textTertiary(isDark),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (footer != null || onToggleExpanded != null) ...[
                Divider(color: dividerColor, height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: showExpanded
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.center,
                    children: [
                      if (showExpanded && footer != null)
                        Expanded(child: footer!),
                      if (onToggleExpanded != null)
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              isExpanded
                                  ? Icons.chevron_left_rounded
                                  : Icons.chevron_right_rounded,
                              size: 18,
                              color: PremiumColors.textSecondary(isDark),
                            ),
                            tooltip: isExpanded
                                ? 'Collapse sidebar'
                                : 'Expand sidebar',
                            onPressed: onToggleExpanded,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class ModernBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onIndexChanged;
  final List<ModernNavigationItem> items;

  const ModernBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onIndexChanged,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = PremiumColors.divider(isDark);
    final displayItems = items.length > 5 ? items.take(5).toList() : items;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: PremiumColors.chrome(isDark).withValues(alpha: 0.88),
            border: Border(top: BorderSide(color: dividerColor, width: 1)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 60,
              child: Row(
                children: List.generate(displayItems.length, (index) {
                  final isSelected = selectedIndex == index;
                  final item = displayItems[index];
                  final activeColor = isDark
                      ? PremiumColors.brandRedDarkMode
                      : PremiumColors.brandRed;

                  return Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onIndexChanged(index),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: PremiumMotion.quick,
                              curve: PremiumMotion.curve,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: isSelected
                                    ? PremiumColors.brandRed.withValues(
                                        alpha: isDark ? 0.20 : 0.10,
                                      )
                                    : Colors.transparent,
                              ),
                              child: Icon(
                                item.icon,
                                size: 21,
                                color: isSelected
                                    ? activeColor
                                    : PremiumColors.textTertiary(isDark),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? activeColor
                                    : PremiumColors.textTertiary(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
