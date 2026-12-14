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
import '../../../../core/widgets/animated_tab_content.dart';
import '../../../../core/widgets/global_filter_bottom_sheet.dart';
import '../../../../core/widgets/invoice_row_action_sheet.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../../../../core/widgets/web_empty_state.dart';
import '../providers/invoice_provider.dart';
import '../widgets/invoice_card.dart';

/// Dashboard-inspired Sales Invoices Page with selection checkboxes, bulk actions,
/// row Actions sheet beside Share, KPI summary, and full web field parity.
class InvoicesPage extends ConsumerWidget {
  const InvoicesPage({super.key});

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Invoices',
      hintText: 'Search by invoice no, customer, GSTIN...',
      initialQuery: ref.read(invoiceSearchQueryProvider),
      searchByOptions: const ['Invoice No.', 'Customer Name', 'GSTIN'],
      selectedSearchBy: ref.read(invoiceSearchByProvider),
      onSearchByChanged: (v) => ref.read(invoiceSearchByProvider.notifier).state = v,
      statusOptions: const ['All', 'Paid', 'Unpaid', 'Overdue', 'Cancelled', 'Deleted'],
      selectedStatus: ref.read(invoiceStatusFilterProvider),
      onStatusChanged: (v) => ref.read(invoiceStatusFilterProvider.notifier).state = v,
      startDate: ref.read(invoiceStartDateProvider),
      endDate: ref.read(invoiceEndDateProvider),
      onStartDateChanged: (v) => ref.read(invoiceStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(invoiceEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(invoiceEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(invoiceEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(invoiceSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(invoiceSearchQueryProvider.notifier).state = '';
        ref.read(invoiceStatusFilterProvider.notifier).state = 'All';
        ref.read(invoiceStartDateProvider.notifier).state = '';
        ref.read(invoiceEndDateProvider.notifier).state = '';
      },
    );
  }

  void _handleRowAction(
    BuildContext context,
    WidgetRef ref,
    InvoiceModel inv,
    InvoiceRowAction action,
  ) {
    final notifier = ref.read(invoicesProvider.notifier);
    switch (action) {
      case InvoiceRowAction.downloadInvoice:
        context.showSnackBar('Downloading Invoice PDF for ${inv.invoiceNo}');
        break;
      case InvoiceRowAction.allInOne:
        context.showSnackBar('Generating All-in-One PDF bundle for ${inv.invoiceNo}');
        break;
      case InvoiceRowAction.delete:
        notifier.setStatus(inv.invoiceNo, 'Deleted');
        context.showSnackBar('${inv.invoiceNo} moved to Deleted');
        break;
      case InvoiceRowAction.cancel:
        notifier.setStatus(inv.invoiceNo, 'Cancelled');
        context.showSnackBar('${inv.invoiceNo} marked Cancelled');
        break;
      case InvoiceRowAction.edit:
        context.push(AppRouter.createInvoice);
        break;
      case InvoiceRowAction.restore:
        notifier.setStatus(inv.invoiceNo, 'Active');
        context.showSnackBar('${inv.invoiceNo} restored to Active');
        break;
    }
  }

  void _toggleSelectAll(WidgetRef ref, List<InvoiceModel> visibleInvoices) {
    final selected = ref.read(invoiceSelectedIdsProvider);
    final visibleIds = visibleInvoices.map((e) => e.invoiceNo).toSet();
    if (visibleIds.isNotEmpty && visibleIds.every(selected.contains)) {
      ref.read(invoiceSelectedIdsProvider.notifier).state =
          selected.difference(visibleIds);
    } else {
      ref.read(invoiceSelectedIdsProvider.notifier).state = {
        ...selected,
        ...visibleIds,
      };
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final invoices = ref.watch(filteredInvoicesProvider);
    final selectedStatus = ref.watch(invoiceStatusFilterProvider);
    final query = ref.watch(invoiceSearchQueryProvider);
    final selectedIds = ref.watch(invoiceSelectedIdsProvider);
    final hasActiveFilters = query.isNotEmpty || selectedStatus != 'All';

    final allVisibleSelected = invoices.isNotEmpty &&
        invoices.every((inv) => selectedIds.contains(inv.invoiceNo));

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_invoices',
        onPressed: () => context.push(AppRouter.createInvoice),
        backgroundColor: ColorManager.dashboardGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.createInvoice,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.manageInvoices,
            subtitle: '${invoices.length} Tax Invoices • FY 2026-27',
            hasActiveFilters: hasActiveFilters,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context, ref),
            onRefreshTap: () async {
              await ref.read(invoicesProvider.notifier).refresh();
              if (context.mounted) {
                context.showSnackBar('Invoices synced with server');
              }
            },
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.dashboardGreen,
              onRefresh: () async {
                await ref.read(invoicesProvider.notifier).refresh();
                if (!context.mounted) return;
                context.showSnackBar('Invoices synced with server');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: ModuleSummaryCard(
                        label: 'Sales Summary',
                        heroValue: '₹ 4,73,500.00',
                        heroSuffix: '${invoices.length} visible',
                        badgeText: 'FY 2026-27',
                        leftTitle: 'Collected / Paid',
                        leftValue: '₹ 48,500.00',
                        leftColor: ColorManager.dashboardGreen,
                        leftRatio: 0.28,
                        rightTitle: StringManager.pendingDue,
                        rightValue: '₹ 4,25,000.00',
                        rightColor: const Color(0xFFEA580C),
                        rightRatio: 0.85,
                        filterChips: const ['All', 'Paid', 'Unpaid', 'Overdue', 'Cancelled', 'Deleted'],
                        selectedChip: selectedStatus,
                        onChipSelected: (val) =>
                            ref.read(invoiceStatusFilterProvider.notifier).state = val,
                      ),
                    ),
                  ),
                  if (invoices.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                        child: selectedIds.isNotEmpty
                            ? _InvoiceBulkBar(
                                selectedCount: selectedIds.length,
                                allSelected: allVisibleSelected,
                                onToggleAll: () => _toggleSelectAll(ref, invoices),
                                onCancelSelected: () {
                                  final count = selectedIds.length;
                                  ref
                                      .read(invoicesProvider.notifier)
                                      .setBulkStatus(selectedIds, 'Cancelled');
                                  ref.read(invoiceSelectedIdsProvider.notifier).state = {};
                                  context.showSnackBar('$count Invoice(s) cancelled');
                                },
                                onDeleteSelected: () {
                                  final count = selectedIds.length;
                                  ref
                                      .read(invoicesProvider.notifier)
                                      .setBulkStatus(selectedIds, 'Deleted');
                                  ref.read(invoiceSelectedIdsProvider.notifier).state = {};
                                  context.showSnackBar('$count Invoice(s) moved to Deleted');
                                },
                                onClear: () =>
                                    ref.read(invoiceSelectedIdsProvider.notifier).state = {},
                              )
                            : _SelectAllStrip(
                                allSelected: allVisibleSelected,
                                count: invoices.length,
                                onToggleAll: () => _toggleSelectAll(ref, invoices),
                              ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: AnimatedTabContent(
                      tabIndex: ['All', 'Paid', 'Unpaid', 'Overdue', 'Cancelled', 'Deleted']
                          .indexOf(selectedStatus)
                          .clamp(0, 5),
                      child: invoices.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: WebEmptyState(
                                onResetFilters: hasActiveFilters
                                    ? () {
                                        ref
                                            .read(invoiceSearchQueryProvider
                                                .notifier)
                                            .state = '';
                                        ref
                                            .read(invoiceStatusFilterProvider
                                                .notifier)
                                            .state = 'All';
                                      }
                                    : null,
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                              itemCount: invoices.length,
                              itemBuilder: (context, index) {
                                final inv = invoices[index];
                                final isSelected =
                                    selectedIds.contains(inv.invoiceNo);
                                return AnimatedListItem(
                                  index: index,
                                  child: InvoiceCard(
                                    invoice: inv,
                                    isSelected: isSelected,
                                    onSelectChanged: (checked) {
                                      final next = {
                                        ...ref
                                            .read(invoiceSelectedIdsProvider),
                                      };
                                      if (checked) {
                                        next.add(inv.invoiceNo);
                                      } else {
                                        next.remove(inv.invoiceNo);
                                      }
                                      ref
                                          .read(invoiceSelectedIdsProvider
                                              .notifier)
                                          .state = next;
                                    },
                                    onActionsTap: () {
                                      InvoiceRowActionSheet.show(
                                        context,
                                        docNo: inv.invoiceNo,
                                        partyName: inv.customerName,
                                        status: inv.status,
                                        statusColor: inv.statusColor,
                                        onActionSelected: (action) =>
                                            _handleRowAction(
                                                context, ref, inv, action),
                                      );
                                    },
                                    onEditTap: () =>
                                        context.push(AppRouter.createInvoice),
                                    onDeleteTap: () {
                                      ref
                                          .read(invoicesProvider.notifier)
                                          .setStatus(inv.invoiceNo, 'Deleted');
                                      context.showSnackBar(
                                          '${inv.invoiceNo} moved to Deleted');
                                    },
                                  ),
                                );
                              },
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

class _SelectAllStrip extends StatelessWidget {
  final bool allSelected;
  final int count;
  final VoidCallback onToggleAll;

  const _SelectAllStrip({
    required this.allSelected,
    required this.count,
    required this.onToggleAll,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        InkWell(
          onTap: onToggleAll,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: allSelected,
                    onChanged: (_) => onToggleAll(),
                    activeColor: ColorManager.dashboardGreen,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Select All ($count)',
                  style: getSemiBoldStyle(
                    fontSize: FontManager.s12,
                    color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        Text(
          'Tap card or Status for Actions',
          style: TextStyle(
            fontSize: 11,
            color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}

class _InvoiceBulkBar extends StatelessWidget {
  final int selectedCount;
  final bool allSelected;
  final VoidCallback onToggleAll;
  final VoidCallback onCancelSelected;
  final VoidCallback onDeleteSelected;
  final VoidCallback onClear;

  const _InvoiceBulkBar({
    required this.selectedCount,
    required this.allSelected,
    required this.onToggleAll,
    required this.onCancelSelected,
    required this.onDeleteSelected,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ColorManager.dashboardGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ColorManager.dashboardGreen.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Checkbox(
              value: allSelected,
              onChanged: (_) => onToggleAll(),
              activeColor: ColorManager.dashboardGreen,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$selectedCount selected',
              style: getSemiBoldStyle(
                color: ColorManager.dashboardGreenDark,
                fontSize: FontManager.s13,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onCancelSelected,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFD97706),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
            ),
            icon: const Icon(Icons.cancel_outlined, size: 15),
            label: const Text('Cancel'),
          ),
          TextButton.icon(
            onPressed: onDeleteSelected,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFDC2626),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 15),
            label: const Text('Delete'),
          ),
          IconButton(
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded, size: 18),
            color: const Color(0xFF64748B),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            tooltip: 'Clear selection',
          ),
        ],
      ),
    );
  }
}
