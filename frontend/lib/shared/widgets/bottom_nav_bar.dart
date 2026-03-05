import 'package:flutter/material.dart';

/// iOS-style floating bottom navigation bar with an animated sliding indicator.
///
/// The bar is a pill-shaped translucent container that floats above the
/// bottom edge. When a tab is selected the filled capsule slides smoothly
/// to the target icon using a spring curve.
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
  }) : super(key: key);

  static const double _barHeight = 64;
  static const double _iconSize = 24;
  static const double _indicatorWidth = 56;
  static const double _indicatorHeight = 40;

  static const _items = [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.map_outlined,
      activeIcon: Icons.map_rounded,
      label: 'Heatmap',
    ),
    _NavItem(
      icon: Icons.edit_outlined,
      activeIcon: Icons.edit_rounded,
      label: 'Publish',
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? const Color(0xFF1E1E1E).withValues(alpha: 0.92)
        : Colors.white.withValues(alpha: 0.92);
    final indicatorColor = Theme.of(context).colorScheme.primary;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 8,
        left: 24,
        right: 24,
      ),
      child: Container(
        height: _barHeight,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(_barHeight / 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth = constraints.maxWidth / _items.length;
            return Stack(
              alignment: Alignment.center,
              children: [
                // ── Sliding indicator ──────────────────────────────────
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  left:
                      currentIndex * tabWidth +
                      (tabWidth - _indicatorWidth) / 2,
                  child: Container(
                    width: _indicatorWidth,
                    height: _indicatorHeight,
                    decoration: BoxDecoration(
                      color: indicatorColor,
                      borderRadius: BorderRadius.circular(_indicatorHeight / 2),
                      boxShadow: [
                        BoxShadow(
                          color: indicatorColor.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Tab icons ─────────────────────────────────────────
                Row(
                  children: List.generate(_items.length, (index) {
                    final isSelected = index == currentIndex;
                    final item = _items[index];
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(index),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Icon(
                                isSelected ? item.activeIcon : item.icon,
                                key: ValueKey('${item.label}_$isSelected'),
                                size: _iconSize,
                                color: isSelected
                                    ? Colors.white
                                    : (isDark
                                          ? Colors.white54
                                          : Colors.black45),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
