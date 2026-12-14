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
import '../providers/masters_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/item_card.dart';

/// Dashboard-inspired Manage Items Page with Forest Green header, overlapping KPI summary,
/// animated segmented tabs ([ Category | Item ]), bottom-sheet search, and FAB.
class ItemsPage extends ConsumerWidget {
  const ItemsPage({super.key});

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Inventory',
      hintText: 'Search by item name, HSN, SKU...',
      initialQuery: ref.read(itemSearchQueryProvider),
      searchByOptions: const ['Item Name', 'HSN/SAC', 'SKU'],
      selectedSearchBy: ref.read(itemSearchByProvider),
      onSearchByChanged: (v) => ref.read(itemSearchByProvider.notifier).state = v,
      startDate: ref.read(itemStartDateProvider),
      endDate: ref.read(itemEndDateProvider),
      onStartDateChanged: (v) => ref.read(itemStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(itemEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(itemEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(itemEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(itemSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(itemSearchQueryProvider.notifier).state = '';
        ref.read(itemStartDateProvider.notifier).state = '';
        ref.read(itemEndDateProvider.notifier).state = '';
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedTab = ref.watch(itemSelectedTabProvider); // 0 = Category, 1 = Item
    final items = ref.watch(filteredItemsProvider);
    final categories = ref.watch(filteredCategoriesProvider);
    final query = ref.watch(itemSearchQueryProvider);
    final isItemTab = selectedTab == 1;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_items',
        onPressed: () {
          if (isItemTab) {
            context.push(AppRouter.addItem);
          } else {
            context.push(AppRouter.addCategory);
          }
        },
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          isItemTab ? StringManager.addItem : StringManager.addCategory,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.manageItems,
            subtitle: isItemTab
                ? '${items.length} Inventory Items • HSN/SAC Mapped'
                : '${categories.length} Item Categories • Stock Groups',
            hasActiveFilters: query.isNotEmpty,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context, ref),
            onRefreshTap: () => context.showSnackBar('Refreshing inventory items...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Inventory catalog refreshed');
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
                            label: 'Stock Valuation Overview',
                            heroValue: '₹ 3,89,620.00',
                            heroSuffix: '${items.length} SKUs tracked',
                            badgeText: 'Inventory Live',
                            leftTitle: 'In Stock SKUs',
                            leftValue: '1 Item',
                            leftColor: ColorManager.primaryGreen,
                            leftRatio: 0.45,
                            rightTitle: 'Low / Out of Stock',
                            rightValue: '2 Items',
                            rightColor: const Color(0xFFEA580C),
                            rightRatio: 0.65,
                          ),
                          const SizedBox(height: 12),
                          AnimatedSegmentedTabs(
                            selectedIndex: selectedTab,
                            onChanged: (idx) => ref.read(itemSelectedTabProvider.notifier).state = idx,
                            tabs: [
                              SegmentedTabItem(
                                label: StringManager.categoryTab,
                                icon: Icons.category_outlined,
                                count: categories.length,
                              ),
                              SegmentedTabItem(
                                label: StringManager.itemTab,
                                icon: Icons.inventory_2_outlined,
                                count: items.length,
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
                      child: (isItemTab && items.isEmpty ||
                              !isItemTab && categories.isEmpty)
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: WebEmptyState(
                                onResetFilters: query.isNotEmpty
                                    ? () => ref
                                        .read(itemSearchQueryProvider.notifier)
                                        .state = ''
                                    : null,
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                              itemCount:
                                  isItemTab ? items.length : categories.length,
                              itemBuilder: (context, index) => AnimatedListItem(
                                index: index,
                                child: isItemTab
                                    ? ItemCard(item: items[index])
                                    : CategoryCard(category: categories[index]),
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
