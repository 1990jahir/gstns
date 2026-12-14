import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';

/// Remote data source for Vendors, Purchase Bills, Incoming Invoices, and Debit Notes.
class PurchaseRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getPurchaseBills() async {
    try {
      final response = await _dio.get('/api/v1/purchase/bills');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> getDebitNotes({int page = 1, int limit = 50, String? status}) async {
    try {
      final response = await _dio.get(
        '/api/v1/debit-notes',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null && status != 'All') 'status': status.toLowerCase(),
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> createDebitNote(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post('/api/v1/debit-notes', data: payload);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> updateDebitNoteStatus({
    required String debitNoteNo,
    required String status,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/v1/debit-notes/$debitNoteNo/status',
        data: {'status': status.toLowerCase()},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
