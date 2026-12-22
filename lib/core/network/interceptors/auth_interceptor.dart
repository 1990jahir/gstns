import 'dart:async';
import 'package:dio/dio.dart';
import '../../router/app_router.dart';
import '../../services/cache_service.dart';
import '../../services/connectivity_service.dart';
import '../../utils/api_logger.dart';
import '../api_context_holder.dart';
import '../api_endpoints.dart';

/// Interceptor automatically injecting Basic or Bearer authentication headers,
/// global company context headers (`X-Financial-Year`, `X-Branch-Id`),
/// and handling 401 token refreshes seamlessly.
class AuthInterceptor extends Interceptor {
  static String? accessToken;
  static String? refreshToken;

  /// Synchronization lock so multiple parallel 401 responses trigger ONLY one refresh call.
  static Completer<bool>? _refreshCompleter;

  static void setTokens({required String access, required String refresh}) {
    accessToken = access;
    refreshToken = refresh;
  }

  static void clearTokens() {
    accessToken = null;
    refreshToken = null;
  }

  bool _isBasicAuthPath(String path) {
    for (final p in ApiEndpoints.basicAuthPaths) {
      if (path.contains(p)) return true;
    }
    return false;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept'] = 'application/json';
    options.headers['Content-Type'] = 'application/json';

    final isBasicAuth = _isBasicAuthPath(options.path);
    if (isBasicAuth) {
      options.headers['Authorization'] = 'Basic ${ApiEndpoints.basicAuthToken}';
    } else {
      // Fall back cleanly to CacheService if memory token was cleared on cold start
      final token = (accessToken != null && accessToken!.isNotEmpty)
          ? accessToken
          : CacheService().getAccessToken();
      if (token != null && token.isNotEmpty) {
        accessToken = token;
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        options.headers['Authorization'] = 'Basic ${ApiEndpoints.basicAuthToken}';
      }

      // Automatically inject company context headers if not explicitly provided
      final ctxHeaders = ApiContextHolder.instance.buildContextHeaders();
      ctxHeaders.forEach((k, v) {
        options.headers.putIfAbsent(k, () => v);
      });
    }

    super.onRequest(options, handler);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;

    final isAuthFlow = path.contains('/auth/login') ||
        path.contains('/auth/token/refresh') ||
        path.contains('/auth/logout') ||
        path.contains('/auth/challenge') ||
        path.contains('/register');

    if (statusCode == 401 && !isAuthFlow) {
      // If a refresh is already active, await it cleanly
      if (_refreshCompleter != null) {
        final ok = await _refreshCompleter!.future;
        if (ok && accessToken != null) {
          final cloned = err.requestOptions;
          cloned.headers['Authorization'] = 'Bearer $accessToken';
          try {
            final res = await Dio(
              BaseOptions(
                baseUrl: ApiEndpoints.baseUrl,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            ).fetch(cloned);
            return handler.resolve(res);
          } catch (_) {}
        }
        return handler.next(err);
      }

      _refreshCompleter = Completer<bool>();
      try {
        final hasRefreshToken = (refreshToken != null && refreshToken!.isNotEmpty) ||
            ((CacheService().getRefreshToken() ?? '').isNotEmpty);
        final refreshed = await _refreshTokenCall();
        _refreshCompleter?.complete(refreshed);
        _refreshCompleter = null;

        if (refreshed && accessToken != null) {
          final cloned = err.requestOptions;
          cloned.headers['Authorization'] = 'Bearer $accessToken';
          final retryRes = await Dio(
            BaseOptions(
              baseUrl: ApiEndpoints.baseUrl,
              connectTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 30),
            ),
          ).fetch(cloned);
          return handler.resolve(retryRes);
        } else if (hasRefreshToken) {
          await _handleSessionExpired();
        }
      } catch (e) {
        ApiLogger.instance.logError(
          statusCode: 401,
          method: err.requestOptions.method,
          path: path,
          errorCode: 'TOKEN_REFRESH_FAILED',
          message: 'Error handling 401 token refresh: $e',
          error: e,
        );
        _refreshCompleter?.complete(false);
        _refreshCompleter = null;
        await _handleSessionExpired();
      }
    }

    super.onError(err, handler);
  }

  /// Dispatches the token refresh request using a clean, isolated Dio instance.
  Future<bool> _refreshTokenCall() async {
    try {
      final currentRefresh = (refreshToken != null && refreshToken!.isNotEmpty)
          ? refreshToken
          : CacheService().getRefreshToken();
      if (currentRefresh == null || currentRefresh.isEmpty) return false;

      final hasInternet = await ConnectivityService().hasInternetConnection();
      if (!hasInternet) return false;

      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Authorization': 'Basic ${ApiEndpoints.basicAuthToken}',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      final response = await refreshDio.post(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': currentRefresh},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        if (data != null && data['access_token'] != null) {
          final newAccess = data['access_token'] as String;
          final newRefresh = (data['refresh_token'] as String?) ?? currentRefresh;

          setTokens(access: newAccess, refresh: newRefresh);
          await CacheService().updateTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );

          ApiLogger.instance.logInfo('Token refreshed & persisted successfully.', tag: 'AUTH');
          return true;
        }
      }
    } catch (e) {
      ApiLogger.instance.logError(
        statusCode: null,
        method: 'POST',
        path: ApiEndpoints.refreshToken,
        errorCode: 'REFRESH_CALL_ERROR',
        message: 'Token refresh network call failed: $e',
        error: e,
      );
    }
    return false;
  }

  /// Clears cached and memory session data and redirects only when a real session expires.
  static Future<void> _handleSessionExpired() async {
    final hadSession = CacheService().isLoggedIn() ||
        (accessToken != null && accessToken!.isNotEmpty);
    clearTokens();
    ApiContextHolder.instance.reset();
    await CacheService().clearSession();
    ApiLogger.instance.logInfo('Session cleared / expired.', tag: 'AUTH');
    if (hadSession) {
      try {
        AppRouter.router.go(AppRouter.login);
      } catch (_) {}
    }
  }
}
