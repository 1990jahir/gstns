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
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../../../../core/widgets/web_empty_state.dart';
import '../providers/banking_provider.dart';
import '../widgets/bank_account_card.dart';

/// Dashboard-inspired Bank Accounts Overview Page with Forest Green header,
/// overlapping liquidity KPI card, staggered animated account cards, and FAB.
class BankAccountsPage extends ConsumerWidget {
  const BankAccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accounts = ref.watch(bankAccountsProvider);

    return Scaffold(
      backgroundColor: isDark
          ? ColorManager.darkBackgroundApp
          : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_bank_accounts',
        onPressed: () => context.push(AppRouter.addBankAccount),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_card_rounded, color: Colors.white),
        label: Text(
          StringManager.addBankAccount,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.bankAccounts,
            subtitle:
                '${accounts.length} Active Treasury Accounts • Reconciled',
            bottomPadding: 14,
            onRefreshTap: () =>
                context.showSnackBar('Refreshing treasury accounts...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Treasury balances synced');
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
                        label: 'Combined Bank Liquidity',
                        heroValue: '₹ 60,54,545.00',
                        heroSuffix: '${accounts.length} accounts active',
                        badgeText: 'Live Treasury',
                        leftTitle: 'Current / Escrow',
                        leftValue: '₹ 43,74,295.00',
                        leftColor: ColorManager.primaryGreen,
                        leftRatio: 0.72,
                        rightTitle: 'OD Credit Facility',
                        rightValue: '₹ 16,80,250.00',
                        rightColor: Colors.blue,
                        rightRatio: 0.28,
                      ),
                    ),
                  ),
                  if (accounts.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: WebEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => AnimatedListItem(
                            index: index,
                            child: AnimatedPressScale(
                              child: BankAccountCard(account: accounts[index]),
                            ),
                          ),
                          childCount: accounts.length,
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
