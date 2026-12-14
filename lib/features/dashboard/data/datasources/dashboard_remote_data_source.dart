import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';

/// Remote data source for Dashboard summary metrics, cash flow charts, and recent activity.
class DashboardRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getDashboardOverview({required String financialYear}) async {
    try {
      final response = await _dio.get(
        '/api/v1/dashboard/overview',
        queryParameters: {'fy': financialYear},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
