import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/customer_model.dart';
import '../../domain/repositories/customer_repository.dart';

export '../../data/models/customer_model.dart';

final customerRepositoryProvider = Provider((ref) => CustomerRepository());

final customerListProvider = StateProvider<List<CustomerModel>>((ref) {
  return CustomerRepository.defaultFallbackCustomers;
});

// Search & Filter state providers
final customerEntriesPerPageProvider = StateProvider<int>((ref) => 50);
final customerStartDateProvider = StateProvider<String>((ref) => '');
final customerEndDateProvider = StateProvider<String>((ref) => '');
final customerSearchByProvider = StateProvider<String>((ref) => 'Customer Name');
final customerTypeFilterProvider = StateProvider<String>((ref) => 'All');
final customerSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredCustomersProvider = Provider<List<CustomerModel>>((ref) {
  final customers = ref.watch(customerListProvider);
  final query = ref.watch(customerSearchQueryProvider).trim().toLowerCase();
  final searchBy = ref.watch(customerSearchByProvider);
  final typeFilter = ref.watch(customerTypeFilterProvider);

  var list = customers;
  if (typeFilter != 'All') {
    list = list.where((c) => c.type == typeFilter).toList();
  }

  if (query.isEmpty) return list;

  return list.where((c) {
    if (searchBy == 'GSTIN') {
      return c.gstin.toLowerCase().contains(query);
    } else if (searchBy == 'Mobile') {
      return c.mobile.replaceAll(' ', '').contains(query);
    } else {
      return c.customerName.toLowerCase().contains(query) ||
          c.companyName.toLowerCase().contains(query);
    }
  }).toList();
});

class CustomerState {
  final bool isLoading;
  final String? errorMessage;
  final String? statusMessage;
  final bool isUsingFallback;

  CustomerState({
    this.isLoading = false,
    this.errorMessage,
    this.statusMessage,
    this.isUsingFallback = false,
  });

  CustomerState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? statusMessage,
    bool? isUsingFallback,
  }) {
    return CustomerState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      statusMessage: statusMessage,
      isUsingFallback: isUsingFallback ?? this.isUsingFallback,
    );
  }
}

class CustomerNotifier extends StateNotifier<CustomerState> {
  final CustomerRepository _repository;
  final Ref _ref;

  CustomerNotifier(this._repository, this._ref) : super(CustomerState());

  Future<void> refreshCustomers({String? search, String? status}) async {
    state = state.copyWith(isLoading: true, errorMessage: null, statusMessage: null);
    final res = await _repository.fetchCustomers(
      search: search,
      status: status,
      perPage: _ref.read(customerEntriesPerPageProvider),
    );
    if (res.isSuccess && res.data != null) {
      if (!res.isFallback || _ref.read(customerListProvider).isEmpty) {
        _ref.read(customerListProvider.notifier).state = res.data!;
      }
      state = state.copyWith(
        isLoading: false,
        statusMessage: res.message,
        isUsingFallback: res.isFallback,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res.displayMessage,
      );
    }
  }

  Future<bool> createCustomer(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, errorMessage: null, statusMessage: null);
    final res = await _repository.createCustomer(data);
    if (res.isSuccess) {
      if (res.data != null) {
        final existing = _ref.read(customerListProvider);
        final party = res.data!;
        final createdModel = CustomerModel(
          id: party.id,
          slNo: existing.length + 1,
          customerName: party.displayName.isNotEmpty
              ? party.displayName
              : '${data['first_name'] ?? ''} ${data['last_name'] ?? ''}'.trim(),
          companyName: party.companyName ?? data['company_name']?.toString() ?? '-',
          gstin: party.gstin ?? data['gstin']?.toString() ?? 'URP',
          mobile: party.mobile ?? data['mobile']?.toString() ?? '-',
          email: party.email ?? data['email']?.toString() ?? '-',
          state: data['state_name']?.toString() ?? 'Maharashtra',
          type: (party.gstin != null && party.gstin!.isNotEmpty) ? 'B2B' : 'B2C',
          outstandingBalance: '₹ 0.00',
          status: party.status.toLowerCase() == 'inactive' ? 'Inactive' : 'Active',
        );
        _ref.read(customerListProvider.notifier).state = [createdModel, ...existing];
      }
      state = state.copyWith(
        isLoading: false,
        statusMessage: res.message,
        isUsingFallback: res.isFallback,
      );
      return true;
    }

    state = state.copyWith(
      isLoading: false,
      errorMessage: res.displayMessage,
    );
    return false;
  }

  Future<bool> toggleStatus(int id, {required bool active}) async {
    state = state.copyWith(isLoading: true, errorMessage: null, statusMessage: null);
    final res = await _repository.toggleCustomerStatus(id, active: active);
    if (res.isSuccess) {
      final list = _ref.read(customerListProvider);
      _ref.read(customerListProvider.notifier).state = [
        for (final c in list)
          if (c.id == id) c.copyWith(status: active ? 'Active' : 'Inactive') else c,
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

  Future<bool> deleteCustomer(int id) async {
    state = state.copyWith(isLoading: true, errorMessage: null, statusMessage: null);
    final res = await _repository.deleteCustomer(id);
    if (res.isSuccess) {
      final list = _ref.read(customerListProvider);
      _ref.read(customerListProvider.notifier).state = list.where((c) => c.id != id).toList();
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

final customerNotifierProvider = StateNotifierProvider<CustomerNotifier, CustomerState>((ref) {
  final repository = ref.watch(customerRepositoryProvider);
  return CustomerNotifier(repository, ref);
});
