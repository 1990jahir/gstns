import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/animated_segmented_tabs.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../data/models/invoice_draft_models.dart';
import 'invoice_form_widgets.dart';

/// Branded green gradient header for Create Tax Invoice page.
class CreateInvoiceHeader extends StatelessWidget {
  final String documentType;
  final String invoiceNo;
  final bool isInterState;
  final VoidCallback onPreviewTap;

  const CreateInvoiceHeader({
    super.key,
    required this.documentType,
    required this.invoiceNo,
    required this.isInterState,
    required this.onPreviewTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [ColorManager.dashboardGreenDark, ColorManager.dashboardGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Row(
            children: [
              AppBackButton(
                onPrimarySurface: true,
                onTap: () => context.pop(),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        'Create $documentType',
                        key: ValueKey(documentType),
                        style: getBoldStyle(fontSize: FontManager.s18, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            invoiceNo.trim().isEmpty ? 'NEW' : invoiceNo.trim(),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            isInterState ? 'Inter-State • IGST' : 'Intra-State • CGST + SGST',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onPreviewTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.visibility_outlined, color: Colors.white, size: 16),
                      SizedBox(width: 5),
                      Text(
                        'Preview',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Overlapping live fintech summary card with Outward/Inward switcher & animated totals.
class CreateInvoiceSummaryHero extends StatelessWidget {
  final String supplyType;
  final InvoiceDraftTotals totals;
  final bool isBillOfSupply;
  final ValueChanged<String> onSupplyTypeChanged;

  const CreateInvoiceSummaryHero({
    super.key,
    required this.supplyType,
    required this.totals,
    required this.isBillOfSupply,
    required this.onSupplyTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSegmentedTabs(
            selectedIndex: supplyType == 'Outward' ? 0 : 1,
            tabs: const [
              SegmentedTabItem(label: 'Outward (Sales)', icon: Icons.north_east_rounded),
              SegmentedTabItem(label: 'Inward (Purchase)', icon: Icons.south_west_rounded),
            ],
            onChanged: (idx) => onSupplyTypeChanged(idx == 0 ? 'Outward' : 'Inward'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Grand Total (Incl. GST)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: AnimatedAmountText(
                        amount: totals.grandTotal,
                        style: getBoldStyle(
                          fontSize: FontManager.s24,
                          color: ColorManager.dashboardGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _MiniMetricBox(label: 'Taxable', value: formatInr(totals.taxableAmount), isDark: isDark),
              const SizedBox(width: 8),
              _MiniMetricBox(
                label: isBillOfSupply ? 'Tax (Exempt)' : (totals.isInterState ? 'IGST' : 'CGST+SGST'),
                value: formatInr(totals.totalTax),
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMetricBox extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _MiniMetricBox({required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}
