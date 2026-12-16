import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../../data/models/reports_models.dart';

/// Collapsible Balance Sheet schedule card displaying web-parity line items,
/// nested Fixed Asset / Investment sub-rows (b/f, additions, depreciation),
/// and optional zero-row filtering.
class BalanceSheetScheduleCard extends StatelessWidget {
  final BalanceSheetSection section;
  final bool isExpanded;
  final bool hideZeroRows;
  final bool isDark;
  final VoidCallback onToggleExpand;
  final ValueChanged<String>? onDrilldownRoute;

  const BalanceSheetScheduleCard({
    super.key,
    required this.section,
    required this.isExpanded,
    required this.hideZeroRows,
    required this.isDark,
    required this.onToggleExpand,
    this.onDrilldownRoute,
  });

  @override
  Widget build(BuildContext context) {
    final visibleItems = hideZeroRows
        ? section.items.where((i) => i.hasNonZeroValue).toList()
        : section.items;

    final hasValue = section.total.abs() > 0.001;
    final headerTint = section.isDeductionSection
        ? const Color(0xFFEA580C)
        : (hasValue ? ColorManager.dashboardGreen : const Color(0xFF64748B));

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExpanded && hasValue
              ? ColorManager.dashboardGreen.withValues(alpha: 0.35)
              : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggleExpand,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              color: hasValue
                  ? ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.10 : 0.06)
                  : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC)),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: headerTint,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: getBoldStyle(
                            fontSize: FontManager.s14,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${visibleItems.length} of ${section.items.length} heads',
                          style: getRegularStyle(
                            fontSize: 11,
                            color: isDark
                                ? ColorManager.darkTextSecondary
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatInr(section.total, includeSymbol: false),
                    style: getBoldStyle(
                      fontSize: FontManager.s14,
                      color: hasValue
                          ? ColorManager.dashboardGreen
                          : (isDark
                              ? ColorManager.darkTextSecondary
                              : const Color(0xFF64748B)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: isDark
                          ? ColorManager.darkTextSecondary
                          : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (visibleItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        'All accounts under ${section.title} are ₹ 0.00',
                        style: getRegularStyle(
                          fontSize: FontManager.s12,
                          color: isDark
                              ? ColorManager.darkTextSecondary
                              : const Color(0xFF64748B),
                        ),
                      ),
                    )
                  else
                    ...visibleItems.map(_buildItemRow),
                  if (section.totalLabel != null) ...[
                    const Divider(height: 18, thickness: 1),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            section.totalLabel!,
                            style: getBoldStyle(
                              fontSize: FontManager.s13,
                              color: ColorManager.dashboardGreen,
                            ),
                          ),
                        ),
                        Text(
                          formatInr(section.total),
                          style: getBoldStyle(
                            fontSize: FontManager.s13,
                            color: ColorManager.dashboardGreen,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            crossFadeState:
                isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(BalanceSheetLineItem item) {
    final isNonZero = item.amount.abs() > 0.001;
    final canDrill = item.drilldownRoute != null && onDrilldownRoute != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: item.isSubtotal
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
                : const EdgeInsets.symmetric(vertical: 2),
            decoration: item.isSubtotal
                ? BoxDecoration(
                    color: ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.12 : 0.07),
                    borderRadius: BorderRadius.circular(8),
                  )
                : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: canDrill
                        ? () => onDrilldownRoute!(item.drilldownRoute!)
                        : null,
                    borderRadius: BorderRadius.circular(6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            item.name,
                            style: isNonZero || item.subLines.isNotEmpty || item.isSubtotal
                                ? getSemiBoldStyle(
                                    fontSize: FontManager.s12,
                                    color: item.isSubtotal
                                        ? ColorManager.dashboardGreen
                                        : (isDark
                                            ? ColorManager.darkTextPrimary
                                            : const Color(0xFF0F172A)),
                                  )
                                : getRegularStyle(
                                    fontSize: FontManager.s12,
                                    color: isDark
                                        ? ColorManager.darkTextSecondary
                                        : const Color(0xFF475569),
                                  ),
                          ),
                        ),
                        if (canDrill) ...[
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.open_in_new_rounded,
                            size: 13,
                            color: ColorManager.dashboardGreen,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  formatInr(item.amount, includeSymbol: false),
                  style: isNonZero || item.isSubtotal
                      ? getBoldStyle(
                          fontSize: FontManager.s12,
                          color: item.isSubtotal
                              ? ColorManager.dashboardGreen
                              : (isDark
                                  ? ColorManager.darkTextPrimary
                                  : const Color(0xFF0F172A)),
                        )
                      : getRegularStyle(
                          fontSize: FontManager.s12,
                          color: isDark
                              ? ColorManager.darkTextSecondary
                              : const Color(0xFF64748B),
                        ),
                ),
              ],
            ),
          ),
          if (item.subLines.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(left: 10, top: 4),
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    width: 1.5,
                  ),
                ),
              ),
              child: Column(
                children: item.subLines.map((sub) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            sub.label,
                            style: getRegularStyle(
                              fontSize: 11.5,
                              color: sub.isDeduction
                                  ? const Color(0xFFEA580C)
                                  : (isDark
                                      ? ColorManager.darkTextSecondary
                                      : const Color(0xFF64748B)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatInr(sub.amount, includeSymbol: false),
                          style: getRegularStyle(
                            fontSize: 11.5,
                            color: sub.isDeduction
                                ? const Color(0xFFEA580C)
                                : (isDark
                                    ? ColorManager.darkTextSecondary
                                    : const Color(0xFF64748B)),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
