import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../data/models/invoice_draft_models.dart';

/// Executive Tax Invoice preview modal mirroring the GSTSOF web print/PDF layout.
class InvoicePreviewSheet extends StatelessWidget {
  final String documentType;
  final String supplyType;
  final String invoiceNo;
  final String invoiceDate;
  final String dueDate;
  final String customerName;
  final String customerGstin;
  final String placeOfSupply;
  final String billingAddress;
  final String bankSummary;
  final String notes;
  final bool reverseCharge;
  final InvoiceTaxType taxType;
  final List<InvoiceLineItem> items;
  final InvoiceDraftTotals totals;

  const InvoicePreviewSheet({
    super.key,
    required this.documentType,
    required this.supplyType,
    required this.invoiceNo,
    required this.invoiceDate,
    required this.dueDate,
    required this.customerName,
    required this.customerGstin,
    required this.placeOfSupply,
    required this.billingAddress,
    required this.bankSummary,
    required this.notes,
    required this.reverseCharge,
    this.taxType = InvoiceTaxType.excludeTax,
    required this.items,
    required this.totals,
  });

  static Future<void> show(
    BuildContext context, {
    required String documentType,
    required String supplyType,
    required String invoiceNo,
    required String invoiceDate,
    required String dueDate,
    required String customerName,
    required String customerGstin,
    required String placeOfSupply,
    required String billingAddress,
    required String bankSummary,
    required String notes,
    required bool reverseCharge,
    InvoiceTaxType taxType = InvoiceTaxType.excludeTax,
    required List<InvoiceLineItem> items,
    required InvoiceDraftTotals totals,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => InvoicePreviewSheet(
        documentType: documentType,
        supplyType: supplyType,
        invoiceNo: invoiceNo,
        invoiceDate: invoiceDate,
        dueDate: dueDate,
        customerName: customerName,
        customerGstin: customerGstin,
        placeOfSupply: placeOfSupply,
        billingAddress: billingAddress,
        bankSummary: bankSummary,
        notes: notes,
        reverseCharge: reverseCharge,
        taxType: taxType,
        items: items,
        totals: totals,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBillOfSupply = documentType == 'Bill of Supply';

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? ColorManager.darkBorder : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_rounded, color: ColorManager.dashboardGreen, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$documentType Preview',
                      style: getBoldStyle(
                        fontSize: FontManager.s16,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Branded Top Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [ColorManager.dashboardGreenDark, ColorManager.dashboardGreen],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              documentType.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              invoiceNo,
                              style: getBoldStyle(fontSize: FontManager.s18, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Kumar Electricals • GSTIN 19ABCDE1234F1Z5',
                              style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.88)),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            supplyType,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Party & Dates Info Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Billed To',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          customerName,
                          style: getBoldStyle(
                            fontSize: FontManager.s14,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        if (customerGstin.isNotEmpty)
                          Text(
                            'GSTIN: $customerGstin',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: ColorManager.dashboardGreen,
                            ),
                          ),
                        if (billingAddress.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              billingAddress,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _InfoChip('Date', invoiceDate, isDark),
                            _InfoChip('Due Date', dueDate, isDark),
                            _InfoChip('POS', placeOfSupply.split('(').first.trim(), isDark),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Line Items Table
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            color: ColorManager.dashboardGreen.withValues(alpha: 0.1),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                          ),
                          child: const Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Text('Item', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text('Qty', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text('Amount', textAlign: TextAlign.right, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                        ),
                        ...items.map((item) {
                          final amt = item.lineTotalFor(taxType: taxType, isBillOfSupply: isBillOfSupply);
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: isDark ? ColorManager.darkBorder : const Color(0xFFF1F5F9),
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                                        ),
                                      ),
                                      Text(
                                        'HSN ${item.hsn.isEmpty ? "-" : item.hsn} • GST ${isBillOfSupply ? 0 : item.taxRatePercent.toInt()}%',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    '${item.quantity % 1 == 0 ? item.quantity.toInt() : item.quantity} ${item.unit}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    formatInr(amt),
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Tax & Totals Summary
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Column(
                      children: [
                        _TotalRow('Taxable Value', formatInr(totals.taxableAmount), isDark),
                        if (totals.isInterState)
                          _TotalRow('IGST', formatInr(totals.igstAmount), isDark)
                        else ...[
                          _TotalRow('CGST', formatInr(totals.cgstAmount), isDark),
                          _TotalRow('SGST', formatInr(totals.sgstAmount), isDark),
                        ],
                        if (totals.shippingCharges + totals.packagingCharges > 0)
                          _TotalRow(
                            'Shipping & Other',
                            formatInr(totals.shippingCharges + totals.packagingCharges),
                            isDark,
                          ),
                        if (totals.roundOffAmount.abs() > 0.001)
                          _TotalRow('Round Off', formatInr(totals.roundOffAmount), isDark),
                        const Divider(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Grand Total',
                              style: getBoldStyle(
                                fontSize: FontManager.s15,
                                color: isDark ? Colors.white : const Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              formatInr(totals.grandTotal),
                              style: getBoldStyle(
                                fontSize: FontManager.s18,
                                color: ColorManager.dashboardGreen,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Bank: $bankSummary • RCM: ${reverseCharge ? "Yes" : "No"}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                    ),
                  ),
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Notes: $notes',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _InfoChip(this.label, this.value, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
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
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _TotalRow(this.label, this.value, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}
