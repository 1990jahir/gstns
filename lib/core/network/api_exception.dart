import 'api_error_handler.dart';

/// Unified typed exception produced by [ApiErrorHandler].
/// Carries the HTTP status code, backend error `code`, server `message`,
/// field-level `validationErrors`, and fallback eligibility flag.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, List<String>> validationErrors;
  final dynamic data;
  final bool isNetworkError;

  const ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
    this.validationErrors = const {},
    this.data,
    this.isNetworkError = false,
  });

  /// Delegates Dio errors to the singleton [ApiErrorHandler].
  factory ApiException.fromDioException(dynamic dioException) =>
      ApiErrorHandler.instance.handleError(dioException);

  /// Whether this error represents a network / transient outage eligible for local fallback.
  bool get isFallbackEligible =>
      isNetworkError ||
      (statusCode != null &&
          (statusCode == 408 ||
              statusCode == 500 ||
              statusCode == 502 ||
              statusCode == 503 ||
              statusCode == 504));

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isValidationError => statusCode == 422;
  bool get isRateLimited => statusCode == 429;

  /// Returns field-level validation message if present, otherwise returns the API [message].
  String get displayMessage {
    if (validationErrors.isEmpty) return message;
    final firstField = validationErrors.entries.first;
    final firstDetail = firstField.value.isNotEmpty ? firstField.value.first : '';
    if (firstDetail.isEmpty || message.contains(firstDetail)) {
      return message;
    }
    return '$message ($firstDetail)';
  }

  /// Extracts the first validation error for a specific form field (e.g. `billing_address.pincode`).
  String? fieldError(String fieldName) {
    final list = validationErrors[fieldName];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  @override
  String toString() => message;
}
