import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';

/// Remote data source for Profit & Loss, Balance Sheet, and Party Ledger reports.
class ReportsRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getProfitLoss({
    required String startDate,
    required String endDate,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.reportsProfitLoss,
        queryParameters: {'start_date': startDate, 'end_date': endDate},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
