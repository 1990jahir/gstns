import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/animated_tab_content.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/invoice_row_action_sheet.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/web_empty_state.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../../data/models/gst_inward_models.dart';
import '../providers/gst_inward_provider.dart';
import 'gst_document_card.dart';
import 'gst_workflow_widgets.dart';
import 'gstr1_context_bar.dart';
import 'reconcile_item_card.dart';
import 'reconcile_match_meter.dart';

/// Shared Invoice-design-context workspace for both Manage GSTR 2A and Manage GSTR 2B.
class Gst2a2bWorkspace extends StatefulWidget {
  final bool isGstr2b;
  final Gstr2a2bState state;
  final Gstr2a2bNotifier notifier;

  const Gst2a2bWorkspace({
    super.key,
    required this.isGstr2b,
    required this.state,
    required this.notifier,
  });

  @override
  State<Gst2a2bWorkspace> createState() => _Gst2a2bWorkspaceState();
}

class _Gst2a2bWorkspaceState extends State<Gst2a2bWorkspace> {
  bool _showSearchBar = false;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.state.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDocDetailsSheet(BuildContext context, GstSupplierDocModel doc) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? ColorManager.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: ColorManager.dashboardGreen.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        doc.docType.label,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: ColorManager.dashboardGreenDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        doc.invoiceNumber,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SheetDetailRow('Supplier Name', doc.supplierName),
                _SheetDetailRow('Supplier GSTIN', doc.supplierGstin),
                _SheetDetailRow('Invoice Date', doc.invoiceDate),
                _SheetDetailRow('GSTR-1 Status', '${doc.gstr1FilingStatus} (${doc.gstr1FilingDate})'),
                _SheetDetailRow('Taxpayer Type', doc.taxpayerType),
                if (widget.isGstr2b)
                  _SheetDetailRow('Original Invoice', doc.originalInvoiceNoDate),
                const Divider(height: 18),
                _SheetDetailRow('Taxable Amount', formatInr(doc.taxableAmount)),
                _SheetDetailRow('IGST / CGST / SGST',
                    '${formatInr(doc.igst)} / ${formatInr(doc.cgst)} / ${formatInr(doc.sgst)}'),
                _SheetDetailRow('Total Invoice Value', formatInr(doc.totalAmount)),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openRowActionSheet(BuildContext context, GstSupplierDocModel doc) {
    final isFiled = doc.gstr1FilingStatus == 'Filed';
    InvoiceRowActionSheet.show(
      context,
      docNo: doc.invoiceNumber,
      partyName: doc.supplierName,
      status: isFiled ? 'Active' : 'Pending',
      statusColor: isFiled ? ColorManager.primaryGreen : const Color(0xFFD97706),
      onActionSelected: (action) {
        switch (action) {
          case InvoiceRowAction.downloadInvoice:
          case InvoiceRowAction.allInOne:
            context.showSnackBar('Exported ${doc.invoiceNumber} to CSV/PDF');
          case InvoiceRowAction.edit:
          case InvoiceRowAction.restore:
            widget.notifier.setStep(2);
          case InvoiceRowAction.cancel:
          case InvoiceRowAction.delete:
            context.showSnackBar(
              'Action ${action.name} noted for ${doc.invoiceNumber}',
            );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = widget.state;
    final notifier = widget.notifier;
    final title = widget.isGstr2b ? 'Manage GSTR 2B' : 'Manage GSTR 2A';
    final shortCode = widget.isGstr2b ? 'GSTR 2B' : 'GSTR 2A';
    final hyphenCode = widget.isGstr2b ? 'GSTR-2B' : 'GSTR-2A';

    final hasFilters = state.selectedSupplierGstin != 'All GSTINs' ||
        state.selectedSupplierName != 'All Suppliers' ||
        state.selectedFilingStatus != 'All Statuses' ||
        state.searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      body: Column(
        children: [
          ModulePageHeader(
            title: title,
            subtitle: '${state.selectedPeriod} • Supplier Auto-Drafted ITC',
            bottomPadding: 14,
            hasActiveFilters: hasFilters || _showSearchBar,
            onSearchTap: () => setState(() => _showSearchBar = !_showSearchBar),
            onRefreshTap: () async {
              await notifier.downloadFromGstn();
              if (!context.mounted) return;
              context.showSnackBar('Refreshed $shortCode data for ${state.selectedPeriod}');
            },
          ),
          if (_showSearchBar)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: TextField(
                controller: _searchController,
                onChanged: notifier.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search supplier name, GSTIN or invoice no...',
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
                context.showSnackBar('$shortCode refreshed for ${state.selectedPeriod}');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  // Company & Period of Return selector card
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
                  // 3-step Carousel Tabs
                  SliverToBoxAdapter(
                    child: GstStepCarousel(
                      selectedIndex: state.selectedStep,
                      onChanged: notifier.setStep,
                      tabs: [
                        GstStepTabItem(
                          index: 0,
                          numberPrefix: '1',
                          label: 'Supplier Data ($shortCode)',
                          icon: Icons.description_outlined,
                        ),
                        const GstStepTabItem(
                          index: 1,
                          numberPrefix: '2',
                          label: 'My Data (Purchase)',
                          icon: Icons.receipt_long_outlined,
                        ),
                        const GstStepTabItem(
                          index: 2,
                          numberPrefix: '3',
                          label: 'Match & Reconcile',
                          icon: Icons.cloud_done_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),

                  SliverToBoxAdapter(
                    child: AnimatedTabContent(
                      tabIndex: state.selectedStep,
                      child: state.isDownloading
                          ? const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                children: [
                                  SkeletonListCard(),
                                  SkeletonListCard(),
                                  SkeletonListCard(),
                                ],
                              ),
                            )
                          : switch (state.selectedStep) {
                        0 => _buildSupplierStepBody(
                            context, state, notifier, shortCode, hyphenCode),
                        1 => _buildPurchaseStepBody(context, state, notifier),
                        _ => _buildReconcileStepBody(
                            context, state, notifier, hyphenCode),
                      },
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 28)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierStepBody(
    BuildContext context,
    Gstr2a2bState state,
    Gstr2a2bNotifier notifier,
    String shortCode,
    String hyphenCode,
  ) {
    final docs = state.filteredSupplierDocs;
    final allSelected =
        docs.isNotEmpty && docs.every((d) => state.selectedIds.contains(d.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GstActionNoticeBanner(
            title: 'Supplier Data (Same as $hyphenCode) | ${state.selectedPeriod}',
            primaryButtonLabel:
                widget.isGstr2b ? null : 'Download Supplier Data From GSTN',
            isLoading: state.isDownloading,
            onPrimaryTap: widget.isGstr2b
                ? null
                : () async {
                    await notifier.downloadFromGstn();
                    if (!context.mounted) return;
                    context.showSnackBar(
                        'Downloaded ${docs.length} supplier documents from GSTN');
                  },
            onRefreshTap: () async {
              await notifier.downloadFromGstn();
              if (!context.mounted) return;
              context.showSnackBar('$shortCode supplier table refreshed');
            },
            noticeText:
                'As a taxpayer you are not required to file $shortCode. This is a read-only document provided, so that you can have a record of all the invoices received from various supplier taxpayers in this month.',
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GstFilterSummaryPanel(
            typeOptions: GstInwardDocType.values.map((e) => e.label).toList(),
            selectedType: state.docType.label,
            onTypeChanged: (val) => notifier.setDocType(
              val == GstInwardDocType.cdn.label
                  ? GstInwardDocType.cdn
                  : GstInwardDocType.invoice,
            ),
            gstinOptions: state.availableSupplierGstins,
            selectedGstin: state.selectedSupplierGstin,
            onGstinChanged: notifier.setSupplierGstin,
            nameOptions: state.availableSupplierNames,
            selectedName: state.selectedSupplierName,
            onNameChanged: notifier.setSupplierName,
            filingStatusOptions:
                widget.isGstr2b ? null : const ['All Statuses', 'Filed', 'Not Filed'],
            selectedFilingStatus:
                widget.isGstr2b ? null : state.selectedFilingStatus,
            onFilingStatusChanged:
                widget.isGstr2b ? null : notifier.setFilingStatus,
            summary: state.supplierSummary,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GstEntriesToolbar(
            entriesLimit: state.entriesLimit,
            onLimitChanged: notifier.setEntriesLimit,
            allSelected: allSelected,
            selectedCount: state.selectedIds.length,
            onToggleSelectAll: docs.isEmpty ? null : notifier.toggleSelectAllSupplierDocs,
            onDownloadCsv: () => context.showSnackBar(
              'Downloading ${docs.length} $shortCode records as CSV...',
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (docs.isEmpty)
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
            itemCount: docs.length,
            itemBuilder: (context, idx) {
              final doc = docs[idx];
              return AnimatedListItem(
                index: idx,
                child: GstSupplierDocumentCard(
                  doc: doc,
                  isGstr2b: widget.isGstr2b,
                  isSelected: state.selectedIds.contains(doc.id),
                  onToggleSelect: () => notifier.toggleSelect(doc.id),
                  onActionTap: () => _openRowActionSheet(context, doc),
                  onViewTap: () => _openDocDetailsSheet(context, doc),
                  onShareTap: () => context.showSnackBar(
                    'Sharing ${doc.invoiceNumber} (${doc.supplierName})',
                  ),
                ),
              );
            },
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(
            docs.isEmpty
                ? 'Showing 0 to 0 of 0 records'
                : 'Showing 1 to ${docs.length} of ${docs.length} records',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              fontFamily: 'Inter',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPurchaseStepBody(
    BuildContext context,
    Gstr2a2bState state,
    Gstr2a2bNotifier notifier,
  ) {
    final bills = state.filteredPurchaseDocs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GstFilterSummaryPanel(
            typeOptions: GstInwardDocType.values.map((e) => e.label).toList(),
            selectedType: state.docType.label,
            onTypeChanged: (val) => notifier.setDocType(
              val == GstInwardDocType.cdn.label
                  ? GstInwardDocType.cdn
                  : GstInwardDocType.invoice,
            ),
            gstinOptions: state.availableSupplierGstins,
            selectedGstin: state.selectedSupplierGstin,
            onGstinChanged: notifier.setSupplierGstin,
            nameOptions: state.availableSupplierNames,
            selectedName: state.selectedSupplierName,
            onNameChanged: notifier.setSupplierName,
            summary: state.purchaseSummary,
          ),
        ),
        const SizedBox(height: 12),
        if (bills.isEmpty)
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
            itemCount: bills.length,
            itemBuilder: (context, idx) {
              final bill = bills[idx];
              return AnimatedListItem(
                index: idx,
                child: GstPurchaseBookCard(
                  doc: bill,
                  onViewTap: () => context.showSnackBar(
                    'Purchase Bill ${bill.billNumber} • ${bill.reconcileStatus}',
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildReconcileStepBody(
    BuildContext context,
    Gstr2a2bState state,
    Gstr2a2bNotifier notifier,
    String hyphenCode,
  ) {
    final items = state.filteredReconcileItems;
    final filters = ['All', 'Matched', 'Mismatch', 'Missing'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: ReconcileMatchMeter(
            matchedPercent: 52,
            mismatchPercent: 24,
            missingPercent: 24,
            claimableSummary: '₹ 1,10,732 ITC Verified',
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ElevatedButton.icon(
            onPressed: state.isReconciling
                ? null
                : () async {
                    await notifier.runReconcile();
                    if (!context.mounted) return;
                    context.showSnackBar(
                        'Books vs $hyphenCode reconciliation completed');
                  },
            icon: state.isReconciling
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.auto_fix_high_rounded, size: 18),
            label: Text(state.isReconciling
                ? 'Reconciling Purchase Register...'
                : 'Auto-Reconcile Books vs $hyphenCode'),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.dashboardGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filters.length,
            separatorBuilder: (context, idx) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final f = filters[idx];
              final active = f == state.reconcileFilter;
              return ChoiceChip(
                label: Text(f),
                selected: active,
                selectedColor: ColorManager.dashboardGreen,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : const Color(0xFF475569),
                ),
                onSelected: (_) => notifier.setReconcileFilter(f),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: WebEmptyState(
              message: 'No record found.',
              onResetFilters: () => notifier.setReconcileFilter('All'),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (context, idx) => AnimatedListItem(
              index: idx,
              child: ReconcileItemCard(item: items[idx]),
            ),
          ),
      ],
    );
  }
}

class _SheetDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _SheetDetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
