import 'package:flutter/material.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/invoice_provider.dart';

/// Dashboard-aligned Delivery Challan card preserving 100% of web fields:
/// SL. No, Action, Date, Challan No., Consignee Name, Vehicle No., Goods Type, Approximate Value, Status
class DeliveryChallanCard extends StatelessWidget {
  final DeliveryChallanModel challan;

  const DeliveryChallanCard({super.key, required this.challan});

  @override
  Widget build(BuildContext context) {
    return ExpandableFintechCard(
      slNo: challan.slNo,
      primaryCode: challan.challanNo,
      dateText: challan.date,
      statusText: challan.status,
      statusColor: challan.statusColor,
      title: challan.receiverName,
      subtitle: '${challan.goodsType} • ${challan.vehicleNo}',
      amountLabel: 'Approx. Value',
      amountValue: challan.approxValue,
      expandedFields: [
        CardMetaField(
          label: 'Consignee Name',
          value: challan.receiverName,
          isBold: true,
        ),
        CardMetaField(
          label: 'Vehicle No.',
          value: challan.vehicleNo,
          isBold: true,
        ),
        CardMetaField(label: 'Goods Type', value: challan.goodsType),
        CardMetaField(label: 'Date', value: challan.date),
        CardMetaField(
          label: 'Approximate Value',
          value: challan.approxValue,
          isBold: true,
        ),
      ],
    );
  }
}
