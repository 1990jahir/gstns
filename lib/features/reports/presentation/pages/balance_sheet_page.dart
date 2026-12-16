import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/animated_segmented_tabs.dart';
import '../../../../core/widgets/animated_tab_content.dart';
import '../../../../core/widgets/global_filter_bottom_sheet.dart';
import '../../../../core/widgets/global_loader.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../providers/reports_provider.dart';
import '../widgets/balance_sheet_schedule_card.dart';

/// Full Balance Sheet Statement Page matching GSTSOF web schedules
/// with Capital & Liabilities vs Assets & Properties tabs, collapsible web-parity
/// itemized schedules, zero-row filtering, and reconciliation notice.
class BalanceSheetPage extends ConsumerWidget {
  const BalanceSheetPage({super.key});

  void _onDownloadReport(BuildContext context) {
    GlobalLoader.show(context, message: 'Preparing Balance Sheet PDF...');
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!context.mounted) return;
      GlobalLoader.hide(context);
      context.showSnackBar('Balance Sheet PDF downloaded');
    });
  }

  void _openDateFilterSheet(
    BuildContext context,
    WidgetRef ref,
    ReportsState state,
  ) {
    var tempStart = state.startDate;
    var tempEnd = state.endDate;

    GlobalFilterBottomSheet.show(
      context,
      title: 'Balance Sheet Period',
      hintText: 'Filter schedules...',
      startDate: tempStart,
      endDate: tempEnd,
      onStartDateChanged: (val) => tempStart = val,
      onEndDateChanged: (val) => tempEnd = val,
      onApply: () {
        ref.read(reportsNotifierProvider.notifier).setDateRange(tempStart, tempEnd);
        context.showSnackBar('Balance Sheet updated to as at $tempEnd');
      },
      onReset: () {
        ref
            .read(reportsNotifierProvider.notifier)
            .setDateRange('01/04/2026', '16/12/2026');
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(reportsNotifierProvider);
    final notifier = ref.read(reportsNotifierProvider.notifier);
    final report = state.balanceSheet;

    final activeSections = report == null
        ? const <BalanceSheetSection>[]
        : (state.bsSelectedTab == 0
            ? report.liabilitiesSections
            : report.assetsSections);
    final allExpanded = report != null &&
        activeSections.isNotEmpty &&
        activeSections.every((s) => state.expandedSections.contains(s.id));

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_balance_sheet',
        onPressed: () => _onDownloadReport(context),
        backgroundColor: ColorManager.dashboardGreen,
        icon: const Icon(Icons.download_rounded, color: Colors.white),
        label: const Text(
          StringManager.downloadReportBtn,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: 'Inter',
          ),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.balanceSheetTitle,
            subtitle: report != null
                ? '${report.companyName} • as at ${report.endDate}'
                : 'Statement of Affairs',
            bottomPadding: 14,
            onSearchTap: () => _openDateFilterSheet(context, ref, state),
            secondaryActionIcon: Icons.download_rounded,
            secondaryActionTooltip: StringManager.downloadReportBtn,
            onSecondaryActionTap: () => _onDownloadReport(context),
            onRefreshTap: () async {
              await notifier.loadReports();
              if (context.mounted) {
                context.showSnackBar('Balance Sheet synced with server');
              }
            },
          ),
          Expanded(
            child: report == null
                ? const Center(
                    child: CircularProgressIndicator(color: ColorManager.dashboardGreen),
                  )
                : RefreshIndicator(
                    color: ColorManager.dashboardGreen,
                    onRefresh: () async {
                      await notifier.loadReports();
                      if (context.mounted) {
                        context.showSnackBar('Balance Sheet refreshed');
                      }
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                            child: ModuleSummaryCard(
                              label: '${report.companyName} • Balance Sheet',
                              heroValue: formatInr(report.totalLiabilities),
                              heroSuffix: 'as at ${report.endDate}',
                              badgeText: report.isBalanced ? 'Balanced' : 'Unbalanced',
                              leftTitle: 'Capital & Liabilities',
                              leftValue: formatInr(report.totalLiabilities),
                              leftColor: ColorManager.dashboardGreen,
                              leftRatio: 1.0,
                              rightTitle: 'Assets & Properties',
                              rightValue: formatInr(report.totalAssets),
                              rightColor: Colors.blue,
                              rightRatio: 1.0,
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                            child: AnimatedSegmentedTabs(
                              selectedIndex: state.bsSelectedTab,
                              onChanged: notifier.setBsTab,
                              tabs: [
                                SegmentedTabItem(
                                  label: 'Capital & Liabilities',
                                  count: report.liabilitiesSections.length,
                                ),
                                SegmentedTabItem(
                                  label: 'Assets & Properties',
                                  count: report.assetsSections.length,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Quick View Controls (Hide ₹0.00 rows + Expand/Collapse All)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                            child: Row(
                              children: [
                                _ControlPill(
                                  icon: state.hideZeroRows
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  label: state.hideZeroRows
                                      ? 'Non-zero only'
                                      : 'Show all heads',
                                  isActive: state.hideZeroRows,
                                  isDark: isDark,
                                  onTap: notifier.toggleHideZeroRows,
                                ),
                                const SizedBox(width: 8),
                                _ControlPill(
                                  icon: allExpanded
                                      ? Icons.unfold_less_rounded
                                      : Icons.unfold_more_rounded,
                                  label: allExpanded ? 'Collapse all' : 'Expand all',
                                  isActive: allExpanded,
                                  isDark: isDark,
                                  onTap: () => notifier.setAllExpandedForCurrentTab(!allExpanded),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                          sliver: SliverToBoxAdapter(
                            child: AnimatedTabContent(
                              tabIndex: state.bsSelectedTab,
                              child: Column(
                                key: ValueKey('bs_tab_${state.bsSelectedTab}'),
                                children: [
                                  ...activeSections.asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final section = entry.value;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: AnimatedListItem(
                                        index: idx,
                                        child: BalanceSheetScheduleCard(
                                          section: section,
                                          isExpanded: state.expandedSections
                                              .contains(section.id),
                                          hideZeroRows: state.hideZeroRows,
                                          isDark: isDark,
                                          onToggleExpand: () =>
                                              notifier.toggleSection(section.id),
                                          onDrilldownRoute: (route) =>
                                              context.push(route),
                                        ),
                                      ),
                                    );
                                  }),
                                  _buildSideTotalBanner(
                                    label: state.bsSelectedTab == 0
                                        ? 'Total Capital & Liabilities'
                                        : 'Total Assets & Properties',
                                    total: state.bsSelectedTab == 0
                                        ? report.totalLiabilities
                                        : report.totalAssets,
                                    isDark: isDark,
                                  ),
                                  const SizedBox(height: 12),
                                  _buildReconciliationNotice(
                                    report.reconciliationNote,
                                    isDark,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideTotalBanner({
    required String label,
    required double total,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColorManager.dashboardGreen.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: getBoldStyle(
                fontSize: FontManager.s14,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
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
    );
  }

  Widget _buildReconciliationNotice(String note, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF451A03).withValues(alpha: 0.35)
            : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF92400E) : const Color(0xFFFDE68A),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 19,
            color: Color(0xFFD97706),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              note,
              style: getRegularStyle(
                fontSize: 12,
                color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _ControlPill({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? ColorManager.dashboardGreen.withValues(alpha: 0.14)
              : (isDark ? ColorManager.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? ColorManager.dashboardGreen
                : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isActive
                  ? ColorManager.dashboardGreen
                  : (isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B)),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? ColorManager.dashboardGreen
                    : (isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155)),
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
