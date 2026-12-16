import 'package:flutter/material.dart';
import '../res/color_manager.dart';

/// Global pixel-perfect Select Field widget matching [GlobalInputField] dimensions (`height: 56`),
/// internal floating label, and border styling so it aligns on the exact same baseline in any `Row`.
///
/// Replaces native [DropdownButton] menus with a clean searchable bottom-sheet selector
/// ("Select Unit", "Select State", "Select Customer", etc.).
class GlobalSelectField extends StatefulWidget {
  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String> onChanged;
  final String Function(String item)? itemLabelBuilder;
  final String? hintText;
  final String? sheetTitle;
  final IconData? prefixIcon;
  final FormFieldValidator<String>? validator;
  final Color? fillColor;
  final Color? backgroundColor;
  final bool? enableSearch;

  const GlobalSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.itemLabelBuilder,
    this.hintText,
    this.sheetTitle,
    this.prefixIcon,
    this.validator,
    this.fillColor,
    this.backgroundColor,
    this.enableSearch,
  });

  @override
  State<GlobalSelectField> createState() => _GlobalSelectFieldState();
}

class _GlobalSelectFieldState extends State<GlobalSelectField> {
  bool _isOpen = false;

  String get _cleanLabel => widget.label.replaceAll('*', '').trim();

  bool _isPlaceholder(String? val) {
    if (val == null || val.trim().isEmpty) return true;
    final lower = val.trim().toLowerCase();
    return lower == 'please select' || lower.startsWith('select ');
  }

  Future<void> _openPicker(FormFieldState<String>? fieldState) async {
    if (widget.items.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _isOpen = true);

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SelectBottomSheet(
        title: widget.sheetTitle ??
            widget.hintText ??
            'Select $_cleanLabel',
        items: widget.items,
        selectedValue: widget.value,
        itemLabelBuilder: widget.itemLabelBuilder,
        enableSearch: widget.enableSearch ?? widget.items.length > 6,
      ),
    );

    if (mounted) {
      setState(() => _isOpen = false);
    }

    if (selected != null) {
      fieldState?.didChange(selected);
      widget.onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.validator != null) {
      return FormField<String>(
        initialValue: widget.value,
        validator: widget.validator,
        builder: (fieldState) {
          return _buildBox(context, fieldState: fieldState);
        },
      );
    }
    return _buildBox(context);
  }

  Widget _buildBox(BuildContext context, {FormFieldState<String>? fieldState}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentValue = widget.value;
    final hasSelection = !_isPlaceholder(currentValue);
    final isFloating = hasSelection || _isOpen;
    final hasError = fieldState != null && fieldState.hasError;

    final surfaceBg = widget.backgroundColor ??
        widget.fillColor ??
        (isDark ? ColorManager.darkCardSurface : Colors.white);
    final lineColor =
        isDark ? ColorManager.darkBorderColor : ColorManager.lightBorder;
    final textColor =
        isDark ? ColorManager.darkTextPrimary : ColorManager.lightTextPrimary;
    final mutedColor =
        isDark ? ColorManager.darkTextSecondary : ColorManager.lightTextSecondary;
    const brandColor = ColorManager.dashboardGreen;

    final borderColor = hasError
        ? ColorManager.red
        : (_isOpen ? brandColor : lineColor);

    final hasPrefixIcon = widget.prefixIcon != null;
    final double contentLeft = hasPrefixIcon ? 42.0 : 14.0;

    final displayText = hasSelection
        ? (widget.itemLabelBuilder?.call(currentValue!) ?? currentValue!)
        : (widget.hintText ?? 'Select $_cleanLabel');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openPicker(fieldState),
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              height: 56,
              decoration: BoxDecoration(
                color: surfaceBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                  width: _isOpen || hasError ? 1.5 : 1.2,
                ),
                boxShadow: _isOpen
                    ? [
                        BoxShadow(
                          color: brandColor.withValues(alpha: isDark ? 0.25 : 0.15),
                          blurRadius: 0,
                          spreadRadius: 3,
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                children: [
                  if (hasPrefixIcon)
                    Positioned(
                      left: 14,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Icon(
                          widget.prefixIcon,
                          size: 20,
                          color: _isOpen ? brandColor : mutedColor,
                        ),
                      ),
                    ),
                  Positioned(
                    left: contentLeft,
                    right: 36,
                    top: 0,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(top: isFloating ? 17.0 : 0.0),
                        child: Text(
                          displayText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: hasSelection ? 14.5 : 14.0,
                            fontWeight:
                                hasSelection ? FontWeight.w600 : FontWeight.w500,
                            color: hasSelection ? textColor : mutedColor,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isFloating)
                    Positioned(
                      left: contentLeft,
                      top: 7,
                      right: 36,
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w700,
                          color: _isOpen
                              ? brandColor
                              : (hasError ? ColorManager.red : mutedColor),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  Positioned(
                    right: 10,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: AnimatedRotation(
                        turns: _isOpen ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 21,
                          color: _isOpen ? brandColor : mutedColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError && fieldState.errorText != null) ...[
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(left: 4.0),
            child: Text(
              fieldState.errorText!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: ColorManager.red,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SelectBottomSheet extends StatefulWidget {
  final String title;
  final List<String> items;
  final String? selectedValue;
  final String Function(String item)? itemLabelBuilder;
  final bool enableSearch;

  const _SelectBottomSheet({
    required this.title,
    required this.items,
    required this.selectedValue,
    this.itemLabelBuilder,
    required this.enableSearch,
  });

  @override
  State<_SelectBottomSheet> createState() => _SelectBottomSheetState();
}

class _SelectBottomSheetState extends State<_SelectBottomSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = _query.trim().isEmpty
        ? widget.items
        : widget.items.where((item) {
            final label = widget.itemLabelBuilder?.call(item) ?? item;
            return label.toLowerCase().contains(_query.trim().toLowerCase());
          }).toList();

    final maxHeight = MediaQuery.of(context).size.height * 0.72;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color:
                            ColorManager.dashboardGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.checklist_rounded,
                        size: 18,
                        color: ColorManager.dashboardGreen,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? ColorManager.darkTextPrimary
                              : ColorManager.lightTextPrimary,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : ColorManager.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.enableSearch)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search options...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: ColorManager.dashboardGreen,
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.clear_rounded, size: 18),
                            )
                          : null,
                      filled: true,
                      fillColor: isDark
                          ? ColorManager.darkCardSurface
                          : const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              const Divider(height: 1),
              Flexible(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          'No matching options found',
                          style: TextStyle(
                            color: isDark
                                ? ColorManager.darkTextSecondary
                                : ColorManager.lightTextSecondary,
                            fontFamily: 'Inter',
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 2),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final label =
                              widget.itemLabelBuilder?.call(item) ?? item;
                          final isSelected = item == widget.selectedValue;
                          return InkWell(
                            onTap: () => Navigator.of(context).pop(item),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? ColorManager.dashboardGreen
                                        .withValues(alpha: 0.11)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: isSelected
                                    ? Border.all(
                                        color: ColorManager.dashboardGreen
                                            .withValues(alpha: 0.4),
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? (isDark
                                                ? Colors.white
                                                : ColorManager.dashboardGreenDark)
                                            : (isDark
                                                ? ColorManager.darkTextPrimary
                                                : ColorManager.lightTextPrimary),
                                        fontFamily: 'Inter',
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 20,
                                      color: ColorManager.dashboardGreen,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
