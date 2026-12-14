import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/invoice_provider.dart';

/// Dashboard-aligned Tax Invoice card with selection checkbox and row action trigger
/// beside Share matching web Manage Invoice / Purchase Invoice parity.
class InvoiceCard extends StatelessWidget {
  final InvoiceModel invoice;
  final bool isSelected;
  final ValueChanged<bool> onSelectChanged;
  final VoidCallback onActionsTap;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  const InvoiceCard({
    super.key,
    required this.invoice,
    required this.isSelected,
    required this.onSelectChanged,
    required this.onActionsTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    return ExpandableFintechCard(
      slNo: invoice.slNo,
      primaryCode: invoice.invoiceNo,
      dateText: invoice.date,
      statusText: invoice.status,
      statusColor: invoice.statusColor,
      title: invoice.customerName,
      subtitle: 'GSTIN: ${invoice.gstin} • Due ${invoice.dueDate}',
      amountLabel: 'Invoice Amount',
      amountValue: invoice.invoiceAmount,
      amountColor: ColorManager.dashboardGreen,
      showCheckbox: true,
      isSelected: isSelected,
      onSelectChanged: onSelectChanged,
      onStatusTap: onActionsTap,
      onActionsTap: onActionsTap,
      onEditTap: onEditTap,
      onDeleteTap: onDeleteTap,
      expandedFields: [
        CardMetaField(label: 'Customer Name', value: invoice.customerName, isBold: true),
        CardMetaField(label: 'GSTIN', value: invoice.gstin),
        CardMetaField(label: 'Taxable Value', value: invoice.taxableAmount),
        CardMetaField(label: 'Total Tax', value: invoice.totalTax),
        CardMetaField(label: 'Invoice Date', value: invoice.date),
        CardMetaField(label: 'EWB No.', value: invoice.ewbNo),
        CardMetaField(
          label: 'Due Date',
          value: invoice.dueDate,
          isBold: true,
          valueColor: invoice.status == 'Overdue' ? Colors.redAccent : null,
        ),
      ],
    );
  }
}
