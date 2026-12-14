import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/purchase_provider.dart';

/// Dashboard-aligned Purchase Invoice card preserving 100% of web Manage Purchase Invoice fields:
/// Checkbox, Sl No, Status (`Active v` action menu), Invoice No., Invoice Date, EWB No.,
/// Company Name, Vendor GSTIN, Taxable Amount, plus Actions beside Share.
class PurchaseBillCard extends StatelessWidget {
  final PurchaseBillModel bill;
  final bool isSelected;
  final ValueChanged<bool> onSelectChanged;
  final VoidCallback onActionsTap;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  const PurchaseBillCard({
    super.key,
    required this.bill,
    required this.isSelected,
    required this.onSelectChanged,
    required this.onActionsTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  Color _statusColor() {
    switch (bill.status.toLowerCase()) {
      case 'cancelled':
        return const Color(0xFFEA580C);
      case 'deleted':
        return Colors.redAccent;
      default:
        return ColorManager.dashboardGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sColor = _statusColor();
    return ExpandableFintechCard(
      slNo: bill.slNo,
      primaryCode: bill.billNo,
      dateText: bill.date,
      statusText: bill.status,
      statusColor: sColor,
      extraBadgeText: bill.itcStatus,
      extraBadgeColor: bill.itcColor,
      title: bill.vendor,
      subtitle: 'GSTIN: ${bill.gstin} • EWB: ${bill.ewbNo}',
      amountLabel: 'Taxable Amount',
      amountValue: bill.taxableValue,
      amountColor: ColorManager.dashboardGreen,
      showCheckbox: true,
      isSelected: isSelected,
      onSelectChanged: onSelectChanged,
      onStatusTap: onActionsTap,
      onActionsTap: onActionsTap,
      onEditTap: onEditTap,
      onDeleteTap: onDeleteTap,
      expandedFields: [
        CardMetaField(label: 'Company Name', value: bill.vendor, isBold: true),
        CardMetaField(label: 'Vendor GSTIN', value: bill.gstin),
        CardMetaField(label: 'Invoice No.', value: bill.billNo),
        CardMetaField(label: 'Invoice Date', value: bill.date),
        CardMetaField(label: 'EWB No.', value: bill.ewbNo),
        CardMetaField(label: 'Taxable Amount', value: bill.taxableValue, isBold: true),
        CardMetaField(label: 'Total Tax', value: bill.totalTax),
        CardMetaField(
          label: 'ITC Status',
          value: bill.itcStatus,
          isBold: true,
          valueColor: bill.itcColor,
        ),
      ],
    );
  }
}
