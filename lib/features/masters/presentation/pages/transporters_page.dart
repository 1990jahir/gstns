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
import '../providers/masters_provider.dart';
import '../widgets/transporter_card.dart';

/// Dashboard-inspired Transporters Directory Page with Forest Green header, overlapping summary card,
/// GlobalFilterBottomSheet search, staggered card animations, and 100% web field parity.
class TransportersPage extends ConsumerWidget {
  const TransportersPage({super.key});

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Transporters',
      hintText: 'Search by name, TRANSIN ID, phone...',
      initialQuery: ref.read(transporterSearchQueryProvider),
      searchByOptions: const ['Transporter Name', 'Transporter ID', 'Phone'],
      selectedSearchBy: ref.read(transporterSearchByProvider),
      onSearchByChanged: (v) => ref.read(transporterSearchByProvider.notifier).state = v,
      startDate: ref.read(transporterStartDateProvider),
      endDate: ref.read(transporterEndDateProvider),
      onStartDateChanged: (v) => ref.read(transporterStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(transporterEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(transporterEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(transporterEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(transporterSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(transporterSearchQueryProvider.notifier).state = '';
        ref.read(transporterStartDateProvider.notifier).state = '';
        ref.read(transporterEndDateProvider.notifier).state = '';
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final transporters = ref.watch(filteredTransportersProvider);
    final query = ref.watch(transporterSearchQueryProvider);

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_transporters',
        onPressed: () => context.push(AppRouter.addTransporter),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.addTransporter,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.transporters,
            subtitle: '${transporters.length} Logistics Partners • E-Way Enabled',
            hasActiveFilters: query.isNotEmpty,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context, ref),
            onRefreshTap: () => context.showSnackBar('Refreshing transporters...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Transporters directory refreshed');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Logistics & Fleet Overview',
                        heroValue: '22 Vehicles',
                        heroSuffix: '${transporters.length} partners',
                        badgeText: 'NIC Verified',
                        leftTitle: 'Heavy Trucks',
                        leftValue: '14 Active',
                        leftColor: ColorManager.primaryGreen,
                        leftRatio: 0.64,
                        rightTitle: 'Interstate Trailers',
                        rightValue: '8 Active',
                        rightColor: Colors.blue,
                        rightRatio: 0.36,
                      ),
                    ),
                  ),
                  if (transporters.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: WebEmptyState(
                        onResetFilters: query.isNotEmpty
                            ? () => ref.read(transporterSearchQueryProvider.notifier).state = ''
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
                            child: TransporterCard(transporter: transporters[index]),
                          ),
                          childCount: transporters.length,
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
