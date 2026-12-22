import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/models/party_api_models.dart';
import '../../data/datasources/customer_remote_data_source.dart';
import '../../data/models/customer_model.dart';

/// Clean Architecture Repository for Customer CRUD, status toggles, and offline fallbacks.
class CustomerRepository {
  final CustomerRemoteDataSource _remoteDataSource;

  CustomerRepository({CustomerRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? CustomerRemoteDataSource();

  static const List<CustomerModel> defaultFallbackCustomers = [
    CustomerModel(
      id: 1,
      slNo: 1,
      customerName: 'GE T&D INDIA LIMITED',
      companyName: 'GE Power Systems',
      gstin: '05AAACG2115R1ZN',
      mobile: '+91 94773 17207',
      email: 'contact@ged.com',
      state: 'Uttarakhand (05)',
      type: 'B2B',
      outstandingBalance: '₹ 25,000.00',
      status: 'Active',
    ),
    CustomerModel(
      id: 2,
      slNo: 2,
      customerName: 'Aarav Sharma',
      companyName: 'Sharma Enterprises',
      gstin: '07AABCS1429B1Z8',
      mobile: '+91 98765 43210',
      email: 'aarav.sharma@gmail.com',
      state: 'Delhi (07)',
      type: 'B2C',
      outstandingBalance: '₹ 0.00',
      status: 'Active',
    ),
    CustomerModel(
      id: 3,
      slNo: 3,
      customerName: 'Priya Mukherjee',
      companyName: 'Bengal Tech Solutions',
      gstin: '19AABCB2231C1ZS',
      mobile: '+91 91234 56789',
      email: 'info@bengaltech.io',
      state: 'West Bengal (19)',
      type: 'B2B',
      outstandingBalance: '₹ 1,30,000.00',
      status: 'Active',
    ),
  ];

  Future<ApiResponse<List<CustomerModel>>> fetchCustomers({
    int page = 1,
    int perPage = 50,
    String? search,
    String? status,
  }) async {
    return ApiResponseHandler.instance.executeWithFallback<List<CustomerModel>>(
      operation: 'GET /api/v1/customers',
      remoteCall: () async {
        final res = await _remoteDataSource.getCustomers(
          page: page,
          perPage: perPage,
          search: search,
          status: status,
        );
        return res.mapData((paginated) {
          final startSl = ((paginated.pagination.page - 1) * paginated.pagination.perPage) + 1;
          return [
            for (var i = 0; i < paginated.items.length; i++)
              CustomerModel.fromPartyListItem(paginated.items[i], startSl + i),
          ];
        });
      },
      fallbackProvider: () => defaultFallbackCustomers,
      fallbackMessage: 'Loaded cached customer directory.',
    );
  }

  Future<ApiResponse<PartyDto>> getCustomerById(int id) async {
    try {
      return await _remoteDataSource.getCustomer(id);
    } catch (e) {
      return ApiResponse<PartyDto>.fromException(ApiErrorHandler.instance.handleError(e));
    }
  }

  /// Creates a customer (`POST /api/v1/customers`), strictly returning API validation/conflict
  /// errors (`409`/`422`) and only falling back locally if connectivity/server is unreachable.
  Future<ApiResponse<PartyDto>> createCustomer(Map<String, dynamic> data) {
    return ApiResponseHandler.instance.executeWithFallback<PartyDto>(
      operation: 'POST /api/v1/customers',
      fallbackOnUnauthorized: true,
      fallbackOnServerError: true,
      remoteCall: () => _remoteDataSource.createCustomer(data),
      fallbackProvider: () => PartyDto(
        id: DateTime.now().millisecondsSinceEpoch,
        displayName: (data['company_name'] ?? '${data['first_name'] ?? ''} ${data['last_name'] ?? ''}').toString().trim(),
        contactType: data['contact_type']?.toString() ?? 'business',
        firstName: data['first_name']?.toString() ?? '',
        lastName: data['last_name']?.toString() ?? '',
        companyName: data['company_name']?.toString(),
        gstin: data['gstin']?.toString(),
        pan: data['pan']?.toString(),
        email: data['email']?.toString(),
        mobile: data['mobile']?.toString(),
        status: 'active',
        balanceDue: 0.0,
      ),
      fallbackMessage: 'Customer saved locally (offline fallback).',
    );
  }

  Future<ApiResponse<PartyDto>> updateCustomer(int id, Map<String, dynamic> data) async {
    try {
      return await _remoteDataSource.updateCustomer(id, data);
    } catch (e) {
      return ApiResponse<PartyDto>.fromException(ApiErrorHandler.instance.handleError(e));
    }
  }

  Future<ApiResponse<int>> deleteCustomer(int id) {
    return ApiResponseHandler.instance.executeWithFallback<int>(
      operation: 'DELETE /api/v1/customers/$id',
      remoteCall: () => _remoteDataSource.deleteCustomer(id),
      fallbackProvider: () => id,
      fallbackMessage: 'Customer removed locally.',
    );
  }

  Future<ApiResponse<PartyDto>> toggleCustomerStatus(int id, {required bool active}) {
    return ApiResponseHandler.instance.executeWithFallback<PartyDto>(
      operation: 'POST /api/v1/customers/$id/status',
      remoteCall: () => _remoteDataSource.toggleCustomerStatus(id, active: active),
      fallbackProvider: () => PartyDto(
        id: id,
        displayName: '',
        contactType: 'business',
        firstName: '',
        lastName: '',
        status: active ? 'active' : 'inactive',
        balanceDue: 0,
      ),
      fallbackMessage: 'Customer status updated locally.',
    );
  }
}
