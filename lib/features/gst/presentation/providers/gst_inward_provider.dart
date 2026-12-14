import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../data/models/gst_inward_models.dart';
import 'gst_provider.dart';

const List<String> kGstCompanies = [
  '05AAACG2115R1ZN - GE T&D INDIA LIMITED',
  '05AAACG2115R1ZN - GE T&D INDIA LIMITED (Primary)',
  '27AABCU9603R1ZM - APEX COMPONENTS PVT LTD',
  '07AADCB2230M1Z5 - BHARAT LOGISTICS LLP',
];

const List<String> kGstPeriods = [
  'Nov 2026',
  'Oct 2026',
  'Sep 2026',
  'Aug 2026',
  'Dec 2026',
];

const List<String> kImsTypes = [
  'All Other ITC',
  'Inward Supplies from ISD',
  'Import of Goods',
];

const List<String> kImsHeadings = [
  'B2B - Invoices',
  'B2B - Invoices (Amendments)',
  'B2B - Debit Notes',
  'B2B - Debit Notes (Amendments)',
  'B2B - Credit Notes',
  'B2B - Credit Notes (Amendments)',
  'ECO [9(5)] - Invoices',
  'ECO [9(5)] - Invoices (Amendments)',
];

/// Aggregate helper for any list of taxable GST documents.
GstFilterSummaryModel computeGstFilterSummary({
  required List<double> taxables,
  required List<double> igsts,
  required List<double> sgsts,
  required List<double> cgsts,
}) {
  if (taxables.isEmpty) return GstFilterSummaryModel.empty;
  double sumTaxable = 0;
  double sumIgst = 0;
  double sumSgst = 0;
  double sumCgst = 0;
  for (var i = 0; i < taxables.length; i++) {
    sumTaxable += taxables[i];
    sumIgst += igsts[i];
    sumSgst += sgsts[i];
    sumCgst += cgsts[i];
  }
  final totalTax = sumIgst + sumSgst + sumCgst;
  return GstFilterSummaryModel(
    totalInvoices: taxables.length,
    taxableAmount: sumTaxable,
    totalTax: totalTax,
    totalIgst: sumIgst,
    totalSgst: sumSgst,
    totalCgst: sumCgst,
    totalTransactions: sumTaxable + totalTax,
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// GSTR-2A & GSTR-2B STATE & NOTIFIERS
// ═══════════════════════════════════════════════════════════════════════════

class Gstr2a2bState {
  final bool isGstr2b;
  final String selectedCompany;
  final String selectedPeriod;
  final int selectedStep; // 0: Supplier Data, 1: My Data (Purchase), 2: Match & Reconcile
  final GstInwardDocType docType;
  final String selectedSupplierGstin;
  final String selectedSupplierName;
  final String selectedFilingStatus;
  final String searchQuery;
  final int entriesLimit; // 20, 50, 100
  final Set<String> selectedIds;
  final String reconcileFilter; // All, Matched, Mismatch, Missing
  final bool isDownloading;
  final bool isReconciling;
  final DateTime? lastSyncedAt;
  final List<GstSupplierDocModel> allSupplierDocs;
  final List<GstPurchaseBookDocModel> allPurchaseDocs;
  final List<Gstr2bReconcileItemModel> reconcileItems;

  const Gstr2a2bState({
    required this.isGstr2b,
    required this.selectedCompany,
    required this.selectedPeriod,
    this.selectedStep = 0,
    this.docType = GstInwardDocType.invoice,
    this.selectedSupplierGstin = 'All GSTINs',
    this.selectedSupplierName = 'All Suppliers',
    this.selectedFilingStatus = 'All Statuses',
    this.searchQuery = '',
    this.entriesLimit = 20,
    this.selectedIds = const {},
    this.reconcileFilter = 'All',
    this.isDownloading = false,
    this.isReconciling = false,
    this.lastSyncedAt,
    required this.allSupplierDocs,
    required this.allPurchaseDocs,
    required this.reconcileItems,
  });

  List<String> get availableSupplierGstins {
    final set = <String>{'All GSTINs'};
    for (final d in allSupplierDocs) {
      if (d.period == selectedPeriod) set.add(d.supplierGstin);
    }
    return set.toList();
  }

  List<String> get availableSupplierNames {
    final set = <String>{'All Suppliers'};
    for (final d in allSupplierDocs) {
      if (d.period == selectedPeriod) set.add(d.supplierName);
    }
    return set.toList();
  }

  List<GstSupplierDocModel> get filteredSupplierDocs {
    final q = searchQuery.trim().toLowerCase();
    return allSupplierDocs.where((d) {
      if (d.period != selectedPeriod) return false;
      if (d.docType != docType) return false;
      if (selectedSupplierGstin != 'All GSTINs' && d.supplierGstin != selectedSupplierGstin) {
        return false;
      }
      if (selectedSupplierName != 'All Suppliers' && d.supplierName != selectedSupplierName) {
        return false;
      }
      if (!isGstr2b && selectedFilingStatus != 'All Statuses') {
        if (selectedFilingStatus == 'Filed' && d.gstr1FilingStatus != 'Filed') return false;
        if (selectedFilingStatus == 'Not Filed' && d.gstr1FilingStatus == 'Filed') return false;
      }
      if (q.isNotEmpty) {
        final match = d.supplierName.toLowerCase().contains(q) ||
            d.supplierGstin.toLowerCase().contains(q) ||
            d.invoiceNumber.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).take(entriesLimit).toList();
  }

  List<GstPurchaseBookDocModel> get filteredPurchaseDocs {
    final q = searchQuery.trim().toLowerCase();
    return allPurchaseDocs.where((d) {
      if (d.period != selectedPeriod) return false;
      if (d.docType != docType) return false;
      if (selectedSupplierGstin != 'All GSTINs' && d.supplierGstin != selectedSupplierGstin) {
        return false;
      }
      if (selectedSupplierName != 'All Suppliers' && d.supplierName != selectedSupplierName) {
        return false;
      }
      if (q.isNotEmpty) {
        final match = d.supplierName.toLowerCase().contains(q) ||
            d.supplierGstin.toLowerCase().contains(q) ||
            d.billNumber.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).take(entriesLimit).toList();
  }

  List<Gstr2bReconcileItemModel> get filteredReconcileItems {
    final q = searchQuery.trim().toLowerCase();
    return reconcileItems.where((item) {
      if (reconcileFilter != 'All' && !item.status.toLowerCase().contains(reconcileFilter.toLowerCase())) {
        return false;
      }
      if (q.isNotEmpty) {
        final match = item.supplier.toLowerCase().contains(q) ||
            item.invoiceNo.toLowerCase().contains(q) ||
            item.status.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();
  }

  GstFilterSummaryModel get supplierSummary {
    final list = filteredSupplierDocs;
    return computeGstFilterSummary(
      taxables: list.map((e) => e.taxableAmount).toList(),
      igsts: list.map((e) => e.igst).toList(),
      sgsts: list.map((e) => e.sgst).toList(),
      cgsts: list.map((e) => e.cgst).toList(),
    );
  }

  GstFilterSummaryModel get purchaseSummary {
    final list = filteredPurchaseDocs;
    return computeGstFilterSummary(
      taxables: list.map((e) => e.taxableAmount).toList(),
      igsts: list.map((e) => e.igst).toList(),
      sgsts: list.map((e) => e.sgst).toList(),
      cgsts: list.map((e) => e.cgst).toList(),
    );
  }

  Gstr2a2bState copyWith({
    String? selectedCompany,
    String? selectedPeriod,
    int? selectedStep,
    GstInwardDocType? docType,
    String? selectedSupplierGstin,
    String? selectedSupplierName,
    String? selectedFilingStatus,
    String? searchQuery,
    int? entriesLimit,
    Set<String>? selectedIds,
    String? reconcileFilter,
    bool? isDownloading,
    bool? isReconciling,
    DateTime? lastSyncedAt,
    List<GstSupplierDocModel>? allSupplierDocs,
    List<GstPurchaseBookDocModel>? allPurchaseDocs,
    List<Gstr2bReconcileItemModel>? reconcileItems,
  }) {
    return Gstr2a2bState(
      isGstr2b: isGstr2b,
      selectedCompany: selectedCompany ?? this.selectedCompany,
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      selectedStep: selectedStep ?? this.selectedStep,
      docType: docType ?? this.docType,
      selectedSupplierGstin: selectedSupplierGstin ?? this.selectedSupplierGstin,
      selectedSupplierName: selectedSupplierName ?? this.selectedSupplierName,
      selectedFilingStatus: selectedFilingStatus ?? this.selectedFilingStatus,
      searchQuery: searchQuery ?? this.searchQuery,
      entriesLimit: entriesLimit ?? this.entriesLimit,
      selectedIds: selectedIds ?? this.selectedIds,
      reconcileFilter: reconcileFilter ?? this.reconcileFilter,
      isDownloading: isDownloading ?? this.isDownloading,
      isReconciling: isReconciling ?? this.isReconciling,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      allSupplierDocs: allSupplierDocs ?? this.allSupplierDocs,
      allPurchaseDocs: allPurchaseDocs ?? this.allPurchaseDocs,
      reconcileItems: reconcileItems ?? this.reconcileItems,
    );
  }
}

class Gstr2a2bNotifier extends StateNotifier<Gstr2a2bState> {
  Gstr2a2bNotifier({required bool isGstr2b})
      : super(Gstr2a2bState(
          isGstr2b: isGstr2b,
          selectedCompany: kGstCompanies.first,
          selectedPeriod: 'Nov 2026',
          allSupplierDocs: _seedSupplierDocs(isGstr2b: isGstr2b),
          allPurchaseDocs: _seedPurchaseDocs(),
          reconcileItems: _seedReconcileItems(),
        ));

  void setCompany(String company) => state = state.copyWith(selectedCompany: company);

  void setPeriod(String period) => state = state.copyWith(
        selectedPeriod: period,
        selectedSupplierGstin: 'All GSTINs',
        selectedSupplierName: 'All Suppliers',
        selectedIds: const {},
      );

  void setStep(int step) => state = state.copyWith(selectedStep: step, selectedIds: const {});

  void setDocType(GstInwardDocType type) =>
      state = state.copyWith(docType: type, selectedIds: const {});

  void setSupplierGstin(String gstin) => state = state.copyWith(selectedSupplierGstin: gstin);

  void setSupplierName(String name) => state = state.copyWith(selectedSupplierName: name);

  void setFilingStatus(String status) => state = state.copyWith(selectedFilingStatus: status);

  void setSearchQuery(String query) => state = state.copyWith(searchQuery: query);

  void setEntriesLimit(int limit) => state = state.copyWith(entriesLimit: limit);

  void setReconcileFilter(String filter) => state = state.copyWith(reconcileFilter: filter);

  void resetFilters() => state = state.copyWith(
        selectedSupplierGstin: 'All GSTINs',
        selectedSupplierName: 'All Suppliers',
        selectedFilingStatus: 'All Statuses',
        searchQuery: '',
        reconcileFilter: 'All',
        selectedIds: const {},
      );

  void toggleSelect(String id) {
    final next = Set<String>.from(state.selectedIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(selectedIds: next);
  }

  void toggleSelectAllSupplierDocs() {
    final visibleIds = state.filteredSupplierDocs.map((e) => e.id).toSet();
    final allSelected =
        visibleIds.isNotEmpty && visibleIds.every((id) => state.selectedIds.contains(id));
    state = state.copyWith(selectedIds: allSelected ? const {} : visibleIds);
  }

  Future<void> downloadFromGstn() async {
    state = state.copyWith(isDownloading: true);
    await Future.delayed(const Duration(milliseconds: 650));
    state = state.copyWith(
      isDownloading: false,
      lastSyncedAt: DateTime.now(),
    );
  }

  Future<void> runReconcile() async {
    state = state.copyWith(isReconciling: true);
    await Future.delayed(const Duration(milliseconds: 700));
    state = state.copyWith(isReconciling: false);
  }

  static List<GstSupplierDocModel> _seedSupplierDocs({required bool isGstr2b}) => [
        GstSupplierDocModel(
          id: 's-1',
          slNo: 1,
          period: 'Nov 2026',
          docType: GstInwardDocType.invoice,
          supplierGstin: '27ZZVTS1333J1ZV',
          supplierName: 'MUMBAI COMPONENTS',
          gstr1FilingStatus: 'Filed',
          gstr1FilingDate: '11/12/2026',
          taxpayerType: 'Regular',
          invoiceNumber: 'VINV/2026/0109',
          invoiceDate: '03/11/2026',
          originalInvoiceNoDate: '-',
          itcAvailability: 'Yes',
          taxableAmount: 221060.00,
          igst: 39790.80,
          cgst: 0,
          sgst: 0,
        ),
        GstSupplierDocModel(
          id: 's-2',
          slNo: 2,
          period: 'Nov 2026',
          docType: GstInwardDocType.invoice,
          supplierGstin: '33ZZVTS1222G1ZD',
          supplierName: 'CHENNAI PACKAGING',
          gstr1FilingStatus: 'Filed',
          gstr1FilingDate: '10/12/2026',
          taxpayerType: 'Regular',
          invoiceNumber: 'VINV/2026/0106',
          invoiceDate: '16/11/2026',
          originalInvoiceNoDate: '-',
          itcAvailability: 'Yes',
          taxableAmount: 396620.00,
          igst: 71391.60,
          cgst: 0,
          sgst: 0,
        ),
        GstSupplierDocModel(
          id: 's-3',
          slNo: 3,
          period: 'Nov 2026',
          docType: GstInwardDocType.invoice,
          supplierGstin: '05AABCC4521M1Z2',
          supplierName: 'DEHRADUN SWITCHGEAR LTD',
          gstr1FilingStatus: isGstr2b ? 'Filed' : 'Not Filed',
          gstr1FilingDate: isGstr2b ? '13/12/2026' : 'Pending',
          taxpayerType: 'Regular',
          invoiceNumber: 'DSL/26-27/448',
          invoiceDate: '21/11/2026',
          originalInvoiceNoDate: '-',
          itcAvailability: isGstr2b ? 'Yes' : 'Hold',
          taxableAmount: 145000.00,
          igst: 0,
          cgst: 13050.00,
          sgst: 13050.00,
        ),
        GstSupplierDocModel(
          id: 's-4',
          slNo: 4,
          period: 'Nov 2026',
          docType: GstInwardDocType.cdn,
          supplierGstin: '27ZZVTS1333J1ZV',
          supplierName: 'MUMBAI COMPONENTS',
          gstr1FilingStatus: 'Filed',
          gstr1FilingDate: '11/12/2026',
          taxpayerType: 'Regular',
          invoiceNumber: 'DN/2026/0018',
          invoiceDate: '24/11/2026',
          originalInvoiceNoDate: 'VINV/2026/0109 (03/11/2026)',
          itcAvailability: 'Yes',
          taxableAmount: 24500.00,
          igst: 4410.00,
          cgst: 0,
          sgst: 0,
        ),
        GstSupplierDocModel(
          id: 's-5',
          slNo: 1,
          period: 'Oct 2026',
          docType: GstInwardDocType.invoice,
          supplierGstin: '07ZZVTS1185F1ZW',
          supplierName: 'DELHI FURNITURE HOUSE',
          gstr1FilingStatus: 'Filed',
          gstr1FilingDate: '11/11/2026',
          taxpayerType: 'Regular',
          invoiceNumber: 'VINV/2026/0105',
          invoiceDate: '10/10/2026',
          originalInvoiceNoDate: '-',
          itcAvailability: 'Yes',
          taxableAmount: 73500.00,
          igst: 13230.00,
          cgst: 0,
          sgst: 0,
        ),
      ];

  static List<GstPurchaseBookDocModel> _seedPurchaseDocs() => const [
        GstPurchaseBookDocModel(
          id: 'p-1',
          slNo: 1,
          period: 'Nov 2026',
          docType: GstInwardDocType.invoice,
          supplierGstin: '27ZZVTS1333J1ZV',
          supplierName: 'MUMBAI COMPONENTS',
          billNumber: 'VINV/2026/0109',
          billDate: '03/11/2026',
          taxableAmount: 221060.00,
          igst: 39790.80,
          cgst: 0,
          sgst: 0,
          reconcileStatus: 'Matched',
        ),
        GstPurchaseBookDocModel(
          id: 'p-2',
          slNo: 2,
          period: 'Nov 2026',
          docType: GstInwardDocType.invoice,
          supplierGstin: '33ZZVTS1222G1ZD',
          supplierName: 'CHENNAI PACKAGING',
          billNumber: 'VINV/2026/0106',
          billDate: '16/11/2026',
          taxableAmount: 394120.00,
          igst: 70941.60,
          cgst: 0,
          sgst: 0,
          reconcileStatus: 'Mismatch',
        ),
        GstPurchaseBookDocModel(
          id: 'p-3',
          slNo: 3,
          period: 'Nov 2026',
          docType: GstInwardDocType.invoice,
          supplierGstin: '05AAACD1920P1Z8',
          supplierName: 'DEBNATH COMPANY',
          billNumber: 'URP/2026-27/2',
          billDate: '19/11/2026',
          taxableAmount: 24026.40,
          igst: 0,
          cgst: 2162.38,
          sgst: 2162.38,
          reconcileStatus: 'Missing in Portal',
        ),
      ];

  static List<Gstr2bReconcileItemModel> _seedReconcileItems() => [
        const Gstr2bReconcileItemModel(
          supplier: 'MUMBAI COMPONENTS',
          invoiceNo: 'VINV/2026/0109',
          date: '03/11/2026',
          booksTax: '₹ 39,790.80',
          portalTax: '₹ 39,790.80',
          status: 'Matched',
          statusColor: ColorManager.primaryGreen,
          discrepancy: 'None - Exact Taxable & IGST Match',
        ),
        const Gstr2bReconcileItemModel(
          supplier: 'CHENNAI PACKAGING',
          invoiceNo: 'VINV/2026/0106',
          date: '16/11/2026',
          booksTax: '₹ 70,941.60',
          portalTax: '₹ 71,391.60',
          status: 'Value Mismatch',
          statusColor: Color(0xFFD97706),
          discrepancy: 'Difference of ₹ 450.00 in IGST vs GSTR-1 portal data',
        ),
        const Gstr2bReconcileItemModel(
          supplier: 'DEBNATH COMPANY',
          invoiceNo: 'URP/2026-27/2',
          date: '19/11/2026',
          booksTax: '₹ 4,324.76',
          portalTax: '₹ 0.00',
          status: 'Missing in Portal',
          statusColor: Color(0xFFDC2626),
          discrepancy: 'Present in Purchase Register; not uploaded by supplier',
        ),
        const Gstr2bReconcileItemModel(
          supplier: 'DEHRADUN SWITCHGEAR LTD',
          invoiceNo: 'DSL/26-27/448',
          date: '21/11/2026',
          booksTax: '₹ 0.00',
          portalTax: '₹ 26,100.00',
          status: 'Missing in Books',
          statusColor: Color(0xFF2563EB),
          discrepancy: 'Auto-drafted on GSTN; pending entry in Purchase Register',
        ),
      ];
}

final gstr2aProvider =
    StateNotifierProvider<Gstr2a2bNotifier, Gstr2a2bState>(
  (ref) => Gstr2a2bNotifier(isGstr2b: false),
);

final gstr2bProvider =
    StateNotifierProvider<Gstr2a2bNotifier, Gstr2a2bState>(
  (ref) => Gstr2a2bNotifier(isGstr2b: true),
);

// ═══════════════════════════════════════════════════════════════════════════
// IMS (INVOICE MANAGEMENT SYSTEM) STATE & NOTIFIER
// ═══════════════════════════════════════════════════════════════════════════

class ImsState {
  final String selectedCompany;
  final String selectedPeriod;
  final int selectedTab; // 0: 1. Inward Supplies, 1: 2. Outward Supplies
  final String selectedType; // All Other ITC, Inward Supplies from ISD, Import of Goods
  final String selectedHeading; // B2B - Invoices, etc.
  final String selectedSupplierGstin;
  final String selectedSupplierName;
  final String searchQuery;
  final int entriesLimit;
  final Set<String> selectedIds;
  final bool isDownloading;
  final bool isComputingGstr2b;
  final DateTime? gstr2bComputedAt;
  final List<ImsInvoiceModel> allItems;

  const ImsState({
    required this.selectedCompany,
    required this.selectedPeriod,
    this.selectedTab = 0,
    this.selectedType = 'All Other ITC',
    this.selectedHeading = 'B2B - Invoices',
    this.selectedSupplierGstin = 'All GSTINs',
    this.selectedSupplierName = 'All Suppliers',
    this.searchQuery = '',
    this.entriesLimit = 20,
    this.selectedIds = const {},
    this.isDownloading = false,
    this.isComputingGstr2b = false,
    this.gstr2bComputedAt,
    required this.allItems,
  });

  List<ImsInvoiceModel> get scopedByTabTypeHeading {
    final isInward = selectedTab == 0;
    return allItems.where((e) {
      if (e.isInward != isInward) return false;
      if (e.period != selectedPeriod) return false;
      if (e.typeCategory != selectedType) return false;
      if (e.heading != selectedHeading) return false;
      return true;
    }).toList();
  }

  List<ImsInvoiceModel> get filteredItems {
    final q = searchQuery.trim().toLowerCase();
    return scopedByTabTypeHeading.where((e) {
      if (selectedSupplierGstin != 'All GSTINs' && e.supplierGstin != selectedSupplierGstin) {
        return false;
      }
      if (selectedSupplierName != 'All Suppliers' && e.supplierName != selectedSupplierName) {
        return false;
      }
      if (q.isNotEmpty) {
        final match = e.supplierName.toLowerCase().contains(q) ||
            e.supplierGstin.toLowerCase().contains(q) ||
            e.invoiceNumber.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).take(entriesLimit).toList();
  }

  List<String> get availableSupplierGstins {
    final set = <String>{'All GSTINs'};
    for (final d in scopedByTabTypeHeading) {
      set.add(d.supplierGstin);
    }
    return set.toList();
  }

  List<String> get availableSupplierNames {
    final set = <String>{'All Suppliers'};
    for (final d in scopedByTabTypeHeading) {
      set.add(d.supplierName);
    }
    return set.toList();
  }

  int get acceptCount =>
      scopedByTabTypeHeading.where((e) => e.action == ImsActionStatus.accept).length;
  int get rejectCount =>
      scopedByTabTypeHeading.where((e) => e.action == ImsActionStatus.reject).length;
  int get pendingCount =>
      scopedByTabTypeHeading.where((e) => e.action == ImsActionStatus.pending).length;
  int get noActionCount =>
      scopedByTabTypeHeading.where((e) => e.action == ImsActionStatus.noAction).length;
  int get totalCount => scopedByTabTypeHeading.length;

  GstFilterSummaryModel get filterSummary {
    final list = filteredItems;
    return computeGstFilterSummary(
      taxables: list.map((e) => e.taxableAmount).toList(),
      igsts: list.map((e) => e.igst).toList(),
      sgsts: list.map((e) => e.sgst).toList(),
      cgsts: list.map((e) => e.cgst).toList(),
    );
  }

  ImsState copyWith({
    String? selectedCompany,
    String? selectedPeriod,
    int? selectedTab,
    String? selectedType,
    String? selectedHeading,
    String? selectedSupplierGstin,
    String? selectedSupplierName,
    String? searchQuery,
    int? entriesLimit,
    Set<String>? selectedIds,
    bool? isDownloading,
    bool? isComputingGstr2b,
    DateTime? gstr2bComputedAt,
    List<ImsInvoiceModel>? allItems,
  }) {
    return ImsState(
      selectedCompany: selectedCompany ?? this.selectedCompany,
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      selectedTab: selectedTab ?? this.selectedTab,
      selectedType: selectedType ?? this.selectedType,
      selectedHeading: selectedHeading ?? this.selectedHeading,
      selectedSupplierGstin: selectedSupplierGstin ?? this.selectedSupplierGstin,
      selectedSupplierName: selectedSupplierName ?? this.selectedSupplierName,
      searchQuery: searchQuery ?? this.searchQuery,
      entriesLimit: entriesLimit ?? this.entriesLimit,
      selectedIds: selectedIds ?? this.selectedIds,
      isDownloading: isDownloading ?? this.isDownloading,
      isComputingGstr2b: isComputingGstr2b ?? this.isComputingGstr2b,
      gstr2bComputedAt: gstr2bComputedAt ?? this.gstr2bComputedAt,
      allItems: allItems ?? this.allItems,
    );
  }
}

class ImsNotifier extends StateNotifier<ImsState> {
  ImsNotifier()
      : super(ImsState(
          selectedCompany: '05AAACG2115R1ZN - GE T&D INDIA LIMITED (Primary)',
          selectedPeriod: 'Nov 2026',
          allItems: _seedImsItems(),
        ));

  void setCompany(String company) => state = state.copyWith(selectedCompany: company);

  void setPeriod(String period) => state = state.copyWith(
        selectedPeriod: period,
        selectedSupplierGstin: 'All GSTINs',
        selectedSupplierName: 'All Suppliers',
        selectedIds: const {},
      );

  void setTab(int tab) => state = state.copyWith(
        selectedTab: tab,
        selectedSupplierGstin: 'All GSTINs',
        selectedSupplierName: 'All Suppliers',
        selectedIds: const {},
      );

  void setType(String type) => state = state.copyWith(
        selectedType: type,
        selectedIds: const {},
      );

  void setHeading(String heading) => state = state.copyWith(
        selectedHeading: heading,
        selectedIds: const {},
      );

  void setSupplierGstin(String gstin) => state = state.copyWith(selectedSupplierGstin: gstin);

  void setSupplierName(String name) => state = state.copyWith(selectedSupplierName: name);

  void setSearchQuery(String query) => state = state.copyWith(searchQuery: query);

  void setEntriesLimit(int limit) => state = state.copyWith(entriesLimit: limit);

  void resetFilters() => state = state.copyWith(
        selectedSupplierGstin: 'All GSTINs',
        selectedSupplierName: 'All Suppliers',
        searchQuery: '',
        selectedIds: const {},
      );

  void toggleSelect(String id) {
    final next = Set<String>.from(state.selectedIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(selectedIds: next);
  }

  void toggleSelectAll() {
    final visible = state.filteredItems.map((e) => e.id).toSet();
    final allSelected =
        visible.isNotEmpty && visible.every((id) => state.selectedIds.contains(id));
    state = state.copyWith(selectedIds: allSelected ? const {} : visible);
  }

  void setItemAction(String id, ImsActionStatus action) {
    final updated = state.allItems
        .map((item) => item.id == id ? item.copyWith(action: action) : item)
        .toList();
    state = state.copyWith(allItems: updated);
  }

  void bulkSetAction(ImsActionStatus action) {
    if (state.selectedIds.isEmpty) return;
    final ids = state.selectedIds;
    final updated = state.allItems
        .map((item) => ids.contains(item.id) ? item.copyWith(action: action) : item)
        .toList();
    state = state.copyWith(allItems: updated, selectedIds: const {});
  }

  Future<void> downloadFromGstn() async {
    state = state.copyWith(isDownloading: true);
    await Future.delayed(const Duration(milliseconds: 650));
    state = state.copyWith(isDownloading: false);
  }

  Future<void> computeGstr2b() async {
    state = state.copyWith(isComputingGstr2b: true);
    await Future.delayed(const Duration(milliseconds: 700));
    state = state.copyWith(
      isComputingGstr2b: false,
      gstr2bComputedAt: DateTime.now(),
    );
  }

  static List<ImsInvoiceModel> _seedImsItems() => const [
        ImsInvoiceModel(
          id: 'ims-1',
          slNo: 1,
          isInward: true,
          period: 'Nov 2026',
          typeCategory: 'All Other ITC',
          heading: 'B2B - Invoices',
          supplierGstin: '27ZZVTS1333J1ZV',
          supplierName: 'MUMBAI COMPONENTS',
          invoiceNumber: 'VINV/2026/0109',
          invoiceDate: '03/11/2026',
          invoiceType: 'Regular',
          taxableAmount: 221060.00,
          igst: 39790.80,
          cgst: 0,
          sgst: 0,
          action: ImsActionStatus.accept,
        ),
        ImsInvoiceModel(
          id: 'ims-2',
          slNo: 2,
          isInward: true,
          period: 'Nov 2026',
          typeCategory: 'All Other ITC',
          heading: 'B2B - Invoices',
          supplierGstin: '33ZZVTS1222G1ZD',
          supplierName: 'CHENNAI PACKAGING',
          invoiceNumber: 'VINV/2026/0106',
          invoiceDate: '16/11/2026',
          invoiceType: 'Regular',
          taxableAmount: 396620.00,
          igst: 71391.60,
          cgst: 0,
          sgst: 0,
          action: ImsActionStatus.noAction,
        ),
        ImsInvoiceModel(
          id: 'ims-3',
          slNo: 3,
          isInward: true,
          period: 'Nov 2026',
          typeCategory: 'All Other ITC',
          heading: 'B2B - Invoices',
          supplierGstin: '05AABCC4521M1Z2',
          supplierName: 'DEHRADUN SWITCHGEAR LTD',
          invoiceNumber: 'DSL/26-27/448',
          invoiceDate: '21/11/2026',
          invoiceType: 'Regular',
          taxableAmount: 145000.00,
          igst: 0,
          cgst: 13050.00,
          sgst: 13050.00,
          action: ImsActionStatus.pending,
        ),
        ImsInvoiceModel(
          id: 'ims-4',
          slNo: 1,
          isInward: true,
          period: 'Nov 2026',
          typeCategory: 'All Other ITC',
          heading: 'B2B - Debit Notes',
          supplierGstin: '27ZZVTS1333J1ZV',
          supplierName: 'MUMBAI COMPONENTS',
          invoiceNumber: 'DN/2026/0018',
          invoiceDate: '24/11/2026',
          invoiceType: 'Debit Note',
          taxableAmount: 24500.00,
          igst: 4410.00,
          cgst: 0,
          sgst: 0,
          action: ImsActionStatus.noAction,
        ),
        ImsInvoiceModel(
          id: 'ims-5',
          slNo: 1,
          isInward: false,
          period: 'Nov 2026',
          typeCategory: 'All Other ITC',
          heading: 'B2B - Invoices',
          supplierGstin: '29AABCT1234K1Z1',
          supplierName: 'KARNATAKA GRID CORP',
          invoiceNumber: 'GE/2026-27/114',
          invoiceDate: '18/11/2026',
          invoiceType: 'Regular',
          taxableAmount: 185000.00,
          igst: 33300.00,
          cgst: 0,
          sgst: 0,
          action: ImsActionStatus.accept,
        ),
      ];
}

final imsProvider = StateNotifierProvider<ImsNotifier, ImsState>(
  (ref) => ImsNotifier(),
);

// ═══════════════════════════════════════════════════════════════════════════
// GSTR-3B STATE & NOTIFIER
// ═══════════════════════════════════════════════════════════════════════════

class Gstr3bState {
  final Gstr3bOverviewModel overview;
  final bool isFetching;

  const Gstr3bState({
    required this.overview,
    this.isFetching = false,
  });

  Gstr3bState copyWith({
    Gstr3bOverviewModel? overview,
    bool? isFetching,
  }) {
    return Gstr3bState(
      overview: overview ?? this.overview,
      isFetching: isFetching ?? this.isFetching,
    );
  }
}

class Gstr3bNotifier extends StateNotifier<Gstr3bState> {
  Gstr3bNotifier()
      : super(const Gstr3bState(
          overview: Gstr3bOverviewModel(
            gstin: '05AAACG2115R1ZN - GE T&D INDIA LIMITED',
            legalName: 'GE T&D INDIA LIMITED',
            returnPeriod: 'Nov 2026',
            status: 'Pending',
            dueDate: '20/12/2026',
            outputLiability: 92628.31,
            eligibleItc: 58498.31,
            cashPayable: 34130.00,
            creditUtilized: 58498.31,
            lateFeeInterest: 0.0,
          ),
        ));

  void setPeriod(String period) {
    final isOct = period == 'Oct 2026';
    state = state.copyWith(
      overview: state.overview.copyWith(
        returnPeriod: period,
        status: isOct ? 'Filed' : 'Pending',
        dueDate: isOct ? '20/11/2026' : '20/12/2026',
        outputLiability: isOct ? 84210.00 : 92628.31,
        eligibleItc: isOct ? 51400.00 : 58498.31,
        cashPayable: isOct ? 32810.00 : 34130.00,
      ),
    );
  }

  void setCompany(String company) {
    final parts = company.split(' - ');
    final legal = parts.length > 1 ? parts.sublist(1).join(' - ') : company;
    state = state.copyWith(
      overview: state.overview.copyWith(
        gstin: company,
        legalName: legal,
      ),
    );
  }

  Future<void> fetchGstr3b() async {
    state = state.copyWith(isFetching: true);
    await Future.delayed(const Duration(milliseconds: 650));
    state = state.copyWith(
      isFetching: false,
      overview: state.overview.copyWith(lastFetchedAt: DateTime.now()),
    );
  }

  void fileReturn() {
    state = state.copyWith(
      overview: state.overview.copyWith(status: 'Filed'),
    );
  }
}

final gstr3bProvider = StateNotifierProvider<Gstr3bNotifier, Gstr3bState>(
  (ref) => Gstr3bNotifier(),
);
