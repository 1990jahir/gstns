import 'package:flutter/material.dart';
import '../res/color_manager.dart';

class SegmentedTabItem {
  final String label;
  final IconData? icon;
  final int? count;

  const SegmentedTabItem({
    required this.label,
    this.icon,
    this.count,
  });
}

/// Modern animated segmented pill switcher with a smooth sliding indicator thumb
/// gliding horizontally between options (`Curves.easeOutCubic`).
class AnimatedSegmentedTabs extends StatelessWidget {
  final int selectedIndex;
  final List<SegmentedTabItem> tabs;
  final ValueChanged<int> onChanged;
  final double height;
  final double borderRadius;
  final Color? activeFillColor;
  final Color? activeTextColor;
  final Color? activeIconColor;

  const AnimatedSegmentedTabs({
    super.key,
    required this.selectedIndex,
    required this.tabs,
    required this.onChanged,
    this.height = 46,
    this.borderRadius = 14,
    this.activeFillColor,
    this.activeTextColor,
    this.activeIconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final count = tabs.length;
    if (count == 0) return const SizedBox.shrink();

    final safeIndex = selectedIndex.clamp(0, count - 1);
    final thumbFill =
        activeFillColor ?? (isDark ? ColorManager.dashboardGreen : Colors.white);
    final useSolidThumb = activeFillColor != null;

    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B)
            : const Color(0xFFE2E8F0).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = constraints.maxWidth / count;

          return Stack(
            children: [
              // Smoothly gliding pill thumb
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: slotWidth * safeIndex,
                top: 0,
                bottom: 0,
                width: slotWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: thumbFill,
                    borderRadius: BorderRadius.circular(borderRadius - 3),
                    boxShadow: [
                      BoxShadow(
                        color: (activeFillColor ?? Colors.black)
                            .withValues(alpha: isDark || useSolidThumb ? 0.22 : 0.07),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: List.generate(count, (i) {
                  final item = tabs[i];
                  final isSelected = i == safeIndex;
                  final defaultTextColor = isSelected
                      ? (activeTextColor ??
                          (useSolidThumb || isDark
                              ? Colors.white
                              : const Color(0xFF0F172A)))
                      : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B));
                  final defaultIconColor = isSelected
                      ? (activeIconColor ??
                          (useSolidThumb || isDark
                              ? Colors.white
                              : ColorManager.dashboardGreen))
                      : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B));

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onChanged(i),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (item.icon != null) ...[
                                Icon(item.icon, size: 16, color: defaultIconColor),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: defaultTextColor,
                                    fontFamily: 'Inter',
                                  ),
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              if (item.count != null) ...[
                                const SizedBox(width: 6),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? ColorManager.dashboardGreen
                                            .withValues(alpha: isDark ? 0.3 : 0.14)
                                        : (isDark
                                            ? const Color(0xFF334155)
                                            : const Color(0xFFCBD5E1)
                                                .withValues(alpha: 0.55)),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${item.count}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? (isDark
                                              ? Colors.white
                                              : ColorManager.dashboardGreenDark)
                                          : (isDark
                                              ? const Color(0xFF94A3B8)
                                              : const Color(0xFF475569)),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
