import 'package:dio/dio.dart';
import '../utils/api_logger.dart';
import 'api_exception.dart';

/// Singleton HTTP Status & Error Handling Engine synced with Apidog's standard Error schema:
/// `{ "status": "error", "status_code": int, "code": string, "message": string, "errors": {...} }`.
///
/// Maps every HTTP status code (400..599 & unexpected 1xx/3xx) and every Dio network failure
/// cleanly while ALWAYS prioritizing the backend API's `message` field.
class ApiErrorHandler {
  static final ApiErrorHandler _instance = ApiErrorHandler._internal();
  factory ApiErrorHandler() => _instance;
  static ApiErrorHandler get instance => _instance;

  ApiErrorHandler._internal();

  /// Converts any error object ([ApiException], [DioException], or arbitrary exception)
  /// into a normalized [ApiException].
  ApiException handleError(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) return handleDioException(error);
    return ApiException(
      message: error.toString().replaceFirst('Exception: ', ''),
      errorCode: 'UNKNOWN_ERROR',
    );
  }

  /// Handles all [DioException] types including timeouts, connectivity drops, SSL failures, and HTTP error responses.
  ApiException handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException(
          statusCode: 408,
          errorCode: 'CONNECTION_TIMEOUT',
          message: 'Connection timed out while reaching GSTSOF servers. Please check your internet.',
          isNetworkError: true,
        );
      case DioExceptionType.sendTimeout:
        return const ApiException(
          statusCode: 408,
          errorCode: 'SEND_TIMEOUT',
          message: 'Request timed out while uploading data. Please retry.',
          isNetworkError: true,
        );
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          statusCode: 504,
          errorCode: 'RECEIVE_TIMEOUT',
          message: 'Server took too long to respond. Please try again shortly.',
          isNetworkError: true,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          statusCode: null,
          errorCode: 'NO_INTERNET',
          message: 'No internet connection detected. Showing offline data where available.',
          isNetworkError: true,
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          statusCode: 495,
          errorCode: 'SSL_CERTIFICATE_ERROR',
          message: 'Secure SSL handshake failed. Please verify your device date and network.',
          isNetworkError: true,
        );
      case DioExceptionType.cancel:
        return const ApiException(
          statusCode: 499,
          errorCode: 'REQUEST_CANCELLED',
          message: 'Request was cancelled before completion.',
          isNetworkError: false,
        );
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 500;
        return handleStatusCode(
          statusCode: statusCode,
          responseBody: error.response?.data,
        );
      case DioExceptionType.unknown:
        final response = error.response;
        if (response != null) {
          return handleStatusCode(
            statusCode: response.statusCode ?? 500,
            responseBody: response.data,
          );
        }
        return ApiException(
          statusCode: null,
          errorCode: 'NETWORK_ERROR',
          message: 'Unable to connect to GSTSOF servers: ${error.message ?? 'Unexpected network error'}',
          isNetworkError: true,
        );
    }
  }

  /// Exhaustive HTTP status code mapper that ALWAYS extracts and honors the backend API `message`,
  /// `code`, and `errors` validation map first, falling back to descriptive defaults per status code.
  ApiException handleStatusCode({
    required int statusCode,
    dynamic responseBody,
    String? fallbackMessage,
  }) {
    final parsed = _extractErrorFields(responseBody);
    final apiMessage = parsed.message;
    final apiCode = parsed.code;
    final validationErrors = parsed.errors;

    final resolvedMessage = (apiMessage != null && apiMessage.isNotEmpty)
        ? apiMessage
        : (fallbackMessage ?? defaultMessageForStatus(statusCode));

    final resolvedCode = (apiCode != null && apiCode.isNotEmpty)
        ? apiCode
        : defaultCodeForStatus(statusCode);

    final exception = ApiException(
      statusCode: parsed.statusCode ?? statusCode,
      errorCode: resolvedCode,
      message: resolvedMessage,
      validationErrors: validationErrors,
      data: responseBody,
      isNetworkError: statusCode == 408 || statusCode == 502 || statusCode == 503 || statusCode == 504,
    );

    ApiLogger.instance.logError(
      statusCode: exception.statusCode,
      method: 'STATUS',
      path: resolvedCode,
      errorCode: resolvedCode,
      message: exception.displayMessage,
      data: responseBody,
    );

    return exception;
  }

  /// Maps every standard HTTP status code to a concise default user-friendly message
  /// (used only if the API payload omitted `message`).
  String defaultMessageForStatus(int statusCode) {
    switch (statusCode) {
      case 300:
      case 301:
      case 302:
      case 307:
      case 308:
        return 'Resource moved or redirected ($statusCode).';
      case 400:
        return 'Bad request. Please verify the submitted fields.';
      case 401:
        return 'Authentication failed or session expired. Please sign in again.';
      case 402:
        return 'Subscription plan payment or credit required to continue.';
      case 403:
        return 'Access denied. You do not have permission for this action.';
      case 404:
        return 'Requested record or endpoint was not found.';
      case 405:
        return 'HTTP method is not allowed for this endpoint.';
      case 406:
        return 'Requested response format is not acceptable by the server.';
      case 408:
        return 'Request timed out. Please retry.';
      case 409:
        return 'Conflict detected (duplicate entry, record in use, or idempotency mismatch).';
      case 410:
        return 'The requested resource is no longer available.';
      case 412:
        return 'Precondition failed on this request.';
      case 413:
        return 'Uploaded payload is too large for the server to process.';
      case 415:
        return 'Unsupported request media type.';
      case 422:
        return 'Validation failed. Please check the highlighted form fields.';
      case 423:
        return 'Account or resource is temporarily locked.';
      case 429:
        return 'Too many requests. Please wait briefly before retrying.';
      case 495:
        return 'SSL certificate verification failed.';
      case 499:
        return 'Request was cancelled by client.';
      case 500:
        return 'Internal server error encountered. Please try again later.';
      case 501:
        return 'This feature is not implemented on the server yet.';
      case 502:
        return 'Bad gateway response from upstream server.';
      case 503:
        return 'GSTSOF service is temporarily unavailable for maintenance.';
      case 504:
        return 'Gateway timeout while waiting for server response.';
      default:
        if (statusCode >= 400 && statusCode < 500) {
          return 'Client request error ($statusCode).';
        }
        if (statusCode >= 500) {
          return 'Server error ($statusCode). Please try again later.';
        }
        return 'Unexpected HTTP response status ($statusCode).';
    }
  }

  /// Maps HTTP status codes to Apidog error code identifiers.
  String defaultCodeForStatus(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'INVALID_REQUEST';
      case 401:
        return 'UNAUTHENTICATED';
      case 402:
        return 'PLAN_REQUIRED';
      case 403:
        return 'FORBIDDEN';
      case 404:
        return 'NOT_FOUND';
      case 405:
        return 'METHOD_NOT_ALLOWED';
      case 408:
        return 'REQUEST_TIMEOUT';
      case 409:
        return 'CONFLICT';
      case 413:
        return 'PAYLOAD_TOO_LARGE';
      case 415:
        return 'UNSUPPORTED_MEDIA_TYPE';
      case 422:
        return 'VALIDATION_FAILED';
      case 423:
        return 'ACCOUNT_LOCKED';
      case 429:
        return 'TOO_MANY_REQUESTS';
      case 500:
        return 'SERVER_ERROR';
      case 502:
        return 'BAD_GATEWAY';
      case 503:
        return 'SERVICE_UNAVAILABLE';
      case 504:
        return 'GATEWAY_TIMEOUT';
      default:
        return 'HTTP_$statusCode';
    }
  }

  _ParsedErrorPayload _extractErrorFields(dynamic body) {
    if (body is! Map) {
      if (body is String && body.trim().isNotEmpty && !body.trimLeft().startsWith('<')) {
        return _ParsedErrorPayload(message: body.trim());
      }
      return const _ParsedErrorPayload();
    }

    final map = Map<String, dynamic>.from(body);
    final rawMessage = map['message']?.toString().trim();
    final rawCode = map['code']?.toString().trim();
    final rawStatusCode = (map['status_code'] as num?)?.toInt();

    final errorsMap = <String, List<String>>{};
    final rawErrors = map['errors'];
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        final k = key.toString();
        if (value is List) {
          errorsMap[k] = value.map((e) => e.toString()).toList();
        } else if (value != null) {
          errorsMap[k] = [value.toString()];
        }
      });
    }

    // If API returned 422 validation errors with a generic message, surface first field error too if needed.
    String? effectiveMessage = rawMessage;
    if ((effectiveMessage == null || effectiveMessage.isEmpty) && errorsMap.isNotEmpty) {
      final firstList = errorsMap.values.first;
      if (firstList.isNotEmpty) {
        effectiveMessage = firstList.first;
      }
    }

    return _ParsedErrorPayload(
      statusCode: rawStatusCode,
      code: rawCode,
      message: effectiveMessage,
      errors: errorsMap,
    );
  }
}

class _ParsedErrorPayload {
  final int? statusCode;
  final String? code;
  final String? message;
  final Map<String, List<String>> errors;

  const _ParsedErrorPayload({
    this.statusCode,
    this.code,
    this.message,
    this.errors = const {},
  });
}
