import 'package:flutter/material.dart';
import '../res/color_manager.dart';
import '../res/font_manager.dart';
import '../res/styles_manager.dart';

/// Dashboard-style overlapping summary KPI card matching IncomeExpenseSummaryCard.
/// Supports animated hero figures, 2 breakdown sub-metrics with animated ratio bars,
/// and optional quick status filter chips.
class ModuleSummaryCard extends StatelessWidget {
  final String label;
  final String heroValue;
  final String? heroSuffix;
  final String? badgeText;
  final Color? badgeColor;
  final String leftTitle;
  final String leftValue;
  final Color leftColor;
  final double leftRatio;
  final String rightTitle;
  final String rightValue;
  final Color rightColor;
  final double rightRatio;
  final List<String>? filterChips;
  final String? selectedChip;
  final ValueChanged<String>? onChipSelected;

  const ModuleSummaryCard({
    super.key,
    required this.label,
    required this.heroValue,
    this.heroSuffix,
    this.badgeText,
    this.badgeColor,
    required this.leftTitle,
    required this.leftValue,
    this.leftColor = ColorManager.primaryGreen,
    this.leftRatio = 0.72,
    required this.rightTitle,
    required this.rightValue,
    this.rightColor = const Color(0xFFEA580C),
    this.rightRatio = 0.42,
    this.filterChips,
    this.selectedChip,
    this.onChipSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top label + badge pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: getBoldStyle(
                    fontSize: FontManager.s15,
                    color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A),
                  ),
                ),
              ),
              if (badgeText != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  flex: 2,
                  fit: FlexFit.loose,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (badgeColor ?? ColorManager.primaryGreen).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeColor ?? ColorManager.primaryGreen,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Animated Hero Figure
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Text(
                      heroValue,
                      key: ValueKey(heroValue),
                      maxLines: 1,
                      style: getBoldStyle(
                        fontSize: 25,
                        color: ColorManager.dashboardGreen,
                      ),
                    ),
                  ),
                ),
              ),
              if (heroSuffix != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  flex: 2,
                  child: Text(
                    heroSuffix!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: getMediumStyle(
                      fontSize: FontManager.s12,
                      color: isDark
                          ? ColorManager.darkTextSecondary
                          : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),

          // Two Breakdown Columns with Animated Progress Bars (matches Dashboard)
          Row(
            children: [
              Expanded(
                child: _BreakdownColumn(
                  title: leftTitle,
                  value: leftValue,
                  color: leftColor,
                  ratio: leftRatio,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _BreakdownColumn(
                  title: rightTitle,
                  value: rightValue,
                  color: rightColor,
                  ratio: rightRatio,
                  isDark: isDark,
                ),
              ),
            ],
          ),

          // Optional Quick Status Chips
          if (filterChips != null && filterChips!.isNotEmpty && onChipSelected != null) ...[
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: filterChips!.map((chip) {
                  final isSelected = chip == selectedChip;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => onChipSelected!(chip),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? ColorManager.primaryGreen
                              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? ColorManager.primaryGreen
                                : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Text(
                          chip,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569)),
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BreakdownColumn extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final double ratio;
  final bool isDark;

  const _BreakdownColumn({
    required this.title,
    required this.value,
    required this.color,
    required this.ratio,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: getRegularStyle(
                  fontSize: FontManager.s12,
                  color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: Text(
            value,
            key: ValueKey(value),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: getBoldStyle(
              fontSize: FontManager.s15,
              color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A),
            ),
          ),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final targetWidth = (constraints.maxWidth * ratio.clamp(0.08, 1.0));
            return Container(
              height: 4,
              width: constraints.maxWidth,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(2),
              ),
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                height: 4,
                width: targetWidth,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
