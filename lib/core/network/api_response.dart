import 'package:dio/dio.dart';
import '../utils/api_logger.dart';
import 'api_error_handler.dart';
import 'api_exception.dart';

/// Standard generic API response wrapper synced with Apidog's envelope:
/// Success (`200`, `201`, `202`, `204`): `{ "status": "success", "status_code": 200, "message": "...", "data": T }`
/// Error (`4xx` / `5xx`): `{ "status": "error", "status_code": 422, "code": "...", "message": "...", "errors": {...} }`
/// Offline fallback: `isFallback = true` with cached/demo data while preserving clear status `message`.
class ApiResponse<T> {
  final String status;
  final int statusCode;
  final String message;
  final T? data;
  final String? errorCode;
  final Map<String, List<String>> errors;
  final bool isFallback;

  const ApiResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    this.data,
    this.errorCode,
    this.errors = const {},
    this.isFallback = false,
  });

  bool get isSuccess => status == 'success' && statusCode >= 200 && statusCode < 300;
  bool get isError => !isSuccess;
  bool get isCreated => statusCode == 201;
  bool get isNoContent => statusCode == 204;

  /// Always returns the API response message (or field validation detail when available).
  String get displayMessage {
    if (errors.isNotEmpty) {
      final firstList = errors.values.first;
      if (firstList.isNotEmpty && !message.contains(firstList.first)) {
        return '$message (${firstList.first})';
      }
    }
    return message;
  }

  factory ApiResponse.success({
    T? data,
    String message = 'Operation completed successfully.',
    int statusCode = 200,
    bool isFallback = false,
  }) {
    return ApiResponse<T>(
      status: 'success',
      statusCode: statusCode,
      message: message,
      data: data,
      isFallback: isFallback,
    );
  }

  factory ApiResponse.fallback({
    required T data,
    String message = 'Loaded offline fallback data.',
    int statusCode = 200,
  }) {
    return ApiResponse<T>(
      status: 'success',
      statusCode: statusCode,
      message: message,
      data: data,
      isFallback: true,
    );
  }

  factory ApiResponse.error({
    required String message,
    int statusCode = 500,
    String? errorCode,
    Map<String, List<String>> errors = const {},
    T? data,
  }) {
    return ApiResponse<T>(
      status: 'error',
      statusCode: statusCode,
      message: message,
      errorCode: errorCode,
      errors: errors,
      data: data,
      isFallback: false,
    );
  }

  factory ApiResponse.fromException(ApiException exception, {T? fallbackData}) {
    return ApiResponse<T>(
      status: 'error',
      statusCode: exception.statusCode ?? 0,
      message: exception.displayMessage,
      errorCode: exception.errorCode,
      errors: exception.validationErrors,
      data: fallbackData,
      isFallback: false,
    );
  }

  /// Transforms the inner [data] payload while preserving `status`, `statusCode`, `message`, and errors.
  ApiResponse<R> mapData<R>(R Function(T value) mapper) {
    return ApiResponse<R>(
      status: status,
      statusCode: statusCode,
      message: message,
      data: data != null ? mapper(data as T) : null,
      errorCode: errorCode,
      errors: errors,
      isFallback: isFallback,
    );
  }
}

/// Singleton Response Processor & Fallback Orchestrator.
/// Parses every HTTP status code uniformly into [ApiResponse<T>] and executes remote calls
/// with graceful offline fallback when connectivity or server outages occur.
class ApiResponseHandler {
  static final ApiResponseHandler _instance = ApiResponseHandler._internal();
  factory ApiResponseHandler() => _instance;
  static ApiResponseHandler get instance => _instance;

  ApiResponseHandler._internal();

  /// Parses a raw Dio [Response] into [ApiResponse<T>], honoring every HTTP status code
  /// and extracting `message` and `data` per Apidog specification.
  ApiResponse<T> handleResponse<T>(
    Response<dynamic> response, {
    T Function(dynamic rawData)? parser,
  }) {
    final httpStatus = response.statusCode ?? 0;
    final body = response.data;

    // 2xx Success family (200 OK, 201 Created, 202 Accepted, 204 No Content)
    if (httpStatus >= 200 && httpStatus < 300) {
      if (httpStatus == 204 || body == null || (body is String && body.isEmpty)) {
        return ApiResponse<T>.success(
          statusCode: httpStatus,
          message: defaultSuccessMessage(httpStatus),
          data: parser != null ? parser(null) : null,
        );
      }

      if (body is Map) {
        final map = Map<String, dynamic>.from(body);
        final payloadStatus = map['status']?.toString().toLowerCase() ?? 'success';
        final bodyStatusCode = (map['status_code'] as num?)?.toInt() ?? httpStatus;
        final apiMessage = map['message']?.toString().trim();

        // Guard against servers returning HTTP 200 with `{status: "error", ...}`
        if (payloadStatus == 'error') {
          final exception = ApiErrorHandler.instance.handleStatusCode(
            statusCode: bodyStatusCode >= 400 ? bodyStatusCode : 400,
            responseBody: map,
          );
          return ApiResponse<T>.fromException(exception);
        }

        final rawData = map.containsKey('data') ? map['data'] : map;
        final parsedData = parser != null ? parser(rawData) : (rawData as T?);

        return ApiResponse<T>.success(
          statusCode: bodyStatusCode,
          message: (apiMessage != null && apiMessage.isNotEmpty)
              ? apiMessage
              : defaultSuccessMessage(bodyStatusCode),
          data: parsedData,
        );
      }

      return ApiResponse<T>.success(
        statusCode: httpStatus,
        message: defaultSuccessMessage(httpStatus),
        data: parser != null ? parser(body) : (body as T?),
      );
    }

    // Any 3xx / 4xx / 5xx status code routed through Singleton ApiErrorHandler
    final exception = ApiErrorHandler.instance.handleStatusCode(
      statusCode: httpStatus,
      responseBody: body,
    );
    return ApiResponse<T>.fromException(exception);
  }

  /// Parses an already-decoded JSON [Map] (e.g., cached or test payload) into [ApiResponse<T>].
  ApiResponse<T> parseJsonEnvelope<T>(
    Map<String, dynamic> map, {
    int defaultHttpStatus = 200,
    T Function(dynamic rawData)? parser,
  }) {
    final status = map['status']?.toString().toLowerCase() ?? 'success';
    final statusCode = (map['status_code'] as num?)?.toInt() ?? defaultHttpStatus;
    if (status == 'error' || statusCode >= 400) {
      final ex = ApiErrorHandler.instance.handleStatusCode(
        statusCode: statusCode >= 400 ? statusCode : 400,
        responseBody: map,
      );
      return ApiResponse<T>.fromException(ex);
    }
    final rawData = map.containsKey('data') ? map['data'] : map;
    final parsed = parser != null ? parser(rawData) : (rawData as T?);
    final apiMessage = map['message']?.toString().trim();
    return ApiResponse<T>.success(
      statusCode: statusCode,
      message: (apiMessage != null && apiMessage.isNotEmpty)
          ? apiMessage
          : defaultSuccessMessage(statusCode),
      data: parsed,
    );
  }

  /// Executes [remoteCall] and automatically falls back to [fallbackProvider] on offline/network
  /// failures or server outages while strictly preserving real API validation errors (`400`, `409`, `422`, `429`).
  Future<ApiResponse<T>> executeWithFallback<T>({
    required String operation,
    required Future<ApiResponse<T>> Function() remoteCall,
    required T Function() fallbackProvider,
    String? fallbackMessage,
    bool fallbackOnUnauthorized = true,
    bool fallbackOnServerError = true,
    bool fallbackOnNotFound = false,
  }) async {
    try {
      final live = await remoteCall();
      if (live.isSuccess) return live;

      final code = live.statusCode;
      final shouldFallback = (fallbackOnUnauthorized && code == 401) ||
          (fallbackOnServerError && (code >= 500 || code == 408 || code == 0)) ||
          (fallbackOnNotFound && code == 404);

      if (shouldFallback) {
        ApiLogger.instance.logFallback(
          operation: operation,
          reason: 'HTTP $code: ${live.message}',
        );
        return ApiResponse<T>.fallback(
          data: fallbackProvider(),
          message: fallbackMessage ?? live.message,
          statusCode: code == 0 ? 200 : code,
        );
      }

      // Preserve user-actionable API errors (400, 403, 409, 422, 429) with exact server message
      return live;
    } catch (error) {
      final apiError = ApiErrorHandler.instance.handleError(error);
      final code = apiError.statusCode ?? 0;
      final shouldFallback = apiError.isNetworkError ||
          (fallbackOnUnauthorized && apiError.isUnauthorized) ||
          (fallbackOnServerError && (code >= 500 || code == 408)) ||
          (fallbackOnNotFound && apiError.isNotFound);

      if (shouldFallback) {
        ApiLogger.instance.logFallback(
          operation: operation,
          reason: apiError.displayMessage,
        );
        return ApiResponse<T>.fallback(
          data: fallbackProvider(),
          message: fallbackMessage ?? apiError.displayMessage,
        );
      }

      return ApiResponse<T>.fromException(apiError);
    }
  }

  /// Default human-readable success message per 2xx HTTP status code when `message` is omitted.
  String defaultSuccessMessage(int statusCode) {
    switch (statusCode) {
      case 200:
        return 'Request succeeded.';
      case 201:
        return 'Resource created successfully.';
      case 202:
        return 'Request accepted for processing.';
      case 204:
        return 'Action completed successfully (no content).';
      default:
        return 'Completed ($statusCode).';
    }
  }
}
