import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Signature for custom log sink (useful for unit testing without stdout pollution).
typedef ApiLogSink = void Function(String formattedMessage);

/// Single centralized debug logger for all API requests, responses, errors, and fallbacks.
/// Maintain verbosity, formatting, and header redaction from this one class.
class ApiLogger {
  static final ApiLogger _instance = ApiLogger._internal();
  factory ApiLogger() => _instance;
  static ApiLogger get instance => _instance;

  ApiLogger._internal();

  /// Master switch; defaults to [kDebugMode] so release builds stay quiet unless explicitly enabled.
  bool enabled = kDebugMode;

  /// Granular toggles maintainable in one place.
  bool logHeaders = true;
  bool logQuery = true;
  bool logRequestBody = true;
  bool logResponseBody = true;
  bool redactSensitiveHeaders = true;
  int maxBodyLength = 2500;

  /// Optional custom sink (defaults to [debugPrint]).
  ApiLogSink? customSink;

  void _emit(String line) {
    if (!enabled) return;
    if (customSink != null) {
      customSink!(line);
    } else {
      debugPrint(line);
    }
  }

  /// Logs an outgoing HTTP request.
  void logRequest({
    required String method,
    required String path,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    dynamic data,
  }) {
    if (!enabled) return;
    final buffer = StringBuffer()
      ..writeln('┌── [API REQUEST] $method $path');
    if (logHeaders && headers != null && headers.isNotEmpty) {
      buffer.writeln('│ Headers: ${_formatMap(_sanitizeHeaders(headers))}');
    }
    if (logQuery && queryParameters != null && queryParameters.isNotEmpty) {
      buffer.writeln('│ Query: ${_formatPayload(queryParameters)}');
    }
    if (logRequestBody && data != null) {
      buffer.writeln('│ Body: ${_formatPayload(data)}');
    }
    buffer.write('└──────────────────────────────────────────');
    _emit(buffer.toString());
  }

  /// Logs a successful HTTP response.
  void logResponse({
    required int? statusCode,
    required String method,
    required String path,
    int? durationMs,
    dynamic data,
  }) {
    if (!enabled) return;
    final timing = durationMs != null ? ' (${durationMs}ms)' : '';
    final buffer = StringBuffer()
      ..writeln('┌── [API RESPONSE] $statusCode $method $path$timing');
    if (logResponseBody && data != null) {
      buffer.writeln('│ Body: ${_formatPayload(data)}');
    }
    buffer.write('└──────────────────────────────────────────');
    _emit(buffer.toString());
  }

  /// Logs an API/network failure with status code, code, message, and error payload.
  void logError({
    int? statusCode,
    required String method,
    required String path,
    int? durationMs,
    String? errorCode,
    String? message,
    dynamic data,
    Object? error,
  }) {
    if (!enabled) return;
    final timing = durationMs != null ? ' (${durationMs}ms)' : '';
    final codeTag = errorCode != null ? ' [$errorCode]' : '';
    final buffer = StringBuffer()
      ..writeln('┌── [API ERROR] ${statusCode ?? 'NETWORK'} $method $path$timing$codeTag');
    if (message != null && message.isNotEmpty) {
      buffer.writeln('│ Message: $message');
    }
    if (data != null) {
      buffer.writeln('│ Response: ${_formatPayload(data)}');
    } else if (error != null) {
      buffer.writeln('│ Error: $error');
    }
    buffer.write('└──────────────────────────────────────────');
    _emit(buffer.toString());
  }

  /// Logs when the app seamlessly falls back to local/cached data.
  void logFallback({
    required String operation,
    required String reason,
  }) {
    if (!enabled) return;
    _emit('[API FALLBACK] $operation -> Using offline/cached fallback ($reason)');
  }

  /// General API subsystem diagnostic log (challenge solver, token refresh, context sync).
  void logInfo(String message, {String tag = 'GSTSOF_API'}) {
    if (!enabled) return;
    _emit('[$tag] $message');
  }

  Map<String, dynamic> _sanitizeHeaders(Map<String, dynamic> raw) {
    final sanitized = <String, dynamic>{};
    raw.forEach((key, value) {
      final lower = key.toLowerCase();
      if (redactSensitiveHeaders &&
          (lower == 'authorization' || lower == 'x-challenge-nonce')) {
        sanitized[key] = _maskSecret(value?.toString() ?? '');
      } else {
        sanitized[key] = value;
      }
    });
    return sanitized;
  }

  String _maskSecret(String value) {
    if (value.isEmpty) return '';
    final parts = value.split(' ');
    if (parts.length == 2 && parts[1].length > 10) {
      final token = parts[1];
      return '${parts[0]} ${token.substring(0, 6)}...${token.substring(token.length - 4)}';
    }
    if (value.length > 10) {
      return '${value.substring(0, 4)}***${value.substring(value.length - 3)}';
    }
    return '***';
  }

  String _formatMap(Map<String, dynamic> map) => _formatPayload(map);

  String _formatPayload(dynamic payload) {
    String text;
    try {
      if (payload is Map || payload is List) {
        text = jsonEncode(payload);
      } else {
        text = payload.toString();
      }
    } catch (_) {
      text = payload.toString();
    }
    if (text.length > maxBodyLength) {
      return '${text.substring(0, maxBodyLength)}... [truncated ${text.length - maxBodyLength} chars]';
    }
    return text;
  }
}
