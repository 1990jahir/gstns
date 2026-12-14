import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../data/models/purchase_models.dart';

enum DebitNoteRowAction {
  downloadInvoice,
  allInOne,
  fileGstr1,
  delete,
  cancel,
  edit,
  restore,
}

/// Action bottom sheet mirroring the exact `Active v` dropdown menu on gstsof.com/user/debit-notes/list:
/// Download Invoice, All in One, File GSTR1, Delete, Cancel, Edit (+ Restore if inactive).
class DebitNoteActionSheet extends StatelessWidget {
  final DebitNoteModel note;
  final ValueChanged<DebitNoteRowAction> onActionSelected;

  const DebitNoteActionSheet({
    super.key,
    required this.note,
    required this.onActionSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required DebitNoteModel note,
    required ValueChanged<DebitNoteRowAction> onActionSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => DebitNoteActionSheet(
        note: note,
        onActionSelected: onActionSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isActive = note.status == 'Active';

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
                  color: isDark ? ColorManager.darkBorder : const Color(0xFFCBD5E1),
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
                    color: note.statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.receipt_long_rounded, color: note.statusColor, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.debitNoteNo,
                        style: getBoldStyle(
                          fontSize: FontManager.s15,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        '${note.vendor} • ${note.billRef}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: note.statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    note.status,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: note.statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _ActionTile(
              icon: Icons.download_for_offline_outlined,
              label: 'Download Invoice',
              color: ColorManager.dashboardGreen,
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                onActionSelected(DebitNoteRowAction.downloadInvoice);
              },
            ),
            _ActionTile(
              icon: Icons.picture_as_pdf_outlined,
              label: 'All in One',
              color: const Color(0xFF2563EB),
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                onActionSelected(DebitNoteRowAction.allInOne);
              },
            ),
            _ActionTile(
              icon: Icons.description_outlined,
              label: 'File GSTR1',
              color: const Color(0xFF7C3AED),
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                onActionSelected(DebitNoteRowAction.fileGstr1);
              },
            ),
            _ActionTile(
              icon: Icons.edit_note_rounded,
              label: 'Edit',
              color: ColorManager.dashboardGreen,
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                onActionSelected(DebitNoteRowAction.edit);
              },
            ),
            if (isActive) ...[
              _ActionTile(
                icon: Icons.cancel_outlined,
                label: 'Cancel',
                color: const Color(0xFFEA580C),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  onActionSelected(DebitNoteRowAction.cancel);
                },
              ),
              _ActionTile(
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                color: Colors.redAccent,
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  onActionSelected(DebitNoteRowAction.delete);
                },
              ),
            ] else
              _ActionTile(
                icon: Icons.restore_rounded,
                label: 'Restore to Active',
                color: ColorManager.dashboardGreen,
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  onActionSelected(DebitNoteRowAction.restore);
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
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionTile({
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
        color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF94A3B8),
      ),
      onTap: onTap,
    );
  }
}
