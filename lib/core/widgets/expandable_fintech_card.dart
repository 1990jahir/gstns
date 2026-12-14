import 'package:flutter/material.dart';
import '../res/color_manager.dart';
import '../utils/extensions.dart';
import 'animated_list_item.dart';

/// Metadata entry displayed inside the expandable card drawer or primary rows.
class CardMetaField {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const CardMetaField({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });
}

/// Reusable Dashboard-style fintech card preserving 100% of web table columns.
/// Collapsed view stays clean & scannable; tapping smoothly expands secondary web fields
/// (`AnimatedSize` + `AnimatedRotation`) and quick action pills (`View`, `Edit`, `Share`, `Delete`).
class ExpandableFintechCard extends StatefulWidget {
  final int slNo;
  final String primaryCode;
  final String? dateText;
  final String statusText;
  final Color statusColor;
  final String title;
  final String? subtitle;
  final String amountLabel;
  final String amountValue;
  final Color? amountColor;
  final List<CardMetaField> expandedFields;
  final String? extraBadgeText;
  final Color? extraBadgeColor;
  final bool showQuickActions;
  final bool showCheckbox;
  final bool isSelected;
  final ValueChanged<bool>? onSelectChanged;
  final VoidCallback? onStatusTap;
  final VoidCallback? onActionsTap;
  final VoidCallback? onViewTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onDeleteTap;

  const ExpandableFintechCard({
    super.key,
    required this.slNo,
    required this.primaryCode,
    this.dateText,
    required this.statusText,
    required this.statusColor,
    required this.title,
    this.subtitle,
    required this.amountLabel,
    required this.amountValue,
    this.amountColor,
    required this.expandedFields,
    this.extraBadgeText,
    this.extraBadgeColor,
    this.showQuickActions = true,
    this.showCheckbox = false,
    this.isSelected = false,
    this.onSelectChanged,
    this.onStatusTap,
    this.onActionsTap,
    this.onViewTap,
    this.onEditTap,
    this.onShareTap,
    this.onDeleteTap,
  });

  @override
  State<ExpandableFintechCard> createState() => _ExpandableFintechCardState();
}

class _ExpandableFintechCardState extends State<ExpandableFintechCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedPressScale(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? ColorManager.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.isSelected
                ? ColorManager.dashboardGreen
                : (_isExpanded
                    ? ColorManager.dashboardGreen.withValues(alpha: 0.45)
                    : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0))),
            width: widget.isSelected ? 1.5 : (_isExpanded ? 1.4 : 1.0),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Row: Optional Checkbox + #SL.No pill + Primary Code + Date + Status Badge
              Row(
                children: [
                  if (widget.showCheckbox) ...[
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: widget.isSelected,
                        activeColor: ColorManager.dashboardGreen,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        onChanged: (v) => widget.onSelectChanged?.call(v ?? false),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: ColorManager.primaryGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      '#${widget.slNo}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ColorManager.primaryGreen,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.dateText != null
                          ? '${widget.primaryCode} • ${widget.dateText}'
                          : widget.primaryCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  if (widget.extraBadgeText != null) ...[
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: (widget.extraBadgeColor ?? Colors.blue).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        widget.extraBadgeText!,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: widget.extraBadgeColor ?? Colors.blue,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                  InkWell(
                    onTap: widget.onStatusTap ?? widget.onActionsTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.statusColor.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(8),
                        border: (widget.onStatusTap != null || widget.onActionsTap != null)
                            ? Border.all(color: widget.statusColor.withValues(alpha: 0.3))
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.statusText,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: widget.statusColor,
                              fontFamily: 'Inter',
                            ),
                          ),
                          if (widget.onStatusTap != null || widget.onActionsTap != null) ...[
                            const SizedBox(width: 2),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 14,
                              color: widget.statusColor,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Main Entity Title + Hero Amount + Expand Chevron
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                            fontFamily: 'Inter',
                          ),
                        ),
                        if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            widget.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        widget.amountLabel,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        widget.amountValue,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: widget.amountColor ?? ColorManager.primaryGreen,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),

              // Expandable Full Web Metadata Drawer
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _isExpanded
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1),
                          ),
                          _buildFieldsGrid(isDark),
                          if (widget.showQuickActions) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.start,
                              children: [
                                _QuickActionChip(
                                  icon: Icons.visibility_outlined,
                                  label: 'View',
                                  color: Colors.blue,
                                  onTap: widget.onViewTap ??
                                      () => context.showSnackBar('Viewing ${widget.primaryCode}'),
                                ),
                                _QuickActionChip(
                                  icon: Icons.edit_outlined,
                                  label: 'Edit',
                                  color: ColorManager.dashboardGreen,
                                  onTap: widget.onEditTap ??
                                      () => context.showSnackBar('Editing ${widget.primaryCode}'),
                                ),
                                _QuickActionChip(
                                  icon: Icons.share_outlined,
                                  label: 'Share',
                                  color: const Color(0xFF0D9488),
                                  onTap: widget.onShareTap ??
                                      () => context.showSnackBar('Sharing ${widget.primaryCode}'),
                                ),
                                if (widget.onActionsTap != null)
                                  _QuickActionChip(
                                    icon: Icons.more_horiz_rounded,
                                    label: 'Actions',
                                    color: const Color(0xFF2563EB),
                                    onTap: widget.onActionsTap!,
                                  ),
                                _QuickActionChip(
                                  icon: Icons.delete_outline_rounded,
                                  label: 'Delete',
                                  color: Colors.redAccent,
                                  onTap: widget.onDeleteTap ??
                                      () => context.showSnackBar('Delete ${widget.primaryCode}'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldsGrid(bool isDark) {
    final rows = <Widget>[];
    for (var i = 0; i < widget.expandedFields.length; i += 2) {
      final left = widget.expandedFields[i];
      final right = i + 1 < widget.expandedFields.length ? widget.expandedFields[i + 1] : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: i + 2 < widget.expandedFields.length ? 10 : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _MetaItem(field: left, isDark: isDark, alignEnd: false)),
              const SizedBox(width: 12),
              Expanded(
                child: right != null
                    ? _MetaItem(field: right, isDark: isDark, alignEnd: true)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _MetaItem extends StatelessWidget {
  final CardMetaField field;
  final bool isDark;
  final bool alignEnd;

  const _MetaItem({
    required this.field,
    required this.isDark,
    required this.alignEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          field.label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          field.value,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: field.isBold ? FontWeight.w700 : FontWeight.w500,
            color: field.valueColor ?? (isDark ? Colors.white : const Color(0xFF0F172A)),
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: color,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
