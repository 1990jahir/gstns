import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';

/// Remote data source for Items, Categories, and Transporters masters.
class MastersRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getItems() async {
    try {
      final response = await _dio.get('/api/v1/masters/items');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
