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
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/global_filter_bottom_sheet.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../../../../core/widgets/web_empty_state.dart';
import '../providers/customer_provider.dart';
import '../widgets/customer_card.dart';

/// Dashboard-inspired Manage Customers Page featuring Forest Green header, overlapping KPI summary,
/// GlobalFilterBottomSheet search, staggered card animations, and 100% web field parity.
class CustomersPage extends ConsumerStatefulWidget {
  const CustomersPage({super.key});

  @override
  ConsumerState<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends ConsumerState<CustomersPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(customerNotifierProvider.notifier).refreshCustomers(),
    );
  }

  void _openFilterSheet(BuildContext context) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Customers',
      hintText: 'Search by customer name, GSTIN, mobile...',
      initialQuery: ref.read(customerSearchQueryProvider),
      searchByOptions: const ['Customer Name', 'GSTIN', 'Mobile'],
      selectedSearchBy: ref.read(customerSearchByProvider),
      onSearchByChanged: (v) => ref.read(customerSearchByProvider.notifier).state = v,
      statusOptions: const ['All', 'B2B', 'B2C'],
      selectedStatus: ref.read(customerTypeFilterProvider),
      onStatusChanged: (v) => ref.read(customerTypeFilterProvider.notifier).state = v,
      startDate: ref.read(customerStartDateProvider),
      endDate: ref.read(customerEndDateProvider),
      onStartDateChanged: (v) => ref.read(customerStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(customerEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(customerEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(customerEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(customerSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(customerSearchQueryProvider.notifier).state = '';
        ref.read(customerTypeFilterProvider.notifier).state = 'All';
        ref.read(customerStartDateProvider.notifier).state = '';
        ref.read(customerEndDateProvider.notifier).state = '';
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final customerState = ref.watch(customerNotifierProvider);
    final customers = ref.watch(filteredCustomersProvider);
    final selectedType = ref.watch(customerTypeFilterProvider);
    final query = ref.watch(customerSearchQueryProvider);
    final hasActiveFilters = query.isNotEmpty || selectedType != 'All';

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_customers',
        onPressed: () => context.push(AppRouter.addCustomer),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.addCustomer,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.manageCustomers,
            subtitle: '${customers.length} Active Parties • B2B & B2C',
            hasActiveFilters: hasActiveFilters,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context),
            onRefreshTap: () async {
              await ref.read(customerNotifierProvider.notifier).refreshCustomers();
              if (!context.mounted) return;
              final st = ref.read(customerNotifierProvider);
              context.showSnackBar(
                st.errorMessage ?? st.statusMessage ?? 'Customers refreshed',
                isError: st.errorMessage != null,
              );
            },
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await ref.read(customerNotifierProvider.notifier).refreshCustomers();
                if (!context.mounted) return;
                final st = ref.read(customerNotifierProvider);
                context.showSnackBar(
                  st.errorMessage ?? st.statusMessage ?? 'Customers directory refreshed',
                  isError: st.errorMessage != null,
                );
              },
              child: customerState.isLoading
                  ? const ListingSkeletonSlivers()
                  : CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Customer Receivables',
                        heroValue: '₹ 1,55,000.00',
                        heroSuffix: '${customers.length} customers',
                        badgeText: 'Active Directory',
                        leftTitle: 'B2B Registered',
                        leftValue: '2 Parties',
                        leftColor: Colors.blue,
                        leftRatio: 0.67,
                        rightTitle: 'B2C Retail',
                        rightValue: '1 Party',
                        rightColor: Colors.purple,
                        rightRatio: 0.33,
                        filterChips: const ['All', 'B2B', 'B2C'],
                        selectedChip: selectedType,
                        onChipSelected: (val) => ref.read(customerTypeFilterProvider.notifier).state = val,
                      ),
                    ),
                  ),
                  if (customers.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: WebEmptyState(
                        onResetFilters: hasActiveFilters
                            ? () {
                                ref.read(customerSearchQueryProvider.notifier).state = '';
                                ref.read(customerTypeFilterProvider.notifier).state = 'All';
                              }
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
                            child: CustomerCard(customer: customers[index]),
                          ),
                          childCount: customers.length,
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
