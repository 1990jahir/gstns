import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/res/color_manager.dart';
import '../../core/res/font_manager.dart';
import '../../core/res/styles_manager.dart';
import '../../core/utils/extensions.dart';

/// Global Reusable Search & Filter Bottom Sheet component.
/// Preserves simple call compatibility while supporting rich web-parity controls:
/// keyword search, Search By chips, Status filter chips, Date Range pickers, and Entries limit.
class GlobalFilterBottomSheet extends StatefulWidget {
  final String title;
  final String hintText;
  final String? initialQuery;
  final ValueChanged<String>? onSearchChanged;
  final List<String>? searchByOptions;
  final String? selectedSearchBy;
  final ValueChanged<String>? onSearchByChanged;
  final List<String>? statusOptions;
  final String? selectedStatus;
  final ValueChanged<String>? onStatusChanged;
  final String? startDate;
  final String? endDate;
  final ValueChanged<String>? onStartDateChanged;
  final ValueChanged<String>? onEndDateChanged;
  final int? entriesPerPage;
  final ValueChanged<int>? onEntriesPerPageChanged;
  final VoidCallback? onReset;
  final VoidCallback? onApply;

  const GlobalFilterBottomSheet({
    super.key,
    required this.title,
    required this.hintText,
    this.initialQuery,
    this.onSearchChanged,
    this.searchByOptions,
    this.selectedSearchBy,
    this.onSearchByChanged,
    this.statusOptions,
    this.selectedStatus,
    this.onStatusChanged,
    this.startDate,
    this.endDate,
    this.onStartDateChanged,
    this.onEndDateChanged,
    this.entriesPerPage,
    this.onEntriesPerPageChanged,
    this.onReset,
    this.onApply,
  });

  static void show(
    BuildContext context, {
    required String title,
    required String hintText,
    String? initialQuery,
    ValueChanged<String>? onSearchChanged,
    List<String>? searchByOptions,
    String? selectedSearchBy,
    ValueChanged<String>? onSearchByChanged,
    List<String>? statusOptions,
    String? selectedStatus,
    ValueChanged<String>? onStatusChanged,
    String? startDate,
    String? endDate,
    ValueChanged<String>? onStartDateChanged,
    ValueChanged<String>? onEndDateChanged,
    int? entriesPerPage,
    ValueChanged<int>? onEntriesPerPageChanged,
    VoidCallback? onReset,
    VoidCallback? onApply,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GlobalFilterBottomSheet(
        title: title,
        hintText: hintText,
        initialQuery: initialQuery,
        onSearchChanged: onSearchChanged,
        searchByOptions: searchByOptions,
        selectedSearchBy: selectedSearchBy,
        onSearchByChanged: onSearchByChanged,
        statusOptions: statusOptions,
        selectedStatus: selectedStatus,
        onStatusChanged: onStatusChanged,
        startDate: startDate,
        endDate: endDate,
        onStartDateChanged: onStartDateChanged,
        onEndDateChanged: onEndDateChanged,
        entriesPerPage: entriesPerPage,
        onEntriesPerPageChanged: onEntriesPerPageChanged,
        onReset: onReset,
        onApply: onApply,
      ),
    );
  }

  @override
  State<GlobalFilterBottomSheet> createState() => _GlobalFilterBottomSheetState();
}

class _GlobalFilterBottomSheetState extends State<GlobalFilterBottomSheet> {
  late final TextEditingController _queryController;
  String? _searchBy;
  String? _status;
  String _startDate = '';
  String _endDate = '';
  int? _entries;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialQuery ?? '');
    _searchBy = widget.selectedSearchBy;
    _status = widget.selectedStatus;
    _startDate = widget.startDate ?? '';
    _endDate = widget.endDate ?? '';
    _entries = widget.entriesPerPage;
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: ColorManager.primaryGreen,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    final formatted =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    setState(() {
      if (isStart) {
        _startDate = formatted;
        widget.onStartDateChanged?.call(formatted);
      } else {
        _endDate = formatted;
        widget.onEndDateChanged?.call(formatted);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: ColorManager.primaryGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.tune_rounded, color: ColorManager.primaryGreen, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      widget.title,
                      style: getBoldStyle(
                        fontSize: FontManager.s16,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => context.pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Search Keyword Input
            TextField(
              controller: _queryController,
              onChanged: (val) {
                setState(() {});
                widget.onSearchChanged?.call(val);
              },
              decoration: InputDecoration(
                hintText: widget.hintText,
                prefixIcon: const Icon(Icons.search_rounded, color: ColorManager.primaryGreen),
                suffixIcon: _queryController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _queryController.clear();
                          setState(() {});
                          widget.onSearchChanged?.call('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: ColorManager.primaryGreen, width: 1.5),
                ),
              ),
            ),

            // Search By Chips
            if (widget.searchByOptions != null && widget.searchByOptions!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _SectionTitle(label: 'Search By', isDark: isDark),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.searchByOptions!.map((opt) {
                  final selected = opt == _searchBy;
                  return _FilterPillChip(
                    label: opt,
                    isSelected: selected,
                    isDark: isDark,
                    onTap: () {
                      setState(() => _searchBy = opt);
                      widget.onSearchByChanged?.call(opt);
                    },
                  );
                }).toList(),
              ),
            ],

            // Status / Type Chips
            if (widget.statusOptions != null && widget.statusOptions!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _SectionTitle(label: 'Status', isDark: isDark),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.statusOptions!.map((opt) {
                  final selected = opt == _status;
                  return _FilterPillChip(
                    label: opt,
                    isSelected: selected,
                    isDark: isDark,
                    onTap: () {
                      setState(() => _status = opt);
                      widget.onStatusChanged?.call(opt);
                    },
                  );
                }).toList(),
              ),
            ],

            // Date Range Pickers
            if (widget.onStartDateChanged != null || widget.onEndDateChanged != null) ...[
              const SizedBox(height: 16),
              _SectionTitle(label: 'Date Range', isDark: isDark),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _DatePickerBox(
                      label: _startDate.isEmpty ? 'Start Date' : _startDate,
                      hasValue: _startDate.isNotEmpty,
                      isDark: isDark,
                      onTap: () => _pickDate(true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DatePickerBox(
                      label: _endDate.isEmpty ? 'End Date' : _endDate,
                      hasValue: _endDate.isNotEmpty,
                      isDark: isDark,
                      onTap: () => _pickDate(false),
                    ),
                  ),
                ],
              ),
            ],

            // Entries Per Page Selector
            if (widget.onEntriesPerPageChanged != null) ...[
              const SizedBox(height: 16),
              _SectionTitle(label: 'Show Entries', isDark: isDark),
              const SizedBox(height: 8),
              Row(
                children: [10, 25, 50, 100].map((val) {
                  final selected = val == (_entries ?? 50);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterPillChip(
                      label: '$val',
                      isSelected: selected,
                      isDark: isDark,
                      onTap: () {
                        setState(() => _entries = val);
                        widget.onEntriesPerPageChanged?.call(val);
                      },
                    ),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 22),

            // Footer Actions: Reset + Apply Filters
            Row(
              children: [
                if (widget.onReset != null) ...[
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      onPressed: () {
                        _queryController.clear();
                        widget.onReset?.call();
                        context.pop();
                        context.showSnackBar('Filters cleared');
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white70 : const Color(0xFF475569),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 3,
                  child: ElevatedButton(
                    onPressed: () {
                      context.pop();
                      if (widget.onApply != null) {
                        widget.onApply!();
                      } else {
                        context.showSnackBar('Filter applied successfully');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontFamily: 'Inter'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  final bool isDark;

  const _SectionTitle({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
        fontFamily: 'Inter',
      ),
    );
  }
}

class _FilterPillChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterPillChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorManager.primaryGreen
              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? ColorManager.primaryGreen
                : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}

class _DatePickerBox extends StatelessWidget {
  final String label;
  final bool hasValue;
  final bool isDark;
  final VoidCallback onTap;

  const _DatePickerBox({
    required this.label,
    required this.hasValue,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasValue
                ? ColorManager.primaryGreen
                : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 15,
              color: hasValue ? ColorManager.primaryGreen : const Color(0xFF64748B),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                  color: hasValue
                      ? (isDark ? Colors.white : const Color(0xFF0F172A))
                      : (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
