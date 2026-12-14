import '../../../../core/network/api_exception.dart';
import '../../data/datasources/banking_remote_data_source.dart';

/// Repository managing bank accounts, transactions, expenses, and cash flow operations.
class BankingRepository {
  final BankingRemoteDataSource _remoteDataSource = BankingRemoteDataSource();

  Future<Map<String, dynamic>> getBankAccounts() async {
    try {
      return await _remoteDataSource.getBankAccounts();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }
}
