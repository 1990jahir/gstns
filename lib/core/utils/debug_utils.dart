import 'api_logger.dart';

/// Backward-compatible façade delegating all debug logging to the single [ApiLogger] class.
class DebugUtils {
  static void log(String message, {String tag = 'GSTSOF_DEBUG'}) {
    ApiLogger.instance.logInfo(message, tag: tag);
  }

  static void logError(String message, {Object? error, StackTrace? stackTrace}) {
    ApiLogger.instance.logError(
      method: 'INTERNAL',
      path: tagPathFromMessage(message),
      message: message,
      error: error,
    );
  }

  static String tagPathFromMessage(String message) =>
      message.length > 48 ? '${message.substring(0, 48)}...' : message;
}
