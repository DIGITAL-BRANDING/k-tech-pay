import 'package:dio/dio.dart';
import '../../storage/secure_storage.dart';
import '../../utils/logger.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage, this._onSessionExpired);

  final SecureStorageService _storage;
  final Future<void> Function() _onSessionExpired;

  // Track if we're already refreshing to prevent infinite loops
  bool _isRefreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth for public endpoints
    if (_isPublicEndpoint(options.path)) {
      return handler.next(options);
    }

    final token = await _storage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
      options.headers['Accept'] = 'application/json';
      options.headers['Content-Type'] = 'application/json';
    }

    appLogger.api(options.method, options.path);
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;
      try {
        final refreshed = await _refreshToken(err.requestOptions);
        if (refreshed != null) {
          _isRefreshing = false;
          return handler.resolve(refreshed);
        }
      } catch (_) {
        // Refresh failed
      } finally {
        _isRefreshing = false;
      }

      // Refresh failed — force logout
      await _storage.clearAuth();
      await _onSessionExpired();
    }

    return handler.next(err);
  }

  Future<Response?> _refreshToken(RequestOptions originalRequest) async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null) return null;

    try {
      final dio = Dio(); // Plain Dio without interceptors for refresh
      final response = await dio.post(
        '${originalRequest.baseUrl}/token/refresh',
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final newToken = response.data['access_token'] as String?;
        final newRefresh = response.data['refresh_token'] as String?;

        if (newToken != null) {
          await _storage.saveAccessToken(newToken);
          if (newRefresh != null) {
            await _storage.saveRefreshToken(newRefresh);
          }

          // Retry original request with new token
          final retryDio = Dio();
          final retryOptions = Options(
            method: originalRequest.method,
            headers: {
              ...originalRequest.headers,
              'Authorization': 'Bearer $newToken',
            },
          );

          return await retryDio.request(
            originalRequest.path,
            data: originalRequest.data,
            queryParameters: originalRequest.queryParameters,
            options: retryOptions,
          );
        }
      }
    } catch (e) {
      appLogger.e('Token refresh failed', error: e);
    }
    return null;
  }

  bool _isPublicEndpoint(String path) {
    const publicPaths = [
      '/login',
      '/register',
      '/otp/send',
      '/otp/verify',
      '/password/forgot',
      '/password/reset',
      '/token/refresh',
    ];
    return publicPaths.any((p) => path.contains(p));
  }
}
