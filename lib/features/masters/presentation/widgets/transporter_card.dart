import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/masters_provider.dart';

/// Dashboard-aligned Transporter card preserving 100% of web fields:
/// SL. No, Action, Transporter Name, Transporter ID, Contact Person, Phone, Active Vehicles, Status
class TransporterCard extends StatelessWidget {
  final TransporterModel transporter;

  const TransporterCard({super.key, required this.transporter});

  @override
  Widget build(BuildContext context) {
    return ExpandableFintechCard(
      slNo: transporter.slNo,
      primaryCode: transporter.transporterId,
      statusText: transporter.status,
      statusColor: ColorManager.dashboardGreen,
      title: transporter.name,
      subtitle: '${transporter.contactPerson} • ${transporter.phone}',
      amountLabel: 'Fleet Size',
      amountValue: transporter.activeVehicles,
      expandedFields: [
        CardMetaField(
          label: 'TRANSIN / ID',
          value: transporter.transporterId,
          isBold: true,
        ),
        CardMetaField(
          label: 'Contact Person',
          value: transporter.contactPerson,
        ),
        CardMetaField(label: 'Phone', value: transporter.phone),
        CardMetaField(
          label: 'Active Vehicles',
          value: transporter.activeVehicles,
          isBold: true,
        ),
      ],
    );
  }
}
