import '../../../../core/network/api_exception.dart';
import '../../data/datasources/purchase_remote_data_source.dart';

/// Repository managing vendors, purchase bills, GSTR-2B inward bills, and debit notes.
class PurchaseRepository {
  final PurchaseRemoteDataSource _remoteDataSource = PurchaseRemoteDataSource();

  Future<Map<String, dynamic>> getPurchaseBills() async {
    try {
      return await _remoteDataSource.getPurchaseBills();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<Map<String, dynamic>> getDebitNotes({int page = 1, int limit = 50, String? status}) async {
    try {
      return await _remoteDataSource.getDebitNotes(page: page, limit: limit, status: status);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<Map<String, dynamic>> createDebitNote(Map<String, dynamic> payload) async {
    try {
      return await _remoteDataSource.createDebitNote(payload);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<Map<String, dynamic>> updateDebitNoteStatus({
    required String debitNoteNo,
    required String status,
  }) async {
    try {
      return await _remoteDataSource.updateDebitNoteStatus(
        debitNoteNo: debitNoteNo,
        status: status,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }
}
