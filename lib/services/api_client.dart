import 'package:dio/dio.dart';
import 'dart:developer' as developer;
import '../config/api_config.dart';

/// Base API Client
///
/// Provides basic HTTP operations with Dio.
/// This is the base class that other API clients extend.
class ApiClient {
  late final Dio dio;
  final String environment;

  ApiClient({this.environment = 'development'}) {
    _initializeDio();
  }

  /// Initialize Dio with base configuration
  void _initializeDio() {
    dio = Dio(
      BaseOptions(
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: ApiConfig.defaultHeaders,
      ),
    );

    // Add custom logging interceptor that handles 403 errors quietly
    if (ApiConfig.enableHttpLogs) {
      dio.interceptors.add(_CustomLogInterceptor());
    }
  }

  /// Check if error is a permission/access error that should be handled quietly
  bool _isPermissionError(dynamic error) {
    if (error is DioException) {
      return error.response?.statusCode == 403;
    }
    return error.toString().toLowerCase().contains('403') ||
        error.toString().toLowerCase().contains('insufficient permissions') ||
        error.toString().toLowerCase().contains('forbidden');
  }

  /// Generic GET request
  ///
  /// Returns the response data directly, not the Response object.
  /// This matches the pattern used by existing services.
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      developer.log('GET $path', name: 'ApiClient');

      final response = await dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );

      developer.log('GET $path - Status: ${response.statusCode}',
          name: 'ApiClient');
      return response.data as T;
    } catch (e) {
      // Handle permission errors more quietly
      if (_isPermissionError(e)) {
        developer.log('GET $path - Access restricted (403)', name: 'ApiClient');
      } else {
        developer.log('GET $path - Error: $e', name: 'ApiClient');
      }
      rethrow;
    }
  }

  /// Generic POST request
  Future<T> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      developer.log('POST $path', name: 'ApiClient');

      final response = await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );

      developer.log('POST $path - Status: ${response.statusCode}',
          name: 'ApiClient');
      return response.data as T;
    } catch (e) {
      // Handle permission errors more quietly
      if (_isPermissionError(e)) {
        developer.log('POST $path - Access restricted (403)',
            name: 'ApiClient');
      } else {
        developer.log('POST $path - Error: $e', name: 'ApiClient');
      }
      rethrow;
    }
  }

  /// Generic PUT request
  Future<T> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      developer.log('PUT $path', name: 'ApiClient');

      final response = await dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );

      developer.log('PUT $path - Status: ${response.statusCode}',
          name: 'ApiClient');
      return response.data as T;
    } catch (e) {
      // Handle permission errors more quietly
      if (_isPermissionError(e)) {
        developer.log('PUT $path - Access restricted (403)', name: 'ApiClient');
      } else {
        developer.log('PUT $path - Error: $e', name: 'ApiClient');
      }
      rethrow;
    }
  }

  /// Generic DELETE request
  Future<T> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      developer.log('DELETE $path', name: 'ApiClient');

      final response = await dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );

      developer.log('DELETE $path - Status: ${response.statusCode}',
          name: 'ApiClient');
      return response.data as T;
    } catch (e) {
      // Handle permission errors more quietly
      if (_isPermissionError(e)) {
        developer.log('DELETE $path - Access restricted (403)',
            name: 'ApiClient');
      } else {
        developer.log('DELETE $path - Error: $e', name: 'ApiClient');
      }
      rethrow;
    }
  }

  /// Generic PATCH request
  Future<T> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      developer.log('PATCH $path', name: 'ApiClient');

      final response = await dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );

      developer.log('PATCH $path - Status: ${response.statusCode}',
          name: 'ApiClient');
      return response.data as T;
    } catch (e) {
      // Handle permission errors more quietly
      if (_isPermissionError(e)) {
        developer.log('PATCH $path - Access restricted (403)',
            name: 'ApiClient');
      } else {
        developer.log('PATCH $path - Error: $e', name: 'ApiClient');
      }
      rethrow;
    }
  }
}

/// Custom log interceptor that handles 403 errors more gracefully
class _CustomLogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log('→ ${options.method} ${options.path}', name: 'HTTP');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log('← ${response.statusCode} ${response.requestOptions.path}',
        name: 'HTTP');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;

    if (statusCode == 403) {
      // Handle 403 errors quietly - just log the restriction
      developer.log('✋ 403 $path - Access restricted', name: 'HTTP');
    } else {
      // Log other errors normally
      developer.log('✗ ${statusCode ?? 'ERROR'} $path - ${err.message}',
          name: 'HTTP');
    }

    super.onError(err, handler);
  }
}
