import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/global_input_field.dart';
import '../../../masters/presentation/providers/masters_provider.dart';
import '../../data/models/invoice_draft_models.dart';
import 'invoice_form_widgets.dart';

/// Bottom sheet for adding/editing a line item with Discount Type (%/₹), CESS, HSN, Stock in Hand & Tax Type math.
class InvoiceLineItemSheet extends StatefulWidget {
  final List<ItemModel> catalogItems;
  final InvoiceLineItem? existingItem;
  final InvoiceTaxType taxType;
  final bool isBillOfSupply;
  final ValueChanged<InvoiceLineItem> onSaveItem;

  const InvoiceLineItemSheet({
    super.key,
    required this.catalogItems,
    this.existingItem,
    required this.taxType,
    required this.isBillOfSupply,
    required this.onSaveItem,
  });

  static Future<void> show(
    BuildContext context, {
    required List<ItemModel> catalogItems,
    InvoiceLineItem? existingItem,
    required InvoiceTaxType taxType,
    required bool isBillOfSupply,
    required ValueChanged<InvoiceLineItem> onSaveItem,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => InvoiceLineItemSheet(
        catalogItems: catalogItems,
        existingItem: existingItem,
        taxType: taxType,
        isBillOfSupply: isBillOfSupply,
        onSaveItem: onSaveItem,
      ),
    );
  }

  @override
  State<InvoiceLineItemSheet> createState() => _InvoiceLineItemSheetState();
}

class _InvoiceLineItemSheetState extends State<InvoiceLineItemSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _hsnController;
  late final TextEditingController _stockController;
  late final TextEditingController _qtyController;
  late final TextEditingController _rateController;
  late final TextEditingController _discountController;
  late final TextEditingController _cessController;

  late String _unit;
  late double _taxRate;
  late InvoiceDiscountType _discountType;

  static const List<String> _units = ['Pcs', 'Kgs', 'Mtr', 'Drum', 'Box', 'Nos', 'Ltr', 'Hrs'];
  static const List<double> _gstSlabs = [0, 5, 12, 18, 28];

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _hsnController = TextEditingController(text: item?.hsn ?? '');
    _stockController = TextEditingController(text: item?.stockInHand ?? '');
    _qtyController = TextEditingController(
      text: item != null ? (item.quantity % 1 == 0 ? '${item.quantity.toInt()}' : '${item.quantity}') : '1',
    );
    _rateController = TextEditingController(
      text: item != null ? item.rate.toStringAsFixed(2) : '',
    );
    _discountController = TextEditingController(
      text: item != null && item.discountValue > 0 ? item.discountValue.toStringAsFixed(0) : '0',
    );
    _cessController = TextEditingController(
      text: item != null && item.cessPercent > 0 ? item.cessPercent.toStringAsFixed(0) : '0',
    );
    _unit = item?.unit ?? 'Pcs';
    _taxRate = item?.taxRatePercent ?? 18;
    _discountType = item?.discountType ?? InvoiceDiscountType.percent;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hsnController.dispose();
    _stockController.dispose();
    _qtyController.dispose();
    _rateController.dispose();
    _discountController.dispose();
    _cessController.dispose();
    super.dispose();
  }

  double _parse(TextEditingController c, {double fallback = 0}) {
    return double.tryParse(c.text.replaceAll(',', '').trim()) ?? fallback;
  }

  InvoiceLineItem _buildPreviewItem() {
    return InvoiceLineItem(
      id: widget.existingItem?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      hsn: _hsnController.text.trim(),
      stockInHand: _stockController.text.trim(),
      quantity: _parse(_qtyController, fallback: 1).clamp(0.01, 999999),
      unit: _unit,
      rate: _parse(_rateController).clamp(0, 99999999),
      discountType: _discountType,
      discountValue: _parse(_discountController).clamp(0, 99999999),
      taxRatePercent: widget.isBillOfSupply ? 0 : _taxRate,
      cessPercent: widget.isBillOfSupply ? 0 : _parse(_cessController).clamp(0, 100),
    );
  }

  void _applyCatalogItem(ItemModel item) {
    final numericPrice = item.salePrice.replaceAll(RegExp(r'[^0-9.]'), '');
    final numericTax = double.tryParse(item.taxRate.replaceAll('%', '').trim()) ?? 18;
    setState(() {
      _nameController.text = item.name;
      _hsnController.text = item.hsn;
      _stockController.text = item.stock;
      _rateController.text = numericPrice;
      _unit = _units.contains(item.unit) ? item.unit : 'Pcs';
      _taxRate = _gstSlabs.contains(numericTax) ? numericTax : 18;
    });
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSaveItem(_buildPreviewItem());
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final preview = _buildPreviewItem();
    final taxable = preview.taxableAmountFor(taxType: widget.taxType, isBillOfSupply: widget.isBillOfSupply);
    final tax = preview.taxAmountFor(taxType: widget.taxType, isBillOfSupply: widget.isBillOfSupply);
    final cess = preview.cessAmountFor(taxType: widget.taxType, isBillOfSupply: widget.isBillOfSupply);
    final total = preview.lineTotalFor(taxType: widget.taxType, isBillOfSupply: widget.isBillOfSupply);

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      padding: EdgeInsets.fromLTRB(18, 12, 18, 16 + bottomInset),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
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
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.inventory_2_outlined, color: ColorManager.dashboardGreen, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.existingItem == null ? 'Add Line Item' : 'Edit Line Item',
                      style: getBoldStyle(
                        fontSize: FontManager.s16,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      widget.taxType.label,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: ColorManager.dashboardGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (widget.catalogItems.isNotEmpty) ...[
                Text(
                  'Quick Pick from Item Master',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.catalogItems.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = widget.catalogItems[index];
                      final isChosen = _nameController.text.trim() == cat.name;
                      return ActionChip(
                        onPressed: () => _applyCatalogItem(cat),
                        backgroundColor: isChosen
                            ? ColorManager.dashboardGreen.withValues(alpha: 0.14)
                            : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
                        side: BorderSide(
                          color: isChosen
                              ? ColorManager.dashboardGreen
                              : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                        ),
                        label: Text(
                          '${cat.name} (${cat.salePrice})',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: isChosen
                                ? ColorManager.dashboardGreen
                                : (isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GlobalInputField(
                        controller: _nameController,
                        label: 'Item Details *',
                        hintText: 'e.g. NATURAL RUBBER - OFF SHEET',
                        prefixIcon: Icons.shopping_bag_outlined,
                        onChanged: (_) => setState(() {}),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Item name required' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: GlobalInputField(
                              controller: _hsnController,
                              label: 'HSN / SAC',
                              hintText: 'e.g. 40012100',
                              prefixIcon: Icons.qr_code_2_rounded,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GlobalInputField(
                              controller: _stockController,
                              label: 'Stock in Hand',
                              hintText: 'e.g. 142 Pcs',
                              prefixIcon: Icons.inventory_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: GlobalInputField(
                              controller: _qtyController,
                              label: 'Quantity *',
                              hintText: '1',
                              prefixIcon: Icons.numbers_rounded,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (_) => setState(() {}),
                              validator: (v) {
                                final q = double.tryParse(v ?? '');
                                if (q == null || q <= 0) return 'Invalid qty';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InvoiceDropdownField(
                              label: 'Unit *',
                              value: _unit,
                              items: _units,
                              onChanged: (v) {
                                if (v != null) setState(() => _unit = v);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GlobalInputField(
                              controller: _rateController,
                              label: 'Rate (₹) *',
                              hintText: '0.00',
                              prefixIcon: Icons.currency_rupee_rounded,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (_) => setState(() {}),
                              validator: (v) {
                                final r = double.tryParse((v ?? '').replaceAll(',', ''));
                                if (r == null || r < 0) return 'Invalid rate';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Discount Type (% / ₹) & Amount + CESS
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 56,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              children: [
                                _DiscTypeBtn(
                                  label: '%',
                                  selected: _discountType == InvoiceDiscountType.percent,
                                  onTap: () => setState(() => _discountType = InvoiceDiscountType.percent),
                                ),
                                _DiscTypeBtn(
                                  label: '₹',
                                  selected: _discountType == InvoiceDiscountType.amount,
                                  onTap: () => setState(() => _discountType = InvoiceDiscountType.amount),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GlobalInputField(
                              controller: _discountController,
                              label: 'Discount',
                              hintText: '0',
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GlobalInputField(
                              controller: _cessController,
                              label: 'CESS (%)',
                              hintText: '0',
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      if (!widget.isBillOfSupply) ...[
                        const SizedBox(height: 14),
                        Text(
                          'Tax % *',
                          style: getMediumStyle(
                            fontSize: FontManager.s13,
                            color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: _gstSlabs.map((slab) {
                            final selected = _taxRate == slab;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: slab == _gstSlabs.last ? 0 : 6),
                                child: InkWell(
                                  onTap: () => setState(() => _taxRate = slab),
                                  borderRadius: BorderRadius.circular(10),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? ColorManager.dashboardGreen
                                          : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: selected
                                            ? ColorManager.dashboardGreen
                                            : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${slab.toInt()}%',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : (isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: ColorManager.dashboardGreen.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Taxable: ${formatInr(taxable)}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
                          ),
                        ),
                        Text(
                          'Tax: ${formatInr(tax)} • CESS: ${formatInr(cess)}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Line Total',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: ColorManager.dashboardGreen,
                          ),
                        ),
                        Text(
                          formatInr(total),
                          style: getBoldStyle(
                            fontSize: FontManager.s16,
                            color: ColorManager.dashboardGreen,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: widget.existingItem == null ? 'Add Row' : 'Update Row',
                icon: Icons.check_circle_outline_rounded,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscTypeBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DiscTypeBtn({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? ColorManager.dashboardGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : (isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B)),
          ),
        ),
      ),
    );
  }
}
