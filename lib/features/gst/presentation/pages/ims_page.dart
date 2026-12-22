import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/animated_tab_content.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/web_empty_state.dart';
import '../../data/models/gst_inward_models.dart';
import '../providers/gst_inward_provider.dart';
import '../widgets/gst_document_card.dart';
import '../widgets/gst_workflow_widgets.dart';
import '../widgets/gstr1_context_bar.dart';

/// Manage IMS (Invoice Management System) Screen with Inward/Outward tabs,
/// Types, 8 Headings carousel, live Accept/Reject/Pending/No Action/Total counts,
/// Compute GSTR-2B, CSV export, and selectable Invoice cards.
class ImsPage extends ConsumerStatefulWidget {
  const ImsPage({super.key});

  @override
  ConsumerState<ImsPage> createState() => _ImsPageState();
}

class _ImsPageState extends ConsumerState<ImsPage> {
  bool _showSearchBar = false;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(imsProvider);
    final notifier = ref.read(imsProvider.notifier);
    final items = state.filteredItems;
    final isInward = state.selectedTab == 0;
    final allSelected =
        items.isNotEmpty && items.every((e) => state.selectedIds.contains(e.id));

    final hasFilters = state.selectedSupplierGstin != 'All GSTINs' ||
        state.selectedSupplierName != 'All Suppliers' ||
        state.searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      body: Column(
        children: [
          ModulePageHeader(
            title: 'Manage IMS',
            subtitle: '${state.selectedPeriod} • ${isInward ? "Inward" : "Outward"} Supplies',
            bottomPadding: 14,
            hasActiveFilters: hasFilters || _showSearchBar,
            onSearchTap: () => setState(() => _showSearchBar = !_showSearchBar),
            onRefreshTap: () async {
              await notifier.downloadFromGstn();
              if (!context.mounted) return;
              context.showSnackBar('IMS dashboard refreshed for ${state.selectedPeriod}');
            },
          ),
          if (_showSearchBar)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: TextField(
                controller: _searchController,
                onChanged: notifier.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search supplier GSTIN, name or invoice no...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: state.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            notifier.setSearchQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark ? ColorManager.darkCard : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.dashboardGreen,
              onRefresh: () async {
                await notifier.downloadFromGstn();
                if (!context.mounted) return;
                context.showSnackBar('IMS data refreshed for ${state.selectedPeriod}');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  // Context Bar: Manage IMS of Company + Period of Return
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Gstr1ContextSelectors(
                        selectedCompany: state.selectedCompany,
                        selectedPeriod: state.selectedPeriod,
                        onCompanyChanged: notifier.setCompany,
                        onPeriodChanged: notifier.setPeriod,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  // 2 Tabs Carousel: 1. Inward Supplies | 2. Outward Supplies
                  SliverToBoxAdapter(
                    child: GstStepCarousel(
                      selectedIndex: state.selectedTab,
                      onChanged: notifier.setTab,
                      tabs: const [
                        GstStepTabItem(
                          index: 0,
                          numberPrefix: '1.',
                          label: 'Inward Supplies',
                          icon: Icons.south_west_rounded,
                        ),
                        GstStepTabItem(
                          index: 1,
                          numberPrefix: '2.',
                          label: 'Outward Supplies',
                          icon: Icons.north_east_rounded,
                        ),
                      ],
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  SliverToBoxAdapter(
                    child: AnimatedTabContent(
                      tabIndex: state.selectedTab,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Banner: Download Inward IMS Data From GSTN + Refresh + helper text
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: GstActionNoticeBanner(
                              title: isInward
                                  ? 'Inward IMS Data | ${state.selectedPeriod}'
                                  : 'Outward IMS Data | ${state.selectedPeriod}',
                              primaryButtonLabel: isInward
                                  ? 'Download Inward IMS Data From GSTN'
                                  : 'Download Outward IMS Data From GSTN',
                              isLoading: state.isDownloading,
                              onPrimaryTap: () async {
                                await notifier.downloadFromGstn();
                                if (!context.mounted) return;
                                context.showSnackBar(
                                  'Downloaded ${state.totalCount} IMS records from GSTN',
                                );
                              },
                              onRefreshTap: () async {
                                await notifier.downloadFromGstn();
                                if (!context.mounted) return;
                                context.showSnackBar('IMS dashboard refreshed');
                              },
                              noticeText: isInward
                                  ? 'Dashboard to view and act on Imports and Inward supplies reported by your supplier in IFF/GSTR-1/1A/5/6.'
                                  : 'View recipient Accept / Reject / Pending status on your outward supplies saved or filed in GSTR-1/1A/IFF.',
                            ),
                          ),
                          const SizedBox(height: 12),
                          // IMS Filter & Control Card: Types, Headings, Counts, Search & Filter, Filter Summary
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: GstFilterSummaryPanel(
                              typeOptions: kImsTypes,
                              selectedType: state.selectedType,
                              onTypeChanged: notifier.setType,
                              headingsOptions: kImsHeadings,
                              selectedHeading: state.selectedHeading,
                              onHeadingChanged: notifier.setHeading,
                              countsRow: _ImsCountsBar(
                                accept: state.acceptCount,
                                reject: state.rejectCount,
                                pending: state.pendingCount,
                                noAction: state.noActionCount,
                                total: state.totalCount,
                              ),
                              gstinOptions: state.availableSupplierGstins,
                              selectedGstin: state.selectedSupplierGstin,
                              onGstinChanged: notifier.setSupplierGstin,
                              nameOptions: state.availableSupplierNames,
                              selectedName: state.selectedSupplierName,
                              onNameChanged: notifier.setSupplierName,
                              summary: state.filterSummary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Show 20/50/100 Entries + Compute GSTR-2B + Download CSV + Select All
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: GstEntriesToolbar(
                              entriesLimit: state.entriesLimit,
                              onLimitChanged: notifier.setEntriesLimit,
                              allSelected: allSelected,
                              selectedCount: state.selectedIds.length,
                              onToggleSelectAll:
                                  items.isEmpty ? null : notifier.toggleSelectAll,
                              isComputingGstr2b: state.isComputingGstr2b,
                              onComputeGstr2b: () async {
                                await notifier.computeGstr2b();
                                if (!context.mounted) return;
                                context.showSnackBar(
                                  'GSTR-2B recomputed from ${state.acceptCount} accepted & ${state.pendingCount} pending IMS invoices',
                                );
                              },
                              onDownloadCsv: () => context.showSnackBar(
                                'Exporting ${items.length} IMS records to CSV...',
                              ),
                            ),
                          ),
                          if (state.selectedIds.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: ColorManager.dashboardGreen
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: ColorManager.dashboardGreen
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${state.selectedIds.length} selected:',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: ColorManager.dashboardGreenDark,
                                        ),
                                      ),
                                    ),
                                    _BulkPill(
                                      label: 'ACCEPT',
                                      color: ColorManager.primaryGreen,
                                      onTap: () {
                                        notifier
                                            .bulkSetAction(ImsActionStatus.accept);
                                        context.showSnackBar(
                                            'Marked selected invoices as Accepted');
                                      },
                                    ),
                                    const SizedBox(width: 6),
                                    _BulkPill(
                                      label: 'REJECT',
                                      color: const Color(0xFFDC2626),
                                      onTap: () {
                                        notifier
                                            .bulkSetAction(ImsActionStatus.reject);
                                        context.showSnackBar(
                                            'Marked selected invoices as Rejected');
                                      },
                                    ),
                                    const SizedBox(width: 6),
                                    _BulkPill(
                                      label: 'PENDING',
                                      color: const Color(0xFFD97706),
                                      onTap: () {
                                        notifier
                                            .bulkSetAction(ImsActionStatus.pending);
                                        context.showSnackBar(
                                            'Marked selected invoices as Pending');
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 12),
                          if (state.isDownloading)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                children: [
                                  SkeletonListCard(),
                                  SkeletonListCard(),
                                  SkeletonListCard(),
                                ],
                              ),
                            )
                          else if (items.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: WebEmptyState(
                                message: 'No record found.',
                                onResetFilters: () {
                                  _searchController.clear();
                                  notifier.resetFilters();
                                },
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: items.length,
                              itemBuilder: (context, idx) {
                                final item = items[idx];
                                return AnimatedListItem(
                                  index: idx,
                                  child: ImsDocumentCard(
                                    item: item,
                                    isSelected: state.selectedIds.contains(item.id),
                                    onToggleSelect: () =>
                                        notifier.toggleSelect(item.id),
                                    onActionSelected: (action) {
                                      notifier.setItemAction(item.id, action);
                                      context.showSnackBar(
                                        '${item.invoiceNumber} marked as ${action.label}',
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                            child: Text(
                              items.isEmpty
                                  ? 'Showing 0 to 0 of 0 records'
                                  : 'Showing 1 to ${items.length} of ${items.length} records',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                        ],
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

class _ImsCountsBar extends StatelessWidget {
  final int accept;
  final int reject;
  final int pending;
  final int noAction;
  final int total;

  const _ImsCountsBar({
    required this.accept,
    required this.reject,
    required this.pending,
    required this.noAction,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Counts',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _CountChip(label: 'Accept', count: accept, color: ColorManager.primaryGreen),
            const SizedBox(width: 6),
            _CountChip(label: 'Reject', count: reject, color: const Color(0xFFDC2626)),
            const SizedBox(width: 6),
            _CountChip(label: 'Pending', count: pending, color: const Color(0xFFD97706)),
            const SizedBox(width: 6),
            _CountChip(
              label: 'No Action',
              count: noAction,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
            ),
            const SizedBox(width: 6),
            _CountChip(
              label: 'Total',
              count: total,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ],
        ),
      ],
    );
  }
}

class _CountChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _CountChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BulkPill extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BulkPill({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}
