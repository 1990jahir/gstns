import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../../data/models/gst_inward_models.dart';

/// Invoice-context expandable fintech card for GSTR-2A and GSTR-2B supplier documents.
class GstSupplierDocumentCard extends StatelessWidget {
  final GstSupplierDocModel doc;
  final bool isGstr2b;
  final bool isSelected;
  final VoidCallback onToggleSelect;
  final VoidCallback onActionTap;
  final VoidCallback onViewTap;
  final VoidCallback onShareTap;

  const GstSupplierDocumentCard({
    super.key,
    required this.doc,
    required this.isGstr2b,
    required this.isSelected,
    required this.onToggleSelect,
    required this.onActionTap,
    required this.onViewTap,
    required this.onShareTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFiled = doc.gstr1FilingStatus == 'Filed';
    final statusColor = isFiled ? ColorManager.primaryGreen : const Color(0xFFD97706);

    final fields = <CardMetaField>[
      CardMetaField(label: 'SL NO.', value: '${doc.slNo}'),
      CardMetaField(
        label: 'Supplier GSTIN',
        value: doc.supplierGstin,
        isBold: true,
        valueColor: ColorManager.dashboardGreenDark,
      ),
      if (!isGstr2b) ...[
        CardMetaField(label: 'GSTR1 Filing Status', value: doc.gstr1FilingStatus),
        CardMetaField(label: 'Taxpayer Type', value: doc.taxpayerType),
      ],
      CardMetaField(label: 'GSTR1 Filing Date', value: doc.gstr1FilingDate),
      CardMetaField(label: 'Invoice Number', value: doc.invoiceNumber),
      CardMetaField(label: 'Invoice Date', value: doc.invoiceDate),
      if (isGstr2b)
        CardMetaField(label: 'Original Invoice', value: doc.originalInvoiceNoDate),
      CardMetaField(label: 'Taxable Amount', value: formatInr(doc.taxableAmount)),
      CardMetaField(
        label: 'Total Tax',
        value: formatInr(doc.totalTax),
        isBold: true,
        valueColor: ColorManager.dashboardGreenDark,
      ),
      CardMetaField(
        label: 'IGST / CGST / SGST',
        value:
            '${formatInr(doc.igst)} / ${formatInr(doc.cgst)} / ${formatInr(doc.sgst)}',
      ),
    ];

    return ExpandableFintechCard(
      slNo: doc.slNo,
      primaryCode: doc.invoiceNumber,
      dateText: doc.invoiceDate,
      statusText: isGstr2b ? 'ITC: ${doc.itcAvailability}' : doc.gstr1FilingStatus,
      statusColor: statusColor,
      title: doc.supplierName,
      subtitle: 'GSTIN: ${doc.supplierGstin}',
      amountLabel: 'Invoice Value',
      amountValue: formatInr(doc.totalAmount),
      amountColor: ColorManager.dashboardGreenDark,
      extraBadgeText: doc.docType.label,
      extraBadgeColor: const Color(0xFF0284C7),
      showCheckbox: true,
      isSelected: isSelected,
      onSelectChanged: (_) => onToggleSelect(),
      showQuickActions: true,
      onActionsTap: onActionTap,
      onViewTap: onViewTap,
      onShareTap: onShareTap,
      expandedFields: fields,
    );
  }
}

/// Invoice-context expandable fintech card for Step 2 "My Data (Purchase)" ledger items.
class GstPurchaseBookCard extends StatelessWidget {
  final GstPurchaseBookDocModel doc;
  final VoidCallback onViewTap;

  const GstPurchaseBookCard({
    super.key,
    required this.doc,
    required this.onViewTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMatched = doc.reconcileStatus == 'Matched';
    final statusColor = isMatched
        ? ColorManager.primaryGreen
        : doc.reconcileStatus == 'Mismatch'
            ? const Color(0xFFD97706)
            : const Color(0xFFDC2626);

    return ExpandableFintechCard(
      slNo: doc.slNo,
      primaryCode: doc.billNumber,
      dateText: doc.billDate,
      statusText: doc.reconcileStatus,
      statusColor: statusColor,
      title: doc.supplierName,
      subtitle: 'GSTIN: ${doc.supplierGstin}',
      amountLabel: 'Purchase Value',
      amountValue: formatInr(doc.totalAmount),
      amountColor: ColorManager.dashboardGreenDark,
      extraBadgeText: doc.docType.label,
      extraBadgeColor: const Color(0xFF475569),
      showQuickActions: true,
      onViewTap: onViewTap,
      expandedFields: [
        CardMetaField(label: 'SL NO.', value: '${doc.slNo}'),
        CardMetaField(label: 'Supplier GSTIN', value: doc.supplierGstin),
        CardMetaField(label: 'Bill No.', value: doc.billNumber),
        CardMetaField(label: 'Bill Date', value: doc.billDate),
        CardMetaField(label: 'Taxable Amount', value: formatInr(doc.taxableAmount)),
        CardMetaField(
          label: 'Total Tax',
          value: formatInr(doc.totalTax),
          isBold: true,
          valueColor: ColorManager.dashboardGreenDark,
        ),
      ],
    );
  }
}

/// Invoice-context expandable fintech card for IMS records with inline Accept / Reject / Pending actions.
class ImsDocumentCard extends StatefulWidget {
  final ImsInvoiceModel item;
  final bool isSelected;
  final VoidCallback onToggleSelect;
  final ValueChanged<ImsActionStatus> onActionSelected;

  const ImsDocumentCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onToggleSelect,
    required this.onActionSelected,
  });

  @override
  State<ImsDocumentCard> createState() => _ImsDocumentCardState();
}

class _ImsDocumentCardState extends State<ImsDocumentCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final item = widget.item;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: widget.isSelected
              ? ColorManager.dashboardGreen
              : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
          width: widget.isSelected ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: widget.onToggleSelect,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Icon(
                            widget.isSelected
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            size: 20,
                            color: widget.isSelected
                                ? ColorManager.dashboardGreen
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          '#${item.slNo}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: ColorManager.dashboardGreenDark,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.invoiceNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: item.action.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.action.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: item.action.color,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.supplierName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : const Color(0xFF1E293B),
                                fontFamily: 'Inter',
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'GSTIN: ${item.supplierGstin} • ${item.invoiceType}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF64748B),
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatInr(item.totalAmount),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: ColorManager.dashboardGreenDark,
                              fontFamily: 'Inter',
                            ),
                          ),
                          Text(
                            'Tax: ${formatInr(item.totalTax)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // ACCEPT | REJECT | PENDING inline segmented action buttons (from IMS screenshot)
                  Row(
                    children: [
                      _ImsActionPill(
                        label: 'ACCEPT',
                        active: item.action == ImsActionStatus.accept,
                        color: ColorManager.primaryGreen,
                        onTap: () => widget.onActionSelected(ImsActionStatus.accept),
                      ),
                      const SizedBox(width: 8),
                      _ImsActionPill(
                        label: 'REJECT',
                        active: item.action == ImsActionStatus.reject,
                        color: const Color(0xFFDC2626),
                        onTap: () => widget.onActionSelected(ImsActionStatus.reject),
                      ),
                      const SizedBox(width: 8),
                      _ImsActionPill(
                        label: 'PENDING',
                        active: item.action == ImsActionStatus.pending,
                        color: const Color(0xFFD97706),
                        onTap: () => widget.onActionSelected(ImsActionStatus.pending),
                      ),
                      const Spacer(),
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: const Color(0xFF64748B),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: BoxDecoration(
                color: isDark ? ColorManager.darkSurface : const Color(0xFFF8FAFC),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                border: Border(
                  top: BorderSide(
                    color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
                  ),
                ),
              ),
              child: Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _MiniInfo(label: 'SL. NO.', value: '${item.slNo}'),
                  _MiniInfo(label: 'Invoice Date', value: item.invoiceDate),
                  _MiniInfo(label: 'Taxable Amount', value: formatInr(item.taxableAmount)),
                  _MiniInfo(label: 'IGST', value: formatInr(item.igst)),
                  _MiniInfo(label: 'CGST', value: formatInr(item.cgst)),
                  _MiniInfo(label: 'SGST', value: formatInr(item.sgst)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ImsActionPill extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _ImsActionPill({
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? color : color.withValues(alpha: 0.35),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : color,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final String label;
  final String value;

  const _MiniInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontFamily: 'Inter',
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}

/// Web-parity Metadata Summary Card for GSTR-3B Monthly Return (GSTIN, Legal Name, Return Period, Status, Due Date).
class Gstr3bMetadataOverviewCard extends StatelessWidget {
  final Gstr3bOverviewModel overview;
  final VoidCallback onSystemSummaryTap;
  final VoidCallback onHelpManualTap;

  const Gstr3bMetadataOverviewCard({
    super.key,
    required this.overview,
    required this.onSystemSummaryTap,
    required this.onHelpManualTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFiled = overview.status.toLowerCase() == 'filed';
    final statusColor = isFiled ? ColorManager.primaryGreen : const Color(0xFFD97706);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? ColorManager.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _OverviewMetaTile(
                icon: Icons.storefront_outlined,
                label: 'GSTIN',
                value: overview.gstin,
              ),
              const Divider(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _OverviewMetaTile(
                      icon: Icons.person_outline_rounded,
                      label: 'Legal Name',
                      value: overview.legalName,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OverviewMetaTile(
                      icon: Icons.calendar_today_outlined,
                      label: 'Return Period',
                      value: overview.returnPeriod,
                    ),
                  ),
                ],
              ),
              const Divider(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: ColorManager.dashboardGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: ColorManager.dashboardGreenDark,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF64748B),
                                  fontFamily: 'Inter',
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  overview.status,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OverviewMetaTile(
                      icon: Icons.event_available_outlined,
                      label: 'Due Date',
                      value: overview.dueDate,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Bottom Links: System generated summary status + Help Manual
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onSystemSummaryTap,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: ColorManager.dashboardGreenDark,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(
                                text: 'Click here',
                                style: TextStyle(
                                  color: ColorManager.dashboardGreenDark,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              TextSpan(
                                text:
                                    ' for system generated summary status for GSTR-3B.',
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFFCBD5E1)
                                      : const Color(0xFF334155),
                                ),
                              ),
                            ],
                          ),
                          style: const TextStyle(fontSize: 11.5, fontFamily: 'Inter'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onHelpManualTap,
              icon: const Icon(Icons.menu_book_outlined, size: 16),
              label: const Text('Help Manual'),
              style: TextButton.styleFrom(
                foregroundColor: ColorManager.dashboardGreenDark,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OverviewMetaTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _OverviewMetaTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: ColorManager.dashboardGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: ColorManager.dashboardGreenDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
