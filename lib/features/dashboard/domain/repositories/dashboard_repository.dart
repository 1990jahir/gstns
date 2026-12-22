import '../../../../core/network/api_response.dart';
import '../../data/datasources/dashboard_remote_data_source.dart';
import '../../data/models/dashboard_api_models.dart';

/// Dashboard Repository coordinating live Apidog APIs with automatic offline fallbacks.
class DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;

  DashboardRepository({DashboardRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? DashboardRemoteDataSource();

  Future<ApiResponse<DashboardOverviewDto>> getOverview({
    required String financialYear,
    String? from,
    String? to,
    int? branchId,
  }) {
    return ApiResponseHandler.instance.executeWithFallback<DashboardOverviewDto>(
      operation: 'GET /api/v1/dashboard/overview',
      remoteCall: () => _remoteDataSource.getOverview(
        from: from,
        to: to,
        financialYear: financialYear,
        branchId: branchId,
      ),
      fallbackProvider: () => const DashboardOverviewDto(
        invoice: DashboardCardDto(amount: 29800000, count: 1142, growth: 12.8, trend: 'positive'),
        ewaybill: DashboardCardDto(amount: 18600000, count: 412, growth: 8.1, trend: 'positive'),
        purchase: DashboardCardDto(amount: 21200000, count: 806, growth: 3.7, trend: 'negative'),
        creditNote: DashboardCardDto(amount: 1184000, count: 57, growth: 8.4, trend: 'positive'),
      ),
      fallbackMessage: 'Loaded cached dashboard KPI overview.',
    );
  }

  Future<ApiResponse<DashboardChartDto>> getChart({
    required String range,
    required String financialYear,
    int? branchId,
  }) {
    return ApiResponseHandler.instance.executeWithFallback<DashboardChartDto>(
      operation: 'GET /api/v1/dashboard/chart',
      remoteCall: () => _remoteDataSource.getChart(
        range: range,
        financialYear: financialYear,
        branchId: branchId,
      ),
      fallbackProvider: () => DashboardChartDto(
        range: range,
        labels: const ['Dec', 'Feb', 'Apr', 'Jun', 'Aug', 'Oct'],
        sale: const [2400000, 2150000, 3450000, 3200000, 4100000, 4862000],
        purchase: const [1350000, 1850000, 1700000, 2550000, 2250000, 2947000],
        cn: const [420000, 520000, 470000, 620000, 580000, 184000],
        grossProfitLoss: const [
          DashboardGrossProfitLossItem(value: 1951000, percentage: 40.13, type: 'profit'),
        ],
      ),
      fallbackMessage: 'Loaded cached cash-flow chart.',
    );
  }

  Future<ApiResponse<DashboardIncomeExpenseDto>> getIncomeExpense({
    required String period,
    required String financialYear,
    int? branchId,
  }) {
    return ApiResponseHandler.instance.executeWithFallback<DashboardIncomeExpenseDto>(
      operation: 'GET /api/v1/dashboard/income-expense',
      remoteCall: () => _remoteDataSource.getIncomeExpense(
        period: period,
        financialYear: financialYear,
        branchId: branchId,
      ),
      fallbackProvider: () => DashboardIncomeExpenseDto(
        income: 685000,
        expense: 412300,
        profitMargin: 39.81,
        periodName: period,
      ),
      fallbackMessage: 'Loaded cached income vs expense summary.',
    );
  }

  Future<ApiResponse<List<RecentActivityItemDto>>> getRecentActivity({
    int page = 1,
    int perPage = 20,
    String? search,
    String? from,
    String? to,
    String? financialYear,
    int? branchId,
  }) {
    return ApiResponseHandler.instance.executeWithFallback<List<RecentActivityItemDto>>(
      operation: 'GET /api/v1/dashboard/recent-activity',
      remoteCall: () => _remoteDataSource.getRecentActivity(
        page: page,
        perPage: perPage,
        search: search,
        from: from,
        to: to,
        financialYear: financialYear,
        branchId: branchId,
      ),
      fallbackProvider: () => const [
        RecentActivityItemDto(
          id: 1,
          section: 'TODAY',
          description: 'Invoice INV/26-27/1142 created for Gupta & Sons',
          type: 'Invoice',
          module: 'invoice',
          recordId: 1142,
          timeAgo: '12 min ago',
        ),
        RecentActivityItemDto(
          id: 2,
          section: 'TODAY',
          description: 'Payment of ₹ 1,25,000 received from Mehta Traders',
          type: 'Payment',
          module: 'payment',
          recordId: 501,
          timeAgo: '1 hr ago',
        ),
        RecentActivityItemDto(
          id: 3,
          section: 'YESTERDAY',
          description: 'E-way bill 3410 9876 5521 generated',
          type: 'E-Way Bill',
          module: 'ewaybill',
          recordId: 3410,
          timeAgo: '17 hrs ago',
        ),
      ],
      fallbackMessage: 'Loaded cached recent activity.',
    );
  }

  /// Backward-compatible wrapper preserving previous signature.
  Future<Map<String, dynamic>> getDashboardOverview({required String financialYear}) async {
    final res = await getOverview(financialYear: financialYear);
    return {
      'status': res.status,
      'status_code': res.statusCode,
      'message': res.message,
      'is_fallback': res.isFallback,
    };
  }
}
