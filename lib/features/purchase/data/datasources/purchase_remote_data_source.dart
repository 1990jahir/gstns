import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_context_holder.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/models/party_api_models.dart';

/// Remote Data Source for Apidog Vendors (`/api/v1/vendors*`), Purchase Bills, and Debit Notes.
class PurchaseRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  // ==================== VENDORS (Apidog) ====================

  Future<ApiResponse<PaginatedPartiesDto>> getVendors({
    int page = 1,
    int perPage = 50,
    String? search,
    String? status,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.vendors,
        queryParameters: {
          'page': page,
          'per_page': perPage,
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
          if (status != null && status.isNotEmpty && status != 'All')
            'status': status.toLowerCase(),
        },
      );
      return ApiResponseHandler.instance.handleResponse<PaginatedPartiesDto>(
        response,
        parser: (raw) => PaginatedPartiesDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<PartyDto>> getVendor(int id) async {
    try {
      final response = await _dio.get(ApiEndpoints.vendorById(id));
      return ApiResponseHandler.instance.handleResponse<PartyDto>(
        response,
        parser: (raw) => PartyDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<PartyDto>> createVendor(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.vendors,
        data: data,
        options: Options(
          headers: ApiContextHolder.instance.buildContextHeaders(includeIdempotency: true),
        ),
      );
      return ApiResponseHandler.instance.handleResponse<PartyDto>(
        response,
        parser: (raw) => PartyDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<PartyDto>> updateVendor(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(ApiEndpoints.vendorById(id), data: data);
      return ApiResponseHandler.instance.handleResponse<PartyDto>(
        response,
        parser: (raw) => PartyDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<int>> deleteVendor(int id) async {
    try {
      final response = await _dio.delete(ApiEndpoints.vendorById(id));
      return ApiResponseHandler.instance.handleResponse<int>(
        response,
        parser: (raw) => ((raw as Map?)?['id'] as num?)?.toInt() ?? id,
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<PartyDto>> toggleVendorStatus(int id, {required bool active}) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.vendorStatus(id),
        data: {'active': active},
        options: Options(
          headers: ApiContextHolder.instance.buildContextHeaders(includeIdempotency: true),
        ),
      );
      return ApiResponseHandler.instance.handleResponse<PartyDto>(
        response,
        parser: (raw) => PartyDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  // ==================== PURCHASE BILLS & DEBIT NOTES ====================

  Future<Map<String, dynamic>> getPurchaseBills() async {
    try {
      final response = await _dio.get(ApiEndpoints.purchaseBills);
      final parsed = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
        response,
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );
      return {'status': parsed.status, 'status_code': parsed.statusCode, 'message': parsed.message, 'data': parsed.data};
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<Map<String, dynamic>> getDebitNotes({int page = 1, int limit = 50, String? status}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.debitNotes,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null && status != 'All') 'status': status.toLowerCase(),
        },
      );
      final parsed = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
        response,
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );
      return {'status': parsed.status, 'status_code': parsed.statusCode, 'message': parsed.message, 'data': parsed.data};
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<Map<String, dynamic>> createDebitNote(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(ApiEndpoints.debitNotes, data: payload);
      final parsed = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
        response,
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );
      return {'status': parsed.status, 'status_code': parsed.statusCode, 'message': parsed.message, 'data': parsed.data};
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateDebitNoteStatus({
    required String debitNoteNo,
    required String status,
  }) async {
    try {
      final response = await _dio.patch(
        '${ApiEndpoints.debitNotes}/$debitNoteNo/status',
        data: {'status': status.toLowerCase()},
      );
      final parsed = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
        response,
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );
      return {'status': parsed.status, 'status_code': parsed.statusCode, 'message': parsed.message, 'data': parsed.data};
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }
}
