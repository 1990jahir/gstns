import 'package:flutter/material.dart';
import '../res/color_manager.dart';
import '../res/font_manager.dart';
import '../res/styles_manager.dart';

/// Row action options matching the GSTSOF web `Active v` dropdown menu
/// shown in Manage Purchase Invoice / Invoices:
/// Download Invoice, All in One, Delete, Cancel, Edit (+ Restore when inactive).
enum InvoiceRowAction {
  downloadInvoice,
  allInOne,
  delete,
  cancel,
  edit,
  restore,
}

/// Bottom sheet displaying invoice row actions matching the web dropdown menu.
class InvoiceRowActionSheet extends StatelessWidget {
  final String docNo;
  final String partyName;
  final String status;
  final Color statusColor;
  final ValueChanged<InvoiceRowAction> onActionSelected;

  const InvoiceRowActionSheet({
    super.key,
    required this.docNo,
    required this.partyName,
    required this.status,
    required this.statusColor,
    required this.onActionSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required String docNo,
    required String partyName,
    required String status,
    required Color statusColor,
    required ValueChanged<InvoiceRowAction> onActionSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => InvoiceRowActionSheet(
        docNo: docNo,
        partyName: partyName,
        status: status,
        statusColor: statusColor,
        onActionSelected: onActionSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lower = status.toLowerCase();
    final isInactive = lower == 'cancelled' || lower == 'deleted';

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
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
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? ColorManager.darkBorder
                      : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: statusColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        docNo,
                        style: getBoldStyle(
                          fontSize: FontManager.s15,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        partyName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? ColorManager.darkTextSecondary
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _SheetActionTile(
              icon: Icons.download_for_offline_outlined,
              label: 'Download Invoice',
              color: ColorManager.dashboardGreen,
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                onActionSelected(InvoiceRowAction.downloadInvoice);
              },
            ),
            _SheetActionTile(
              icon: Icons.picture_as_pdf_outlined,
              label: 'All in One',
              color: const Color(0xFF2563EB),
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                onActionSelected(InvoiceRowAction.allInOne);
              },
            ),
            if (!isInactive) ...[
              _SheetActionTile(
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                color: Colors.redAccent,
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  onActionSelected(InvoiceRowAction.delete);
                },
              ),
              _SheetActionTile(
                icon: Icons.description_outlined,
                label: 'Cancel',
                color: const Color(0xFFEA580C),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  onActionSelected(InvoiceRowAction.cancel);
                },
              ),
            ] else
              _SheetActionTile(
                icon: Icons.restore_rounded,
                label: 'Restore to Active',
                color: ColorManager.dashboardGreen,
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  onActionSelected(InvoiceRowAction.restore);
                },
              ),
            _SheetActionTile(
              icon: Icons.edit_note_rounded,
              label: 'Edit',
              color: ColorManager.dashboardGreen,
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                onActionSelected(InvoiceRowAction.edit);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _SheetActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(
        label,
        style: getMediumStyle(
          fontSize: FontManager.s14,
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 18,
        color:
            isDark ? ColorManager.darkTextSecondary : const Color(0xFF94A3B8),
      ),
      onTap: onTap,
    );
  }
}
