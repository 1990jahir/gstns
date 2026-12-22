import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/global_select_field.dart';

/// Filter bar for TDS Reports matching GSTSOF web:
/// Date Range (Start/End) + Search + Vendor/Customer selector + TDS Section selector + Reset.
class TdsFilterCard extends StatelessWidget {
  final bool isPayableTab;
  final String startDate;
  final String endDate;
  final String? selectedParty;
  final String? selectedSection;
  final List<String> partyOptions;
  final List<String> sectionOptions;
  final bool hasActiveFilters;
  final bool isDark;
  final void Function(String start, String end) onDateRangeChanged;
  final ValueChanged<String> onPartyChanged;
  final ValueChanged<String> onSectionChanged;
  final VoidCallback onSearchTap;
  final VoidCallback onResetTap;

  const TdsFilterCard({
    super.key,
    required this.isPayableTab,
    required this.startDate,
    required this.endDate,
    required this.selectedParty,
    required this.selectedSection,
    required this.partyOptions,
    required this.sectionOptions,
    required this.hasActiveFilters,
    required this.isDark,
    required this.onDateRangeChanged,
    required this.onPartyChanged,
    required this.onSectionChanged,
    required this.onSearchTap,
    required this.onResetTap,
  });

  DateTime _parseDate(String dmy) {
    final p = dmy.split('/');
    if (p.length == 3) {
      final d = int.tryParse(p[0]);
      final m = int.tryParse(p[1]);
      final y = int.tryParse(p[2]);
      if (d != null && m != null && y != null) {
        return DateTime(y, m, d);
      }
    }
    return DateTime(2026, 12, 16);
  }

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';

  Future<void> _pickDate(BuildContext context, {required bool isStart}) async {
    final initial = _parseDate(isStart ? startDate : endDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    final formatted = _formatDate(picked);
    if (isStart) {
      onDateRangeChanged(formatted, endDate);
    } else {
      onDateRangeChanged(startDate, formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header + Reset Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Date Range & Filter',
                style: getBoldStyle(
                  fontSize: FontManager.s13,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              InkWell(
                onTap: onResetTap,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: hasActiveFilters
                        ? const Color(0xFFDC2626)
                        : const Color(0xFFDC2626).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        size: 13,
                        color: hasActiveFilters
                            ? Colors.white
                            : const Color(0xFFDC2626),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: hasActiveFilters
                              ? Colors.white
                              : const Color(0xFFDC2626),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Start Date + End Date + Green Search Button
          Row(
            children: [
              Expanded(
                child: _DateChipButton(
                  label: 'From',
                  value: startDate,
                  isDark: isDark,
                  onTap: () => _pickDate(context, isStart: true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _DateChipButton(
                  label: 'To',
                  value: endDate,
                  isDark: isDark,
                  onTap: () => _pickDate(context, isStart: false),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 44,
                width: 44,
                child: ElevatedButton(
                  onPressed: onSearchTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.dashboardGreen,
                    padding: EdgeInsets.zero,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Party Selector (Vendor in Payable / Customer in Receivable)
          GlobalSelectField(
            label: isPayableTab ? 'Vendor' : 'Customer',
            hintText: 'Please Select',
            sheetTitle: isPayableTab ? 'Select Vendor' : 'Select Customer',
            prefixIcon: Icons.storefront_outlined,
            value: selectedParty,
            items: partyOptions,
            onChanged: onPartyChanged,
          ),
          const SizedBox(height: 10),

          // TDS Section Selector
          GlobalSelectField(
            label: 'TDS Section',
            hintText: 'All Sections',
            sheetTitle: 'Select TDS Section',
            prefixIcon: Icons.gavel_rounded,
            value: selectedSection,
            items: sectionOptions,
            onChanged: onSectionChanged,
          ),
        ],
      ),
    );
  }
}

class _DateChipButton extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  final VoidCallback onTap;

  const _DateChipButton({
    required this.label,
    required this.value,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 14,
              color: ColorManager.dashboardGreen,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? ColorManager.darkTextSecondary
                          : const Color(0xFF64748B),
                      fontFamily: 'Inter',
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: getSemiBoldStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
