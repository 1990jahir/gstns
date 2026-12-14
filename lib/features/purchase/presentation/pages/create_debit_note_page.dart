import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/global_select_field.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../providers/purchase_provider.dart';
import '../widgets/debit_note_form_widgets.dart';

/// Full web-parity Create / Edit Debit Note page covering all fields from
/// https://gstsof.com/user/debit-notes/list:
/// Company Name, Vendor GSTIN, Debit Note No., Debit Note Date, Invoice No.,
/// Invoice Date, Invoice Amount, EWB No., Taxable Amount, Tax Slab, Reason & ITC.
class CreateDebitNotePage extends ConsumerStatefulWidget {
  final DebitNoteModel? existingNote;

  const CreateDebitNotePage({super.key, this.existingNote});

  @override
  ConsumerState<CreateDebitNotePage> createState() =>
      _CreateDebitNotePageState();
}

class _CreateDebitNotePageState extends ConsumerState<CreateDebitNotePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _dnNoCtrl;
  late final TextEditingController _dnDateCtrl;
  late final TextEditingController _vendorGstinCtrl;
  late final TextEditingController _invoiceNoCtrl;
  late final TextEditingController _invoiceDateCtrl;
  late final TextEditingController _invoiceAmountCtrl;
  late final TextEditingController _ewbNoCtrl;
  late final TextEditingController _taxableAmountCtrl;
  late final TextEditingController _notesCtrl;

  late String _selectedVendor;
  late String _reason;
  double _taxRate = 18.0;
  bool _reverseItc = true;

  static const _reasons = [
    'Purchase Return',
    'Post-Purchase Discount',
    'Deficiency in Service',
    'Quantity Shortfall',
    'Tax Overcharge',
    'Other',
  ];

  bool get _isEditing => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingNote;
    final notesCount = ref.read(debitNotesNotifierProvider).length;

    _selectedVendor = existing?.vendor ?? 'DEBNATH COMPANY';
    _reason = existing != null && _reasons.contains(existing.reason)
        ? existing.reason
        : _reasons.first;

    _dnNoCtrl = TextEditingController(
      text: existing?.debitNoteNo ?? 'GE /2026-27/${notesCount + 11}',
    );
    _dnDateCtrl = TextEditingController(
      text: existing?.date ?? _formatToday(),
    );
    _vendorGstinCtrl = TextEditingController(
      text: existing?.vendorGstin ?? 'URP',
    );
    _invoiceNoCtrl = TextEditingController(
      text: existing?.billRef ?? 'URP/2026-27/',
    );
    _invoiceDateCtrl = TextEditingController(
      text: existing?.invoiceDate ?? _formatToday(),
    );
    _invoiceAmountCtrl = TextEditingController(
      text: existing != null
          ? _stripNumber(existing.invoiceAmount).toStringAsFixed(2)
          : '',
    );
    _ewbNoCtrl = TextEditingController(
      text: existing?.ewbNo ?? 'N/A',
    );
    _taxableAmountCtrl = TextEditingController(
      text: existing != null
          ? _stripNumber(existing.taxableAmount).toStringAsFixed(2)
          : '',
    );
    _notesCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _dnNoCtrl.dispose();
    _dnDateCtrl.dispose();
    _vendorGstinCtrl.dispose();
    _invoiceNoCtrl.dispose();
    _invoiceDateCtrl.dispose();
    _invoiceAmountCtrl.dispose();
    _ewbNoCtrl.dispose();
    _taxableAmountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _formatToday() {
    final now = DateTime.now();
    final d = now.day.toString().padLeft(2, '0');
    final m = now.month.toString().padLeft(2, '0');
    return '$d/$m/${now.year}';
  }

  double _stripNumber(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  Color _statusColorFor(String status) {
    switch (status.toLowerCase()) {
      case 'cancelled':
        return const Color(0xFFD97706);
      case 'deleted':
        return const Color(0xFFDC2626);
      default:
        return ColorManager.dashboardGreen;
    }
  }

  double get _taxableVal =>
      double.tryParse(_taxableAmountCtrl.text.trim()) ?? 0.0;
  double get _invoiceAmtVal =>
      double.tryParse(_invoiceAmountCtrl.text.trim()) ?? 0.0;
  double get _gstAmount => _taxableVal * (_taxRate / 100);
  double get _totalDebit => _taxableVal + _gstAmount;

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ColorManager.dashboardGreen,
              onPrimary: ColorManager.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final d = picked.day.toString().padLeft(2, '0');
      final m = picked.month.toString().padLeft(2, '0');
      setState(() => controller.text = '$d/$m/${picked.year}');
    }
  }

  void _onVendorChanged(String? value, List<VendorModel> vendors) {
    if (value == null) return;
    setState(() {
      _selectedVendor = value;
      final match = vendors.where((v) => v.vendorName == value).firstOrNull;
      if (match != null) {
        _vendorGstinCtrl.text =
            match.gstin.trim().isEmpty ? 'URP' : match.gstin.trim();
      }
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final notesCount = ref.read(debitNotesNotifierProvider).length;
    final dnNo = _dnNoCtrl.text.trim();
    final gstin = _vendorGstinCtrl.text.trim().isEmpty
        ? 'URP'
        : _vendorGstinCtrl.text.trim().toUpperCase();
    final ewb = _ewbNoCtrl.text.trim().isEmpty ? 'N/A' : _ewbNoCtrl.text.trim();
    final invAmt = _invoiceAmtVal > 0 ? _invoiceAmtVal : _totalDebit;
    final status = widget.existingNote?.status ?? 'Active';

    final note = DebitNoteModel(
      slNo: widget.existingNote?.slNo ?? (notesCount + 1),
      debitNoteNo: dnNo,
      vendor: _selectedVendor,
      vendorGstin: gstin,
      billRef: _invoiceNoCtrl.text.trim(),
      invoiceDate: _invoiceDateCtrl.text.trim(),
      invoiceAmount: formatInr(invAmt, includeSymbol: false),
      date: _dnDateCtrl.text.trim(),
      ewbNo: ewb,
      taxableAmount: formatInr(_taxableVal, includeSymbol: false),
      amount: formatInr(_totalDebit),
      reason: _reason,
      status: status,
      statusColor: _statusColorFor(status),
    );

    final notifier = ref.read(debitNotesNotifierProvider.notifier);
    if (_isEditing) {
      notifier.updateDebitNote(widget.existingNote!.debitNoteNo, note);
    } else {
      notifier.addDebitNote(note);
    }

    context.showSnackBar(
      _isEditing
          ? 'Debit Note $dnNo updated successfully'
          : 'Debit Note $dnNo created (${note.amount})',
    );
    context.pop();
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefixText,
      labelStyle: getMediumStyle(
        color: const Color(0xFF64748B),
        fontSize: FontManager.s12,
      ),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: ColorManager.dashboardGreen, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vendors = ref.watch(vendorsListProvider);
    final vendorNames = <String>{
      'DEBNATH COMPANY',
      'MR SARKAR',
      'MUMBAI COMPONENTS',
      'LOCAL SUPPLIER TWO',
      ...vendors.map((v) => v.vendorName),
      _selectedVendor,
    }.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: ColorManager.primaryGreen,
        foregroundColor: ColorManager.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 62,
        titleSpacing: 0,
        leading: AppBackButton.appBarLeading(
          context,
          onPrimarySurface: true,
          onTap: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit Debit Note' : 'Create Debit Note',
              style: getBoldStyle(
                color: ColorManager.white,
                fontSize: FontManager.s18,
              ),
            ),
            Text(
              'Purchase return & GST ITC adjustment',
              style: getRegularStyle(
                color: ColorManager.white.withValues(alpha: 0.8),
                fontSize: FontManager.s11,
              ),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            DebitNoteSectionCard(
              title: 'Party & Debit Note Details',
              subtitle: 'Company Name, Vendor GSTIN & Debit Note No.',
              icon: Icons.storefront_rounded,
              child: Column(
                children: [
                  GlobalSelectField(
                    label: 'Company Name *',
                    hintText: 'Select Company / Vendor',
                    value: _selectedVendor,
                    items: vendorNames,
                    prefixIcon: Icons.storefront_outlined,
                    fillColor: const Color(0xFFF1F5F9),
                    onChanged: (val) => _onVendorChanged(val, vendors),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _vendorGstinCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: _inputDecoration(
                      label: 'Vendor GSTIN',
                      hint: 'e.g. 27ZZVTS1333J1ZV or URP',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: TextFormField(
                          controller: _dnNoCtrl,
                          decoration: _inputDecoration(
                            label: 'Debit Note No. *',
                            hint: 'GE /2026-27/11',
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 5,
                        child: DebitNoteDateField(
                          label: 'Debit Note Date *',
                          value: _dnDateCtrl.text,
                          onTap: () => _pickDate(_dnDateCtrl),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            DebitNoteSectionCard(
              title: 'Original Invoice Reference',
              subtitle: 'Invoice No., Invoice Date, Amount & EWB No.',
              icon: Icons.receipt_long_rounded,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: TextFormField(
                          controller: _invoiceNoCtrl,
                          decoration: _inputDecoration(
                            label: 'Invoice No. *',
                            hint: 'URP/2026-27/3',
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 5,
                        child: DebitNoteDateField(
                          label: 'Invoice Date *',
                          value: _invoiceDateCtrl.text,
                          onTap: () => _pickDate(_invoiceDateCtrl),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _invoiceAmountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: _inputDecoration(
                            label: 'Invoice Amount',
                            hint: '0.00',
                            prefixText: '₹ ',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _ewbNoCtrl,
                          decoration: _inputDecoration(
                            label: 'EWB No.',
                            hint: 'N/A or 12-digit EWB',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            DebitNoteSectionCard(
              title: 'Taxable Valuation & Reason',
              subtitle: 'Debit Taxable Amount, GST slab & compliance reason',
              icon: Icons.calculate_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _taxableAmountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: _inputDecoration(
                      label: 'Taxable Amount *',
                      hint: '0.00',
                      prefixText: '₹ ',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      final val = double.tryParse(v?.trim() ?? '');
                      if (val == null || val <= 0) {
                        return 'Enter taxable amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'GST Rate Slab',
                    style: getMediumStyle(
                      color: const Color(0xFF64748B),
                      fontSize: FontManager.s12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [0.0, 5.0, 12.0, 18.0, 28.0].map((rate) {
                      final selected = _taxRate == rate;
                      return ChoiceChip(
                        label: Text('${rate.toInt()}%'),
                        selected: selected,
                        selectedColor:
                            ColorManager.dashboardGreen.withValues(alpha: 0.16),
                        checkmarkColor: ColorManager.dashboardGreen,
                        labelStyle: getSemiBoldStyle(
                          color: selected
                              ? ColorManager.dashboardGreenDark
                              : const Color(0xFF64748B),
                          fontSize: FontManager.s12,
                        ),
                        side: BorderSide(
                          color: selected
                              ? ColorManager.dashboardGreen
                              : const Color(0xFFE2E8F0),
                        ),
                        onSelected: (_) => setState(() => _taxRate = rate),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  GlobalSelectField(
                    label: 'Reason for Debit Note',
                    hintText: 'Select Reason',
                    value: _reason,
                    items: _reasons,
                    prefixIcon: Icons.assignment_return_outlined,
                    fillColor: const Color(0xFFF1F5F9),
                    onChanged: (v) => setState(() => _reason = v),
                  ),
                  const SizedBox(height: 12),
                  DebitNoteItcSwitchCard(
                    value: _reverseItc,
                    onChanged: (v) => setState(() => _reverseItc = v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    decoration: _inputDecoration(
                      label: 'Remarks / Note (Optional)',
                      hint: 'Add return or adjustment remarks...',
                    ),
                  ),
                ],
              ),
            ),
            DebitNoteTaxSummaryCard(
              taxableFormatted: formatInr(_taxableVal),
              gstFormatted: formatInr(_gstAmount),
              totalFormatted: formatInr(_totalDebit),
              invoiceAmountFormatted: formatInr(
                _invoiceAmtVal > 0 ? _invoiceAmtVal : _totalDebit,
              ),
              taxRate: _taxRate,
              reverseItc: _reverseItc,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: ColorManager.white,
            border: const Border(top: BorderSide(color: Color(0xFFEAECEF))),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: getSemiBoldStyle(
                      color: const Color(0xFF64748B),
                      fontSize: FontManager.s14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: Icon(
                    _isEditing ? Icons.check_circle_rounded : Icons.save_rounded,
                    size: 18,
                  ),
                  label: Text(
                    _isEditing ? 'Update Debit Note' : 'Issue Debit Note',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.dashboardGreen,
                    foregroundColor: ColorManager.white,
                    minimumSize: const Size(0, 50),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
