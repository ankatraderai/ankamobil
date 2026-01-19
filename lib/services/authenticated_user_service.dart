import 'package:dio/dio.dart';
import 'dart:developer' as developer;
import 'auth_service.dart';
import '../config/environment.dart';
import '../models/auth_user.dart';

/// Servicio para operaciones de usuario autenticado
///
/// Este servicio maneja endpoints que requieren autenticación JWT.
/// Usa directamente Dio con interceptores para manejar tokens automáticamente.
class AuthenticatedUserService {
  final Dio _dio;
  final AuthService _authService;

  AuthenticatedUserService._internal()
      : _dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        )),
        _authService = AuthService.instance {
    _setupInterceptors();
  }

  static final AuthenticatedUserService _instance =
      AuthenticatedUserService._internal();
  static AuthenticatedUserService get instance => _instance;

  /// URL base del Kong Gateway
  String get _baseUrl => '${Environment.matpKongGatewayUrl}/api/v1';

  /// Configura interceptores para manejar automáticamente la autenticación
  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Agregar automáticamente el token de autorización
          final token = await _authService.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
            developer.log('🔑 Token added to request: ${options.path}',
                name: 'AuthenticatedUserService');
          } else {
            developer.log('⚠️ No token available for request: ${options.path}',
                name: 'AuthenticatedUserService');
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // Si el token expiró (401), intentar refresh automático
          if (error.response?.statusCode == 401) {
            developer.log('🔄 Token expired, attempting refresh...',
                name: 'AuthenticatedUserService');

            final refreshed = await _authService.refreshToken();
            if (refreshed) {
              // Reintentar la request original con el nuevo token
              final token = await _authService.getAccessToken();
              if (token != null) {
                error.requestOptions.headers['Authorization'] = 'Bearer $token';
                developer.log('🔄 Retrying request with new token',
                    name: 'AuthenticatedUserService');

                try {
                  final response = await _dio.fetch(error.requestOptions);
                  handler.resolve(response);
                  return;
                } catch (retryError) {
                  developer.log('❌ Retry failed: $retryError',
                      name: 'AuthenticatedUserService');
                }
              }
            }
            developer.log('❌ Token refresh failed, authentication required',
                name: 'AuthenticatedUserService');
          }
          handler.next(error);
        },
      ),
    );
  }

  /// Obtiene el perfil del usuario actual
  Future<AuthUser> getUserProfile() async {
    try {
      developer.log('📱 Getting user profile...',
          name: 'AuthenticatedUserService');

      final response = await _dio.get('$_baseUrl/auth/profile');

      developer.log('📡 Profile response status: ${response.statusCode}',
          name: 'AuthenticatedUserService');

      if (response.statusCode == 200) {
        final userData = response.data;
        developer.log('✅ Profile retrieved successfully',
            name: 'AuthenticatedUserService');
        return AuthUser.fromJson(userData);
      } else {
        throw Exception('Failed to get profile: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      developer.log('❌ Profile request failed: ${e.message}',
          name: 'AuthenticatedUserService');

      if (e.response?.statusCode == 401) {
        throw Exception('Authentication expired. Please login again.');
      } else if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Insufficient permissions.');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      developer.log('❌ Unexpected error getting profile: $e',
          name: 'AuthenticatedUserService');
      throw Exception('Failed to get user profile: $e');
    }
  }

  /// Actualiza el perfil del usuario
  Future<AuthUser> updateUserProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? companyName,
    String? industry,
    String? address,
    String? taxIdentification,
  }) async {
    try {
      developer.log('📱 Updating user profile...',
          name: 'AuthenticatedUserService');

      final data = <String, dynamic>{};
      if (firstName != null) data['first_name'] = firstName;
      if (lastName != null) data['last_name'] = lastName;
      if (email != null) data['email'] = email;
      if (companyName != null) data['company_name'] = companyName;
      if (industry != null) data['industry'] = industry;
      if (address != null) data['address'] = address;
      if (taxIdentification != null) {
        data['tax_identification'] = taxIdentification;
      }

      final response = await _dio.put('$_baseUrl/auth/profile', data: data);

      developer.log('📡 Update response status: ${response.statusCode}',
          name: 'AuthenticatedUserService');

      if (response.statusCode == 200) {
        final responseData = response.data;
        developer.log('✅ Profile updated successfully',
            name: 'AuthenticatedUserService');

        if (responseData['level_upgraded'] == true) {
          developer.log('🎉 User level upgraded!',
              name: 'AuthenticatedUserService');
        }

        return AuthUser.fromJson(responseData['user']);
      } else {
        throw Exception('Failed to update profile: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      developer.log('❌ Profile update failed: ${e.message}',
          name: 'AuthenticatedUserService');

      if (e.response?.statusCode == 401) {
        throw Exception('Authentication expired. Please login again.');
      } else if (e.response?.statusCode == 422) {
        final errorData = e.response?.data;
        final errorMessage = errorData?['message'] ?? 'Invalid data provided';
        throw Exception('Validation error: $errorMessage');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      developer.log('❌ Unexpected error updating profile: $e',
          name: 'AuthenticatedUserService');
      throw Exception('Failed to update profile: $e');
    }
  }

  /// Obtiene los límites progresivos del usuario
  Future<Map<String, dynamic>> getProgressiveLimits() async {
    try {
      developer.log('📱 Getting progressive limits...',
          name: 'AuthenticatedUserService');

      final response = await _dio.get('$_baseUrl/auth/progressive/limits');

      developer.log('📡 Limits response status: ${response.statusCode}',
          name: 'AuthenticatedUserService');

      if (response.statusCode == 200) {
        developer.log('✅ Limits retrieved successfully',
            name: 'AuthenticatedUserService');
        return response.data;
      } else {
        throw Exception('Failed to get limits: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      developer.log('❌ Limits request failed: ${e.message}',
          name: 'AuthenticatedUserService');

      if (e.response?.statusCode == 401) {
        throw Exception('Authentication expired. Please login again.');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      developer.log('❌ Unexpected error getting limits: $e',
          name: 'AuthenticatedUserService');
      throw Exception('Failed to get progressive limits: $e');
    }
  }

  /// Obtiene el progreso de completitud del perfil
  Future<Map<String, dynamic>> getProfileCompletion() async {
    try {
      developer.log('📱 Getting profile completion...',
          name: 'AuthenticatedUserService');

      final response =
          await _dio.get('$_baseUrl/auth/progressive/profile-completion');

      developer.log('📡 Completion response status: ${response.statusCode}',
          name: 'AuthenticatedUserService');

      if (response.statusCode == 200) {
        developer.log('✅ Profile completion retrieved successfully',
            name: 'AuthenticatedUserService');
        return response.data;
      } else {
        throw Exception(
            'Failed to get profile completion: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      developer.log('❌ Profile completion request failed: ${e.message}',
          name: 'AuthenticatedUserService');

      if (e.response?.statusCode == 401) {
        throw Exception('Authentication expired. Please login again.');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      developer.log('❌ Unexpected error getting profile completion: $e',
          name: 'AuthenticatedUserService');
      throw Exception('Failed to get profile completion: $e');
    }
  }

  /// Verifica el estado de autenticación
  Future<bool> verifyAuthentication() async {
    try {
      final token = await _authService.getAccessToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      developer.log('❌ Error verifying authentication: $e',
          name: 'AuthenticatedUserService');
      return false;
    }
  }

  /// Obtiene información de diagnóstico de la autenticación
  Future<Map<String, dynamic>> getAuthDiagnostics() async {
    return await _authService.getDiagnosticInfo();
  }

  /// Realiza una llamada genérica a un endpoint autenticado
  Future<T> authenticatedRequest<T>(
    String method,
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      Response<T> response;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await _dio.get<T>(path, queryParameters: queryParameters);
          break;
        case 'POST':
          response = await _dio.post<T>(path,
              data: data, queryParameters: queryParameters);
          break;
        case 'PUT':
          response = await _dio.put<T>(path,
              data: data, queryParameters: queryParameters);
          break;
        case 'DELETE':
          response = await _dio.delete<T>(path,
              data: data, queryParameters: queryParameters);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      return response.data as T;
    } catch (e) {
      developer.log('❌ Authenticated request failed: $e',
          name: 'AuthenticatedUserService');
      rethrow;
    }
  }
}
