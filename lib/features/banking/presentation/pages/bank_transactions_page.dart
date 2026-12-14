import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/global_filter_bottom_sheet.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../../../../core/widgets/web_empty_state.dart';
import '../providers/banking_provider.dart';
import '../widgets/bank_transaction_tile.dart';

/// Dashboard-inspired Bank Transactions Page with Forest Green header, overlapping KPI summary,
/// GlobalFilterBottomSheet search, staggered card animations, and 100% web field parity.
class BankTransactionsPage extends ConsumerWidget {
  const BankTransactionsPage({super.key});

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Transactions',
      hintText: 'Search by ref/UTR, party, account...',
      initialQuery: ref.read(transactionSearchQueryProvider),
      searchByOptions: const ['Ref / No.', 'Account', 'Party'],
      selectedSearchBy: ref.read(transactionSearchByProvider),
      onSearchByChanged: (v) => ref.read(transactionSearchByProvider.notifier).state = v,
      startDate: ref.read(transactionStartDateProvider),
      endDate: ref.read(transactionEndDateProvider),
      onStartDateChanged: (v) => ref.read(transactionStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(transactionEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(transactionEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(transactionEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(transactionSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(transactionSearchQueryProvider.notifier).state = '';
        ref.read(transactionStartDateProvider.notifier).state = '';
        ref.read(transactionEndDateProvider.notifier).state = '';
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final transactions = ref.watch(filteredTransactionsProvider);
    final query = ref.watch(transactionSearchQueryProvider);

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_bank_transactions',
        onPressed: () => context.push(AppRouter.recordPayment),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.recordPayment,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.bankTransactions,
            subtitle: '${transactions.length} Statement Entries • Reconciled',
            hasActiveFilters: query.isNotEmpty,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context, ref),
            onRefreshTap: () => context.showSnackBar('Refreshing bank passbook...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Bank passbook synced');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Cash Flow Movement',
                        heroValue: '+ ₹ 71,050.00',
                        heroSuffix: 'Net inflow',
                        badgeText: 'All Matched',
                        leftTitle: 'Total Credits (In)',
                        leftValue: '₹ 1,68,500.00',
                        leftColor: ColorManager.primaryGreen,
                        leftRatio: 0.72,
                        rightTitle: 'Total Debits (Out)',
                        rightValue: '₹ 97,450.00',
                        rightColor: const Color(0xFFEA580C),
                        rightRatio: 0.42,
                      ),
                    ),
                  ),
                  if (transactions.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: WebEmptyState(
                        onResetFilters: query.isNotEmpty
                            ? () => ref.read(transactionSearchQueryProvider.notifier).state = ''
                            : null,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => AnimatedListItem(
                            index: index,
                            child: BankTransactionTile(transaction: transactions[index]),
                          ),
                          childCount: transactions.length,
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
