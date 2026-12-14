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
import '../widgets/credit_note_card.dart';

/// Dashboard-inspired Credit Notes Page with Forest Green header, overlapping summary card,
/// bottom-sheet search & filters, staggered animations, and 100% web field parity.
class CreditNotesPage extends ConsumerWidget {
  const CreditNotesPage({super.key});

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    GlobalFilterBottomSheet.show(
      context,
      title: 'Search & Filter Credit Notes',
      hintText: 'Search by CN no, customer, invoice no...',
      initialQuery: ref.read(creditNoteSearchQueryProvider),
      searchByOptions: const ['Credit Note No.', 'Customer Name', 'Invoice No.'],
      selectedSearchBy: ref.read(creditNoteSearchByProvider),
      onSearchByChanged: (v) => ref.read(creditNoteSearchByProvider.notifier).state = v,
      startDate: ref.read(creditNoteStartDateProvider),
      endDate: ref.read(creditNoteEndDateProvider),
      onStartDateChanged: (v) => ref.read(creditNoteStartDateProvider.notifier).state = v,
      onEndDateChanged: (v) => ref.read(creditNoteEndDateProvider.notifier).state = v,
      entriesPerPage: ref.read(creditNoteEntriesPerPageProvider),
      onEntriesPerPageChanged: (v) => ref.read(creditNoteEntriesPerPageProvider.notifier).state = v,
      onSearchChanged: (val) => ref.read(creditNoteSearchQueryProvider.notifier).state = val,
      onReset: () {
        ref.read(creditNoteSearchQueryProvider.notifier).state = '';
        ref.read(creditNoteStartDateProvider.notifier).state = '';
        ref.read(creditNoteEndDateProvider.notifier).state = '';
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notes = ref.watch(filteredCreditNotesProvider);
    final query = ref.watch(creditNoteSearchQueryProvider);

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_credit_notes',
        onPressed: () => context.push(AppRouter.createCreditNote),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.createCreditNote,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.creditNotes,
            subtitle: '${notes.length} Credit Notes • Sales Returns',
            hasActiveFilters: query.isNotEmpty,
            bottomPadding: 14,
            onSearchTap: () => _openFilterSheet(context, ref),
            onRefreshTap: () => context.showSnackBar('Refreshing credit notes...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Credit notes refreshed');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Credit Notes Overview',
                        heroValue: '₹ 17,700.00',
                        heroSuffix: '${notes.length} notes',
                        badgeText: 'GSTR-1 Table 9B',
                        leftTitle: 'Issued Notes',
                        leftValue: '₹ 12,500.00',
                        leftColor: ColorManager.primaryGreen,
                        leftRatio: 0.71,
                        rightTitle: 'Pending Approval',
                        rightValue: '₹ 5,200.00',
                        rightColor: Colors.orange,
                        rightRatio: 0.29,
                      ),
                    ),
                  ),
                  if (notes.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: WebEmptyState(
                        onResetFilters: query.isNotEmpty
                            ? () => ref.read(creditNoteSearchQueryProvider.notifier).state = ''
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
                            child: CreditNoteCard(creditNote: notes[index]),
                          ),
                          childCount: notes.length,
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
