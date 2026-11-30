import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';
import '../storage/secure_storage.dart';

/// Singleton Dio client with:
///   • Base options (URL, timeouts, JSON headers)
///   • Auth interceptor  – attaches Bearer token from [SecureStorage]
///   • Refresh interceptor – retries on 401, refreshes token or logs out
class ApiClient {
  ApiClient({
    required SecureStorage secureStorage,
    required void Function() onLogout,
  })  : _secureStorage = secureStorage,
        _onLogout = onLogout {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        sendTimeout: AppConstants.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        responseType: ResponseType.json,
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(_secureStorage),
      _RefreshInterceptor(_dio, _secureStorage, _onLogout),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (o) => _log(o.toString()),
      ),
    ]);
  }

  late final Dio _dio;
  final SecureStorage _secureStorage;
  final void Function() _onLogout;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(path,
          queryParameters: queryParameters, options: options);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(path,
          data: data, queryParameters: queryParameters, options: options);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(path,
          data: data, queryParameters: queryParameters, options: options);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(path,
          data: data, queryParameters: queryParameters, options: options);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(path,
          data: data, queryParameters: queryParameters, options: options);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  // ignore: avoid_print
  static void _log(String msg) => print('[ApiClient] $msg');
}

// ---------------------------------------------------------------------------
// Auth interceptor – add Bearer token to every request
// ---------------------------------------------------------------------------
class _AuthInterceptor extends Interceptor {
  const _AuthInterceptor(this._storage);
  final SecureStorage _storage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth for endpoints that don't need a token.
    final skipPaths = ['/auth/login', '/auth/register'];
    final isSkipped = skipPaths.any((p) => options.path.endsWith(p));

    if (!isSkipped) {
      final token = await _storage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    return handler.next(options);
  }
}

// ---------------------------------------------------------------------------
// Refresh interceptor – on 401, attempt token refresh; on failure, logout
// ---------------------------------------------------------------------------
class _RefreshInterceptor extends Interceptor {
  _RefreshInterceptor(this._dio, this._storage, this._onLogout);

  final Dio _dio;
  final SecureStorage _storage;
  final void Function() _onLogout;

  bool _isRefreshing = false;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;

    // Only handle 401 and avoid refresh loops
    if (response?.statusCode != 401 || _isRefreshing) {
      return handler.next(_mapToAppException(err));
    }

    // Skip refresh for /auth/login and /auth/refresh themselves
    final path = err.requestOptions.path;
    if (path.contains('/auth/login') ||
        path.contains('/auth/register') ||
        path.contains('/auth/refresh')) {
      return handler.next(_mapToAppException(err));
    }

    _isRefreshing = true;

    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        _performLogout();
        return handler.reject(err);
      }

      // Call the refresh endpoint using a fresh Dio to avoid interceptor loops.
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: AppConstants.apiBaseUrl,
          connectTimeout: AppConstants.connectTimeout,
          receiveTimeout: AppConstants.receiveTimeout,
          headers: {'Content-Type': 'application/json'},
        ),
      );

      final refreshResponse = await refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken = refreshResponse.data['accessToken'] as String?;
      final newRefreshToken = refreshResponse.data['refreshToken'] as String?;

      if (newAccessToken == null) {
        _performLogout();
        return handler.reject(err);
      }

      await _storage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken ?? refreshToken,
      );

      // Retry the original request with the new token.
      final retryOptions = err.requestOptions
        ..headers['Authorization'] = 'Bearer $newAccessToken';

      final retryResponse = await _dio.fetch(retryOptions);
      return handler.resolve(retryResponse);
    } on DioException catch (e) {
      _performLogout();
      return handler.next(_mapToAppException(e));
    } catch (_) {
      _performLogout();
      return handler.reject(err);
    } finally {
      _isRefreshing = false;
    }
  }

  void _performLogout() {
    _storage.clearAll().whenComplete(_onLogout);
  }

  /// Maps a [DioException] to a typed [AppException] for upper layers.
  DioException _mapToAppException(DioException err) {
    // We re-throw as a DioException so the data-source layer can inspect it.
    return err;
  }
}

// ---------------------------------------------------------------------------
// Helper to parse structured error body
// ---------------------------------------------------------------------------

/// Extracts a human-readable message from the EventPass error body:
/// `{"error": {"code": "...", "message": "...", "details": []}}`
String parseApiErrorMessage(dynamic responseData,
    [String fallback = 'Une erreur s\'est produite.']) {
  if (responseData == null) return fallback;
  if (responseData is Map<String, dynamic>) {
    final error = responseData['error'];
    if (error is Map<String, dynamic>) {
      return (error['message'] as String?) ?? fallback;
    }
    return (responseData['message'] as String?) ?? fallback;
  }
  return fallback;
}

/// Extracts the error code from the EventPass error body.
String? parseApiErrorCode(dynamic responseData) {
  if (responseData == null) return null;
  if (responseData is Map<String, dynamic>) {
    final error = responseData['error'];
    if (error is Map<String, dynamic>) {
      return error['code'] as String?;
    }
  }
  return null;
}

/// Extracts the list of field-level validation details.
List<String> parseApiErrorDetails(dynamic responseData) {
  if (responseData == null) return [];
  if (responseData is Map<String, dynamic>) {
    final error = responseData['error'];
    if (error is Map<String, dynamic>) {
      final details = error['details'];
      if (details is List) {
        return details.map((e) => e.toString()).toList();
      }
    }
  }
  return [];
}

/// Converts a [DioException] into the most specific [AppException] subclass.
AppException dioToAppException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      final data = e.response?.data;
      final message = parseApiErrorMessage(data);
      final code = parseApiErrorCode(data);
      final details = parseApiErrorDetails(data);

      switch (statusCode) {
        case 401:
          return UnauthorizedException(message, code);
        case 403:
          return ForbiddenException(message, code);
        case 404:
          return NotFoundException(message, code);
        case 400:
        case 422:
          return ValidationException(message, code: code, details: details);
        default:
          return ServerException(message, code);
      }
    default:
      final raw = (e.message ?? e.error?.toString() ?? '').trim();
      if (raw.toLowerCase().contains('xmlhttprequest') ||
          raw.toLowerCase().contains('failed to fetch') ||
          raw.toLowerCase().contains('network') ||
          raw.toLowerCase().contains('connection')) {
        return const NetworkException();
      }
      return ServerException(
        raw.isNotEmpty ? 'Erreur inattendue: $raw' : 'Erreur inattendue.',
      );
  }
}
