import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';

/// TDS Report Screen for the Reports -> `- TDS Report` web menu item.
class TdsReportPage extends StatelessWidget {
  const TdsReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const entries = [
      (
        slNo: 1,
        section: '194C - Contractors',
        deductee: 'DEBNATH COMPANY',
        pan: 'AAACD1920P',
        date: '20/11/2026',
        amount: '₹ 1,85,000.00',
        tdsAmount: '₹ 3,700.00',
        status: 'Deposited',
      ),
      (
        slNo: 2,
        section: '194J - Professional Fees',
        deductee: 'KAPOOR ASSOCIATES',
        pan: 'AABCK4421M',
        date: '13/11/2026',
        amount: '₹ 95,000.00',
        tdsAmount: '₹ 9,500.00',
        status: 'Pending Challan',
      ),
      (
        slNo: 3,
        section: '194H - Commission',
        deductee: 'MR. AMIT JOSHI',
        pan: 'BCEPJ8812K',
        date: '28/10/2026',
        amount: '₹ 42,000.00',
        tdsAmount: '₹ 2,100.00',
        status: 'Deposited',
      ),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      body: Column(
        children: [
          ModulePageHeader(
            title: 'TDS Report',
            subtitle: 'Form 26Q / 24Q Deduction Summary • FY 2026-27',
            bottomPadding: 14,
            onRefreshTap: () =>
                context.showSnackBar('TDS deduction register synced'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.dashboardGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 450));
                if (!context.mounted) return;
                context.showSnackBar('TDS report refreshed');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                slivers: [
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Total TDS Deducted',
                        heroValue: '₹ 15,300.00',
                        heroSuffix: '3 entries',
                        badgeText: 'Q3 FY 2026-27',
                        leftTitle: 'Deposited',
                        leftValue: '₹ 5,800.00',
                        leftColor: ColorManager.dashboardGreen,
                        leftRatio: 0.38,
                        rightTitle: 'Pending Deposit',
                        rightValue: '₹ 9,500.00',
                        rightColor: Color(0xFFEA580C),
                        rightRatio: 0.62,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 30),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = entries[index];
                          final deposited = item.status == 'Deposited';
                          return AnimatedListItem(
                            index: index,
                            child: ExpandableFintechCard(
                              slNo: item.slNo,
                              primaryCode: item.section,
                              dateText: item.date,
                              statusText: item.status,
                              statusColor: deposited
                                  ? ColorManager.dashboardGreen
                                  : const Color(0xFFD97706),
                              title: item.deductee,
                              subtitle: 'PAN: ${item.pan} • Gross ${item.amount}',
                              amountLabel: 'TDS Amount',
                              amountValue: item.tdsAmount,
                              amountColor: ColorManager.dashboardGreenDark,
                              showQuickActions: true,
                              onShareTap: () => context.showSnackBar(
                                  'Exported TDS certificate for ${item.deductee}'),
                              expandedFields: [
                                CardMetaField(
                                    label: 'Section', value: item.section),
                                CardMetaField(label: 'PAN', value: item.pan),
                                CardMetaField(
                                    label: 'Payment Date', value: item.date),
                                CardMetaField(
                                    label: 'Gross Paid', value: item.amount),
                                CardMetaField(
                                  label: 'TDS Deducted',
                                  value: item.tdsAmount,
                                  isBold: true,
                                  valueColor: ColorManager.dashboardGreenDark,
                                ),
                              ],
                            ),
                          );
                        },
                        childCount: entries.length,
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
