import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/customer_provider.dart';

/// Dashboard-aligned Customer card preserving 100% of web fields:
/// SL. No, Action, Customer Name, GSTIN/UIN, Mobile No., Email, City/State, Outstanding Balance, Status
class CustomerCard extends StatelessWidget {
  final CustomerModel customer;

  const CustomerCard({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    final hasDue = customer.outstandingBalance != '₹ 0.00';

    return ExpandableFintechCard(
      slNo: customer.slNo,
      primaryCode: customer.gstin,
      statusText: customer.status,
      statusColor: ColorManager.primaryGreen,
      extraBadgeText: customer.type,
      extraBadgeColor: customer.type == 'B2B' ? Colors.blue : Colors.purple,
      title: customer.customerName,
      subtitle: '${customer.companyName} • ${customer.state}',
      amountLabel: 'Outstanding',
      amountValue: customer.outstandingBalance,
      amountColor: hasDue ? const Color(0xFFEA580C) : ColorManager.primaryGreen,
      expandedFields: [
        CardMetaField(label: 'Company / Trade Name', value: customer.companyName, isBold: true),
        CardMetaField(label: 'GSTIN / UIN', value: customer.gstin),
        CardMetaField(label: 'Mobile No.', value: customer.mobile),
        CardMetaField(label: 'Email', value: customer.email),
        CardMetaField(label: 'City / State', value: customer.state),
        CardMetaField(
          label: 'Outstanding Balance',
          value: customer.outstandingBalance,
          isBold: true,
          valueColor: hasDue ? const Color(0xFFEA580C) : ColorManager.primaryGreen,
        ),
      ],
    );
  }
}
