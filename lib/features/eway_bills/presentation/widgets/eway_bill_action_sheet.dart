import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../data/models/eway_bill_models.dart';

enum EwayBillRowAction {
  downloadEwb,
  printDetailed,
  updateVehicle,
  extendValidity,
  cancelEwb,
  discardEwb,
  restoreActive,
}

/// Bottom action sheet shown when tapping an E-Way Bill's `Status v` pill or `Actions` button.
class EwayBillActionSheet extends StatelessWidget {
  final EwayBillModel ewb;
  final ValueChanged<EwayBillRowAction> onSelected;

  const EwayBillActionSheet({
    super.key,
    required this.ewb,
    required this.onSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required EwayBillModel ewb,
    required ValueChanged<EwayBillRowAction> onSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => EwayBillActionSheet(ewb: ewb, onSelected: onSelected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isActive = ewb.status.toLowerCase() == 'active';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EWB #${ewb.ewbNo}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Inter',
                        ),
                      ),
                      Text(
                        '${ewb.invoiceNo} • ${ewb.isGeneratedByOther ? ewb.generatedByCompany : ewb.customerOrVendor}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ewb.statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    ewb.status,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: ewb.statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            _ActionTile(
              icon: Icons.download_rounded,
              label: 'Download E-Way Bill PDF',
              onTap: () {
                Navigator.pop(context);
                onSelected(EwayBillRowAction.downloadEwb);
              },
            ),
            _ActionTile(
              icon: Icons.print_outlined,
              label: 'Print Detailed EWB (Form EWB-01)',
              onTap: () {
                Navigator.pop(context);
                onSelected(EwayBillRowAction.printDetailed);
              },
            ),
            if (!ewb.isGeneratedByOther) ...[
              _ActionTile(
                icon: Icons.local_shipping_outlined,
                label: 'Update Vehicle Details (Part-B)',
                color: ColorManager.dashboardGreenDark,
                onTap: () {
                  Navigator.pop(context);
                  onSelected(EwayBillRowAction.updateVehicle);
                },
              ),
              _ActionTile(
                icon: Icons.update_rounded,
                label: 'Extend EWB Validity',
                onTap: () {
                  Navigator.pop(context);
                  onSelected(EwayBillRowAction.extendValidity);
                },
              ),
            ],
            if (isActive && ewb.isGeneratedByOther)
              _ActionTile(
                icon: Icons.block_rounded,
                label: 'Discard E-Way Bill',
                color: const Color(0xFFD97706),
                onTap: () {
                  Navigator.pop(context);
                  onSelected(EwayBillRowAction.discardEwb);
                },
              ),
            if (isActive)
              _ActionTile(
                icon: Icons.cancel_outlined,
                label: 'Cancel E-Way Bill',
                color: const Color(0xFFDC2626),
                onTap: () {
                  Navigator.pop(context);
                  onSelected(EwayBillRowAction.cancelEwb);
                },
              )
            else
              _ActionTile(
                icon: Icons.restore_rounded,
                label: 'Restore to Active',
                color: ColorManager.dashboardGreenDark,
                onTap: () {
                  Navigator.pop(context);
                  onSelected(EwayBillRowAction.restoreActive);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = color ?? (isDark ? Colors.white : const Color(0xFF1E293B));
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
      leading: Icon(icon, size: 20, color: fg),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: fg,
          fontFamily: 'Inter',
        ),
      ),
      onTap: onTap,
    );
  }
}
