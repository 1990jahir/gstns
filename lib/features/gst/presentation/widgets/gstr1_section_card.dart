import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../providers/gst_provider.dart';

/// Frequently Used Section card matching web Manage GSTR-1 Image 1:
/// Shows Type of Invoice, Count of Documents, Taxable Amount (A),
/// Tax Amount (B), Total Invoice Value, and Eye Action per table.
class Gstr1FrequentlyUsedCard extends StatelessWidget {
  final List<Gstr1SectionModel> sections;
  final ValueChanged<Gstr1SectionModel> onViewSection;

  const Gstr1FrequentlyUsedCard({
    super.key,
    required this.sections,
    required this.onViewSection,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          Row(
            children: [
              Text(
                'Frequently Used Section',
                style: getBoldStyle(
                  fontSize: FontManager.s16,
                  color: isDark
                      ? ColorManager.darkTextPrimary
                      : const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              Text(
                '${sections.length} Tables',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? ColorManager.darkTextSecondary
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < sections.length; i++) ...[
            Gstr1SectionCard(
              section: sections[i],
              onViewTap: () => onViewSection(sections[i]),
            ),
            if (i < sections.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// Mobile fintech card representation of a GSTR-1 table row with all 6 web columns:
/// Type of Invoice, Count of Documents, Taxable Amount (A), Tax Amount (B), Total Invoice Value, Action (Eye).
class Gstr1SectionCard extends StatelessWidget {
  final Gstr1SectionModel section;
  final VoidCallback? onViewTap;

  const Gstr1SectionCard({
    super.key,
    required this.section,
    this.onViewTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? ColorManager.darkCardSurface : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onViewTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.title,
                          style: getSemiBoldStyle(
                            fontSize: FontManager.s14,
                            color: isDark
                                ? ColorManager.darkTextPrimary
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: ColorManager.dashboardGreen
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Table ${section.code}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: ColorManager.dashboardGreen,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Count: ${section.count}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? ColorManager.darkTextSecondary
                                    : const Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'View / Edit ${section.title}',
                    child: InkWell(
                      onTap: onViewTap,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.visibility_outlined,
                          size: 18,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(
                height: 1,
                color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MetricCol(
                      label: 'Taxable (A)',
                      value: section.isDashValues
                          ? '-'
                          : '₹ ${section.taxableValue}',
                      isDark: isDark,
                    ),
                  ),
                  Expanded(
                    child: _MetricCol(
                      label: 'Tax (B)',
                      value:
                          section.isDashValues ? '-' : '₹ ${section.totalTax}',
                      isDark: isDark,
                    ),
                  ),
                  Expanded(
                    child: _MetricCol(
                      label: 'Total Value',
                      value: section.isDashValues
                          ? '-'
                          : '₹ ${section.totalInvoiceValue}',
                      highlight: !section.isDashValues,
                      alignEnd: true,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCol extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final bool alignEnd;
  final bool isDark;

  const _MetricCol({
    required this.label,
    required this.value,
    this.highlight = false,
    this.alignEnd = false,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: isDark
                ? ColorManager.darkTextSecondary
                : const Color(0xFF64748B),
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
            color: highlight
                ? ColorManager.dashboardGreen
                : (isDark
                    ? ColorManager.darkTextPrimary
                    : const Color(0xFF0F172A)),
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}
