import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';

/// Remote data source for Banking accounts, transactions, expenses, and income.
class BankingRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getBankAccounts() async {
    try {
      final response = await _dio.get('/api/v1/banking/accounts');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
