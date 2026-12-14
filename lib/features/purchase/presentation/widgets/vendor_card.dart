import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/purchase_provider.dart';

/// Dashboard-aligned Vendor card preserving 100% of web fields:
/// SL. No, Action, Vendor Name, GSTIN, Phone/Mobile, Email, State, Payable Balance, Status
class VendorCard extends StatelessWidget {
  final VendorModel vendor;

  const VendorCard({super.key, required this.vendor});

  @override
  Widget build(BuildContext context) {
    return ExpandableFintechCard(
      slNo: vendor.slNo,
      primaryCode: vendor.gstin,
      statusText: vendor.status,
      statusColor: ColorManager.primaryGreen,
      title: vendor.vendorName,
      subtitle: '${vendor.tradeName} • ${vendor.state}',
      amountLabel: 'Payable Balance',
      amountValue: vendor.totalPayable,
      amountColor: const Color(0xFFEA580C),
      expandedFields: [
        CardMetaField(label: 'Trade Name', value: vendor.tradeName, isBold: true),
        CardMetaField(label: 'GSTIN / PAN', value: '${vendor.gstin} / ${vendor.pan}'),
        CardMetaField(label: 'Phone / Mobile', value: vendor.phone),
        CardMetaField(label: 'Email', value: vendor.email),
        CardMetaField(label: 'State', value: vendor.state),
        CardMetaField(
          label: 'Payable Balance',
          value: vendor.totalPayable,
          isBold: true,
          valueColor: const Color(0xFFEA580C),
        ),
      ],
    );
  }
}
