import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../data/models/purchase_models.dart';

/// Dashboard-aligned Debit Note card preserving 100% of gstsof.com/user/debit-notes/list columns:
/// Checkbox, Sl No, Status (`Active v` action trigger), Invoice No., Invoice Date, Invoice Amount,
/// Debit Note Date, Debit Note No., EWB No., Company Name, Vendor GSTIN, Taxable Amount, Reason.
class DebitNoteCard extends StatefulWidget {
  final DebitNoteModel debitNote;
  final bool isSelected;
  final ValueChanged<bool> onSelectChanged;
  final VoidCallback onStatusActionsTap;
  final VoidCallback onEditTap;

  const DebitNoteCard({
    super.key,
    required this.debitNote,
    required this.isSelected,
    required this.onSelectChanged,
    required this.onStatusActionsTap,
    required this.onEditTap,
  });

  @override
  State<DebitNoteCard> createState() => _DebitNoteCardState();
}

class _DebitNoteCardState extends State<DebitNoteCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dn = widget.debitNote;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: widget.isSelected
              ? ColorManager.dashboardGreen
              : (_expanded
                  ? ColorManager.dashboardGreen.withValues(alpha: 0.45)
                  : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0))),
          width: widget.isSelected ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 13, 14, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Row 1: Checkbox + Sl No + Debit Note No. + Debit Note Date + Status Action Pill
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: widget.isSelected,
                      activeColor: ColorManager.dashboardGreen,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onChanged: (v) => widget.onSelectChanged(v ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      '#${dn.slNo}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ColorManager.dashboardGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dn.debitNoteNo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: getBoldStyle(
                            fontSize: FontManager.s13,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'DN Date: ${dn.date}',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Interactive Status Pill (`Active v`) matching web dropdown trigger
                  InkWell(
                    onTap: widget.onStatusActionsTap,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: dn.statusColor.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: dn.statusColor.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dn.status,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: dn.statusColor,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.keyboard_arrow_down_rounded, size: 15, color: dn.statusColor),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),

              // Row 2: Company Name + Vendor GSTIN + Invoice No. vs Invoice Amount
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dn.vendor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: getBoldStyle(
                            fontSize: FontManager.s15,
                            color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Inv: ${dn.billRef} • GSTIN: ${dn.vendorGstin}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Taxable Amt',
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                        ),
                      ),
                      Text(
                        dn.taxableAmount,
                        style: getBoldStyle(
                          fontSize: FontManager.s15,
                          color: ColorManager.dashboardGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),

              // Expandable Full Web Columns Grid
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: _expanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Divider(
                              height: 1,
                              color: isDark ? ColorManager.darkBorder : const Color(0xFFF1F5F9),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 14,
                              runSpacing: 10,
                              children: [
                                _MetaItem('Invoice No.', dn.billRef, isDark),
                                _MetaItem('Invoice Date', dn.invoiceDate.isEmpty ? '-' : dn.invoiceDate, isDark),
                                _MetaItem('Invoice Amount', dn.invoiceAmount, isDark),
                                _MetaItem('Debit Note Date', dn.date, isDark),
                                _MetaItem('Debit Note No.', dn.debitNoteNo, isDark),
                                _MetaItem('EWB No.', dn.ewbNo, isDark),
                                _MetaItem('Vendor GSTIN', dn.vendorGstin, isDark),
                                _MetaItem('Taxable Amount', dn.taxableAmount, isDark,
                                    color: ColorManager.dashboardGreen),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Reason: ${dn.reason}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: widget.onEditTap,
                                    icon: const Icon(Icons.edit_outlined, size: 15, color: ColorManager.dashboardGreen),
                                    label: const Text(
                                      'Edit',
                                      style: TextStyle(
                                        color: ColorManager.dashboardGreen,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      side: BorderSide(color: ColorManager.dashboardGreen.withValues(alpha: 0.45)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => context.showSnackBar('Sharing ${dn.debitNoteNo}'),
                                    icon: const Icon(Icons.share_outlined, size: 15, color: Color(0xFF0D9488)),
                                    label: const Text(
                                      'Share',
                                      style: TextStyle(
                                        color: Color(0xFF0D9488),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      side: BorderSide(color: const Color(0xFF0D9488).withValues(alpha: 0.45)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: widget.onStatusActionsTap,
                                    icon: const Icon(Icons.more_horiz_rounded, size: 16, color: Color(0xFF2563EB)),
                                    label: const Text(
                                      'Actions',
                                      style: TextStyle(
                                        color: Color(0xFF2563EB),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      side: BorderSide(color: const Color(0xFF2563EB).withValues(alpha: 0.45)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  final Color? color;

  const _MetaItem(this.label, this.value, this.isDark, {this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 145,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color ?? (isDark ? Colors.white : const Color(0xFF0F172A)),
            ),
          ),
        ],
      ),
    );
  }
}
