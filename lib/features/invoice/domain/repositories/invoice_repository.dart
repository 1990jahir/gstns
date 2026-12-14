import '../../../../core/network/api_exception.dart';
import '../../data/datasources/invoice_remote_data_source.dart';

/// Repository managing invoice creation, retrieval, and GST calculations.
class InvoiceRepository {
  final InvoiceRemoteDataSource _remoteDataSource = InvoiceRemoteDataSource();

  Future<Map<String, dynamic>> getInvoices({int page = 1, String? search}) async {
    try {
      return await _remoteDataSource.getInvoices(page: page, search: search);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<Map<String, dynamic>> createInvoice(Map<String, dynamic> payload) async {
    try {
      return await _remoteDataSource.createInvoice(payload);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }
}
