import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../data/models/invoice_draft_models.dart';
import 'invoice_form_widgets.dart';

/// Note + Invoice Summary card matching gstsof.com/user/bills/create Image 2:
/// Note textarea, Taxable Amount (with Tax Type sublabel), CGST+SGST / IGST, CESS,
/// inline Shipping Charges input, Round off toggle, and Total Amount.
class CreateInvoiceChargesSection extends StatelessWidget {
  final TextEditingController notesController;
  final TextEditingController shippingChargeController;
  final InvoiceTaxType taxType;
  final bool autoRoundOff;
  final bool reverseCharge;
  final bool isBillOfSupply;
  final InvoiceDraftTotals totals;
  final VoidCallback onChargesChanged;
  final ValueChanged<bool> onAutoRoundOffChanged;
  final ValueChanged<bool> onReverseChargeChanged;

  const CreateInvoiceChargesSection({
    super.key,
    required this.notesController,
    required this.shippingChargeController,
    required this.taxType,
    required this.autoRoundOff,
    required this.reverseCharge,
    required this.isBillOfSupply,
    required this.totals,
    required this.onChargesChanged,
    required this.onAutoRoundOffChanged,
    required this.onReverseChargeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Note Card
        InvoiceSectionCard(
          title: 'Note',
          subtitle: 'Add a note or additional information...',
          icon: Icons.note_alt_outlined,
          children: [
            TextFormField(
              controller: notesController,
              maxLines: 3,
              style: getRegularStyle(
                fontSize: FontManager.s13,
                color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                hintText: 'Add a note or additional information...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF94A3B8),
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.all(13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: const BorderSide(color: ColorManager.dashboardGreen, width: 1.5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Invoice Summary Card (exact match to Web Image 2)
        InvoiceSectionCard(
          title: 'Invoice Summary',
          subtitle: 'Tax breakdown, shipping charges & round off',
          icon: Icons.receipt_long_rounded,
          children: [
            // Taxable Amount row with Exclude/Include Tax subtitle
            _SummaryIconRow(
              icon: Icons.payments_outlined,
              title: 'Taxable Amount',
              subtitle: taxType.label,
              trailingValue: formatInr(totals.taxableAmount),
              isDark: isDark,
            ),
            if (!isBillOfSupply) ...[
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: totals.isInterState
                    ? _SummaryIconRow(
                        key: const ValueKey('igst'),
                        icon: Icons.account_balance_outlined,
                        title: 'IGST (Inter-State)',
                        trailingValue: formatInr(totals.igstAmount),
                        isDark: isDark,
                      )
                    : Column(
                        key: const ValueKey('cgst_sgst'),
                        children: [
                          _SummaryIconRow(
                            icon: Icons.account_balance_outlined,
                            title: 'CGST',
                            trailingValue: formatInr(totals.cgstAmount),
                            isDark: isDark,
                          ),
                          const SizedBox(height: 8),
                          _SummaryIconRow(
                            icon: Icons.account_balance_outlined,
                            title: 'SGST',
                            trailingValue: formatInr(totals.sgstAmount),
                            isDark: isDark,
                          ),
                        ],
                      ),
              ),
            ],
            const SizedBox(height: 10),
            _SummaryIconRow(
              icon: Icons.percent_rounded,
              title: 'CESS',
              trailingValue: formatInr(totals.cessAmount),
              isDark: isDark,
            ),
            const SizedBox(height: 10),

            // Shipping Charges row with inline input box
            Row(
              children: [
                _IconPill(icon: Icons.local_shipping_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Shipping Charges',
                    style: getMediumStyle(
                      fontSize: FontManager.s13,
                      color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
                    ),
                  ),
                ),
                SizedBox(
                  width: 82,
                  height: 36,
                  child: TextField(
                    controller: shippingChargeController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.right,
                    onChanged: (_) => onChargesChanged(),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                    decoration: InputDecoration(
                      hintText: '0.00',
                      filled: true,
                      fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFCBD5E1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFCBD5E1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: const BorderSide(color: ColorManager.dashboardGreen, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  formatInr(totals.shippingCharges),
                  style: getBoldStyle(
                    fontSize: FontManager.s13,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Round off toggle row
            Row(
              children: [
                _IconPill(icon: Icons.swap_vert_rounded),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Round off',
                    style: getMediumStyle(
                      fontSize: FontManager.s13,
                      color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
                    ),
                  ),
                ),
                Transform.scale(
                  scale: 0.85,
                  child: Switch(
                    value: autoRoundOff,
                    activeTrackColor: ColorManager.dashboardGreen,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: onAutoRoundOffChanged,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatInr(totals.roundOffAmount),
                  style: getBoldStyle(
                    fontSize: FontManager.s13,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Reverse Charge (RCM) compact switch
            Row(
              children: [
                _IconPill(icon: Icons.gavel_rounded),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Reverse Charge (RCM)',
                    style: getMediumStyle(
                      fontSize: FontManager.s13,
                      color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
                    ),
                  ),
                ),
                Transform.scale(
                  scale: 0.85,
                  child: Switch(
                    value: reverseCharge,
                    activeTrackColor: ColorManager.dashboardGreen,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: onReverseChargeChanged,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1),
            ),

            // Total Amount row
            Row(
              children: [
                _IconPill(icon: Icons.account_balance_wallet_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Total Amount',
                    style: getBoldStyle(
                      fontSize: FontManager.s16,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                AnimatedAmountText(
                  amount: totals.grandTotal,
                  style: getBoldStyle(
                    fontSize: FontManager.s18,
                    color: ColorManager.dashboardGreen,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _IconPill extends StatelessWidget {
  final IconData icon;
  const _IconPill({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: ColorManager.dashboardGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16, color: ColorManager.dashboardGreen),
    );
  }
}

class _SummaryIconRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String trailingValue;
  final bool isDark;

  const _SummaryIconRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.trailingValue,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _IconPill(icon: icon),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: getMediumStyle(
                  fontSize: FontManager.s13,
                  color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                  ),
                ),
            ],
          ),
        ),
        Text(
          trailingValue,
          style: getBoldStyle(
            fontSize: FontManager.s13,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
