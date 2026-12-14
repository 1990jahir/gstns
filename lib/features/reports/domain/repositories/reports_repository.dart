import '../../../../core/network/api_exception.dart';
import '../../data/datasources/reports_remote_data_source.dart';

/// Repository managing financial reports (Trading, P&L, Balance Sheet, Party Ledger).
class ReportsRepository {
  final ReportsRemoteDataSource _remoteDataSource = ReportsRemoteDataSource();

  Future<Map<String, dynamic>> getProfitLoss({
    required String startDate,
    required String endDate,
  }) async {
    try {
      return await _remoteDataSource.getProfitLoss(startDate: startDate, endDate: endDate);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }
}
