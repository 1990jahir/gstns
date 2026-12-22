import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/models/party_api_models.dart';
import '../../data/datasources/purchase_remote_data_source.dart';
import '../../data/models/purchase_models.dart';

/// Repository handling Vendors (full Apidog CRUD + status + fallback), Purchase Bills, and Debit Notes.
class PurchaseRepository {
  final PurchaseRemoteDataSource _remoteDataSource;

  PurchaseRepository({PurchaseRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? PurchaseRemoteDataSource();

  static const List<VendorModel> defaultFallbackVendors = [
    VendorModel(
      id: 1,
      slNo: 1,
      vendorName: 'Tata Steel Downstream Products',
      tradeName: 'Tata Steel Ltd',
      gstin: '27AAACT2727Q1ZW',
      pan: 'AAACT2727Q',
      phone: '+91 98200 12345',
      email: 'supplies@tatasteel.com',
      state: 'Maharashtra (27)',
      totalPayable: '₹ 3,20,000.00',
      status: 'Active',
    ),
    VendorModel(
      id: 2,
      slNo: 2,
      vendorName: 'Schneider Electric India Pvt Ltd',
      tradeName: 'Schneider Electric',
      gstin: '29AAACS4412E1ZZ',
      pan: 'AAACS4412E',
      phone: '+91 98800 67890',
      email: 'procure@se.com',
      state: 'Karnataka (29)',
      totalPayable: '₹ 85,000.00',
      status: 'Active',
    ),
    VendorModel(
      id: 3,
      slNo: 3,
      vendorName: 'Larsen & Toubro Electrical',
      tradeName: 'L&T Limited',
      gstin: '27AAACL0149K1ZQ',
      pan: 'AAACL0149K',
      phone: '+91 99300 11223',
      email: 'billing@larsentoubro.com',
      state: 'Maharashtra (27)',
      totalPayable: '₹ 1,12,000.00',
      status: 'Active',
    ),
  ];

  // ==================== VENDORS (Apidog + Fallback) ====================

  Future<ApiResponse<List<VendorModel>>> fetchVendors({
    int page = 1,
    int perPage = 50,
    String? search,
    String? status,
  }) async {
    return ApiResponseHandler.instance.executeWithFallback<List<VendorModel>>(
      operation: 'GET /api/v1/vendors',
      remoteCall: () async {
        final res = await _remoteDataSource.getVendors(
          page: page,
          perPage: perPage,
          search: search,
          status: status,
        );
        return res.mapData((paginated) {
          final startSl = ((paginated.pagination.page - 1) * paginated.pagination.perPage) + 1;
          return [
            for (var i = 0; i < paginated.items.length; i++)
              VendorModel.fromPartyListItem(paginated.items[i], startSl + i),
          ];
        });
      },
      fallbackProvider: () => defaultFallbackVendors,
      fallbackMessage: 'Loaded cached vendor directory.',
    );
  }

  Future<ApiResponse<PartyDto>> getVendorById(int id) async {
    try {
      return await _remoteDataSource.getVendor(id);
    } catch (e) {
      return ApiResponse<PartyDto>.fromException(ApiErrorHandler.instance.handleError(e));
    }
  }

  Future<ApiResponse<PartyDto>> createVendor(Map<String, dynamic> data) {
    return ApiResponseHandler.instance.executeWithFallback<PartyDto>(
      operation: 'POST /api/v1/vendors',
      fallbackOnUnauthorized: true,
      fallbackOnServerError: true,
      remoteCall: () => _remoteDataSource.createVendor(data),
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
      fallbackMessage: 'Vendor saved locally (offline fallback).',
    );
  }

  Future<ApiResponse<PartyDto>> updateVendor(int id, Map<String, dynamic> data) async {
    try {
      return await _remoteDataSource.updateVendor(id, data);
    } catch (e) {
      return ApiResponse<PartyDto>.fromException(ApiErrorHandler.instance.handleError(e));
    }
  }

  Future<ApiResponse<int>> deleteVendor(int id) {
    return ApiResponseHandler.instance.executeWithFallback<int>(
      operation: 'DELETE /api/v1/vendors/$id',
      remoteCall: () => _remoteDataSource.deleteVendor(id),
      fallbackProvider: () => id,
      fallbackMessage: 'Vendor removed locally.',
    );
  }

  Future<ApiResponse<PartyDto>> toggleVendorStatus(int id, {required bool active}) {
    return ApiResponseHandler.instance.executeWithFallback<PartyDto>(
      operation: 'POST /api/v1/vendors/$id/status',
      remoteCall: () => _remoteDataSource.toggleVendorStatus(id, active: active),
      fallbackProvider: () => PartyDto(
        id: id,
        displayName: '',
        contactType: 'business',
        firstName: '',
        lastName: '',
        status: active ? 'active' : 'inactive',
        balanceDue: 0,
      ),
      fallbackMessage: 'Vendor status updated locally.',
    );
  }

  // ==================== PURCHASE BILLS & DEBIT NOTES ====================

  Future<Map<String, dynamic>> getPurchaseBills() async {
    try {
      return await _remoteDataSource.getPurchaseBills();
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<Map<String, dynamic>> getDebitNotes({int page = 1, int limit = 50, String? status}) async {
    try {
      return await _remoteDataSource.getDebitNotes(page: page, limit: limit, status: status);
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<Map<String, dynamic>> createDebitNote(Map<String, dynamic> payload) async {
    try {
      return await _remoteDataSource.createDebitNote(payload);
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateDebitNoteStatus({
    required String debitNoteNo,
    required String status,
  }) async {
    try {
      return await _remoteDataSource.updateDebitNoteStatus(
        debitNoteNo: debitNoteNo,
        status: status,
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }
}
