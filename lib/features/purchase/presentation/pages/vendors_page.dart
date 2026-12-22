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
import '../providers/purchase_provider.dart';
import '../widgets/vendor_card.dart';

/// Dashboard-inspired Manage Vendors Page with Forest Green header, overlapping KPI summary,
/// GlobalFilterBottomSheet search, staggered card animations, and 100% web field parity.
class VendorsPage extends ConsumerStatefulWidget {
  const VendorsPage({super.key});

  @override
  ConsumerState<VendorsPage> createState() => _VendorsPageState();
}

class _VendorsPageState extends ConsumerState<VendorsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(vendorNotifierProvider.notifier).refreshVendors(),
    );
  }

  void _openFilterSheet(BuildContext context) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Vendors',
      hintText: 'Search by vendor name, GSTIN, phone...',
      initialQuery: ref.read(vendorSearchQueryProvider),
      searchByOptions: const ['Vendor Name', 'GSTIN', 'Phone'],
      selectedSearchBy: ref.read(vendorSearchByProvider),
      onSearchByChanged: (v) => ref.read(vendorSearchByProvider.notifier).state = v,
      startDate: ref.read(vendorStartDateProvider),
      endDate: ref.read(vendorEndDateProvider),
      onStartDateChanged: (v) => ref.read(vendorStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(vendorEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(vendorEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(vendorEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(vendorSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(vendorSearchQueryProvider.notifier).state = '';
        ref.read(vendorStartDateProvider.notifier).state = '';
        ref.read(vendorEndDateProvider.notifier).state = '';
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final vendorState = ref.watch(vendorNotifierProvider);
    final vendors = ref.watch(filteredVendorsProvider);
    final query = ref.watch(vendorSearchQueryProvider);

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_vendors',
        onPressed: () => context.push(AppRouter.addVendor),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.addVendor,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.manageVendors,
            subtitle: '${vendors.length} Active Suppliers • GST Verified',
            hasActiveFilters: query.isNotEmpty,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context),
            onRefreshTap: () async {
              await ref.read(vendorNotifierProvider.notifier).refreshVendors();
              if (!context.mounted) return;
              final st = ref.read(vendorNotifierProvider);
              context.showSnackBar(
                st.errorMessage ?? st.statusMessage ?? 'Vendors directory refreshed',
                isError: st.errorMessage != null,
              );
            },
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await ref.read(vendorNotifierProvider.notifier).refreshVendors();
                if (!context.mounted) return;
                final st = ref.read(vendorNotifierProvider);
                context.showSnackBar(
                  st.errorMessage ?? st.statusMessage ?? 'Vendors directory refreshed',
                  isError: st.errorMessage != null,
                );
              },
              child: vendorState.isLoading
                  ? const ListingSkeletonSlivers()
                  : CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Vendor Payables',
                        heroValue: '₹ 5,17,000.00',
                        heroSuffix: '${vendors.length} suppliers',
                        badgeText: 'All GST Registered',
                        leftTitle: 'Maharashtra Suppliers',
                        leftValue: '2 Vendors',
                        leftColor: ColorManager.primaryGreen,
                        leftRatio: 0.67,
                        rightTitle: 'Interstate (IGST)',
                        rightValue: '1 Vendor',
                        rightColor: Colors.blue,
                        rightRatio: 0.33,
                      ),
                    ),
                  ),
                  if (vendors.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: WebEmptyState(
                        onResetFilters: query.isNotEmpty
                            ? () => ref.read(vendorSearchQueryProvider.notifier).state = ''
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
                            child: VendorCard(vendor: vendors[index]),
                          ),
                          childCount: vendors.length,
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
