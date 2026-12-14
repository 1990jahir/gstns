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
import '../../../../core/widgets/animated_segmented_tabs.dart';
import '../../../../core/widgets/animated_tab_content.dart';
import '../../../../core/widgets/global_filter_bottom_sheet.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../../../../core/widgets/web_empty_state.dart';
import '../providers/banking_provider.dart';
import '../widgets/expense_card.dart';
import '../widgets/expense_category_card.dart';

/// Dashboard-inspired Manage Expenses Page with Forest Green header, overlapping KPI summary,
/// animated segmented tabs ([ Category | Item ]), GlobalFilterBottomSheet search, and 100% web field parity.
class ExpensesPage extends ConsumerWidget {
  const ExpensesPage({super.key});

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Expenses',
      hintText: 'Search by EXP no, party, category...',
      initialQuery: ref.read(expenseSearchQueryProvider),
      searchByOptions: const ['Expense No.', 'Party', 'Category'],
      selectedSearchBy: ref.read(expenseSearchByProvider),
      onSearchByChanged: (v) => ref.read(expenseSearchByProvider.notifier).state = v,
      startDate: ref.read(expenseStartDateProvider),
      endDate: ref.read(expenseEndDateProvider),
      onStartDateChanged: (v) => ref.read(expenseStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(expenseEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(expenseEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(expenseEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(expenseSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(expenseSearchQueryProvider.notifier).state = '';
        ref.read(expenseStartDateProvider.notifier).state = '';
        ref.read(expenseEndDateProvider.notifier).state = '';
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedTab = ref.watch(expenseSelectedTabProvider); // 0 = Category, 1 = Item
    final expenseItems = ref.watch(filteredExpensesProvider);
    final expenseCategories = ref.watch(filteredExpenseCategoriesProvider);
    final query = ref.watch(expenseSearchQueryProvider);
    final isItemTab = selectedTab == 1;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_expenses',
        onPressed: () {
          if (isItemTab) {
            context.push(AppRouter.addExpense);
          } else {
            context.push(AppRouter.addCategory);
          }
        },
        backgroundColor: ColorManager.primaryGreen,
        icon: Icon(isItemTab ? Icons.add_rounded : Icons.category_outlined, color: Colors.white),
        label: Text(
          isItemTab ? StringManager.chooseItem : StringManager.addCategory,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.manageExpenses,
            subtitle: isItemTab
                ? '${expenseItems.length} Expense Items • ITC & Payment Tracked'
                : '${expenseCategories.length} Expense Categories • Cost Heads',
            hasActiveFilters: query.isNotEmpty,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context, ref),
            onRefreshTap: () => context.showSnackBar('Refreshing expenses from server...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Expenses synced with server');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: Column(
                        children: [
                          ModuleSummaryCard(
                            label: 'Expense Outflow Summary',
                            heroValue: '₹ 2,43,500.00',
                            heroSuffix: '${expenseItems.length} entries',
                            badgeText: 'This Month',
                            leftTitle: 'GST Claimable (ITC)',
                            leftValue: '₹ 63,500.00',
                            leftColor: ColorManager.primaryGreen,
                            leftRatio: 0.26,
                            rightTitle: 'Payroll & Non-GST',
                            rightValue: '₹ 1,80,000.00',
                            rightColor: const Color(0xFFEA580C),
                            rightRatio: 0.74,
                          ),
                          const SizedBox(height: 12),
                          AnimatedSegmentedTabs(
                            selectedIndex: selectedTab,
                            onChanged: (idx) => ref.read(expenseSelectedTabProvider.notifier).state = idx,
                            tabs: [
                              SegmentedTabItem(
                                label: StringManager.categoryTab,
                                icon: Icons.category_outlined,
                                count: expenseCategories.length,
                              ),
                              SegmentedTabItem(
                                label: StringManager.itemTab,
                                icon: Icons.list_alt_rounded,
                                count: expenseItems.length,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: AnimatedTabContent(
                      tabIndex: selectedTab,
                      child: (isItemTab && expenseItems.isEmpty ||
                              !isItemTab && expenseCategories.isEmpty)
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: WebEmptyState(
                                onResetFilters: query.isNotEmpty
                                    ? () => ref
                                        .read(expenseSearchQueryProvider.notifier)
                                        .state = ''
                                    : null,
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                              itemCount: isItemTab
                                  ? expenseItems.length
                                  : expenseCategories.length,
                              itemBuilder: (context, index) => AnimatedListItem(
                                index: index,
                                child: isItemTab
                                    ? ExpenseCard(expense: expenseItems[index])
                                    : ExpenseCategoryCard(
                                        category: expenseCategories[index]),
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
