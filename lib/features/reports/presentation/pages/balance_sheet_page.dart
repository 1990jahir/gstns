import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';

/// Dashboard-inspired Balance Sheet Financial Statement Page with Forest Green header,
/// overlapping balance summary card, and staggered animated schedule cards.
class BalanceSheetPage extends StatelessWidget {
  const BalanceSheetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_balance_sheet',
        onPressed: () => context.showSnackBar('Downloading Balance Sheet PDF...'),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.download_rounded, color: Colors.white),
        label: const Text(
          'Export PDF',
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontFamily: 'Inter'),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.balanceSheetTitle,
            subtitle: 'As on 31 October 2026 • Balanced',
            bottomPadding: 14,
            secondaryActionIcon: Icons.download_rounded,
            secondaryActionTooltip: 'Download Balance Sheet PDF',
            onSecondaryActionTap: () => context.showSnackBar('Downloading Balance Sheet PDF...'),
            onRefreshTap: () => context.showSnackBar('Refreshing Balance Sheet...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Balance sheet refreshed');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Statement of Affairs',
                        heroValue: '₹ 1,48,50,000.00',
                        heroSuffix: 'Assets = Liabilities',
                        badgeText: 'Balanced',
                        leftTitle: 'Total Assets',
                        leftValue: '₹ 1,48,50,000.00',
                        leftColor: ColorManager.primaryGreen,
                        leftRatio: 1.0,
                        rightTitle: 'Equity & Liabilities',
                        rightValue: '₹ 1,48,50,000.00',
                        rightColor: Colors.blue,
                        rightRatio: 1.0,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        AnimatedListItem(
                          index: 0,
                          child: _buildScheduleCard(
                            title: 'ASSETS',
                            color: ColorManager.primaryGreen,
                            items: [
                              {'name': 'Fixed Assets (Plant & Machinery, Computers)', 'amount': '₹ 45,20,000.00'},
                              {'name': 'Current Assets (Closing Stock / Inventory)', 'amount': '₹ 38,50,455.00'},
                              {'name': 'Sundry Debtors (Customer Receivables)', 'amount': '₹ 4,25,000.00'},
                              {'name': 'Bank Liquidity & Cash in Hand', 'amount': '₹ 60,54,545.00'},
                            ],
                            total: '₹ 1,48,50,000.00',
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(height: 16),
                        AnimatedListItem(
                          index: 1,
                          child: _buildScheduleCard(
                            title: 'EQUITY & LIABILITIES',
                            color: Colors.blue,
                            items: [
                              {'name': 'Capital Account (Owner’s Equity)', 'amount': '₹ 80,00,000.00'},
                              {'name': 'Retained Earnings & Reserves', 'amount': '₹ 42,15,000.00'},
                              {'name': 'Sundry Creditors (Vendor Payables)', 'amount': '₹ 5,17,000.00'},
                              {'name': 'Duties & Taxes (GST Payable to Govt)', 'amount': '₹ 34,130.00'},
                              {'name': 'Short-Term Provisions & Expenses Payable', 'amount': '₹ 20,83,870.00'},
                            ],
                            total: '₹ 1,48,50,000.00',
                            isDark: isDark,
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

  Widget _buildScheduleCard({
    required String title,
    required Color color,
    required List<Map<String, String>> items,
    required String total,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 0.5,
                  fontFamily: 'Inter',
                ),
              ),
              Text(
                total,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          ...items.map((it) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      it['name']!,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF4B5563),
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  Text(
                    it['amount']!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
