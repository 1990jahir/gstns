import '../../../../core/network/api_exception.dart';
import '../../data/datasources/profile_remote_data_source.dart';

/// Repository managing profile, company, and invoice configuration state.
class ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource = ProfileRemoteDataSource();

  Future<Map<String, dynamic>> getProfile() async {
    try {
      return await _remoteDataSource.getProfile();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }
}
