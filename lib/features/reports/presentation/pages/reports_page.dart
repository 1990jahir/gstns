import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/string_manager.dart';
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
import '../widgets/report_section_card.dart';

/// Trading, Profit & Loss Report matching GSTSOF web structure with
/// live P&L metrics, smooth Trading / P&L tabs, date range filtering, and row drilldowns.
class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  void _onDownloadReport(BuildContext context) {
    GlobalLoader.show(context, message: StringManager.downloadingPdfReport);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!context.mounted) return;
      GlobalLoader.hide(context);
      context.showSnackBar(StringManager.reportDownloadedSuccessfully);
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
      title: 'Filter P&L Period',
      hintText: 'Filter particulars...',
      startDate: tempStart,
      endDate: tempEnd,
      onStartDateChanged: (val) => tempStart = val,
      onEndDateChanged: (val) => tempEnd = val,
      onApply: () {
        ref.read(reportsNotifierProvider.notifier).setDateRange(tempStart, tempEnd);
        context.showSnackBar(StringManager.reportFilteredSuccessfully);
      },
      onReset: () {
        ref
            .read(reportsNotifierProvider.notifier)
            .setDateRange('01/04/2026', '16/12/2026');
      },
    );
  }

  void _handleDrilldown(BuildContext context, ReportLineEntryModel entry) {
    final route = entry.drilldownRoute;
    if (route != null) {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(reportsNotifierProvider);
    final notifier = ref.read(reportsNotifierProvider.notifier);
    final report = state.profitLoss;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_reports',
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
            title: StringManager.profitLossReportTitle,
            subtitle: 'Period: ${state.startDate} – ${state.endDate}',
            bottomPadding: 14,
            onSearchTap: () => _openDateFilterSheet(context, ref, state),
            secondaryActionIcon: Icons.download_rounded,
            secondaryActionTooltip: StringManager.downloadReportBtn,
            onSecondaryActionTap: () => _onDownloadReport(context),
            onRefreshTap: () async {
              await notifier.loadReports();
              if (context.mounted) {
                context.showSnackBar('Profit & Loss statement synced');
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
                        context.showSnackBar('Profit & Loss statement refreshed');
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
                              label: 'Trading & Nett Profit Overview',
                              heroValue: formatInr(report.netProfit),
                              heroSuffix: 'Gross ${formatInr(report.grossProfit)}',
                              badgeText: '${state.startDate} – ${state.endDate}',
                              leftTitle: 'Sales Accounts (Cr)',
                              leftValue: formatInr(report.totalSales),
                              leftColor: ColorManager.dashboardGreen,
                              leftRatio: 0.68,
                              rightTitle: 'Purchase Accounts (Dr)',
                              rightValue: formatInr(report.totalPurchase),
                              rightColor: const Color(0xFFEA580C),
                              rightRatio: 0.85,
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                            child: AnimatedSegmentedTabs(
                              selectedIndex: state.plSelectedTab,
                              onChanged: notifier.setPlTab,
                              tabs: const [
                                SegmentedTabItem(
                                  label: 'Trading A/c',
                                  icon: Icons.storefront_outlined,
                                ),
                                SegmentedTabItem(
                                  label: 'Profit & Loss A/c',
                                  icon: Icons.trending_up_rounded,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                          sliver: SliverToBoxAdapter(
                            child: AnimatedTabContent(
                              tabIndex: state.plSelectedTab,
                              child: state.plSelectedTab == 0
                                  ? Column(
                                      key: const ValueKey('trading_account'),
                                      children: [
                                        AnimatedListItem(
                                          index: 0,
                                          child: ReportSectionCard(
                                            title: StringManager.debitSideTitle,
                                            sideTag: 'DR',
                                            isDark: isDark,
                                            items: report.tradingDebitItems,
                                            total: report.tradingDebitTotal,
                                            onDrilldown: (entry) =>
                                                _handleDrilldown(context, entry),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        AnimatedListItem(
                                          index: 1,
                                          child: ReportSectionCard(
                                            title: StringManager.creditSideTitle,
                                            sideTag: 'CR',
                                            isDark: isDark,
                                            items: report.tradingCreditItems,
                                            total: report.tradingCreditTotal,
                                            onDrilldown: (entry) =>
                                                _handleDrilldown(context, entry),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      key: const ValueKey('pl_account'),
                                      children: [
                                        AnimatedListItem(
                                          index: 0,
                                          child: ReportSectionCard(
                                            title: 'Profit & Loss • Debit (Expenses & Nett Profit)',
                                            sideTag: 'DR',
                                            isDark: isDark,
                                            items: report.plDebitItems,
                                            total: report.plDebitTotal,
                                            onDrilldown: (entry) =>
                                                _handleDrilldown(context, entry),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        AnimatedListItem(
                                          index: 1,
                                          child: ReportSectionCard(
                                            title: 'Profit & Loss • Credit (Gross Profit & Incomes)',
                                            sideTag: 'CR',
                                            isDark: isDark,
                                            items: report.plCreditItems,
                                            total: report.plCreditTotal,
                                            onDrilldown: (entry) =>
                                                _handleDrilldown(context, entry),
                                          ),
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
}
