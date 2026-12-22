import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/animated_segmented_tabs.dart';
import '../../../../core/widgets/animated_tab_content.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../../../../core/widgets/web_empty_state.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../providers/reports_provider.dart';
import '../widgets/tds_filter_card.dart';

/// TDS Reports (Payable & Receivable) matching GSTSOF web with:
/// Pending to Govt, Deposited via ITNS 281 & Advance Tax Receivable KPIs,
/// Payable vs Receivable tabs, Date/Party/TDS Section filtering, and full register details.
class TdsReportPage extends ConsumerWidget {
  const TdsReportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(reportsNotifierProvider);
    final notifier = ref.read(reportsNotifierProvider.notifier);

    final summary = state.tdsSummary;
    final entries = state.filteredTdsEntries;
    final isPayable = state.tdsSelectedTab == 0;
    final payableCount =
        state.tdsEntries.where((e) => e.type == TdsType.payable).length;
    final receivableCount =
        state.tdsEntries.where((e) => e.type == TdsType.receivable).length;

    return Scaffold(
      backgroundColor:
          isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      body: Column(
        children: [
          ModulePageHeader(
            title: 'TDS Reports',
            subtitle:
                'Payable & Receivable • ${state.tdsStartDate} – ${state.tdsEndDate}',
            bottomPadding: 14,
            hasActiveFilters: state.hasTdsFilters,
            onRefreshTap: () async {
              await notifier.loadReports();
              if (context.mounted) {
                context.showSnackBar('TDS Payable & Receivable register synced');
              }
            },
          ),
          Expanded(
            child: state.isLoading
                ? const StatementSkeletonView()
                : RefreshIndicator(
              color: ColorManager.dashboardGreen,
              onRefresh: () async {
                await notifier.loadReports();
                if (!context.mounted) return;
                context.showSnackBar('TDS report refreshed');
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
                        label: 'TDS Payable (Pending to Govt)',
                        heroValue: formatInr(summary.payablePending),
                        heroSuffix: 'Deposited ${formatInr(summary.payableDeposited)}',
                        badgeText: 'ITNS 281 • 26AS',
                        leftTitle: 'Deposited to Govt',
                        leftValue: formatInr(summary.payableDeposited),
                        leftColor: ColorManager.dashboardGreen,
                        leftRatio: summary.totalPayable > 0
                            ? summary.payableDeposited / summary.totalPayable
                            : 0.08,
                        rightTitle: 'Receivable (Adv. Tax)',
                        rightValue: formatInr(summary.receivableAdvanceTax),
                        rightColor: Colors.blue,
                        rightRatio: 0.45,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                      child: AnimatedSegmentedTabs(
                        selectedIndex: state.tdsSelectedTab,
                        onChanged: notifier.setTdsTab,
                        tabs: [
                          SegmentedTabItem(
                            label: 'TDS Payable',
                            icon: Icons.north_east_rounded,
                            count: payableCount,
                          ),
                          SegmentedTabItem(
                            label: 'TDS Receivable',
                            icon: Icons.south_west_rounded,
                            count: receivableCount,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: TdsFilterCard(
                        isPayableTab: isPayable,
                        startDate: state.tdsStartDate,
                        endDate: state.tdsEndDate,
                        selectedParty: state.tdsSelectedParty,
                        selectedSection: state.tdsSelectedSection,
                        partyOptions: state.tdsPartyOptions,
                        sectionOptions: ReportsState.tdsSectionsList,
                        hasActiveFilters: state.hasTdsFilters,
                        isDark: isDark,
                        onDateRangeChanged: notifier.setTdsDateRange,
                        onPartyChanged: notifier.setTdsParty,
                        onSectionChanged: notifier.setTdsSection,
                        onSearchTap: () => context.showSnackBar(
                          'Showing ${entries.length} ${isPayable ? 'Payable' : 'Receivable'} record(s)',
                        ),
                        onResetTap: notifier.resetTdsFilters,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    sliver: SliverToBoxAdapter(
                      child: AnimatedTabContent(
                        tabIndex: state.tdsSelectedTab,
                        child: entries.isEmpty
                            ? WebEmptyState(
                                key: ValueKey('tds_empty_${state.tdsSelectedTab}'),
                                message: isPayable
                                    ? 'No TDS Payable records found for the selected period.'
                                    : 'No TDS Receivable records found for the selected period.',
                                onResetFilters: state.hasTdsFilters
                                    ? notifier.resetTdsFilters
                                    : null,
                              )
                            : Column(
                                key: ValueKey('tds_list_${state.tdsSelectedTab}'),
                                children: entries.asMap().entries.map((mapEntry) {
                                  final index = mapEntry.key;
                                  final item = mapEntry.value;
                                  final isPositive = item.status == 'Deposited' ||
                                      item.status == 'Reflected in 26AS';

                                  return AnimatedListItem(
                                    index: index,
                                    child: ExpandableFintechCard(
                                      slNo: item.slNo,
                                      primaryCode: item.voucherNo,
                                      dateText: item.date,
                                      statusText: item.status,
                                      statusColor: isPositive
                                          ? ColorManager.dashboardGreen
                                          : const Color(0xFFD97706),
                                      title: item.partyName,
                                      subtitle:
                                          '${item.section} • Inv: ${item.invoiceNo}',
                                      amountLabel: 'TDS Amount (₹)',
                                      amountValue: formatInr(item.tdsAmount),
                                      amountColor: ColorManager.dashboardGreenDark,
                                      showQuickActions: true,
                                      onShareTap: () => context.showSnackBar(
                                        'Exported TDS certificate (${item.voucherNo}) for ${item.partyName}',
                                      ),
                                      expandedFields: [
                                        CardMetaField(
                                            label: 'Date', value: item.date),
                                        CardMetaField(
                                            label: 'Voucher No',
                                            value: item.voucherNo),
                                        CardMetaField(
                                            label: 'Branch', value: item.branch),
                                        CardMetaField(
                                            label: 'Invoice No',
                                            value: item.invoiceNo),
                                        CardMetaField(
                                            label: 'PAN', value: item.pan),
                                        CardMetaField(
                                            label: 'Section', value: item.section),
                                        CardMetaField(
                                          label: 'Base Amount (₹)',
                                          value: formatInr(item.baseAmount),
                                        ),
                                        CardMetaField(
                                          label: 'Rate %',
                                          value: '${item.ratePercent}%',
                                        ),
                                        CardMetaField(
                                          label: 'TDS Amount (₹)',
                                          value: formatInr(item.tdsAmount),
                                          isBold: true,
                                          valueColor: ColorManager.dashboardGreenDark,
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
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
