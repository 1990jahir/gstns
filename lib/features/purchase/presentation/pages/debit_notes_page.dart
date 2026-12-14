import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/animated_tab_content.dart';
import '../../../../core/widgets/global_filter_bottom_sheet.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../../../../core/widgets/web_empty_state.dart';
import '../providers/purchase_provider.dart';
import '../widgets/debit_note_action_sheet.dart';
import '../widgets/debit_note_card.dart';
import '../widgets/debit_note_sort_sheet.dart';
import '../widgets/debit_note_status_tabs.dart';

/// Manage Debit Note screen with full web parity for
/// https://gstsof.com/user/debit-notes/list.
class DebitNotesPage extends ConsumerWidget {
  const DebitNotesPage({super.key});

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Filter Debit Notes',
      hintText: 'Search Invoice No., DN No., Company, GSTIN or EWB...',
      initialQuery: ref.read(debitNoteSearchQueryProvider),
      searchByOptions: const [
        'Invoice No.',
        'Debit Note No.',
        'Company Name',
        'Vendor GSTIN',
        'EWB No.',
      ],
      selectedSearchBy: ref.read(debitNoteSearchByProvider),
      onSearchByChanged: (val) =>
          ref.read(debitNoteSearchByProvider.notifier).state = val,
      statusOptions: const ['All', 'Active', 'Cancelled', 'Deleted'],
      selectedStatus: ref.read(debitNoteStatusFilterProvider),
      onStatusChanged: (val) =>
          ref.read(debitNoteStatusFilterProvider.notifier).state = val,
      startDate: ref.read(debitNoteStartDateProvider),
      endDate: ref.read(debitNoteEndDateProvider),
      onStartDateChanged: (val) =>
          ref.read(debitNoteStartDateProvider.notifier).state = val,
      onEndDateChanged: (val) =>
          ref.read(debitNoteEndDateProvider.notifier).state = val,
      entriesPerPage: ref.read(debitNoteEntriesPerPageProvider),
      onEntriesPerPageChanged: (val) =>
          ref.read(debitNoteEntriesPerPageProvider.notifier).state = val,
      onSearchChanged: (val) =>
          ref.read(debitNoteSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(debitNoteSearchQueryProvider.notifier).state = '';
        ref.read(debitNoteSearchByProvider.notifier).state = 'Invoice No.';
        ref.read(debitNoteStatusFilterProvider.notifier).state = 'All';
        ref.read(debitNoteStartDateProvider.notifier).state = '';
        ref.read(debitNoteEndDateProvider.notifier).state = '';
        ref.read(debitNoteEntriesPerPageProvider.notifier).state = 50;
      },
    );
  }

  void _openSortSheet(BuildContext context, WidgetRef ref) {
    DebitNoteSortSheet.show(
      context,
      selectedField: ref.read(debitNoteSortFieldProvider),
      ascending: ref.read(debitNoteSortAscendingProvider),
      onApply: (field, asc) {
        ref.read(debitNoteSortFieldProvider.notifier).state = field;
        ref.read(debitNoteSortAscendingProvider.notifier).state = asc;
      },
    );
  }

  void _handleRowAction(
    BuildContext context,
    WidgetRef ref,
    DebitNoteModel dn,
    DebitNoteRowAction action,
  ) {
    final notifier = ref.read(debitNotesNotifierProvider.notifier);
    switch (action) {
      case DebitNoteRowAction.downloadInvoice:
        context.showSnackBar(
          'Preparing Debit Note PDF for ${dn.debitNoteNo} (${dn.billRef})',
        );
        break;
      case DebitNoteRowAction.allInOne:
        context.showSnackBar(
          'Generating All-in-One PDF bundle for ${dn.debitNoteNo}',
        );
        break;
      case DebitNoteRowAction.fileGstr1:
        context.showSnackBar(
          'Queued ${dn.debitNoteNo} for GSTR-1 / ITC reconciliation',
        );
        break;
      case DebitNoteRowAction.edit:
        context.push(AppRouter.createDebitNote, extra: dn);
        break;
      case DebitNoteRowAction.cancel:
        notifier.setStatus(dn.debitNoteNo, 'Cancelled');
        context.showSnackBar('Debit Note ${dn.debitNoteNo} cancelled');
        break;
      case DebitNoteRowAction.delete:
        notifier.setStatus(dn.debitNoteNo, 'Deleted');
        context.showSnackBar('Debit Note ${dn.debitNoteNo} moved to Deleted');
        break;
      case DebitNoteRowAction.restore:
        notifier.setStatus(dn.debitNoteNo, 'Active');
        context.showSnackBar('Debit Note ${dn.debitNoteNo} restored to Active');
        break;
    }
  }

  void _toggleSelectAll(WidgetRef ref, List<DebitNoteModel> visibleNotes) {
    final selected = ref.read(debitNoteSelectedIdsProvider);
    final visibleIds = visibleNotes.map((e) => e.debitNoteNo).toSet();
    if (visibleIds.isNotEmpty && visibleIds.every(selected.contains)) {
      ref.read(debitNoteSelectedIdsProvider.notifier).state =
          selected.difference(visibleIds);
    } else {
      ref.read(debitNoteSelectedIdsProvider.notifier).state = {
        ...selected,
        ...visibleIds,
      };
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(filteredDebitNotesProvider);
    final counts = ref.watch(debitNoteCountsProvider);
    final summary = ref.watch(debitNotesSummaryProvider);
    final statusFilter = ref.watch(debitNoteStatusFilterProvider);
    final query = ref.watch(debitNoteSearchQueryProvider);
    final searchBy = ref.watch(debitNoteSearchByProvider);
    final startDate = ref.watch(debitNoteStartDateProvider);
    final endDate = ref.watch(debitNoteEndDateProvider);
    final entriesLimit = ref.watch(debitNoteEntriesPerPageProvider);
    final sortField = ref.watch(debitNoteSortFieldProvider);
    final sortAsc = ref.watch(debitNoteSortAscendingProvider);
    final selectedIds = ref.watch(debitNoteSelectedIdsProvider);

    final hasFilters = query.isNotEmpty ||
        statusFilter != 'All' ||
        startDate.isNotEmpty ||
        endDate.isNotEmpty ||
        entriesLimit != 50;

    final allVisibleSelected = notes.isNotEmpty &&
        notes.every((n) => selectedIds.contains(n.debitNoteNo));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_debit_notes',
        onPressed: () => context.push(AppRouter.createDebitNote),
        backgroundColor: ColorManager.dashboardGreen,
        foregroundColor: ColorManager.white,
        elevation: 4,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'New Debit Note',
          style: getSemiBoldStyle(
            color: ColorManager.white,
            fontSize: FontManager.s13,
          ),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: 'Manage Debit Note',
            subtitle:
                '${counts.active} Active • ${summary.totalFormatted} Total',
            hasActiveFilters: hasFilters,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context, ref),
            secondaryActionIcon: Icons.sort_rounded,
            secondaryActionTooltip: 'Sort Debit Notes',
            onSecondaryActionTap: () => _openSortSheet(context, ref),
            onRefreshTap: () async {
              await ref.read(debitNotesNotifierProvider.notifier).refresh();
              if (context.mounted) {
                context.showSnackBar('Debit Notes synced with server');
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: ModuleSummaryCard(
              label: 'Total Debit Notes Value',
              heroValue: summary.totalFormatted,
              heroSuffix: '${counts.all} notes',
              badgeText: '${counts.active} Active',
              badgeColor: ColorManager.dashboardGreen,
              leftTitle: 'Active Notes',
              leftValue: summary.activeFormatted,
              leftColor: ColorManager.dashboardGreen,
              leftRatio: summary.activeRatio,
              rightTitle: 'Cancelled / Deleted',
              rightValue: summary.inactiveFormatted,
              rightColor: const Color(0xFFDC2626),
              rightRatio: summary.inactiveRatio,
            ),
          ),
          DebitNoteStatusTabs(
            selectedStatus: statusFilter,
            counts: counts,
            onSelected: (status) =>
                ref.read(debitNoteStatusFilterProvider.notifier).state = status,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: selectedIds.isNotEmpty
                ? _BulkActionBar(
                    selectedCount: selectedIds.length,
                    allSelected: allVisibleSelected,
                    onToggleAll: () => _toggleSelectAll(ref, notes),
                    onCancelSelected: () {
                      ref
                          .read(debitNotesNotifierProvider.notifier)
                          .setBulkStatus(selectedIds, 'Cancelled');
                      ref.read(debitNoteSelectedIdsProvider.notifier).state =
                          {};
                      context.showSnackBar(
                        '${selectedIds.length} Debit Note(s) cancelled',
                      );
                    },
                    onDeleteSelected: () {
                      ref
                          .read(debitNotesNotifierProvider.notifier)
                          .setBulkStatus(selectedIds, 'Deleted');
                      ref.read(debitNoteSelectedIdsProvider.notifier).state =
                          {};
                      context.showSnackBar(
                        '${selectedIds.length} Debit Note(s) moved to Deleted',
                      );
                    },
                    onClear: () =>
                        ref.read(debitNoteSelectedIdsProvider.notifier).state =
                            {},
                  )
                : _ToolbarStrip(
                    visibleCount: notes.length,
                    entriesLimit: entriesLimit,
                    searchBy: searchBy,
                    query: query,
                    sortField: sortField,
                    sortAsc: sortAsc,
                    allSelected: allVisibleSelected,
                    hasRows: notes.isNotEmpty,
                    onToggleAll: () => _toggleSelectAll(ref, notes),
                    onSortTap: () => _openSortSheet(context, ref),
                    onFilterTap: () => _openFilterSheet(context, ref),
                  ),
          ),
          Expanded(
            child: AnimatedTabContent(
              tabIndex: ['All', 'Active', 'Cancelled', 'Deleted']
                  .indexOf(statusFilter)
                  .clamp(0, 3),
              child: notes.isEmpty
                  ? WebEmptyState(
                      message: hasFilters
                          ? 'No Debit Notes match your current filter.'
                          : 'No record found.',
                      onResetFilters: hasFilters
                          ? () {
                              ref
                                  .read(debitNoteSearchQueryProvider.notifier)
                                  .state = '';
                              ref
                                  .read(debitNoteStatusFilterProvider.notifier)
                                  .state = 'All';
                              ref
                                  .read(debitNoteStartDateProvider.notifier)
                                  .state = '';
                              ref.read(debitNoteEndDateProvider.notifier).state =
                                  '';
                              ref
                                  .read(debitNoteEntriesPerPageProvider.notifier)
                                  .state = 50;
                            }
                          : null,
                    )
                  : RefreshIndicator(
                      color: ColorManager.dashboardGreen,
                      onRefresh: () =>
                          ref.read(debitNotesNotifierProvider.notifier).refresh(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final dn = notes[index];
                          final isSelected =
                              selectedIds.contains(dn.debitNoteNo);
                          return AnimatedListItem(
                            index: index,
                            child: DebitNoteCard(
                              debitNote: dn,
                              isSelected: isSelected,
                              onSelectChanged: (checked) {
                                final current = {
                                  ...ref.read(debitNoteSelectedIdsProvider),
                                };
                                if (checked) {
                                  current.add(dn.debitNoteNo);
                                } else {
                                  current.remove(dn.debitNoteNo);
                                }
                                ref
                                    .read(debitNoteSelectedIdsProvider.notifier)
                                    .state = current;
                              },
                              onStatusActionsTap: () {
                                DebitNoteActionSheet.show(
                                  context,
                                  note: dn,
                                  onActionSelected: (action) =>
                                      _handleRowAction(context, ref, dn, action),
                                );
                              },
                              onEditTap: () => context.push(
                                AppRouter.createDebitNote,
                                extra: dn,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolbarStrip extends StatelessWidget {
  final int visibleCount;
  final int entriesLimit;
  final String searchBy;
  final String query;
  final String sortField;
  final bool sortAsc;
  final bool allSelected;
  final bool hasRows;
  final VoidCallback onToggleAll;
  final VoidCallback onSortTap;
  final VoidCallback onFilterTap;

  const _ToolbarStrip({
    required this.visibleCount,
    required this.entriesLimit,
    required this.searchBy,
    required this.query,
    required this.sortField,
    required this.sortAsc,
    required this.allSelected,
    required this.hasRows,
    required this.onToggleAll,
    required this.onSortTap,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (hasRows)
          InkWell(
            onTap: onToggleAll,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: allSelected,
                      onChanged: (_) => onToggleAll(),
                      activeColor: ColorManager.dashboardGreen,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'All',
                    style: getSemiBoldStyle(
                      color: const Color(0xFF64748B),
                      fontSize: FontManager.s12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            query.isNotEmpty
                ? '$visibleCount match ($searchBy: "$query")'
                : 'Showing $visibleCount • Show $entriesLimit',
            style: getMediumStyle(
              color: const Color(0xFF64748B),
              fontSize: FontManager.s12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        InkWell(
          onTap: onSortTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: ColorManager.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  sortAsc
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 13,
                  color: ColorManager.dashboardGreen,
                ),
                const SizedBox(width: 4),
                Text(
                  sortField,
                  style: getSemiBoldStyle(
                    color: ColorManager.lightTextPrimary,
                    fontSize: FontManager.s11,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        InkWell(
          onTap: onFilterTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: ColorManager.dashboardGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.tune_rounded,
                  size: 13,
                  color: ColorManager.dashboardGreen,
                ),
                const SizedBox(width: 4),
                Text(
                  'Filter',
                  style: getSemiBoldStyle(
                    color: ColorManager.dashboardGreenDark,
                    fontSize: FontManager.s11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BulkActionBar extends StatelessWidget {
  final int selectedCount;
  final bool allSelected;
  final VoidCallback onToggleAll;
  final VoidCallback onCancelSelected;
  final VoidCallback onDeleteSelected;
  final VoidCallback onClear;

  const _BulkActionBar({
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
                borderRadius: BorderRadius.circular(4),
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
