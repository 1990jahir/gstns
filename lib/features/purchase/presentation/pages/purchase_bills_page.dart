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
import '../providers/purchase_provider.dart';
import '../widgets/purchase_bill_card.dart';

/// Manage Purchase Invoice screen with web parity for Manage Purchase Invoice:
/// All/Active/Cancelled/Deleted carousel tabs, selection checkboxes, bulk actions,
/// interactive Status v & Actions menu beside Share (Download Invoice, All in One,
/// Delete, Cancel, Edit).
class PurchaseBillsPage extends ConsumerWidget {
  const PurchaseBillsPage({super.key});

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Purchase Invoices',
      hintText: 'Search Invoice No., Company Name, Vendor GSTIN, EWB...',
      initialQuery: ref.read(purchaseSearchQueryProvider),
      searchByOptions: const ['Invoice No.', 'Company Name', 'Vendor GSTIN', 'EWB No.'],
      selectedSearchBy: ref.read(purchaseSearchByProvider),
      onSearchByChanged: (v) => ref.read(purchaseSearchByProvider.notifier).state = v,
      statusOptions: const ['All', 'Active', 'Cancelled', 'Deleted'],
      selectedStatus: ref.read(purchaseStatusFilterProvider),
      onStatusChanged: (v) => ref.read(purchaseStatusFilterProvider.notifier).state = v,
      startDate: ref.read(purchaseStartDateProvider),
      endDate: ref.read(purchaseEndDateProvider),
      onStartDateChanged: (v) => ref.read(purchaseStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(purchaseEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(purchaseEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(purchaseEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(purchaseSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(purchaseSearchQueryProvider.notifier).state = '';
        ref.read(purchaseStatusFilterProvider.notifier).state = 'All';
        ref.read(purchaseStartDateProvider.notifier).state = '';
        ref.read(purchaseEndDateProvider.notifier).state = '';
      },
    );
  }

  void _handleRowAction(
    BuildContext context,
    WidgetRef ref,
    PurchaseBillModel bill,
    InvoiceRowAction action,
  ) {
    final notifier = ref.read(purchaseBillsListProvider.notifier);
    switch (action) {
      case InvoiceRowAction.downloadInvoice:
        context.showSnackBar('Downloading Invoice PDF for ${bill.billNo}');
        break;
      case InvoiceRowAction.allInOne:
        context.showSnackBar('Generating All-in-One PDF bundle for ${bill.billNo}');
        break;
      case InvoiceRowAction.delete:
        notifier.setStatus(bill.billNo, 'Deleted');
        context.showSnackBar('${bill.billNo} moved to Deleted');
        break;
      case InvoiceRowAction.cancel:
        notifier.setStatus(bill.billNo, 'Cancelled');
        context.showSnackBar('${bill.billNo} cancelled');
        break;
      case InvoiceRowAction.edit:
        context.push(AppRouter.createPurchaseBill);
        break;
      case InvoiceRowAction.restore:
        notifier.setStatus(bill.billNo, 'Active');
        context.showSnackBar('${bill.billNo} restored to Active');
        break;
    }
  }

  void _toggleSelectAll(WidgetRef ref, List<PurchaseBillModel> visibleBills) {
    final selected = ref.read(purchaseSelectedIdsProvider);
    final visibleIds = visibleBills.map((e) => e.billNo).toSet();
    if (visibleIds.isNotEmpty && visibleIds.every(selected.contains)) {
      ref.read(purchaseSelectedIdsProvider.notifier).state =
          selected.difference(visibleIds);
    } else {
      ref.read(purchaseSelectedIdsProvider.notifier).state = {
        ...selected,
        ...visibleIds,
      };
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bills = ref.watch(filteredPurchaseBillsProvider);
    final counts = ref.watch(purchaseBillCountsProvider);
    final statusFilter = ref.watch(purchaseStatusFilterProvider);
    final query = ref.watch(purchaseSearchQueryProvider);
    final selectedIds = ref.watch(purchaseSelectedIdsProvider);
    final hasFilters = query.isNotEmpty || statusFilter != 'All';

    final allVisibleSelected =
        bills.isNotEmpty && bills.every((b) => selectedIds.contains(b.billNo));

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_purchase_bills',
        onPressed: () => context.push(AppRouter.createPurchaseBill),
        backgroundColor: ColorManager.dashboardGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.createPurchase,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.managePurchases,
            subtitle: '${counts.active} Active • ${counts.all} Purchase Invoices',
            hasActiveFilters: hasFilters,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context, ref),
            onRefreshTap: () async {
              await ref.read(purchaseBillsListProvider.notifier).refresh();
              if (context.mounted) {
                context.showSnackBar('Purchase invoices synced');
              }
            },
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.dashboardGreen,
              onRefresh: () async {
                await ref.read(purchaseBillsListProvider.notifier).refresh();
                if (!context.mounted) return;
                context.showSnackBar('Purchase invoices synced');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: ModuleSummaryCard(
                        label: 'Purchase & ITC Summary',
                        heroValue: '₹ 6,62,106.40',
                        heroSuffix: '${bills.length} visible',
                        badgeText: '2B Reconciled',
                        leftTitle: 'Active Invoices',
                        leftValue: '${counts.active} Docs',
                        leftColor: ColorManager.dashboardGreen,
                        leftRatio: counts.all == 0 ? 0.5 : counts.active / counts.all,
                        rightTitle: 'Cancelled / Deleted',
                        rightValue: '${counts.cancelled + counts.deleted} Docs',
                        rightColor: const Color(0xFFEA580C),
                        rightRatio: counts.all == 0
                            ? 0.0
                            : (counts.cancelled + counts.deleted) / counts.all,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _PurchaseStatusCarousel(
                        selectedStatus: statusFilter,
                        counts: counts,
                        onSelected: (status) =>
                            ref.read(purchaseStatusFilterProvider.notifier).state = status,
                      ),
                    ),
                  ),
                  if (bills.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: selectedIds.isNotEmpty
                            ? _PurchaseBulkBar(
                                selectedCount: selectedIds.length,
                                allSelected: allVisibleSelected,
                                onToggleAll: () => _toggleSelectAll(ref, bills),
                                onCancelSelected: () {
                                  final count = selectedIds.length;
                                  ref
                                      .read(purchaseBillsListProvider.notifier)
                                      .setBulkStatus(selectedIds, 'Cancelled');
                                  ref.read(purchaseSelectedIdsProvider.notifier).state = {};
                                  context.showSnackBar('$count Purchase Invoice(s) cancelled');
                                },
                                onDeleteSelected: () {
                                  final count = selectedIds.length;
                                  ref
                                      .read(purchaseBillsListProvider.notifier)
                                      .setBulkStatus(selectedIds, 'Deleted');
                                  ref.read(purchaseSelectedIdsProvider.notifier).state = {};
                                  context.showSnackBar('$count Purchase Invoice(s) moved to Deleted');
                                },
                                onClear: () =>
                                    ref.read(purchaseSelectedIdsProvider.notifier).state = {},
                              )
                            : Row(
                                children: [
                                  InkWell(
                                    onTap: () => _toggleSelectAll(ref, bills),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 2, vertical: 4),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: Checkbox(
                                              value: allVisibleSelected,
                                              onChanged: (_) =>
                                                  _toggleSelectAll(ref, bills),
                                              activeColor: ColorManager.dashboardGreen,
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize.shrinkWrap,
                                              visualDensity: VisualDensity.compact,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(5),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Select All (${bills.length})',
                                            style: getSemiBoldStyle(
                                              fontSize: FontManager.s12,
                                              color: isDark
                                                  ? ColorManager.darkTextSecondary
                                                  : const Color(0xFF475569),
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
                  SliverToBoxAdapter(
                    child: AnimatedTabContent(
                      tabIndex: ['All', 'Active', 'Cancelled', 'Deleted']
                          .indexOf(statusFilter)
                          .clamp(0, 3),
                      child: bills.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: WebEmptyState(
                                onResetFilters: hasFilters
                                    ? () {
                                        ref
                                            .read(purchaseSearchQueryProvider
                                                .notifier)
                                            .state = '';
                                        ref
                                            .read(purchaseStatusFilterProvider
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
                              itemCount: bills.length,
                              itemBuilder: (context, index) {
                                final bill = bills[index];
                                final isSelected =
                                    selectedIds.contains(bill.billNo);
                                return AnimatedListItem(
                                  index: index,
                                  child: PurchaseBillCard(
                                    bill: bill,
                                    isSelected: isSelected,
                                    onSelectChanged: (checked) {
                                      final next = {
                                        ...ref
                                            .read(purchaseSelectedIdsProvider),
                                      };
                                      if (checked) {
                                        next.add(bill.billNo);
                                      } else {
                                        next.remove(bill.billNo);
                                      }
                                      ref
                                          .read(purchaseSelectedIdsProvider
                                              .notifier)
                                          .state = next;
                                    },
                                    onActionsTap: () {
                                      final statusColor =
                                          bill.status == 'Cancelled'
                                              ? const Color(0xFFEA580C)
                                              : (bill.status == 'Deleted'
                                                  ? Colors.redAccent
                                                  : ColorManager.dashboardGreen);
                                      InvoiceRowActionSheet.show(
                                        context,
                                        docNo: bill.billNo,
                                        partyName: bill.vendor,
                                        status: bill.status,
                                        statusColor: statusColor,
                                        onActionSelected: (action) =>
                                            _handleRowAction(
                                                context, ref, bill, action),
                                      );
                                    },
                                    onEditTap: () => context
                                        .push(AppRouter.createPurchaseBill),
                                    onDeleteTap: () {
                                      ref
                                          .read(purchaseBillsListProvider
                                              .notifier)
                                          .setStatus(bill.billNo, 'Deleted');
                                      context.showSnackBar(
                                          '${bill.billNo} moved to Deleted');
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

class _PurchaseStatusCarousel extends StatelessWidget {
  final String selectedStatus;
  final PurchaseBillCounts counts;
  final ValueChanged<String> onSelected;

  const _PurchaseStatusCarousel({
    required this.selectedStatus,
    required this.counts,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = [
      (label: 'All', count: counts.all, icon: Icons.receipt_long_outlined),
      (label: 'Active', count: counts.active, icon: Icons.check_circle_outline_rounded),
      (label: 'Cancelled', count: counts.cancelled, icon: Icons.cancel_outlined),
      (label: 'Deleted', count: counts.deleted, icon: Icons.delete_outline_rounded),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final selected = tab.label == selectedStatus;

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onSelected(tab.label),
              borderRadius: BorderRadius.circular(24),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          colors: [
                            ColorManager.dashboardGreen,
                            ColorManager.dashboardGreenDark,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: selected
                      ? null
                      : (isDark ? ColorManager.darkCard : Colors.white),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected
                        ? ColorManager.dashboardGreen
                        : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: selected
                          ? ColorManager.dashboardGreen.withValues(alpha: 0.26)
                          : Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
                      blurRadius: selected ? 10 : 6,
                      offset: Offset(0, selected ? 4 : 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab.icon,
                      size: 16,
                      color: selected
                          ? Colors.white
                          : (isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B)),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : (isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155)),
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.22)
                            : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${tab.count}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : (isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569)),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PurchaseBulkBar extends StatelessWidget {
  final int selectedCount;
  final bool allSelected;
  final VoidCallback onToggleAll;
  final VoidCallback onCancelSelected;
  final VoidCallback onDeleteSelected;
  final VoidCallback onClear;

  const _PurchaseBulkBar({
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
