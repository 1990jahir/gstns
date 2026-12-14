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
import '../providers/banking_provider.dart';
import '../widgets/income_card.dart';

/// Dashboard-inspired Indirect & Other Income Ledger Page connected to Riverpod.
class IncomePage extends ConsumerWidget {
  const IncomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final incomes = ref.watch(incomeListProvider);

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_income',
        onPressed: () => context.push(AppRouter.addIncome),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.addIncome,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.income,
            subtitle: '${incomes.length} Indirect Income Entries • FY 2026-27',
            bottomPadding: 14,
            onRefreshTap: () => context.showSnackBar('Refreshing income ledger...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Income ledger refreshed');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Other Income Summary',
                        heroValue: '₹ 93,250.00',
                        heroSuffix: '${incomes.length} receipts',
                        badgeText: 'Indirect Income',
                        leftTitle: 'Consultancy Fees',
                        leftValue: '₹ 75,000.00',
                        leftColor: ColorManager.primaryGreen,
                        leftRatio: 0.80,
                        rightTitle: 'FD Interest',
                        rightValue: '₹ 18,250.00',
                        rightColor: Colors.blue,
                        rightRatio: 0.20,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => AnimatedListItem(
                          index: index,
                          child: IncomeCard(income: incomes[index]),
                        ),
                        childCount: incomes.length,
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
