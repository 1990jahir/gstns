import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/global_select_field.dart';
import '../../data/models/invoice_draft_models.dart';

/// Smooth animated INR currency ticker used in hero total & sticky bottom summary.
class AnimatedAmountText extends StatelessWidget {
  final double amount;
  final TextStyle style;

  const AnimatedAmountText({
    super.key,
    required this.amount,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: amount, end: amount),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Text(formatInr(value), style: style);
      },
    );
  }
}

/// Fintech section container with optional collapsible expansion & animated chevron.
class InvoiceSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? trailingBadge;
  final bool isCollapsible;
  final bool isExpanded;
  final VoidCallback? onToggleExpand;
  final List<Widget> children;

  const InvoiceSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.trailingBadge,
    this.isCollapsible = false,
    this.isExpanded = true,
    this.onToggleExpand,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: isCollapsible ? onToggleExpand : null,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: ColorManager.dashboardGreen, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: getBoldStyle(
                            fontSize: FontManager.s15,
                            color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A),
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailingBadge != null) ...[
                    const SizedBox(width: 8),
                    trailingBadge!,
                  ],
                  if (isCollapsible) ...[
                    const SizedBox(width: 6),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Divider(
                          height: 1,
                          color: isDark ? ColorManager.darkBorder : const Color(0xFFF1F5F9),
                        ),
                        const SizedBox(height: 12),
                        ...children,
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Styled selector field matching [GlobalInputField] dimensions and floating-label baseline.
class InvoiceDropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final IconData? prefixIcon;

  const InvoiceDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlobalSelectField(
      label: label,
      value: value,
      items: items,
      prefixIcon: prefixIcon,
      backgroundColor: isDark ? ColorManager.darkCardSurface : Colors.white,
      onChanged: (val) => onChanged(val),
    );
  }
}

/// Interactive calendar date picker field formatted as DD/MM/YYYY.
class InvoiceDateField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<DateTime>? onDatePicked;

  const InvoiceDateField({
    super.key,
    required this.label,
    required this.controller,
    this.onDatePicked,
  });

  DateTime _parseDate(String text) {
    final parts = text.split('/');
    if (parts.length == 3) {
      final d = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final y = int.tryParse(parts[2]);
      if (d != null && m != null && y != null) {
        return DateTime(y, m, d);
      }
    }
    return DateTime.now();
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  Future<void> _pickDate(BuildContext context) async {
    final initial = _parseDate(controller.text);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: ColorManager.dashboardGreen,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text = _formatDate(picked);
      onDatePicked?.call(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasText = controller.text.trim().isNotEmpty;
    final surfaceBg = isDark ? ColorManager.darkCardSurface : Colors.white;
    final lineColor = isDark ? ColorManager.darkBorderColor : ColorManager.lightBorder;
    final textColor = isDark ? ColorManager.darkTextPrimary : ColorManager.lightTextPrimary;
    final mutedColor = isDark ? ColorManager.darkTextSecondary : ColorManager.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 5),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
              color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
              fontFamily: 'Inter',
            ),
          ),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _pickDate(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: surfaceBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: lineColor, width: 1.1),
              ),
              child: Stack(
                children: [
                  const Positioned(
                    left: 11,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Icon(
                        Icons.calendar_today_rounded,
                        size: 17,
                        color: ColorManager.dashboardGreen,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 36,
                    right: 10,
                    top: 0,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        hasText ? controller.text : 'DD/MM/YYYY',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: hasText ? textColor : mutedColor,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Interactive line item card with +/- stepper, HSN, Stock in Hand, Discount (%/₹), CESS, and live total.
class InvoiceLineItemTile extends StatelessWidget {
  final int index;
  final InvoiceLineItem item;
  final InvoiceTaxType taxType;
  final bool isBillOfSupply;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<double> onQuantityChanged;

  const InvoiceLineItemTile({
    super.key,
    required this.index,
    required this.item,
    required this.taxType,
    required this.isBillOfSupply,
    required this.onEdit,
    required this.onDelete,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveTax = item.taxAmountFor(taxType: taxType, isBillOfSupply: isBillOfSupply);
    final effectiveCess = item.cessAmountFor(taxType: taxType, isBillOfSupply: isBillOfSupply);
    final effectiveTaxable = item.taxableAmountFor(taxType: taxType, isBillOfSupply: isBillOfSupply);
    final effectiveTotal = item.lineTotalFor(taxType: taxType, isBillOfSupply: isBillOfSupply);
    final isNegativeStock = item.stockInHand.startsWith('-') || item.stockInHand.startsWith('0 ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ColorManager.dashboardGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: ColorManager.dashboardGreen,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: getBoldStyle(
                        fontSize: FontManager.s14,
                        color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (item.hsn.isNotEmpty)
                          _MiniTag(
                            label: 'HSN: ${item.hsn}',
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                            bgColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                          ),
                        if (item.stockInHand.isNotEmpty)
                          _MiniTag(
                            label: 'Stock: ${item.stockInHand}',
                            color: isNegativeStock
                                ? Colors.red.shade600
                                : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569)),
                            bgColor: isNegativeStock
                                ? Colors.red.withValues(alpha: 0.12)
                                : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
                          ),
                        _MiniTag(
                          label: isBillOfSupply
                              ? 'Exempt'
                              : 'GST ${item.taxRatePercent.toStringAsFixed(0)}%',
                          color: ColorManager.dashboardGreen,
                          bgColor: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                        ),
                        if (item.cessPercent > 0 && !isBillOfSupply)
                          _MiniTag(
                            label: 'CESS ${item.cessPercent.toStringAsFixed(0)}%',
                            color: Colors.purple,
                            bgColor: Colors.purple.withValues(alpha: 0.12),
                          ),
                        if (item.discountValue > 0)
                          _MiniTag(
                            label: item.discountType == InvoiceDiscountType.percent
                                ? '${item.discountValue.toStringAsFixed(0)}% OFF'
                                : '-${formatInr(item.discountValue)}',
                            color: const Color(0xFFEA580C),
                            bgColor: const Color(0xFFEA580C).withValues(alpha: 0.12),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18, color: ColorManager.dashboardGreen),
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                padding: EdgeInsets.zero,
                tooltip: 'Edit item',
              ),
              IconButton(
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red.shade400),
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                padding: EdgeInsets.zero,
                tooltip: 'Remove item',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Quantity Stepper + Rate
              Expanded(
                flex: 6,
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? ColorManager.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StepperBtn(
                            icon: Icons.remove_rounded,
                            onTap: item.quantity > 1 ? () => onQuantityChanged(item.quantity - 1) : null,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '${item.quantity % 1 == 0 ? item.quantity.toInt() : item.quantity} ${item.unit}',
                              style: getBoldStyle(
                                fontSize: FontManager.s12,
                                color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          _StepperBtn(
                            icon: Icons.add_rounded,
                            onTap: () => onQuantityChanged(item.quantity + 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '× ${formatInr(item.rate)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        formatInr(effectiveTotal),
                        style: getBoldStyle(
                          fontSize: FontManager.s14,
                          color: ColorManager.dashboardGreen,
                        ),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Taxable ${formatInr(effectiveTaxable)} • Tax ${formatInr(effectiveTax + effectiveCess)}',
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepperBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 16,
          color: onTap != null ? ColorManager.dashboardGreen : Colors.grey.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;

  const _MiniTag({
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: color,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
}
