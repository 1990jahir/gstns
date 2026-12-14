import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/app_switch_tile.dart';
import '../../../../core/widgets/global_input_field.dart';
import '../../../banking/presentation/providers/banking_provider.dart';
import 'invoice_form_widgets.dart';

/// Collapsible Payment Collection, Bank Account, Notes & Terms section widget.
class CreateInvoicePaymentSection extends StatelessWidget {
  final bool isExpanded;
  final String paymentStatus;
  final String paymentMode;
  final String selectedBankName;
  final bool includeSignatory;
  final List<BankAccountModel> bankAccounts;
  final TextEditingController amountReceivedController;
  final TextEditingController paymentRefController;
  final TextEditingController termsController;
  final VoidCallback onToggleExpand;
  final ValueChanged<String> onPaymentStatusChanged;
  final ValueChanged<String> onPaymentModeChanged;
  final ValueChanged<String> onBankChanged;
  final ValueChanged<bool> onSignatoryChanged;

  static const List<String> _paymentStatuses = ['Unpaid', 'Paid', 'Partially Paid'];
  static const List<String> _paymentModes = ['NEFT / RTGS', 'UPI', 'Cash', 'Cheque', 'Card'];

  const CreateInvoicePaymentSection({
    super.key,
    required this.isExpanded,
    required this.paymentStatus,
    required this.paymentMode,
    required this.selectedBankName,
    required this.includeSignatory,
    required this.bankAccounts,
    required this.amountReceivedController,
    required this.paymentRefController,
    required this.termsController,
    required this.onToggleExpand,
    required this.onPaymentStatusChanged,
    required this.onPaymentModeChanged,
    required this.onBankChanged,
    required this.onSignatoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bankNames = bankAccounts.map((b) => b.bankName).toList();
    final showPaymentInputs = paymentStatus != 'Unpaid';

    return InvoiceSectionCard(
      title: 'Payment, Bank & Terms',
      subtitle: 'Collection status, bank account on PDF & notes',
      icon: Icons.account_balance_wallet_outlined,
      isCollapsible: true,
      isExpanded: isExpanded,
      onToggleExpand: onToggleExpand,
      children: [
        Text(
          'Payment Status',
          style: getMediumStyle(
            fontSize: FontManager.s13,
            color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: _paymentStatuses.map((status) {
            final selected = paymentStatus == status;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: status == _paymentStatuses.last ? 0 : 8),
                child: InkWell(
                  onTap: () => onPaymentStatusChanged(status),
                  borderRadius: BorderRadius.circular(11),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? ColorManager.dashboardGreen
                          : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: selected
                            ? ColorManager.dashboardGreen
                            : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : (isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155)),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: showPaymentInputs
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: InvoiceDropdownField(
                              label: 'Payment Mode',
                              value: paymentMode,
                              items: _paymentModes,
                              onChanged: (v) {
                                if (v != null) onPaymentModeChanged(v);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GlobalInputField(
                              controller: amountReceivedController,
                              label: 'Amount Received (₹)',
                              hintText: '0.00',
                              prefixIcon: Icons.currency_rupee_rounded,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GlobalInputField(
                        controller: paymentRefController,
                        label: 'UTR / Cheque / Reference No.',
                        hintText: 'Optional transaction reference',
                        prefixIcon: Icons.receipt_outlined,
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),
        if (bankNames.isNotEmpty) ...[
          InvoiceDropdownField(
            label: 'Bank Account (Displayed on Invoice)',
            value: selectedBankName,
            items: bankNames,
            prefixIcon: Icons.account_balance_rounded,
            onChanged: (v) {
              if (v != null) onBankChanged(v);
            },
          ),
          const SizedBox(height: 12),
        ],
        GlobalInputField(
          controller: termsController,
          label: 'Terms & Conditions',
          hintText: 'Warranty, jurisdiction & payment terms...',
          prefixIcon: Icons.gavel_rounded,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Include Authorized Signatory on PDF',
              style: getMediumStyle(
                fontSize: FontManager.s13,
                color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
              ),
            ),
            AppCompactSwitch(
              value: includeSignatory,
              onChanged: onSignatoryChanged,
            ),
          ],
        ),
      ],
    );
  }
}
