import '../../../../core/network/api_exception.dart';
import '../../data/datasources/masters_remote_data_source.dart';

/// Repository managing inventory items, categories, and transporter masters.
class MastersRepository {
  final MastersRemoteDataSource _remoteDataSource = MastersRemoteDataSource();

  Future<Map<String, dynamic>> getItems() async {
    try {
      return await _remoteDataSource.getItems();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }
}
