import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';

/// Remote data source for E-Way Bills (`Manage Eway Bills` and `Manage Eway Bills By Others`).
class EwayBillRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getEwayBills({
    bool byOther = false,
    int page = 1,
    String? search,
  }) async {
    try {
      final response = await _dio.get(
        byOther ? '/api/v1/eway-bills/by-others' : '/api/v1/eway-bills',
        queryParameters: {
          'page': page,
          'search': ?search,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> updateStatus({
    required String ewbNo,
    required String status,
    String? reason,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/v1/eway-bills/$ewbNo/status',
        data: {'status': status, 'reason': ?reason},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> updateVehicle({
    required String ewbNo,
    required String vehicleNo,
    required String transporterName,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/v1/eway-bills/$ewbNo/vehicle',
        data: {
          'vehicleNo': vehicleNo,
          'transporterName': transporterName,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
