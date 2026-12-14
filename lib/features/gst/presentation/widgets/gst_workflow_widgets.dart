import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/global_select_field.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../../data/models/gst_inward_models.dart';

class GstStepTabItem {
  final int index;
  final String numberPrefix;
  final String label;
  final IconData icon;

  const GstStepTabItem({
    required this.index,
    required this.numberPrefix,
    required this.label,
    required this.icon,
  });
}

/// Carousel-style horizontal step switcher (used across GSTR-2A, GSTR-2B, and IMS).
class GstStepCarousel extends StatelessWidget {
  final List<GstStepTabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const GstStepCarousel({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        separatorBuilder: (context, idx) => const SizedBox(width: 10),
        itemBuilder: (context, idx) {
          final tab = tabs[idx];
          final active = tab.index == selectedIndex;
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onChanged(tab.index),
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: active
                      ? (isDark ? const Color(0xFF0F291A) : Colors.white)
                      : (isDark ? ColorManager.darkCard : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: active
                        ? ColorManager.dashboardGreen
                        : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                    width: active ? 1.5 : 1,
                  ),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: ColorManager.dashboardGreen.withValues(alpha: 0.14),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab.icon,
                      size: 16,
                      color: active
                          ? ColorManager.dashboardGreen
                          : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569)),
                    ),
                    const SizedBox(width: 7),
                    if (tab.numberPrefix.isNotEmpty) ...[
                      Text(
                        tab.numberPrefix,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: active
                              ? ColorManager.dashboardGreen
                              : const Color(0xFF64748B),
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                        color: active
                            ? (isDark ? Colors.white : const Color(0xFF0F172A))
                            : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Fintech banner presenting the GSTN action CTA (`Download ...` + `Refresh`) and read-only note.
class GstActionNoticeBanner extends StatelessWidget {
  final String title;
  final String noticeText;
  final String? primaryButtonLabel;
  final bool isLoading;
  final VoidCallback? onPrimaryTap;
  final VoidCallback onRefreshTap;

  const GstActionNoticeBanner({
    super.key,
    required this.title,
    required this.noticeText,
    this.primaryButtonLabel,
    this.isLoading = false,
    this.onPrimaryTap,
    required this.onRefreshTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: isLoading ? null : onRefreshTap,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Refresh'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColorManager.dashboardGreenDark,
                  side: BorderSide(
                    color: ColorManager.dashboardGreen.withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ),
          if (primaryButtonLabel != null && onPrimaryTap != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : onPrimaryTap,
                icon: isLoading
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_download_outlined, size: 17),
                label: Text(isLoading ? 'Syncing with GSTN...' : primaryButtonLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.dashboardGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF0F291A)
                  : const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: ColorManager.dashboardGreen.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: ColorManager.dashboardGreenDark,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    noticeText,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF334155),
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive Types + Search & Filter (`GlobalSelectField`) + 7-metric Filter Summary Card.
class GstFilterSummaryPanel extends StatelessWidget {
  final List<String> typeOptions;
  final String selectedType;
  final ValueChanged<String> onTypeChanged;
  final List<String>? headingsOptions;
  final String? selectedHeading;
  final ValueChanged<String>? onHeadingChanged;
  final Widget? countsRow;
  final List<String> gstinOptions;
  final String selectedGstin;
  final ValueChanged<String> onGstinChanged;
  final List<String> nameOptions;
  final String selectedName;
  final ValueChanged<String> onNameChanged;
  final List<String>? filingStatusOptions;
  final String? selectedFilingStatus;
  final ValueChanged<String>? onFilingStatusChanged;
  final GstFilterSummaryModel summary;

  const GstFilterSummaryPanel({
    super.key,
    required this.typeOptions,
    required this.selectedType,
    required this.onTypeChanged,
    this.headingsOptions,
    this.selectedHeading,
    this.onHeadingChanged,
    this.countsRow,
    required this.gstinOptions,
    required this.selectedGstin,
    required this.onGstinChanged,
    required this.nameOptions,
    required this.selectedName,
    required this.onNameChanged,
    this.filingStatusOptions,
    this.selectedFilingStatus,
    this.onFilingStatusChanged,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Types Row
          Text(
            'Types',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: typeOptions.map((type) {
              final active = type == selectedType;
              return InkWell(
                onTap: () => onTypeChanged(type),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: active
                        ? ColorManager.dashboardGreen.withValues(alpha: 0.12)
                        : (isDark ? ColorManager.darkSurface : const Color(0xFFF8FAFC)),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: active
                          ? ColorManager.dashboardGreen
                          : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 16,
                        color: active
                            ? ColorManager.dashboardGreen
                            : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        type,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active
                              ? (isDark ? Colors.white : ColorManager.dashboardGreenDark)
                              : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          // Optional Headings Row (IMS)
          if (headingsOptions != null && headingsOptions!.isNotEmpty) ...[
            const Divider(height: 22),
            Text(
              'Headings',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                clipBehavior: Clip.none,
                itemCount: headingsOptions!.length,
                separatorBuilder: (context, idx) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final h = headingsOptions![idx];
                  final active = h == selectedHeading;
                  return InkWell(
                    onTap: () => onHeadingChanged?.call(h),
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: active
                            ? ColorManager.dashboardGreen
                            : (isDark ? ColorManager.darkSurface : const Color(0xFFF8FAFC)),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: active
                              ? ColorManager.dashboardGreen
                              : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            active
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            size: 14,
                            color: active ? Colors.white : const Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            h,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active
                                  ? Colors.white
                                  : (isDark
                                      ? const Color(0xFFCBD5E1)
                                      : const Color(0xFF334155)),
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          // Optional Counts Row (IMS)
          if (countsRow != null) ...[
            const Divider(height: 22),
            countsRow!,
          ],

          const Divider(height: 22),

          // Search & Filter row with unified GlobalSelectField (single-line alignment)
          Text(
            'Search & Filter',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GlobalSelectField(
                  label: 'Supplier GSTIN',
                  value: selectedGstin,
                  items: gstinOptions,
                  onChanged: onGstinChanged,
                  itemLabelBuilder: (s) => s,
                  hintText: 'Select Supplier GSTIN',
                  sheetTitle: 'Filter by Supplier GSTIN',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GlobalSelectField(
                  label: 'Supplier Name',
                  value: selectedName,
                  items: nameOptions,
                  onChanged: onNameChanged,
                  itemLabelBuilder: (s) => s,
                  hintText: 'Select Supplier Name',
                  sheetTitle: 'Filter by Supplier Name',
                ),
              ),
            ],
          ),
          if (filingStatusOptions != null &&
              selectedFilingStatus != null &&
              onFilingStatusChanged != null) ...[
            const SizedBox(height: 10),
            GlobalSelectField(
              label: 'Filing Status',
              value: selectedFilingStatus,
              items: filingStatusOptions!,
              onChanged: onFilingStatusChanged!,
              itemLabelBuilder: (s) => s,
              hintText: 'Select Filing Status',
              sheetTitle: 'Filter by GSTR-1 Filing Status',
            ),
          ],

          const Divider(height: 22),

          // 7-Metric Filter Summary matching web screenshot
          Text(
            'Filter Summary',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = (constraints.maxWidth - 8) / 2;
              final metrics = [
                ('Total Invoices', '${summary.totalInvoices}', true),
                ('Taxable Amount', formatInr(summary.taxableAmount), false),
                ('Total Tax', formatInr(summary.totalTax), false),
                ('Total IGST', formatInr(summary.totalIgst), false),
                ('Total SGST', formatInr(summary.totalSgst), false),
                ('Total CGST', formatInr(summary.totalCgst), false),
                ('Total Transactions', formatInr(summary.totalTransactions), true),
              ];
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: metrics.map((m) {
                  return Container(
                    width: m.$1 == 'Total Transactions'
                        ? constraints.maxWidth
                        : tileWidth,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? ColorManager.darkSurface
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? ColorManager.darkBorder
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            m.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          m.$2,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: m.$3
                                ? ColorManager.dashboardGreenDark
                                : (isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A)),
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Show [20 | 50 | 100 Entries] selector + CSV Download + optional Compute GSTR-2B + Select-All bar.
class GstEntriesToolbar extends StatelessWidget {
  final int entriesLimit;
  final ValueChanged<int> onLimitChanged;
  final VoidCallback onDownloadCsv;
  final VoidCallback? onComputeGstr2b;
  final bool isComputingGstr2b;
  final bool showSelectAll;
  final bool allSelected;
  final int selectedCount;
  final VoidCallback? onToggleSelectAll;

  const GstEntriesToolbar({
    super.key,
    required this.entriesLimit,
    required this.onLimitChanged,
    required this.onDownloadCsv,
    this.onComputeGstr2b,
    this.isComputingGstr2b = false,
    this.showSelectAll = true,
    this.allSelected = false,
    this.selectedCount = 0,
    this.onToggleSelectAll,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Row 1: Show 20 / 50 / 100 Entries (with smooth sliding indicator pill)
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark ? ColorManager.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: ColorManager.dashboardGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Show',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SizedBox(
                  height: 32,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const options = [20, 50, 100];
                      final selectedIdx = options
                          .indexOf(entriesLimit)
                          .clamp(0, options.length - 1);
                      final slotW = constraints.maxWidth / options.length;
                      return Stack(
                        children: [
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            left: slotW * selectedIdx,
                            top: 0,
                            bottom: 0,
                            width: slotW,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: ColorManager.dashboardGreen
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          Row(
                            children: options.map((val) {
                              final active = entriesLimit == val;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => onLimitChanged(val),
                                  behavior: HitTestBehavior.opaque,
                                  child: Center(
                                    child: AnimatedDefaultTextStyle(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: active
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: active
                                            ? ColorManager.dashboardGreenDark
                                            : (isDark
                                                ? const Color(0xFF94A3B8)
                                                : const Color(0xFF475569)),
                                        fontFamily: 'Inter',
                                      ),
                                      child: Text('$val Entries'),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Row 2: Action buttons + Select All
        Row(
          children: [
            if (showSelectAll && onToggleSelectAll != null) ...[
              InkWell(
                onTap: onToggleSelectAll,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? ColorManager.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: allSelected
                          ? ColorManager.dashboardGreen
                          : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        allSelected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 18,
                        color: allSelected
                            ? ColorManager.dashboardGreen
                            : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        selectedCount > 0 ? '$selectedCount Selected' : 'Select All',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : const Color(0xFF334155),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (onComputeGstr2b != null) ...[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isComputingGstr2b ? null : onComputeGstr2b,
                  icon: isComputingGstr2b
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.arrow_back_rounded, size: 15),
                  label: const Text(
                    'Compute GSTR-2B',
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onDownloadCsv,
                icon: const Icon(Icons.download_rounded, size: 15),
                label: const Text(
                  'Download all Invoices as CSV',
                  overflow: TextOverflow.ellipsis,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.dashboardGreenDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
