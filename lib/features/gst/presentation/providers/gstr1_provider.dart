import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../../data/models/gst_models.dart';

/// Complete immutable state mirroring the web Manage GSTR-1 dashboard.
class Gstr1State {
  final String selectedCompany;
  final String selectedPeriod;
  final int activeStep; // 0: Prepare Data, 1: View My Invoices, 2: Upload to GSTIN, 3: File GSTR-1
  final String invoiceFilter;
  final bool isUploadedToGstin;
  final bool isFiled;
  final bool isCleared;
  final bool isBusy;
  final List<Gstr1SectionModel> frequentSections;
  final List<Gstr1SectionModel> invoiceLevelSections;
  final List<Gstr1SectionModel> summaryLevelSections;
  final List<Gstr1InvoiceEntry> invoices;

  const Gstr1State({
    required this.selectedCompany,
    required this.selectedPeriod,
    required this.activeStep,
    required this.invoiceFilter,
    required this.isUploadedToGstin,
    required this.isFiled,
    required this.isCleared,
    required this.isBusy,
    required this.frequentSections,
    required this.invoiceLevelSections,
    required this.summaryLevelSections,
    required this.invoices,
  });

  int get totalInvoices => isCleared ? 0 : invoices.length;

  double get totalTaxable => isCleared
      ? 0.0
      : invoices.fold<double>(0.0, (sum, e) => sum + e.taxableAmount);

  double get totalTax => isCleared
      ? 0.0
      : invoices.fold<double>(0.0, (sum, e) => sum + e.taxAmount);

  double get totalInvoiceValue => isCleared
      ? 0.0
      : invoices.fold<double>(0.0, (sum, e) => sum + e.totalValue);

  String get totalTaxableFormatted => formatInr(totalTaxable);
  String get totalTaxFormatted => formatInr(totalTax);
  String get totalInvoiceValueFormatted => formatInr(totalInvoiceValue);

  Gstr1State copyWith({
    String? selectedCompany,
    String? selectedPeriod,
    int? activeStep,
    String? invoiceFilter,
    bool? isUploadedToGstin,
    bool? isFiled,
    bool? isCleared,
    bool? isBusy,
    List<Gstr1SectionModel>? frequentSections,
    List<Gstr1SectionModel>? invoiceLevelSections,
    List<Gstr1SectionModel>? summaryLevelSections,
    List<Gstr1InvoiceEntry>? invoices,
  }) {
    return Gstr1State(
      selectedCompany: selectedCompany ?? this.selectedCompany,
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      activeStep: activeStep ?? this.activeStep,
      invoiceFilter: invoiceFilter ?? this.invoiceFilter,
      isUploadedToGstin: isUploadedToGstin ?? this.isUploadedToGstin,
      isFiled: isFiled ?? this.isFiled,
      isCleared: isCleared ?? this.isCleared,
      isBusy: isBusy ?? this.isBusy,
      frequentSections: frequentSections ?? this.frequentSections,
      invoiceLevelSections: invoiceLevelSections ?? this.invoiceLevelSections,
      summaryLevelSections: summaryLevelSections ?? this.summaryLevelSections,
      invoices: invoices ?? this.invoices,
    );
  }
}

const kGstr1Companies = <String>[
  '05AAACG2115R1ZN - GE T&D INDIA LIMITED',
  '19ABCDE1234F1Z5 - KUMAR ELECTRICALS',
  '27ZZVTS1333J1ZV - MUMBAI COMPONENTS',
];

const kGstr1Periods = <String>[
  'Nov 2026',
  'Oct 2026',
  'Sep 2026',
  'Aug 2026',
  'Jul 2026',
];

const List<Gstr1InvoiceEntry> _defaultInvoices = [
  Gstr1InvoiceEntry(
    invoiceNo: 'GE/2026-27/101',
    date: '04/11/2026',
    customerName: 'GE T&D INDIA LIMITED',
    gstin: '05AAACG2115R1ZN',
    tableType: 'B2B',
    taxableAmount: 52545.00,
    taxAmount: 5266.85,
    totalValue: 57811.85,
  ),
  Gstr1InvoiceEntry(
    invoiceNo: 'GE/2026-27/102',
    date: '09/11/2026',
    customerName: 'SIEMENS ENERGY INDIA',
    gstin: '27AAACS0764L1Z9',
    tableType: 'B2B',
    taxableAmount: 36000.00,
    taxAmount: 4480.00,
    totalValue: 40480.00,
  ),
  Gstr1InvoiceEntry(
    invoiceNo: 'RET/2026-27/014',
    date: '12/11/2026',
    customerName: 'Walk-in Retail Counter',
    gstin: 'URP',
    tableType: 'B2C Others',
    taxableAmount: 24800.00,
    taxAmount: 1240.00,
    totalValue: 26040.00,
  ),
  Gstr1InvoiceEntry(
    invoiceNo: 'RET/2026-27/015',
    date: '18/11/2026',
    customerName: 'Bengal Electrical Traders',
    gstin: 'URP',
    tableType: 'B2C Others',
    taxableAmount: 22000.00,
    taxAmount: 1100.00,
    totalValue: 23100.00,
  ),
  Gstr1InvoiceEntry(
    invoiceNo: 'RET/2026-27/016',
    date: '24/11/2026',
    customerName: 'Cash Retail Supply',
    gstin: 'URP',
    tableType: 'B2C Others',
    taxableAmount: 20000.00,
    taxAmount: 1000.00,
    totalValue: 21000.00,
  ),
];

const List<Gstr1SectionModel> _defaultFrequentSections = [
  Gstr1SectionModel(
    code: '4A,4B,4C,6B,6C',
    title: 'B2B (4A,4B,4C,6B,6C)',
    count: '2',
    taxableValue: '88,545.00',
    totalTax: '9,746.85',
    totalInvoiceValue: '98,291.85',
    categoryGroup: 'frequent',
  ),
  Gstr1SectionModel(
    code: '7',
    title: 'B2C Others (7)',
    count: '3',
    taxableValue: '66,800.00',
    totalTax: '3,340.00',
    totalInvoiceValue: '70,140.00',
    categoryGroup: 'frequent',
  ),
  Gstr1SectionModel(
    code: '12',
    title: 'HSN Summary of outward supplies (12)',
    count: '5',
    taxableValue: '1,54,714.28',
    totalTax: '13,037.67',
    totalInvoiceValue: '1,67,751.95',
    categoryGroup: 'frequent',
  ),
  Gstr1SectionModel(
    code: '13',
    title: 'Documents Series Summary (13)',
    count: '2',
    taxableValue: '-',
    totalTax: '-',
    totalInvoiceValue: '-',
    isDashValues: true,
    categoryGroup: 'frequent',
  ),
];

const List<Gstr1SectionModel> _defaultInvoiceLevelSections = [
  Gstr1SectionModel(
    code: '4A,4B,4C,6B,6C',
    title: 'B2B Invoices (4A, 4B, 4C, 6B, 6C)',
    count: '2',
    taxableValue: '88,545.00',
    totalTax: '9,746.85',
    totalInvoiceValue: '98,291.85',
    categoryGroup: 'invoice_level',
  ),
  Gstr1SectionModel(
    code: '5A,5B',
    title: 'B2C (Large) Invoices (5A, 5B)',
    count: '0',
    taxableValue: '0.00',
    totalTax: '0.00',
    totalInvoiceValue: '0.00',
    categoryGroup: 'invoice_level',
  ),
  Gstr1SectionModel(
    code: '9B',
    title: 'Credit / Debit Notes (Registered) (9B)',
    count: '0',
    taxableValue: '0.00',
    totalTax: '0.00',
    totalInvoiceValue: '0.00',
    categoryGroup: 'invoice_level',
  ),
  Gstr1SectionModel(
    code: '9B UR',
    title: 'Credit / Debit Notes (Unregistered) (9B)',
    count: '0',
    taxableValue: '0.00',
    totalTax: '0.00',
    totalInvoiceValue: '0.00',
    categoryGroup: 'invoice_level',
  ),
  Gstr1SectionModel(
    code: '6A',
    title: 'Export Invoices (6A)',
    count: '0',
    taxableValue: '0.00',
    totalTax: '0.00',
    totalInvoiceValue: '0.00',
    categoryGroup: 'invoice_level',
  ),
];

const List<Gstr1SectionModel> _defaultSummaryLevelSections = [
  Gstr1SectionModel(
    code: '7',
    title: 'B2C (Others) Summary (7)',
    count: '3',
    taxableValue: '66,800.00',
    totalTax: '3,340.00',
    totalInvoiceValue: '70,140.00',
    categoryGroup: 'summary_level',
  ),
  Gstr1SectionModel(
    code: '8',
    title: 'Nil Rated, Exempted & Non-GST (8)',
    count: '0',
    taxableValue: '0.00',
    totalTax: '0.00',
    totalInvoiceValue: '0.00',
    categoryGroup: 'summary_level',
  ),
  Gstr1SectionModel(
    code: '11A',
    title: 'Advances Received (11A)',
    count: '0',
    taxableValue: '0.00',
    totalTax: '0.00',
    totalInvoiceValue: '0.00',
    categoryGroup: 'summary_level',
  ),
  Gstr1SectionModel(
    code: '12',
    title: 'HSN Summary of outward supplies (12)',
    count: '5',
    taxableValue: '1,54,714.28',
    totalTax: '13,037.67',
    totalInvoiceValue: '1,67,751.95',
    categoryGroup: 'summary_level',
  ),
  Gstr1SectionModel(
    code: '13',
    title: 'Documents Issued Series Summary (13)',
    count: '2',
    taxableValue: '-',
    totalTax: '-',
    totalInvoiceValue: '-',
    isDashValues: true,
    categoryGroup: 'summary_level',
  ),
];

class Gstr1Notifier extends StateNotifier<Gstr1State> {
  Gstr1Notifier()
      : super(
          const Gstr1State(
            selectedCompany: '05AAACG2115R1ZN - GE T&D INDIA LIMITED',
            selectedPeriod: 'Nov 2026',
            activeStep: 0,
            invoiceFilter: 'All',
            isUploadedToGstin: false,
            isFiled: false,
            isCleared: false,
            isBusy: false,
            frequentSections: _defaultFrequentSections,
            invoiceLevelSections: _defaultInvoiceLevelSections,
            summaryLevelSections: _defaultSummaryLevelSections,
            invoices: _defaultInvoices,
          ),
        );

  void selectCompany(String company) {
    state = state.copyWith(selectedCompany: company);
  }

  void selectPeriod(String period) {
    state = state.copyWith(selectedPeriod: period);
  }

  void setActiveStep(int step) {
    state = state.copyWith(activeStep: step);
  }

  void setInvoiceFilter(String filter) {
    state = state.copyWith(invoiceFilter: filter);
  }

  void autocomputeData() {
    state = state.copyWith(
      isCleared: false,
      frequentSections: _defaultFrequentSections,
      invoiceLevelSections: _defaultInvoiceLevelSections,
      summaryLevelSections: _defaultSummaryLevelSections,
      invoices: _defaultInvoices,
    );
  }

  void deleteAllData() {
    final zeroedFreq = state.frequentSections
        .map(
          (s) => s.isDashValues
              ? s.copyWith(count: '0')
              : s.copyWith(
                  count: '0',
                  taxableValue: '0.00',
                  totalTax: '0.00',
                  totalInvoiceValue: '0.00',
                ),
        )
        .toList();
    final zeroedInv = state.invoiceLevelSections
        .map(
          (s) => s.copyWith(
            count: '0',
            taxableValue: '0.00',
            totalTax: '0.00',
            totalInvoiceValue: '0.00',
          ),
        )
        .toList();
    final zeroedSum = state.summaryLevelSections
        .map(
          (s) => s.isDashValues
              ? s.copyWith(count: '0')
              : s.copyWith(
                  count: '0',
                  taxableValue: '0.00',
                  totalTax: '0.00',
                  totalInvoiceValue: '0.00',
                ),
        )
        .toList();

    state = state.copyWith(
      isCleared: true,
      isUploadedToGstin: false,
      isFiled: false,
      frequentSections: zeroedFreq,
      invoiceLevelSections: zeroedInv,
      summaryLevelSections: zeroedSum,
    );
  }

  Future<void> uploadToGstin() async {
    state = state.copyWith(isBusy: true);
    await Future.delayed(const Duration(milliseconds: 500));
    state = state.copyWith(
      isBusy: false,
      isUploadedToGstin: true,
      invoices: [
        for (final inv in state.invoices) inv.copyWith(uploadStatus: 'Uploaded'),
      ],
    );
  }

  Future<void> fileReturn() async {
    state = state.copyWith(isBusy: true);
    await Future.delayed(const Duration(milliseconds: 600));
    state = state.copyWith(
      isBusy: false,
      isUploadedToGstin: true,
      isFiled: true,
      invoices: [
        for (final inv in state.invoices) inv.copyWith(uploadStatus: 'Filed'),
      ],
    );
  }

  Future<void> refresh() async {
    state = state.copyWith(isBusy: true);
    await Future.delayed(const Duration(milliseconds: 450));
    state = state.copyWith(isBusy: false);
  }
}

final gstr1NotifierProvider =
    StateNotifierProvider<Gstr1Notifier, Gstr1State>((ref) {
  return Gstr1Notifier();
});

final filteredGstr1InvoicesProvider = Provider<List<Gstr1InvoiceEntry>>((ref) {
  final state = ref.watch(gstr1NotifierProvider);
  if (state.isCleared) return const [];
  if (state.invoiceFilter == 'All') return state.invoices;
  return state.invoices
      .where((e) => e.tableType == state.invoiceFilter)
      .toList();
});
