import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/api_response.dart';
import '../models/lookup_models.dart';

/// Remote Data Source for all `/api/v1/lookups/*` endpoints from Apidog.
class LookupsRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<ApiResponse<List<LookupStateItem>>> getStates() => _fetchItemsList(
        ApiEndpoints.lookupStates,
        LookupStateItem.fromJson,
      );

  Future<ApiResponse<List<LookupUomItem>>> getUoms() => _fetchItemsList(
        ApiEndpoints.lookupUoms,
        LookupUomItem.fromJson,
      );

  Future<ApiResponse<List<LookupGstRateItem>>> getGstRates() => _fetchItemsList(
        ApiEndpoints.lookupGstRates,
        LookupGstRateItem.fromJson,
      );

  Future<ApiResponse<List<LookupPaymentModeItem>>> getPaymentModes() => _fetchItemsList(
        ApiEndpoints.lookupPaymentModes,
        LookupPaymentModeItem.fromJson,
      );

  Future<ApiResponse<List<LookupTdsSectionItem>>> getTdsSections() => _fetchItemsList(
        ApiEndpoints.lookupTdsSections,
        LookupTdsSectionItem.fromJson,
      );

  Future<ApiResponse<List<LookupGstTreatmentItem>>> getGstTreatments() => _fetchItemsList(
        ApiEndpoints.lookupGstTreatments,
        LookupGstTreatmentItem.fromJson,
      );

  Future<ApiResponse<List<LookupCancelReasonItem>>> getCancelReasons({String? target}) {
    final normalizedTarget = _normalizeCancelTarget(target);
    return _fetchItemsList(
      ApiEndpoints.lookupCancelReasons,
      LookupCancelReasonItem.fromJson,
      queryParameters: {
        'for': ?normalizedTarget,
      },
    );
  }

  Future<ApiResponse<LookupDocumentSeriesResult>> getDocumentSeries({
    required String type,
  }) async {
    try {
      final normalizedType = _normalizeDocumentSeriesType(type);
      final response = await _dio.get(
        ApiEndpoints.lookupDocumentSeries,
        queryParameters: {'type': normalizedType},
      );
      return ApiResponseHandler.instance.handleResponse<LookupDocumentSeriesResult>(
        response,
        parser: (raw) {
          final map = Map<String, dynamic>.from(raw as Map);
          final items = ((map['items'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => LookupDocumentSeriesItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          return LookupDocumentSeriesResult(
            items: items,
            branchId: (map['branch_id'] as num?)?.toInt(),
          );
        },
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  String? _normalizeCancelTarget(String? target) {
    if (target == null || target.trim().isEmpty) return null;
    final clean = target.trim().toLowerCase().replaceAll('-', '').replaceAll('_', '');
    if (clean.contains('way') || clean == 'ewb') return 'ewaybill';
    return 'einvoice';
  }

  String _normalizeDocumentSeriesType(String type) {
    final clean = type.trim().toLowerCase();
    switch (clean) {
      case 'purchase':
      case 'bill':
      case 'bills':
        return 'bills';
      case 'credit_note':
      case 'credit-note':
      case 'credit-notes':
        return 'credit-notes';
      case 'debit_note':
      case 'debit-note':
      case 'debit-notes':
        return 'debit-notes';
      case 'delivery_challan':
      case 'delivery-challan':
      case 'challan':
        return 'delivery-challan';
      default:
        return 'invoice';
    }
  }

  Future<ApiResponse<List<T>>> _fetchItemsList<T>(
    String endpoint,
    T Function(Map<String, dynamic> json) mapper, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
      );
      return ApiResponseHandler.instance.handleResponse<List<T>>(
        response,
        parser: (raw) {
          final map = Map<String, dynamic>.from(raw as Map);
          final items = (map['items'] as List?) ?? const [];
          return items
              .whereType<Map>()
              .map((e) => mapper(Map<String, dynamic>.from(e)))
              .toList();
        },
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }
}
