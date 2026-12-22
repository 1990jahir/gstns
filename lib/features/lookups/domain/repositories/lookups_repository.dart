import '../../../../core/network/api_response.dart';
import '../../data/datasources/lookups_remote_data_source.dart';
import '../../data/models/lookup_models.dart';

/// Lookups Repository providing live reference lists with automatic offline fallbacks.
class LookupsRepository {
  final LookupsRemoteDataSource _remoteDataSource;

  LookupsRepository({LookupsRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? LookupsRemoteDataSource();

  Future<ApiResponse<List<LookupStateItem>>> getStates() {
    return ApiResponseHandler.instance.executeWithFallback<List<LookupStateItem>>(
      operation: 'GET /api/v1/lookups/states',
      remoteCall: _remoteDataSource.getStates,
      fallbackProvider: () => LookupStateItem.defaults,
      fallbackMessage: 'Loaded offline Indian states list.',
    );
  }

  Future<ApiResponse<List<LookupUomItem>>> getUoms() {
    return ApiResponseHandler.instance.executeWithFallback<List<LookupUomItem>>(
      operation: 'GET /api/v1/lookups/uoms',
      remoteCall: _remoteDataSource.getUoms,
      fallbackProvider: () => LookupUomItem.defaults,
      fallbackMessage: 'Loaded offline units of measure.',
    );
  }

  Future<ApiResponse<List<LookupGstRateItem>>> getGstRates() {
    return ApiResponseHandler.instance.executeWithFallback<List<LookupGstRateItem>>(
      operation: 'GET /api/v1/lookups/gst-rates',
      remoteCall: _remoteDataSource.getGstRates,
      fallbackProvider: () => LookupGstRateItem.defaults,
      fallbackMessage: 'Loaded offline GST tax slabs.',
    );
  }

  Future<ApiResponse<List<LookupPaymentModeItem>>> getPaymentModes() {
    return ApiResponseHandler.instance.executeWithFallback<List<LookupPaymentModeItem>>(
      operation: 'GET /api/v1/lookups/payment-modes',
      remoteCall: _remoteDataSource.getPaymentModes,
      fallbackProvider: () => LookupPaymentModeItem.defaults,
      fallbackMessage: 'Loaded offline payment modes.',
    );
  }

  Future<ApiResponse<List<LookupTdsSectionItem>>> getTdsSections() {
    return ApiResponseHandler.instance.executeWithFallback<List<LookupTdsSectionItem>>(
      operation: 'GET /api/v1/lookups/tds-sections',
      remoteCall: _remoteDataSource.getTdsSections,
      fallbackProvider: () => LookupTdsSectionItem.defaults,
      fallbackMessage: 'Loaded offline TDS sections.',
    );
  }

  Future<ApiResponse<List<LookupGstTreatmentItem>>> getGstTreatments() {
    return ApiResponseHandler.instance.executeWithFallback<List<LookupGstTreatmentItem>>(
      operation: 'GET /api/v1/lookups/gst-treatments',
      remoteCall: _remoteDataSource.getGstTreatments,
      fallbackProvider: () => LookupGstTreatmentItem.defaults,
      fallbackMessage: 'Loaded offline GST treatments.',
    );
  }

  Future<ApiResponse<List<LookupCancelReasonItem>>> getCancelReasons({String? target}) {
    return ApiResponseHandler.instance.executeWithFallback<List<LookupCancelReasonItem>>(
      operation: 'GET /api/v1/lookups/cancel-reasons',
      remoteCall: () => _remoteDataSource.getCancelReasons(target: target),
      fallbackProvider: () => LookupCancelReasonItem.defaults,
      fallbackMessage: 'Loaded offline cancel reasons.',
    );
  }

  Future<ApiResponse<LookupDocumentSeriesResult>> getDocumentSeries({required String type}) {
    return ApiResponseHandler.instance.executeWithFallback<LookupDocumentSeriesResult>(
      operation: 'GET /api/v1/lookups/document-series',
      remoteCall: () => _remoteDataSource.getDocumentSeries(type: type),
      fallbackProvider: () => LookupDocumentSeriesResult.defaultForType(type),
      fallbackMessage: 'Loaded offline document series.',
    );
  }
}
