import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../data/models/invoice_draft_models.dart';
import 'invoice_form_widgets.dart';

/// Dynamic Line Items section matching the web table (+ Add Row, Stock in Hand, Discount Type, Totals Footer).
class CreateInvoiceItemsSection extends StatelessWidget {
  final List<InvoiceLineItem> items;
  final InvoiceTaxType taxType;
  final InvoiceDraftTotals totals;
  final bool isBillOfSupply;
  final VoidCallback onAddItem;
  final ValueChanged<int> onEditItem;
  final ValueChanged<int> onDeleteItem;
  final void Function(int index, double quantity) onQuantityChanged;

  const CreateInvoiceItemsSection({
    super.key,
    required this.items,
    required this.taxType,
    required this.totals,
    required this.isBillOfSupply,
    required this.onAddItem,
    required this.onEditItem,
    required this.onDeleteItem,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InvoiceSectionCard(
      title: 'Item Details *',
      subtitle: '${items.length} row${items.length == 1 ? '' : 's'} • ${taxType.label}',
      icon: Icons.shopping_cart_checkout_rounded,
      trailingBadge: InkWell(
        onTap: onAddItem,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [ColorManager.dashboardGreenDark, ColorManager.dashboardGreen],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 15),
              SizedBox(width: 4),
              Text(
                'Add Row',
                style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
      children: [
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.inventory_2_outlined, size: 34, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                Text(
                  'No item rows added',
                  style: getBoldStyle(
                    fontSize: FontManager.s14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pick from Item Masters or add a custom product/service row.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onAddItem,
                  icon: const Icon(Icons.add_rounded, color: ColorManager.dashboardGreen),
                  label: const Text(
                    'Add Row',
                    style: TextStyle(color: ColorManager.dashboardGreen, fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: ColorManager.dashboardGreen),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          )
        else ...[
          for (int i = 0; i < items.length; i++)
            InvoiceLineItemTile(
              key: ValueKey(items[i].id),
              index: i,
              item: items[i],
              taxType: taxType,
              isBillOfSupply: isBillOfSupply,
              onEdit: () => onEditItem(i),
              onDelete: () => onDeleteItem(i),
              onQuantityChanged: (newQty) => onQuantityChanged(i, newQty),
            ),

          // Web Table Totals Footer Strip (Total Qty, Discount, Tax, CESS, Taxable Amount)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.14 : 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorManager.dashboardGreen.withValues(alpha: 0.22)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _FooterStat('Total Qty', totals.totalQuantity.toStringAsFixed(2), isDark),
                  const SizedBox(width: 14),
                  _FooterStat('Discount', formatInr(totals.itemDiscount, includeSymbol: false), isDark),
                  const SizedBox(width: 14),
                  _FooterStat('Tax', formatInr(totals.totalTax, includeSymbol: false), isDark),
                  const SizedBox(width: 14),
                  _FooterStat('CESS', formatInr(totals.cessAmount, includeSymbol: false), isDark),
                  const SizedBox(width: 14),
                  _FooterStat('Taxable', formatInr(totals.taxableAmount), isDark, highlight: true),
                ],
              ),
            ),
          ),

          OutlinedButton.icon(
            onPressed: onAddItem,
            icon: const Icon(Icons.add_circle_outline_rounded, size: 17, color: ColorManager.dashboardGreen),
            label: const Text(
              'Add Row',
              style: TextStyle(color: ColorManager.dashboardGreen, fontWeight: FontWeight.w700, fontSize: 13),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 11),
              side: BorderSide(color: ColorManager.dashboardGreen.withValues(alpha: 0.45)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ],
    );
  }
}

class _FooterStat extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  final bool highlight;

  const _FooterStat(this.label, this.value, this.isDark, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: highlight
                ? ColorManager.dashboardGreen
                : (isDark ? Colors.white : const Color(0xFF0F172A)),
          ),
        ),
      ],
    );
  }
}
