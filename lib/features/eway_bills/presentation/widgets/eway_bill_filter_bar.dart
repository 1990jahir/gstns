import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../providers/eway_bill_provider.dart';

/// Top `Select All` strip & active multi-select bulk bar matching InvoicesPage.
class EwayBillSelectionBar extends StatelessWidget {
  final EwayBillListState state;
  final VoidCallback onToggleAll;
  final VoidCallback onCancelSelected;
  final VoidCallback onClear;

  const EwayBillSelectionBar({
    super.key,
    required this.state,
    required this.onToggleAll,
    required this.onCancelSelected,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visible = state.filteredItems;
    final allSelected =
        visible.isNotEmpty && visible.every((e) => state.selectedEwbNos.contains(e.ewbNo));

    if (state.selectedEwbNos.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? ColorManager.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            InkWell(
              onTap: onToggleAll,
              borderRadius: BorderRadius.circular(6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    allSelected
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: 20,
                    color: allSelected
                        ? ColorManager.dashboardGreen
                        : const Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Select All (${visible.length})',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Text(
              'Show: ${state.entriesPerPage}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: ColorManager.dashboardGreenDark,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ColorManager.dashboardGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ColorManager.dashboardGreen.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onToggleAll,
            child: Icon(
              allSelected
                  ? Icons.check_box_rounded
                  : Icons.indeterminate_check_box_rounded,
              size: 20,
              color: ColorManager.dashboardGreen,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${state.selectedEwbNos.length} EWB selected',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: ColorManager.dashboardGreenDark,
              ),
            ),
          ),
          TextButton(
            onPressed: onCancelSelected,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFDC2626),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 32),
            ),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          IconButton(
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded, size: 18),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
