import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/purchase_provider.dart';

/// Dashboard-aligned Incoming GSTR-2B Invoice card preserving all synced fields.
class IncomingInvoiceCard extends StatelessWidget {
  final IncomingInvoiceModel invoice;
  final int slNo;

  const IncomingInvoiceCard({super.key, required this.invoice, this.slNo = 1});

  @override
  Widget build(BuildContext context) {
    return ExpandableFintechCard(
      slNo: slNo,
      primaryCode: invoice.invoiceNo,
      dateText: invoice.invoiceDate,
      statusText: invoice.syncStatus,
      statusColor: invoice.syncColor,
      title: invoice.supplier,
      subtitle:
          'GSTIN: ${invoice.gstin} • Eligible ITC ${invoice.itcAvailable}',
      amountLabel: 'Invoice Value',
      amountValue: invoice.amount,
      amountColor: ColorManager.primaryGreen,
      expandedFields: [
        CardMetaField(label: 'Supplier', value: invoice.supplier, isBold: true),
        CardMetaField(label: 'GSTIN', value: invoice.gstin),
        CardMetaField(
          label: 'Eligible ITC (2B)',
          value: invoice.itcAvailable,
          isBold: true,
          valueColor: ColorManager.primaryGreen,
        ),
        CardMetaField(label: 'Invoice Date', value: invoice.invoiceDate),
      ],
    );
  }
}
