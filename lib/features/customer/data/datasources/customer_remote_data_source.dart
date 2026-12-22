import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_context_holder.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/models/party_api_models.dart';

/// Remote Data Source implementing all Apidog `/api/v1/customers` endpoints.
class CustomerRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<ApiResponse<PaginatedPartiesDto>> getCustomers({
    int page = 1,
    int perPage = 50,
    String? search,
    String? status,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.customers,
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

  Future<ApiResponse<PartyDto>> getCustomer(int id) async {
    try {
      final response = await _dio.get(ApiEndpoints.customerById(id));
      return ApiResponseHandler.instance.handleResponse<PartyDto>(
        response,
        parser: (raw) => PartyDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<PartyDto>> createCustomer(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.customers,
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

  Future<ApiResponse<PartyDto>> updateCustomer(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(ApiEndpoints.customerById(id), data: data);
      return ApiResponseHandler.instance.handleResponse<PartyDto>(
        response,
        parser: (raw) => PartyDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<int>> deleteCustomer(int id) async {
    try {
      final response = await _dio.delete(ApiEndpoints.customerById(id));
      return ApiResponseHandler.instance.handleResponse<int>(
        response,
        parser: (raw) => ((raw as Map?)?['id'] as num?)?.toInt() ?? id,
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<PartyDto>> toggleCustomerStatus(int id, {required bool active}) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.customerStatus(id),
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
}
