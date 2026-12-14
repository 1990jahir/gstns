import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../../data/models/gstr3b_models.dart';

/// Fintech presentation card for each of the 6 GSTR-3B return sections (`3.1`, `3.1.1`,
/// `3.2`, `4.`, `5.`, `5.1`) matching web portal layout & Invoice-page card styling.
class Gstr3bTableCard extends StatelessWidget {
  final Gstr3bTableCardModel table;
  final VoidCallback onViewDetails;

  const Gstr3bTableCard({
    super.key,
    required this.table,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onViewDetails,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Numbered pill badge + Section title
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0F291A)
                            : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark
                              ? ColorManager.dashboardGreen
                                  .withValues(alpha: 0.35)
                              : const Color(0xFFDBEAFE),
                        ),
                      ),
                      child: Text(
                        table.badgeNumber,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? ColorManager.dashboardGreen
                              : const Color(0xFF0F172A),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          table.title,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Body: Left tinted square icon + Right aligned Tax metric rows
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0F291A)
                            : const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: ColorManager.dashboardGreen
                              .withValues(alpha: 0.18),
                        ),
                      ),
                      child: Icon(
                        table.icon,
                        size: 20,
                        color: ColorManager.dashboardGreenDark,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        children: table.lines.map((line) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    line.label,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: isDark
                                          ? const Color(0xFF94A3B8)
                                          : const Color(0xFF475569),
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  formatInr(line.amount),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: line.amount > 0
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: line.amount > 0
                                        ? ColorManager.dashboardGreenDark
                                        : (isDark
                                            ? Colors.white
                                            : const Color(0xFF0F172A)),
                                    fontFamily: 'Inter',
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
                const Divider(height: 16),
                // Footer: View Details -> interactive trigger
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${table.details.length} schedule row${table.details.length == 1 ? '' : 's'}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                        fontFamily: 'Inter',
                      ),
                    ),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View Details',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: ColorManager.dashboardGreenDark,
                            fontFamily: 'Inter',
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: ColorManager.dashboardGreenDark,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
