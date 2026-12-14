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
import '../providers/invoice_provider.dart';
import '../widgets/delivery_challan_card.dart';

/// Dashboard-inspired Delivery Challans Page with Forest Green header, overlapping KPI summary,
/// bottom-sheet search & filter, staggered animations, and 100% web field parity.
class DeliveryChallansPage extends ConsumerWidget {
  const DeliveryChallansPage({super.key});

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Challans',
      hintText: 'Search by challan no, consignee, vehicle...',
      initialQuery: ref.read(challanSearchQueryProvider),
      searchByOptions: const ['Challan No.', 'Consignee', 'Vehicle No.'],
      selectedSearchBy: ref.read(challanSearchByProvider),
      onSearchByChanged: (v) => ref.read(challanSearchByProvider.notifier).state = v,
      startDate: ref.read(challanStartDateProvider),
      endDate: ref.read(challanEndDateProvider),
      onStartDateChanged: (v) => ref.read(challanStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(challanEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(challanEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(challanEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(challanSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(challanSearchQueryProvider.notifier).state = '';
        ref.read(challanStartDateProvider.notifier).state = '';
        ref.read(challanEndDateProvider.notifier).state = '';
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final challans = ref.watch(filteredDeliveryChallansProvider);
    final query = ref.watch(challanSearchQueryProvider);

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_delivery_challans',
        onPressed: () => context.push(AppRouter.createDeliveryChallan),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.createDeliveryChallan,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.deliveryChallans,
            subtitle: '${challans.length} Active Challans • Goods Movement',
            hasActiveFilters: query.isNotEmpty,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context, ref),
            onRefreshTap: () => context.showSnackBar('Refreshing delivery challans...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Delivery challans refreshed');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Challan Dispatch Value',
                        heroValue: '₹ 5,25,000.00',
                        heroSuffix: '${challans.length} challans',
                        badgeText: 'E-Way Linked',
                        leftTitle: 'In Transit',
                        leftValue: '₹ 3,45,000.00',
                        leftColor: Colors.blue,
                        leftRatio: 0.66,
                        rightTitle: 'Delivered',
                        rightValue: '₹ 1,80,000.00',
                        rightColor: ColorManager.primaryGreen,
                        rightRatio: 0.34,
                      ),
                    ),
                  ),
                  if (challans.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: WebEmptyState(
                        onResetFilters: query.isNotEmpty
                            ? () => ref.read(challanSearchQueryProvider.notifier).state = ''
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
                            child: DeliveryChallanCard(challan: challans[index]),
                          ),
                          childCount: challans.length,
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
