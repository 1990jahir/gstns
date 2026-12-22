import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/global_input_field.dart';
import '../../../masters/presentation/providers/masters_provider.dart';
import 'invoice_form_widgets.dart';

/// Transportation Details + Part B (Transport & Vehicle Details) matching gstsof.com/user/bills/create Images 2 & 3.
class CreateInvoiceTransportSection extends StatelessWidget {
  final bool transportExpanded;
  final bool partBExpanded;
  final bool needsEway;
  final String selectedTransporter;
  final String transportMode;
  final String vehicleType;
  final String transactionType;
  final List<TransporterModel> transporters;
  final TextEditingController transporterIdController;
  final TextEditingController distanceController;
  final TextEditingController transportDocNoController;
  final TextEditingController transportDocDateController;
  final TextEditingController vehicleNoController;
  final VoidCallback onToggleTransport;
  final VoidCallback onTogglePartB;
  final ValueChanged<String> onTransporterChanged;
  final ValueChanged<String> onTransportModeChanged;
  final ValueChanged<String> onVehicleTypeChanged;
  final ValueChanged<String> onTransactionTypeChanged;
  final VoidCallback onManageTransporter;
  final VoidCallback onSearchPinDistance;
  final VoidCallback onVehicleTooltipTap;

  static const List<String> _transactionTypes = [
    'Regular',
    'Bill To - Ship To',
    'Bill From - Dispatch From',
    'Combination of 2 and 3',
  ];

  const CreateInvoiceTransportSection({
    super.key,
    required this.transportExpanded,
    required this.partBExpanded,
    required this.needsEway,
    required this.selectedTransporter,
    required this.transportMode,
    required this.vehicleType,
    required this.transactionType,
    required this.transporters,
    required this.transporterIdController,
    required this.distanceController,
    required this.transportDocNoController,
    required this.transportDocDateController,
    required this.vehicleNoController,
    required this.onToggleTransport,
    required this.onTogglePartB,
    required this.onTransporterChanged,
    required this.onTransportModeChanged,
    required this.onVehicleTypeChanged,
    required this.onTransactionTypeChanged,
    required this.onManageTransporter,
    required this.onSearchPinDistance,
    required this.onVehicleTooltipTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final transporterNames = <String>{
      'Please Select',
      ...transporters.map((t) => t.name),
      'Self / Own Vehicle',
    }.toList();

    return Column(
      children: [
        // Card 1: Transportation Details (Image 2)
        InvoiceSectionCard(
          title: 'Transportation Details',
          subtitle: 'Enter transporter and delivery distance information',
          icon: Icons.local_shipping_outlined,
          isCollapsible: true,
          isExpanded: transportExpanded,
          onToggleExpand: onToggleTransport,
          trailingBadge: needsEway
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEA580C).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Text(
                    'E-Way ≥50K',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFEA580C)),
                  ),
                )
              : null,
          children: [
            InvoiceDropdownField(
              label: 'Transporter',
              value: selectedTransporter,
              items: transporterNames,
              prefixIcon: Icons.local_shipping_outlined,
              onChanged: (v) {
                if (v != null) onTransporterChanged(v);
              },
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: onManageTransporter,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.settings_outlined, size: 14, color: Color(0xFF2563EB)),
                      SizedBox(width: 4),
                      Text(
                        'Manage Transporter',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: GlobalInputField(
                    controller: transporterIdController,
                    label: 'Transporter ID',
                    hintText: '15-char TRANSIN',
                    prefixIcon: Icons.badge_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlobalInputField(
                    controller: distanceController,
                    label: 'Distance (KM) *',
                    hintText: '0',
                    prefixIcon: Icons.route_rounded,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: onSearchPinDistance,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF2563EB)),
                      SizedBox(width: 4),
                      Text(
                        'Search Pin to Pin distance',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Card 2: Part B — Transport & Vehicle Details (Image 3)
        InvoiceSectionCard(
          title: 'Part B',
          subtitle: 'Transport & Vehicle Details',
          icon: Icons.directions_car_outlined,
          isCollapsible: true,
          isExpanded: partBExpanded,
          onToggleExpand: onTogglePartB,
          children: [
            Text(
              'Transport Mode',
              style: getMediumStyle(
                fontSize: FontManager.s13,
                color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _TransportModeCard(
                  label: 'Road',
                  icon: Icons.local_shipping_outlined,
                  selected: transportMode == 'Road',
                  isDark: isDark,
                  onTap: () => onTransportModeChanged('Road'),
                ),
                const SizedBox(width: 8),
                _TransportModeCard(
                  label: 'Rail',
                  icon: Icons.train_outlined,
                  selected: transportMode == 'Rail',
                  isDark: isDark,
                  onTap: () => onTransportModeChanged('Rail'),
                ),
                const SizedBox(width: 8),
                _TransportModeCard(
                  label: 'Air',
                  icon: Icons.flight_outlined,
                  selected: transportMode == 'Air',
                  isDark: isDark,
                  onTap: () => onTransportModeChanged('Air'),
                ),
                const SizedBox(width: 8),
                _TransportModeCard(
                  label: 'Ship',
                  icon: Icons.directions_boat_outlined,
                  selected: transportMode == 'Ship',
                  isDark: isDark,
                  onTap: () => onTransportModeChanged('Ship'),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Vehicle Type * (Regular vs Over Dimensional Cargo)
            Text(
              'Vehicle Type *',
              style: getMediumStyle(
                fontSize: FontManager.s13,
                color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _VehicleTypeRadio(
                  label: 'Regular',
                  selected: vehicleType == 'Regular',
                  isDark: isDark,
                  onTap: () => onVehicleTypeChanged('Regular'),
                ),
                _VehicleTypeRadio(
                  label: 'Over Dimensional Cargo',
                  selected: vehicleType == 'Over Dimensional Cargo',
                  isDark: isDark,
                  onTap: () => onVehicleTypeChanged('Over Dimensional Cargo'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Transport Doc No. & Vehicle No. *
            GlobalInputField(
              controller: transportDocNoController,
              label: 'Transport Doc No.',
              hintText: 'LR / GR / RR / Airway Bill No.',
              prefixIcon: Icons.confirmation_number_outlined,
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: GlobalInputField(
                    controller: vehicleNoController,
                    label: 'Vehicle No. *',
                    hintText: 'TR00000000',
                    prefixIcon: Icons.directions_car_filled_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onVehicleTooltipTap,
                  icon: const Icon(Icons.help_outline_rounded, color: ColorManager.dashboardGreen, size: 22),
                  tooltip: 'Vehicle format info',
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Transport Doc Date & Transaction Type *
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: InvoiceDateField(
                    label: 'Transport Doc Date',
                    controller: transportDocDateController,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InvoiceDropdownField(
                    label: 'Transaction Type *',
                    value: transactionType,
                    items: _transactionTypes,
                    onChanged: (v) {
                      if (v != null) onTransactionTypeChanged(v);
                    },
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

class _TransportModeCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _TransportModeCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.22 : 0.10)
        : (isDark ? const Color(0xFF1E293B) : Colors.white);
    final borderColor = selected
        ? ColorManager.dashboardGreen
        : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0));

    return Expanded(
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: borderColor,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          splashColor: ColorManager.dashboardGreen.withValues(alpha: 0.16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected
                      ? ColorManager.dashboardGreen
                      : (isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B)),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? ColorManager.dashboardGreen
                          : (isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VehicleTypeRadio extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _VehicleTypeRadio({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? ColorManager.dashboardGreen : const Color(0xFF94A3B8),
                    width: selected ? 5 : 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
