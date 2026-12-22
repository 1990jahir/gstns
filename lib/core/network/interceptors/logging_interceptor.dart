import 'package:dio/dio.dart';
import '../../utils/api_logger.dart';

/// Dio Interceptor that records request timing and delegates all logging
/// exclusively to the single centralized [ApiLogger] class.
class LoggingInterceptor extends Interceptor {
  static const String _startTimeKey = '_api_req_start_ms';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startTimeKey] = DateTime.now().millisecondsSinceEpoch;
    ApiLogger.instance.logRequest(
      method: options.method,
      path: options.path,
      headers: options.headers,
      queryParameters: options.queryParameters,
      data: options.data,
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final durationMs = _elapsedMs(response.requestOptions);
    ApiLogger.instance.logResponse(
      statusCode: response.statusCode,
      method: response.requestOptions.method,
      path: response.requestOptions.path,
      durationMs: durationMs,
      data: response.data,
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final durationMs = _elapsedMs(err.requestOptions);
    final body = err.response?.data;
    final code = body is Map ? body['code']?.toString() : null;
    final msg = body is Map ? body['message']?.toString() : err.message;
    ApiLogger.instance.logError(
      statusCode: err.response?.statusCode,
      method: err.requestOptions.method,
      path: err.requestOptions.path,
      durationMs: durationMs,
      errorCode: code,
      message: msg,
      data: body,
      error: err,
    );
    super.onError(err, handler);
  }

  int? _elapsedMs(RequestOptions options) {
    final start = options.extra[_startTimeKey];
    if (start is int) {
      return DateTime.now().millisecondsSinceEpoch - start;
    }
    return null;
  }
}
