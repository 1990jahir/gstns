import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/api_response.dart';
import '../models/dashboard_api_models.dart';

/// Remote Data Source for all 4 Apidog Dashboard endpoints:
/// - `GET /api/v1/dashboard/overview`
/// - `GET /api/v1/dashboard/chart`
/// - `GET /api/v1/dashboard/income-expense`
/// - `GET /api/v1/dashboard/recent-activity`
class DashboardRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<ApiResponse<DashboardOverviewDto>> getOverview({
    String? from,
    String? to,
    String? financialYear,
    int? branchId,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.dashboardOverview,
        queryParameters: {
          if (from != null && from.isNotEmpty) 'from': from,
          if (to != null && to.isNotEmpty) 'to': to,
        },
        options: _contextOptions(financialYear, branchId),
      );
      return ApiResponseHandler.instance.handleResponse<DashboardOverviewDto>(
        response,
        parser: (raw) => DashboardOverviewDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<DashboardChartDto>> getChart({
    String range = '12m',
    String? financialYear,
    int? branchId,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.dashboardChart,
        queryParameters: {'range': range.trim().toLowerCase()},
        options: _contextOptions(financialYear, branchId),
      );
      return ApiResponseHandler.instance.handleResponse<DashboardChartDto>(
        response,
        parser: (raw) => DashboardChartDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<DashboardIncomeExpenseDto>> getIncomeExpense({
    String period = 'this_month',
    String? financialYear,
    int? branchId,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.dashboardIncomeExpense,
        queryParameters: {'period': _normalizeIncomeExpensePeriod(period)},
        options: _contextOptions(financialYear, branchId),
      );
      return ApiResponseHandler.instance.handleResponse<DashboardIncomeExpenseDto>(
        response,
        parser: (raw) =>
            DashboardIncomeExpenseDto.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  String _normalizeIncomeExpensePeriod(String raw) {
    final p = raw.trim().toLowerCase();
    if (p == 'last_month') return 'last_month';
    if (p == 'this_year' || p == 'this_fy' || p == 'fy' || p == 'this_quarter') {
      return 'this_year';
    }
    return 'this_month';
  }

  Future<ApiResponse<List<RecentActivityItemDto>>> getRecentActivity({
    int page = 1,
    int perPage = 20,
    String? search,
    String? from,
    String? to,
    String? financialYear,
    int? branchId,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.dashboardRecentActivity,
        queryParameters: {
          'page': page,
          'per_page': perPage,
          if (search != null && search.isNotEmpty) 'search': search,
          if (from != null && from.isNotEmpty) 'from': from,
          if (to != null && to.isNotEmpty) 'to': to,
        },
        options: _contextOptions(financialYear, branchId),
      );
      return ApiResponseHandler.instance.handleResponse<List<RecentActivityItemDto>>(
        response,
        parser: (raw) {
          final map = Map<String, dynamic>.from(raw as Map);
          final items = (map['items'] as List?) ?? const [];
          return items
              .whereType<Map>()
              .map((e) => RecentActivityItemDto.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        },
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Options? _contextOptions(String? financialYear, int? branchId) {
    if (financialYear == null && branchId == null) return null;
    return Options(
      headers: {
        if (financialYear != null && financialYear.isNotEmpty)
          'X-Financial-Year': financialYear.replaceAll('FY ', '').trim(),
        if (branchId != null) 'X-Branch-Id': branchId.toString(),
      },
    );
  }
}
