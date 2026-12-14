import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/global_filter_bottom_sheet.dart';
import '../../../../core/widgets/global_loader.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../providers/reports_provider.dart';
import '../widgets/report_section_card.dart';

/// Dashboard-inspired Trading, Profit & Loss Reports Page with Forest Green header,
/// overlapping summary card, bottom-sheet date range filter, and staggered animated report cards.
class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  String _startDate = StringManager.defaultStartDate;
  String _endDate = StringManager.defaultEndDate;

  void _onDownloadReport() {
    GlobalLoader.show(context, message: StringManager.downloadingPdfReport);
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      GlobalLoader.hide(context);
      context.showSnackBar(StringManager.reportDownloadedSuccessfully);
    });
  }

  void _openDateFilterSheet() {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Filter P&L Period',
      hintText: 'Filter particulars...',
      startDate: _startDate,
      endDate: _endDate,
      onStartDateChanged: (val) => setState(() => _startDate = val),
      onEndDateChanged: (val) => setState(() => _endDate = val),
      onApply: () {
        ref
            .read(reportsNotifierProvider.notifier)
            .setDateRange(_startDate, _endDate);
        context.showSnackBar(StringManager.reportFilteredSuccessfully);
      },
      onReset: () {
        setState(() {
          _startDate = StringManager.defaultStartDate;
          _endDate = StringManager.defaultEndDate;
        });
        ref
            .read(reportsNotifierProvider.notifier)
            .setDateRange(_startDate, _endDate);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? ColorManager.darkBackgroundApp
          : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_reports',
        onPressed: _onDownloadReport,
        backgroundColor: ColorManager.primaryGreen,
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
            subtitle: 'Period: $_startDate – $_endDate',
            bottomPadding: 14,
            onSearchTap: _openDateFilterSheet,
            secondaryActionIcon: Icons.download_rounded,
            secondaryActionTooltip: StringManager.downloadReportBtn,
            onSecondaryActionTap: _onDownloadReport,
            onRefreshTap: () =>
                context.showSnackBar('Refreshing P&L report...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Profit & Loss statement refreshed');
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
                        label: 'Trading & Net Profit Overview',
                        heroValue: '₹ 0.00',
                        heroSuffix: 'Net Profit / Loss',
                        badgeText: '$_startDate – $_endDate',
                        leftTitle: 'Credit Side (Sales)',
                        leftValue: '₹ 0.00',
                        leftColor: ColorManager.primaryGreen,
                        leftRatio: 0.5,
                        rightTitle: 'Debit Side (Purchase)',
                        rightValue: '₹ 0.00',
                        rightColor: const Color(0xFFEA580C),
                        rightRatio: 0.5,
                      ),
                    ),
                  ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  AnimatedListItem(
                    index: 0,
                    child: ReportSectionCard(
                      title: StringManager.debitSideTitle,
                      isDark: isDark,
                      items: [
                        ReportItemModel(
                          StringManager.openingStockItem,
                          StringManager.defaultAmountZero,
                        ),
                        ReportItemModel(
                          StringManager.purchaseAccountsItem,
                          StringManager.defaultAmountZero,
                          subItems: [
                            ReportItemModel(
                              StringManager.registeredPurchaseItem,
                              StringManager.defaultAmountZero,
                            ),
                            ReportItemModel(
                              StringManager.unregisteredPurchaseItem,
                              StringManager.defaultAmountZero,
                            ),
                            ReportItemModel(
                              StringManager.lessDebitNoteItem,
                              StringManager.defaultAmountZero,
                            ),
                          ],
                        ),
                        ReportItemModel(
                          StringManager.directIncomesItem,
                          StringManager.defaultAmountZero,
                        ),
                        ReportItemModel(
                          StringManager.directExpensesItem,
                          StringManager.defaultAmountZero,
                        ),
                        ReportItemModel(
                          StringManager.grossProfitCoItem,
                          StringManager.defaultAmountZero,
                        ),
                      ],
                      total: StringManager.defaultAmountZero,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedListItem(
                    index: 1,
                    child: ReportSectionCard(
                      title: StringManager.creditSideTitle,
                      isDark: isDark,
                      items: [
                        ReportItemModel(
                          StringManager.salesAccountsItem,
                          StringManager.defaultAmountZero,
                          subItems: [
                            ReportItemModel(
                              StringManager.registeredSalesItem,
                              StringManager.defaultAmountZero,
                            ),
                            ReportItemModel(
                              StringManager.unregisteredSalesItem,
                              StringManager.defaultAmountZero,
                            ),
                            ReportItemModel(
                              StringManager.lessCreditNoteItem,
                              StringManager.defaultAmountZero,
                            ),
                          ],
                        ),
                        ReportItemModel(
                          StringManager.closingStockItem,
                          StringManager.defaultAmountZero,
                        ),
                      ],
                      total: StringManager.defaultAmountZero,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedListItem(
                    index: 2,
                    child: ReportSectionCard(
                      title: StringManager.indirectAccountsTitle,
                      isDark: isDark,
                      items: [
                        ReportItemModel(
                          StringManager.indirectExpensesItem,
                          StringManager.defaultAmountZero,
                        ),
                        ReportItemModel(
                          StringManager.indirectIncomesItem,
                          StringManager.defaultAmountZero,
                        ),
                      ],
                      total: StringManager.defaultAmountZero,
                    ),
                  ),
                ]),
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
