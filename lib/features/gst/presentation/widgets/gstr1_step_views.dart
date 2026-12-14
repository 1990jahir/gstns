import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/global_select_field.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../providers/gst_provider.dart';
import 'gstr1_section_card.dart';

/// Step 2 ("2 View My Invoices"): Period invoices list with table-type filters & Autocompute.
class Gstr1InvoicesStepView extends StatelessWidget {
  final Gstr1State state;
  final List<Gstr1InvoiceEntry> invoices;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onAutocompute;
  final VoidCallback onCreateInvoice;

  const Gstr1InvoicesStepView({
    super.key,
    required this.state,
    required this.invoices,
    required this.onFilterChanged,
    required this.onAutocompute,
    required this.onCreateInvoice,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const filters = ['All', 'B2B', 'B2C Others'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: filters.map((f) {
                    final selected = state.invoiceFilter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: selected,
                        selectedColor: ColorManager.dashboardGreen
                            .withValues(alpha: 0.16),
                        checkmarkColor: ColorManager.dashboardGreen,
                        labelStyle: getSemiBoldStyle(
                          fontSize: FontManager.s12,
                          color: selected
                              ? ColorManager.dashboardGreenDark
                              : (isDark
                                  ? ColorManager.darkTextSecondary
                                  : const Color(0xFF475569)),
                        ),
                        side: BorderSide(
                          color: selected
                              ? ColorManager.dashboardGreen
                              : (isDark
                                  ? ColorManager.darkBorder
                                  : const Color(0xFFE2E8F0)),
                        ),
                        onSelected: (_) => onFilterChanged(f),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onAutocompute,
              style: OutlinedButton.styleFrom(
                foregroundColor: ColorManager.dashboardGreen,
                side: const BorderSide(color: ColorManager.dashboardGreen),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.auto_fix_high_rounded, size: 15),
              label: const Text(
                'Autocompute',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (invoices.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? ColorManager.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color:
                    isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 40,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(height: 10),
                Text(
                  'No GSTR-1 invoices staged for ${state.selectedPeriod}',
                  style: getSemiBoldStyle(
                    fontSize: FontManager.s14,
                    color: isDark
                        ? ColorManager.darkTextPrimary
                        : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Run Autocompute to pull outward invoices or create a new invoice.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? ColorManager.darkTextSecondary
                        : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: onAutocompute,
                      child: const Text('Run Autocompute'),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: onCreateInvoice,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorManager.dashboardGreen,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Create Invoice'),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          for (final inv in invoices)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? ColorManager.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? ColorManager.darkBorder
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        inv.invoiceNo,
                        style: getBoldStyle(
                          fontSize: FontManager.s14,
                          color: ColorManager.dashboardGreen,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          inv.tableType,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: ColorManager.dashboardGreen
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          inv.uploadStatus,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: ColorManager.dashboardGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    inv.customerName,
                    style: getSemiBoldStyle(
                      fontSize: FontManager.s13,
                      color: isDark
                          ? ColorManager.darkTextPrimary
                          : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'GSTIN: ${inv.gstin} • Date: ${inv.date}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark
                          ? ColorManager.darkTextSecondary
                          : const Color(0xFF64748B),
                    ),
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Taxable: ${formatInr(inv.taxableAmount)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? ColorManager.darkTextSecondary
                              : const Color(0xFF475569),
                        ),
                      ),
                      Text(
                        'Tax: ${formatInr(inv.taxAmount)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? ColorManager.darkTextSecondary
                              : const Color(0xFF475569),
                        ),
                      ),
                      Text(
                        formatInr(inv.totalValue),
                        style: getBoldStyle(
                          fontSize: FontManager.s13,
                          color: isDark
                              ? ColorManager.darkTextPrimary
                              : const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

/// Step 3 ("3 Upload to GSTIN"): Portal upload summary and Upload CTA.
class Gstr1UploadStepView extends StatelessWidget {
  final Gstr1State state;
  final VoidCallback onUpload;
  final VoidCallback onDownloadJson;

  const Gstr1UploadStepView({
    super.key,
    required this.state,
    required this.onUpload,
    required this.onDownloadJson,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.cloud_upload_outlined,
                  color: Color(0xFF7C3AED),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upload GSTR-1 to GSTIN Portal',
                      style: getBoldStyle(
                        fontSize: FontManager.s15,
                        color: isDark
                            ? ColorManager.darkTextPrimary
                            : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Period: ${state.selectedPeriod} • ${state.totalInvoices} Documents',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SummaryPair(label: 'Taxable Supplies', value: state.totalTaxableFormatted, isDark: isDark),
          _SummaryPair(label: 'Total Output Tax', value: state.totalTaxFormatted, isDark: isDark),
          _SummaryPair(label: 'Total Invoice Value', value: state.totalInvoiceValueFormatted, isDark: isDark),
          _SummaryPair(
            label: 'Portal Sync Status',
            value: state.isUploadedToGstin ? 'Uploaded to GSTIN' : 'Pending Upload',
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onDownloadJson,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Download JSON'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ColorManager.dashboardGreen,
                    side: const BorderSide(color: ColorManager.dashboardGreen),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: state.isCleared || state.isBusy ? null : onUpload,
                  icon: const Icon(Icons.cloud_done_rounded, size: 18),
                  label: Text(
                    state.isUploadedToGstin ? 'Re-Upload GSTIN' : 'Upload to GSTIN',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.dashboardGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Step 4 ("4 File GSTR-1"): EVC/DSC declaration and return filing submission.
class Gstr1FileStepView extends StatefulWidget {
  final Gstr1State state;
  final VoidCallback onFileReturn;

  const Gstr1FileStepView({
    super.key,
    required this.state,
    required this.onFileReturn,
  });

  @override
  State<Gstr1FileStepView> createState() => _Gstr1FileStepViewState();
}

class _Gstr1FileStepViewState extends State<Gstr1FileStepView> {
  bool _declared = true;
  String _filingMode = 'EVC (Aadhaar / Registered Mobile OTP)';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = widget.state;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'File GSTR-1 Return',
            style: getBoldStyle(
              fontSize: FontManager.s16,
              color: isDark
                  ? ColorManager.darkTextPrimary
                  : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Verify return summary for ${state.selectedPeriod} and submit via EVC or DSC.',
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? ColorManager.darkTextSecondary
                  : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 14),
          GlobalSelectField(
            label: 'Verification Method',
            hintText: 'Select Verification Method',
            value: _filingMode,
            items: const [
              'EVC (Aadhaar / Registered Mobile OTP)',
              'DSC (Digital Signature Certificate)',
            ],
            prefixIcon: Icons.verified_user_outlined,
            onChanged: (val) => setState(() => _filingMode = val),
          ),
          const SizedBox(height: 14),
          CheckboxListTile(
            value: _declared,
            onChanged: (v) => setState(() => _declared = v ?? false),
            contentPadding: EdgeInsets.zero,
            activeColor: ColorManager.dashboardGreen,
            title: Text(
              'I hereby solemnly affirm and declare that the information given herein above is true and correct.',
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? ColorManager.darkTextPrimary
                    : const Color(0xFF334155),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: (!_declared || state.isCleared || state.isBusy)
                ? null
                : widget.onFileReturn,
            icon: Icon(
              state.isFiled ? Icons.verified_rounded : Icons.send_rounded,
              size: 18,
            ),
            label: Text(state.isFiled ? 'GSTR-1 Filed' : 'Proceed to File GSTR-1'),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.dashboardGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryPair extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _SummaryPair({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: isDark
                  ? ColorManager.darkTextSecondary
                  : const Color(0xFF64748B),
            ),
          ),
          Text(
            value,
            style: getSemiBoldStyle(
              fontSize: FontManager.s13,
              color: isDark
                  ? ColorManager.darkTextPrimary
                  : const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet displaying section details + View/Edit + Autocompute actions.
class Gstr1SectionDetailSheet {
  static void showSingleSection(
    BuildContext context, {
    required Gstr1SectionModel section,
    required VoidCallback onViewInvoices,
    required VoidCallback onAutocompute,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? ColorManager.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  section.title,
                  style: getBoldStyle(
                    fontSize: FontManager.s16,
                    color: isDark
                        ? ColorManager.darkTextPrimary
                        : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'GSTR-1 Table ${section.code}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ColorManager.dashboardGreen,
                  ),
                ),
                const SizedBox(height: 16),
                _SummaryPair(
                  label: 'Count of Documents',
                  value: section.count,
                  isDark: isDark,
                ),
                _SummaryPair(
                  label: 'Taxable Amount (A)',
                  value:
                      section.isDashValues ? '-' : '₹ ${section.taxableValue}',
                  isDark: isDark,
                ),
                _SummaryPair(
                  label: 'Tax Amount (B)',
                  value: section.isDashValues ? '-' : '₹ ${section.totalTax}',
                  isDark: isDark,
                ),
                _SummaryPair(
                  label: 'Total Invoice Value',
                  value: section.isDashValues
                      ? '-'
                      : '₹ ${section.totalInvoiceValue}',
                  isDark: isDark,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          onAutocompute();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ColorManager.dashboardGreen,
                          side: const BorderSide(
                              color: ColorManager.dashboardGreen),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
                        label: const Text('Autocompute'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          onViewInvoices();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorManager.dashboardGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.edit_note_rounded, size: 18),
                        label: const Text('View / Edit'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void showCategoryGroup(
    BuildContext context, {
    required String title,
    required List<Gstr1SectionModel> sections,
    required ValueChanged<Gstr1SectionModel> onSectionTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.78,
        ),
        decoration: BoxDecoration(
          color: isDark ? ColorManager.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: getBoldStyle(
                          fontSize: FontManager.s16,
                          color: isDark
                              ? ColorManager.darkTextPrimary
                              : const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: sections.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, index) => Gstr1SectionCard(
                    section: sections[index],
                    onViewTap: () {
                      Navigator.of(ctx).pop();
                      onSectionTap(sections[index]);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showImportSheet(
    BuildContext context, {
    required VoidCallback onSystemSync,
    required VoidCallback onExcelImport,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? ColorManager.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Import GSTR-1 Data',
                  style: getBoldStyle(
                    fontSize: FontManager.s16,
                    color: isDark
                        ? ColorManager.darkTextPrimary
                        : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose a source to populate GSTR-1 outward supply tables.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? ColorManager.darkTextSecondary
                        : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tileColor: isDark
                      ? ColorManager.darkCardSurface
                      : const Color(0xFFF0FDF4),
                  leading: const Icon(
                    Icons.sync_rounded,
                    color: ColorManager.dashboardGreen,
                  ),
                  title: const Text('Sync from GSTSOF Books'),
                  subtitle: const Text('Auto-pull sales invoices & credit notes'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onSystemSync();
                  },
                ),
                const SizedBox(height: 10),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tileColor: isDark
                      ? ColorManager.darkCardSurface
                      : const Color(0xFFF8FAFC),
                  leading: const Icon(
                    Icons.table_chart_outlined,
                    color: Color(0xFF2563EB),
                  ),
                  title: const Text('Import Excel / Tally / Busy JSON'),
                  subtitle: const Text('Upload government Excel template (.xlsx)'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onExcelImport();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
