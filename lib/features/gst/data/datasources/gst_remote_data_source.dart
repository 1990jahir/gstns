import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';

/// Remote data source for GSTR-1, GSTR-3B, and GSTR-2B reconciliation APIs.
class GstRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getGstr1Summary({
    required String period,
    String? gstin,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/gst/gstr1',
        queryParameters: {
          'period': period,
          'gstin': ?gstin,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> autocomputeGstr1({
    required String period,
    required String gstin,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/gst/gstr1/autocompute',
        data: {'period': period, 'gstin': gstin},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> deleteAllGstr1Data({
    required String period,
    required String gstin,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/v1/gst/gstr1',
        queryParameters: {'period': period, 'gstin': gstin},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> getGstr3bSummary({
    required String period,
    String? gstin,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/gst/gstr3b',
        queryParameters: {
          'period': period,
          'gstin': ?gstin,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> saveGstr3b({
    required String period,
    required String gstin,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/gst/gstr3b/save',
        data: {'period': period, 'gstin': gstin, ...payload},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> getSystemGeneratedGstr3b({
    required String period,
    required String gstin,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/gst/gstr3b/system-generated',
        queryParameters: {'period': period, 'gstin': gstin},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> fileGstr3b({
    required String period,
    required String gstin,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/gst/gstr3b/file',
        data: {'period': period, 'gstin': gstin},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
