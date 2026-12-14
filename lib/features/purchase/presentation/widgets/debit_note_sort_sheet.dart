import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';

/// Sort bottom sheet mirroring sortable columns on gstsof.com/user/debit-notes/list.
class DebitNoteSortSheet extends StatelessWidget {
  final String selectedField;
  final bool ascending;
  final void Function(String field, bool ascending) onApply;

  static const List<String> sortFields = [
    'Sl No',
    'Invoice No.',
    'Invoice Date',
    'Invoice Amount',
    'Debit Note Date',
    'Debit Note No.',
    'Company Name',
    'Taxable Amount',
  ];

  const DebitNoteSortSheet({
    super.key,
    required this.selectedField,
    required this.ascending,
    required this.onApply,
  });

  static Future<void> show(
    BuildContext context, {
    required String selectedField,
    required bool ascending,
    required void Function(String field, bool ascending) onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => DebitNoteSortSheet(
        selectedField: selectedField,
        ascending: ascending,
        onApply: onApply,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sort Debit Notes',
                  style: getBoldStyle(
                    fontSize: FontManager.s16,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    onApply(selectedField, !ascending);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          ascending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                          size: 15,
                          color: ColorManager.dashboardGreen,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          ascending ? 'Ascending' : 'Descending',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ColorManager.dashboardGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sortFields.map((field) {
                final selected = field == selectedField;
                return ChoiceChip(
                  label: Text(field),
                  selected: selected,
                  selectedColor: ColorManager.dashboardGreen,
                  backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? Colors.white
                        : (isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155)),
                  ),
                  onSelected: (_) {
                    Navigator.pop(context);
                    onApply(field, selected ? !ascending : ascending);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
