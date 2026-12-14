import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/custom_button.dart';
import 'invoice_form_widgets.dart';

/// Sticky fintech bottom dock displaying live Grand Total, Preview & Save Invoice CTA.
class CreateInvoiceBottomBar extends StatelessWidget {
  final int itemCount;
  final double grandTotal;
  final bool isLoading;
  final VoidCallback onPreview;
  final VoidCallback onSave;

  const CreateInvoiceBottomBar({
    super.key,
    required this.itemCount,
    required this.grandTotal,
    this.isLoading = false,
    required this.onPreview,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        border: Border(
          top: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total ($itemCount item${itemCount == 1 ? '' : 's'})',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                    ),
                  ),
                  AnimatedAmountText(
                    amount: grandTotal,
                    style: getBoldStyle(
                      fontSize: FontManager.s18,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            OutlinedButton(
              onPressed: onPreview,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                side: const BorderSide(color: ColorManager.dashboardGreen),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text(
                'Preview',
                style: TextStyle(
                  color: ColorManager.dashboardGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: CustomButton(
                text: 'Save Invoice',
                icon: Icons.check_circle_rounded,
                isLoading: isLoading,
                onPressed: onSave,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
