import '../../../../core/network/api_exception.dart';
import '../../data/datasources/dashboard_remote_data_source.dart';

/// Repository managing dashboard overview metrics and financial year analytics.
class DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource = DashboardRemoteDataSource();

  Future<Map<String, dynamic>> getDashboardOverview({required String financialYear}) async {
    try {
      return await _remoteDataSource.getDashboardOverview(financialYear: financialYear);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }
}
