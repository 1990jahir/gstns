import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../../data/models/reports_models.dart';

/// Fintech Statement Section Card for Trading & Profit & Loss particulars (Debit / Credit).
/// Supports expandable sub-account breakdowns, highlighted balancing rows, and drilldown icons.
class ReportSectionCard extends StatelessWidget {
  final String title;
  final String sideTag;
  final List<ReportLineEntryModel> items;
  final double total;
  final bool isDark;
  final ValueChanged<ReportLineEntryModel>? onDrilldown;

  const ReportSectionCard({
    super.key,
    required this.title,
    this.sideTag = '',
    required this.items,
    required this.total,
    required this.isDark,
    this.onDrilldown,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tinted Ledger Header matching GSTSOF web soft green strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color: ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.14 : 0.09),
              border: Border(
                bottom: BorderSide(
                  color: ColorManager.dashboardGreen.withValues(alpha: 0.18),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: getBoldStyle(
                      fontSize: FontManager.s14,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                if (sideTag.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      sideTag,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: ColorManager.dashboardGreen,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Text(
                  'Amount (₹)',
                  style: getSemiBoldStyle(
                    fontSize: FontManager.s12,
                    color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),

          // Statement Rows
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...items.map((item) => _buildEntryRow(context, item)),
                const Divider(height: 20, thickness: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: getBoldStyle(
                        fontSize: FontManager.s15,
                        color: ColorManager.dashboardGreen,
                      ),
                    ),
                    Text(
                      formatInr(total),
                      style: getBoldStyle(
                        fontSize: FontManager.s15,
                        color: ColorManager.dashboardGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryRow(BuildContext context, ReportLineEntryModel item) {
    final canDrill = item.drilldownRoute != null && onDrilldown != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: item.isHighlight
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 7)
                : const EdgeInsets.symmetric(vertical: 2),
            decoration: item.isHighlight
                ? BoxDecoration(
                    color: ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.14 : 0.08),
                    borderRadius: BorderRadius.circular(10),
                  )
                : null,
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: canDrill ? () => onDrilldown!(item) : null,
                    borderRadius: BorderRadius.circular(6),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.label,
                            style: getBoldStyle(
                              fontSize: FontManager.s13,
                              color: item.isHighlight
                                  ? ColorManager.dashboardGreen
                                  : (isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A)),
                            ),
                          ),
                        ),
                        if (canDrill) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Icon(
                              Icons.open_in_new_rounded,
                              size: 13,
                              color: ColorManager.dashboardGreen,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatInr(item.amount, includeSymbol: false),
                  style: getBoldStyle(
                    fontSize: FontManager.s13,
                    color: item.isHighlight
                        ? ColorManager.dashboardGreen
                        : (isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A)),
                  ),
                ),
              ],
            ),
          ),
          if (item.subItems.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              margin: const EdgeInsets.only(left: 10),
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    width: 2,
                  ),
                ),
              ),
              child: Column(
                children: item.subItems.map((sub) {
                  final isDeduction = sub.label.startsWith('Less:');
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3.5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            sub.label,
                            style: getRegularStyle(
                              fontSize: FontManager.s12,
                              color: isDeduction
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
                          style: getMediumStyle(
                            fontSize: FontManager.s12,
                            color: isDeduction
                                ? const Color(0xFFEA580C)
                                : (isDark
                                    ? ColorManager.darkTextSecondary
                                    : const Color(0xFF475569)),
                          ),
                        ),
                      ],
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
