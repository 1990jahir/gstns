import 'package:flutter/material.dart';
import '../res/color_manager.dart';
import '../res/font_manager.dart';
import '../res/styles_manager.dart';

/// Sleek compact emerald-gradient summary KPI banner matching Profile Hero & Dashboard styling.
/// Features animated hero figures, a frosted 2-column sub-metric strip with ratio bars,
/// and optional quick status filter chips for all listing pages.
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
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ColorManager.dashboardGreenDark,
            ColorManager.dashboardGreen,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.24 : 0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -26,
            top: -28,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -36,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Label + Frosted Badge Pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: getSemiBoldStyle(
                          fontSize: FontManager.s13,
                          color: Colors.white.withValues(alpha: 0.90),
                        ),
                      ),
                    ),
                    if (badgeText != null) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 2,
                        fit: FlexFit.loose,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (badgeColor != null &&
                                  badgeColor != ColorManager.primaryGreen &&
                                  badgeColor != ColorManager.dashboardGreen) ...[
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: Color.lerp(badgeColor, Colors.white, 0.45),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                              ],
                              Flexible(
                                child: Text(
                                  badgeText!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),

                // Compact Animated Hero Figure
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
                          duration: const Duration(milliseconds: 260),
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
                              fontSize: 22,
                              color: Colors.white,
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
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.84),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),

                // Frosted 2-Column Sub-Metric Strip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _BreakdownColumn(
                          title: leftTitle,
                          value: leftValue,
                          accentColor: leftColor,
                          ratio: leftRatio,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 38,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                      Expanded(
                        child: _BreakdownColumn(
                          title: rightTitle,
                          value: rightValue,
                          accentColor: rightColor,
                          ratio: rightRatio,
                        ),
                      ),
                    ],
                  ),
                ),

                // Optional Quick Status Filter Chips
                if (filterChips != null && filterChips!.isNotEmpty && onChipSelected != null) ...[
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: filterChips!.map((chip) {
                        final isSelected = chip == selectedChip;
                        return Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: GestureDetector(
                            onTap: () => onChipSelected!(chip),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Text(
                                chip,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected
                                      ? ColorManager.dashboardGreenDark
                                      : Colors.white,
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
          ),
        ],
      ),
    );
  }
}

class _BreakdownColumn extends StatelessWidget {
  final String title;
  final String value;
  final Color accentColor;
  final double ratio;

  const _BreakdownColumn({
    required this.title,
    required this.value,
    required this.accentColor,
    required this.ratio,
  });

  Color _resolveOnGradientTint() {
    if (accentColor == ColorManager.primaryGreen ||
        accentColor == ColorManager.dashboardGreen ||
        accentColor == ColorManager.dashboardGreenDark) {
      return Colors.white;
    }
    return Color.lerp(accentColor, Colors.white, 0.58) ?? Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final tint = _resolveOnGradientTint();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: tint,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: getRegularStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: Text(
            value,
            key: ValueKey(value),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: getBoldStyle(
              fontSize: FontManager.s14,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 3,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.20),
            borderRadius: BorderRadius.circular(2),
          ),
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: ratio.clamp(0.08, 1.0)),
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            builder: (context, animatedRatio, child) {
              return FractionallySizedBox(
                widthFactor: animatedRatio,
                alignment: Alignment.centerLeft,
                child: child,
              );
            },
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
