import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';

/// Remote data source handling Tax Invoices, Credit Notes & Delivery Challans API calls.
class InvoiceRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getInvoices({int page = 1, String? search}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.invoices,
        queryParameters: {'page': page, if (search != null && search.isNotEmpty) 'search': search},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> createInvoice(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(ApiEndpoints.invoices, data: payload);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
