import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../data/models/purchase_models.dart';
import '../../domain/repositories/purchase_repository.dart';

export '../../data/models/purchase_models.dart';
export 'debit_notes_provider.dart';

final purchaseRepositoryProvider = Provider((ref) => PurchaseRepository());

final vendorsListProvider = StateProvider<List<VendorModel>>((ref) {
  return PurchaseRepository.defaultFallbackVendors;
});

class VendorState {
  final bool isLoading;
  final String? errorMessage;
  final String? statusMessage;
  final bool isUsingFallback;

  const VendorState({
    this.isLoading = false,
    this.errorMessage,
    this.statusMessage,
    this.isUsingFallback = false,
  });

  VendorState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? statusMessage,
    bool? isUsingFallback,
  }) {
    return VendorState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      statusMessage: statusMessage,
      isUsingFallback: isUsingFallback ?? this.isUsingFallback,
    );
  }
}

class VendorNotifier extends StateNotifier<VendorState> {
  final PurchaseRepository _repository;
  final Ref _ref;

  VendorNotifier(this._repository, this._ref) : super(const VendorState());

  Future<void> refreshVendors({String? search, String? status}) async {
    state = state.copyWith(isLoading: true, errorMessage: null, statusMessage: null);
    final res = await _repository.fetchVendors(
      search: search,
      status: status,
      perPage: _ref.read(vendorEntriesPerPageProvider),
    );
    if (res.isSuccess && res.data != null) {
      if (!res.isFallback || _ref.read(vendorsListProvider).isEmpty) {
        _ref.read(vendorsListProvider.notifier).state = res.data!;
      }
      state = state.copyWith(
        isLoading: false,
        statusMessage: res.message,
        isUsingFallback: res.isFallback,
      );
    } else {
      state = state.copyWith(isLoading: false, errorMessage: res.displayMessage);
    }
  }

  Future<bool> createVendor(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, errorMessage: null, statusMessage: null);
    final res = await _repository.createVendor(data);
    if (res.isSuccess) {
      if (res.data != null) {
        final existing = _ref.read(vendorsListProvider);
        final party = res.data!;
        final created = VendorModel(
          id: party.id,
          slNo: existing.length + 1,
          vendorName: party.displayName.isNotEmpty
              ? party.displayName
              : (data['company_name'] ?? data['first_name'] ?? '').toString(),
          tradeName: party.companyName ?? data['trade_name']?.toString() ?? '-',
          gstin: party.gstin ?? data['gstin']?.toString() ?? 'URP',
          pan: party.pan ?? data['pan']?.toString() ?? '-',
          phone: party.mobile ?? data['mobile']?.toString() ?? '-',
          email: party.email ?? data['email']?.toString() ?? '-',
          state: data['state_name']?.toString() ?? 'Maharashtra',
          totalPayable: '₹ 0.00',
          status: party.status.toLowerCase() == 'inactive' ? 'Inactive' : 'Active',
        );
        _ref.read(vendorsListProvider.notifier).state = [created, ...existing];
      }
      state = state.copyWith(
        isLoading: false,
        statusMessage: res.message,
        isUsingFallback: res.isFallback,
      );
      return true;
    }
    state = state.copyWith(isLoading: false, errorMessage: res.displayMessage);
    return false;
  }

  Future<bool> toggleStatus(int id, {required bool active}) async {
    state = state.copyWith(isLoading: true, errorMessage: null, statusMessage: null);
    final res = await _repository.toggleVendorStatus(id, active: active);
    if (res.isSuccess) {
      final list = _ref.read(vendorsListProvider);
      _ref.read(vendorsListProvider.notifier).state = [
        for (final v in list)
          if (v.id == id) v.copyWith(status: active ? 'Active' : 'Inactive') else v,
      ];
      state = state.copyWith(
        isLoading: false,
        statusMessage: res.message,
        isUsingFallback: res.isFallback,
      );
      return true;
    }
    state = state.copyWith(isLoading: false, errorMessage: res.displayMessage);
    return false;
  }

  Future<bool> deleteVendor(int id) async {
    state = state.copyWith(isLoading: true, errorMessage: null, statusMessage: null);
    final res = await _repository.deleteVendor(id);
    if (res.isSuccess) {
      final list = _ref.read(vendorsListProvider);
      _ref.read(vendorsListProvider.notifier).state = list.where((v) => v.id != id).toList();
      state = state.copyWith(
        isLoading: false,
        statusMessage: res.message,
        isUsingFallback: res.isFallback,
      );
      return true;
    }
    state = state.copyWith(isLoading: false, errorMessage: res.displayMessage);
    return false;
  }
}

final vendorNotifierProvider = StateNotifierProvider<VendorNotifier, VendorState>((ref) {
  final repository = ref.watch(purchaseRepositoryProvider);
  return VendorNotifier(repository, ref);
});

// Search & Filter Providers for Vendors
final vendorEntriesPerPageProvider = StateProvider<int>((ref) => 50);
final vendorStartDateProvider = StateProvider<String>((ref) => '');
final vendorEndDateProvider = StateProvider<String>((ref) => '');
final vendorSearchByProvider = StateProvider<String>((ref) => 'Vendor Name');
final vendorSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredVendorsProvider = Provider<List<VendorModel>>((ref) {
  final vendors = ref.watch(vendorsListProvider);
  final query = ref.watch(vendorSearchQueryProvider).trim().toLowerCase();
  final searchBy = ref.watch(vendorSearchByProvider);

  if (query.isEmpty) return vendors;

  return vendors.where((v) {
    if (searchBy == 'GSTIN') {
      return v.gstin.toLowerCase().contains(query);
    } else if (searchBy == 'Phone') {
      return v.phone.replaceAll(' ', '').contains(query);
    } else {
      return v.vendorName.toLowerCase().contains(query) || v.tradeName.toLowerCase().contains(query);
    }
  }).toList();
});

class PurchaseBillsNotifier extends StateNotifier<List<PurchaseBillModel>> {
  PurchaseBillsNotifier()
      : super(
          const [
            PurchaseBillModel(
              slNo: 1,
              billNo: 'URP/2026-27/4',
              vendor: 'MR SARKAR',
              gstin: 'URP',
              date: '10/11/2026',
              ewbNo: 'N/A',
              taxableValue: '₹ 20,400.00',
              totalTax: '₹ 0.00',
              amount: '₹ 20,400.00',
              itcStatus: 'Unregistered',
              itcColor: Colors.grey,
              status: 'Active',
              dueDate: '25/11/2026',
            ),
            PurchaseBillModel(
              slNo: 2,
              billNo: 'URP/2026-27/2',
              vendor: 'DEBNATH COMPANY',
              gstin: 'URP',
              date: '03/11/2026',
              ewbNo: 'N/A',
              taxableValue: '₹ 24,026.40',
              totalTax: '₹ 0.00',
              amount: '₹ 24,026.40',
              itcStatus: 'Unregistered',
              itcColor: Colors.grey,
              status: 'Active',
              dueDate: '18/11/2026',
            ),
            PurchaseBillModel(
              slNo: 3,
              billNo: 'VINV/2026/0109',
              vendor: 'MUMBAI COMPONENTS',
              gstin: '27ZZVTS1333J1ZV',
              date: '03/06/2026',
              ewbNo: 'N/A',
              taxableValue: '₹ 2,21,060.00',
              totalTax: '₹ 39,790.80',
              amount: '₹ 2,60,850.80',
              itcStatus: 'Eligible ITC',
              itcColor: ColorManager.dashboardGreen,
              status: 'Active',
              dueDate: '18/06/2026',
            ),
            PurchaseBillModel(
              slNo: 4,
              billNo: 'VINV/2026/0106',
              vendor: 'CHENNAI PACKAGING',
              gstin: '33ZZVTS1222G1ZD',
              date: '16/05/2026',
              ewbNo: 'N/A',
              taxableValue: '₹ 3,96,620.00',
              totalTax: '₹ 71,391.60',
              amount: '₹ 4,68,011.60',
              itcStatus: 'Cancelled Return',
              itcColor: Colors.orange,
              status: 'Cancelled',
              dueDate: '31/05/2026',
            ),
          ],
        );

  void setStatus(String billNo, String newStatus) {
    state = [
      for (final b in state)
        if (b.billNo == billNo) b.copyWith(status: newStatus) else b,
    ];
  }

  void setBulkStatus(Set<String> billNos, String newStatus) {
    state = [
      for (final b in state)
        if (billNos.contains(b.billNo)) b.copyWith(status: newStatus) else b,
    ];
  }

  Future<void> refresh() async {
    await Future.delayed(const Duration(milliseconds: 450));
  }
}

final purchaseBillsListProvider =
    StateNotifierProvider<PurchaseBillsNotifier, List<PurchaseBillModel>>(
        (ref) {
  return PurchaseBillsNotifier();
});

// Search & Filter Providers for Purchase Bills
final purchaseEntriesPerPageProvider = StateProvider<int>((ref) => 50);
final purchaseStartDateProvider = StateProvider<String>((ref) => '');
final purchaseEndDateProvider = StateProvider<String>((ref) => '');
final purchaseSearchByProvider = StateProvider<String>((ref) => 'Invoice No.');
final purchaseSearchQueryProvider = StateProvider<String>((ref) => '');
final purchaseStatusFilterProvider = StateProvider<String>((ref) => 'All');
final purchaseSelectedIdsProvider = StateProvider<Set<String>>((ref) => {});

class PurchaseBillCounts {
  final int all;
  final int active;
  final int cancelled;
  final int deleted;

  const PurchaseBillCounts({
    required this.all,
    required this.active,
    required this.cancelled,
    required this.deleted,
  });
}

final purchaseBillCountsProvider = Provider<PurchaseBillCounts>((ref) {
  final bills = ref.watch(purchaseBillsListProvider);
  var active = 0;
  var cancelled = 0;
  var deleted = 0;
  for (final b in bills) {
    if (b.status == 'Active') active++;
    if (b.status == 'Cancelled') cancelled++;
    if (b.status == 'Deleted') deleted++;
  }
  return PurchaseBillCounts(
    all: bills.length,
    active: active,
    cancelled: cancelled,
    deleted: deleted,
  );
});

final filteredPurchaseBillsProvider = Provider<List<PurchaseBillModel>>((ref) {
  final bills = ref.watch(purchaseBillsListProvider);
  final query = ref.watch(purchaseSearchQueryProvider).trim().toLowerCase();
  final searchBy = ref.watch(purchaseSearchByProvider);
  final statusFilter = ref.watch(purchaseStatusFilterProvider);
  final limit = ref.watch(purchaseEntriesPerPageProvider);

  var list = bills;
  if (statusFilter != 'All') {
    list = list.where((b) => b.status == statusFilter).toList();
  }

  if (query.isNotEmpty) {
    list = list.where((b) {
      if (searchBy == 'Company Name' || searchBy == 'Vendor Name') {
        return b.vendor.toLowerCase().contains(query);
      } else if (searchBy == 'Vendor GSTIN' || searchBy == 'GSTIN') {
        return b.gstin.toLowerCase().contains(query);
      } else if (searchBy == 'EWB No.') {
        return b.ewbNo.toLowerCase().contains(query);
      } else {
        return b.billNo.toLowerCase().contains(query);
      }
    }).toList();
  }

  return list.take(limit).toList();
});

final incomingInvoicesListProvider = Provider<List<IncomingInvoiceModel>>((ref) {
  return const [
    IncomingInvoiceModel(
      supplier: 'ABB India Limited',
      gstin: '29AABCA2799F1Z1',
      invoiceNo: 'ABB/2026/0491',
      invoiceDate: '23 Oct 2026',
      amount: '₹ 1,84,000.00',
      itcAvailable: '₹ 28,067.00',
      syncStatus: 'Matched in 2B',
      syncColor: ColorManager.primaryGreen,
    ),
    IncomingInvoiceModel(
      supplier: 'Siemens Healthcare Pvt Ltd',
      gstin: '27AAACS2456K1ZZ',
      invoiceNo: 'SIEM/9941',
      invoiceDate: '19 Oct 2026',
      amount: '₹ 92,000.00',
      itcAvailable: '₹ 14,033.00',
      syncStatus: 'Missing in Books',
      syncColor: Colors.orange,
    ),
  ];
});

// Debit Notes providers are modularized in debit_notes_provider.dart (exported above).
