import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../data/models/gstr3b_models.dart';

/// Interactive bottom sheet allowing inspection & editing of line items inside any
/// GSTR-3B section card (`3.1`, `3.1.1`, `3.2`, `4.`, `5.`, `5.1`), styled like Invoice sheets.
class Gstr3bTableDetailSheet extends StatefulWidget {
  final Gstr3bTableCardModel table;
  final ValueChanged<List<Gstr3bTableRowDetail>> onSave;

  const Gstr3bTableDetailSheet({
    super.key,
    required this.table,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required Gstr3bTableCardModel table,
    required ValueChanged<List<Gstr3bTableRowDetail>> onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Gstr3bTableDetailSheet(table: table, onSave: onSave),
    );
  }

  @override
  State<Gstr3bTableDetailSheet> createState() => _Gstr3bTableDetailSheetState();
}

class _Gstr3bTableDetailSheetState extends State<Gstr3bTableDetailSheet> {
  late List<Gstr3bTableRowDetail> _rows;
  late List<Map<String, TextEditingController>> _controllers;

  bool get _isTaxableOnly => widget.table.id == Gstr3bTableId.table5;
  bool get _hasTaxableAndIgstOnly => widget.table.id == Gstr3bTableId.table32;

  @override
  void initState() {
    super.initState();
    _rows = List.of(widget.table.details);
    _controllers = _rows.map((r) {
      return {
        'taxable': TextEditingController(text: r.taxableValue.toStringAsFixed(2)),
        'igst': TextEditingController(text: r.integratedTax.toStringAsFixed(2)),
        'cgst': TextEditingController(text: r.centralTax.toStringAsFixed(2)),
        'sgst': TextEditingController(text: r.stateUtTax.toStringAsFixed(2)),
        'cess': TextEditingController(text: r.cess.toStringAsFixed(2)),
      };
    }).toList();
  }

  @override
  void dispose() {
    for (final map in _controllers) {
      for (final ctrl in map.values) {
        ctrl.dispose();
      }
    }
    super.dispose();
  }

  void _commitAndClose() {
    final nextRows = <Gstr3bTableRowDetail>[];
    for (var i = 0; i < _rows.length; i++) {
      final c = _controllers[i];
      nextRows.add(
        _rows[i].copyWith(
          taxableValue: double.tryParse(c['taxable']!.text.trim()) ?? 0.0,
          integratedTax: double.tryParse(c['igst']!.text.trim()) ?? 0.0,
          centralTax: double.tryParse(c['cgst']!.text.trim()) ?? 0.0,
          stateUtTax: double.tryParse(c['sgst']!.text.trim()) ?? 0.0,
          cess: double.tryParse(c['cess']!.text.trim()) ?? 0.0,
        ),
      );
    }
    widget.onSave(nextRows);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.86,
      ),
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: ColorManager.dashboardGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.table.badgeNumber,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: ColorManager.dashboardGreenDark,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.table.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const Divider(height: 18),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _rows.length,
              separatorBuilder: (context, idx) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final r = _rows[idx];
                final c = _controllers[idx];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? ColorManager.darkSurface : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.natureOfSupply,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_isTaxableOnly)
                        _AmountField(label: 'Amount (₹)', controller: c['taxable']!)
                      else if (_hasTaxableAndIgstOnly)
                        Row(
                          children: [
                            Expanded(
                              child: _AmountField(
                                  label: 'Taxable Value', controller: c['taxable']!),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AmountField(
                                  label: 'Integrated Tax', controller: c['igst']!),
                            ),
                          ],
                        )
                      else ...[
                        Row(
                          children: [
                            Expanded(
                              child: _AmountField(
                                  label: 'Integrated Tax', controller: c['igst']!),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AmountField(
                                  label: 'Central Tax', controller: c['cgst']!),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _AmountField(
                                  label: 'State/UT Tax', controller: c['sgst']!),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AmountField(
                                  label: 'CESS (₹)', controller: c['cess']!),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _commitAndClose,
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              label: const Text('Confirm Table Values'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorManager.dashboardGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _AmountField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 11.5),
        prefixText: '₹ ',
        isDense: true,
        filled: true,
        fillColor: isDark ? ColorManager.darkCard : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
          ),
        ),
      ),
    );
  }
}
