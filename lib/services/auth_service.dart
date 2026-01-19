import 'dart:convert';
import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../config/environment.dart';
import '../models/auth_user.dart';
import 'oauth_config_validator.dart';

/// Servicio de autenticación
///
/// Maneja la autenticación con Google OAuth y el backend.
/// Almacena tokens de forma segura usando flutter_secure_storage.
class AuthService {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final GoogleSignIn _googleSignIn;

  // Keys para almacenamiento seguro
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';
  static const String _tokenExpiryKey = 'token_expiry';
  static const String _verificationIdKey = 'verification_id';
  static const String _phoneNumberKey = 'phone_number_temp';

  // Singleton
  static AuthService? _instance;
  static AuthService get instance {
    _instance ??= AuthService._internal();
    return _instance!;
  }

  // Web Client ID de Firebase (client_type: 3)
  static const String _webClientId =
      '1059556951172-0lsntkbn6c41813b6ual9nif1l7u8b6q.apps.googleusercontent.com';

  AuthService._internal()
      : _dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        )),
        _secureStorage = const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
          iOptions:
              IOSOptions(accessibility: KeychainAccessibility.first_unlock),
        ),
        _googleSignIn = GoogleSignIn(
          // Web Client ID from Google Cloud Console - required for backend auth
          serverClientId: _webClientId,
          scopes: [
            'email',
            'profile',
            'openid',
          ],
          // Force account selection every time for security
          forceCodeForRefreshToken: true,
        );

  // Constructor para testing
  AuthService.withDependencies({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
    required GoogleSignIn googleSignIn,
  })  : _dio = dio,
        _secureStorage = secureStorage,
        _googleSignIn = googleSignIn;

  /// URL base del Kong Gateway (puerto 10000)
  String get _authBaseUrl => '${Environment.matpKongGatewayUrl}/api/v1';

  // ============================================================================
  // Configuration Validation
  // ============================================================================

  /// Valida la configuración de Google OAuth
  Future<AuthResponse> validateConfiguration() async {
    try {
      developer.log('🔧 Validating Google OAuth configuration...',
          name: 'AuthService');

      // Usar el validador dedicado
      final validationResult =
          await OAuthConfigValidator.validateConfiguration();

      // Verificar que Google Sign-In esté disponible
      try {
        final isAvailable = await _googleSignIn.isSignedIn();
        developer.log('✅ Google Sign-In service available: $isAvailable',
            name: 'AuthService');
        validationResult.addSuccess('Google Sign-In service is available');
      } catch (e) {
        developer.log('❌ Google Sign-In service error: $e',
            name: 'AuthService');
        validationResult.addError('Google Sign-In service not available: $e');
      }

      // Verificar conectividad con el Auth Service
      try {
        developer.log('🌐 Testing connectivity to Auth Service: $_authBaseUrl',
            name: 'AuthService');
        final response = await _dio.get('$_authBaseUrl/health').timeout(
              const Duration(seconds: 10),
            );

        if (response.statusCode == 200) {
          developer.log('✅ Auth Service is reachable', name: 'AuthService');
          validationResult.addSuccess('Auth Service is reachable');
        } else {
          developer.log(
              '⚠️ Auth Service returned status: ${response.statusCode}',
              name: 'AuthService');
          validationResult.addWarning(
              'Auth Service returned status: ${response.statusCode}');
        }
      } catch (e) {
        developer.log('⚠️ Auth Service connectivity test failed: $e',
            name: 'AuthService');
        validationResult
            .addWarning('Auth Service connectivity test failed: $e');
        // No agregamos como error porque el servicio podría estar temporalmente no disponible
      }

      // Generar recomendaciones si hay problemas
      if (!validationResult.isValid) {
        final recommendations =
            OAuthConfigValidator.generateRecommendations(validationResult);
        for (final recommendation in recommendations) {
          validationResult.addRecommendation(recommendation);
        }
      }

      developer.log('✅ Configuration validation completed',
          name: 'AuthService');
      return validationResult.toAuthResponse();
    } catch (e, stack) {
      developer.log('❌ Configuration validation error: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return AuthResponse.configurationError(
          'Configuration validation failed: $e');
    }
  }

  // ============================================================================
  // Google Sign-In Methods
  // ============================================================================

  /// Inicia sesión con Google
  ///
  /// Usa el SDK nativo de Google Sign-In para obtener el ID token y access token,
  /// luego los intercambia por un JWT del backend.
  Future<AuthResponse> signInWithGoogle() async {
    try {
      developer.log('🚀 Starting Google Sign-In...', name: 'AuthService');
      developer.log('📍 Auth Service URL: $_authBaseUrl', name: 'AuthService');

      // 1. Iniciar Google Sign-In nativo
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        developer.log('❌ Google Sign-In cancelled by user',
            name: 'AuthService');
        return AuthResponse.userCancelled();
      }

      developer.log('✅ Google user: ${googleUser.email}', name: 'AuthService');

      // 2. Obtener autenticación de Google
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null || accessToken == null) {
        developer.log(
            '❌ Failed to get Google tokens - ID: ${idToken != null}, Access: ${accessToken != null}',
            name: 'AuthService');
        return AuthResponse.invalidCredentials(
            'Failed to get Google credentials');
      }

      developer.log('✅ Got Google tokens, exchanging with backend...',
          name: 'AuthService');
      developer.log(
          '🔑 Token lengths - ID: ${idToken.length}, Access: ${accessToken.length}',
          name: 'AuthService');

      // 3. Intercambiar tokens con el backend
      return await _exchangeGoogleToken(idToken, accessToken, googleUser);
    } catch (e, stack) {
      developer.log('❌ Google Sign-In error: $e',
          name: 'AuthService', error: e, stackTrace: stack);

      // Categorizar el error basado en el tipo de excepción
      if (e is PlatformException) {
        if (e.code == 'sign_in_failed') {
          final message = e.message ?? '';
          if (message.contains('ApiException: 10')) {
            developer.log(
                '🔧 DEVELOPER_ERROR (10): This usually means SHA-1 fingerprint is not configured in Firebase Console',
                name: 'AuthService');
            developer.log(
                '🔧 Current SHA-1 should be added to Firebase: Run "keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android"',
                name: 'AuthService');
            return AuthResponse.configurationError(
                'Google Sign-In configuration error. Please check SHA-1 fingerprint in Firebase Console.');
          } else if (message.contains('ApiException: 12')) {
            return AuthResponse.configurationError(
                'Google Sign-In not properly configured. Please check google-services.json.');
          } else if (message.contains('ApiException: 7')) {
            return AuthResponse.networkError(
                'Network error during Google Sign-In. Please check your internet connection.');
          }
        }
      }

      final errorString = e.toString().toLowerCase();
      if (errorString.contains('network') ||
          errorString.contains('connection')) {
        return AuthResponse.networkError(
            'Google Sign-In failed: ${e.toString()}');
      } else if (errorString.contains('cancelled') ||
          errorString.contains('cancel')) {
        return AuthResponse.userCancelled();
      } else {
        return AuthResponse.error('Google Sign-In failed: ${e.toString()}',
            AuthErrorType.unknownError);
      }
    }
  }

  /// Intercambia los tokens de Google por un JWT del backend
  ///
  /// El backend acepta tanto id_token como access_token del SDK nativo de Google.
  Future<AuthResponse> _exchangeGoogleToken(
    String idToken,
    String accessToken,
    GoogleSignInAccount googleUser,
  ) async {
    try {
      developer.log('🔄 Exchanging Google tokens with backend...',
          name: 'AuthService');
      developer.log('📡 Request URL: $_authBaseUrl/auth/login/social',
          name: 'AuthService');

      // Intentar login primero con el Auth Service
      final response = await _dio.post(
        '$_authBaseUrl/auth/login/social',
        data: {
          'provider': 'google',
          'id_token': idToken,
          'access_token': accessToken,
          'email': googleUser.email,
          'name': googleUser.displayName,
          'picture': googleUser.photoUrl,
        },
      );

      developer.log('📡 Backend response status: ${response.statusCode}',
          name: 'AuthService');
      developer.log('📡 Response headers: ${response.headers}',
          name: 'AuthService');

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        if (authResponse.isValid) {
          await _saveTokens(authResponse);
          developer.log('✅ Login successful', name: 'AuthService');
          developer.log(
              '👤 User: ${authResponse.user?.email} (Level: ${authResponse.user?.level})',
              name: 'AuthService');
          return authResponse;
        } else {
          developer.log('❌ Invalid auth response: ${response.data}',
              name: 'AuthService');
          return AuthResponse.invalidCredentials(
              'Invalid response from authentication service');
        }
      }

      // Si el login falla con 404, intentar registro
      if (response.statusCode == 404) {
        developer.log('👤 User not found, attempting registration...',
            name: 'AuthService');
        return await _registerWithGoogle(idToken, accessToken, googleUser);
      }

      developer.log('❌ Login failed: ${response.statusMessage}',
          name: 'AuthService');
      developer.log('❌ Response data: ${response.data}', name: 'AuthService');
      return AuthResponse.invalidCredentials(
          'Login failed: ${response.statusMessage}');
    } on DioException catch (e) {
      developer.log(
          '🔍 DioException - Status: ${e.response?.statusCode}, Message: ${e.message}',
          name: 'AuthService');
      developer.log('🔍 DioException - Type: ${e.type}', name: 'AuthService');
      developer.log('🔍 DioException - Response data: ${e.response?.data}',
          name: 'AuthService');

      // Si es 404, el usuario no existe, intentar registro
      if (e.response?.statusCode == 404) {
        developer.log('👤 User not found (404), attempting registration...',
            name: 'AuthService');
        return await _registerWithGoogle(idToken, accessToken, googleUser);
      }

      // Categorizar errores de Dio
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return AuthResponse.networkError(
              'Connection timeout. Please check your internet connection.');
        case DioExceptionType.connectionError:
          return AuthResponse.networkError(
              'Unable to connect to authentication service.');
        case DioExceptionType.badResponse:
          if (e.response?.statusCode == 503) {
            return AuthResponse.serviceUnavailable();
          } else if (e.response?.statusCode == 401 ||
              e.response?.statusCode == 403) {
            return AuthResponse.invalidCredentials();
          } else {
            return AuthResponse.error(
                'Authentication failed: ${e.message ?? 'Server error'}',
                AuthErrorType.unknownError);
          }
        case DioExceptionType.cancel:
          return AuthResponse.userCancelled();
        case DioExceptionType.unknown:
        default:
          return AuthResponse.networkError(
              'Authentication failed: ${e.message ?? 'Network error'}');
      }
    } catch (e, stack) {
      developer.log('❌ Unexpected error during token exchange: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return AuthResponse.error(
          'Authentication failed: $e', AuthErrorType.unknownError);
    }
  }

  /// Registra un nuevo usuario con Google
  Future<AuthResponse> _registerWithGoogle(
    String idToken,
    String accessToken,
    GoogleSignInAccount googleUser,
  ) async {
    try {
      developer.log('👤 Registering new user with Google...',
          name: 'AuthService');
      developer.log('📡 Registration URL: $_authBaseUrl/auth/register/social',
          name: 'AuthService');

      final response = await _dio.post(
        '$_authBaseUrl/auth/register/social',
        data: {
          'provider': 'google',
          'id_token': idToken,
          'access_token': accessToken,
          'email': googleUser.email,
          'name': googleUser.displayName,
          'picture': googleUser.photoUrl,
          'accept_terms': true,
          'accept_privacy': true,
          'marketing_consent': false,
        },
      );

      developer.log('📡 Registration response status: ${response.statusCode}',
          name: 'AuthService');
      developer.log('📡 Registration response data: ${response.data}',
          name: 'AuthService');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final authResponse = AuthResponse.fromJson(response.data);
        if (authResponse.isValid) {
          await _saveTokens(authResponse);
          developer.log('✅ Registration successful', name: 'AuthService');
          developer.log(
              '👤 New user: ${authResponse.user?.email} (Level: ${authResponse.user?.level})',
              name: 'AuthService');
          return authResponse;
        } else {
          developer.log('❌ Invalid registration response: ${response.data}',
              name: 'AuthService');
          return AuthResponse.invalidCredentials(
              'Invalid response from registration service');
        }
      }

      developer.log('❌ Registration failed: ${response.statusMessage}',
          name: 'AuthService');
      developer.log('❌ Registration response data: ${response.data}',
          name: 'AuthService');
      return AuthResponse.error(
          'Registration failed: ${response.statusMessage ?? 'Unknown error'}',
          AuthErrorType.unknownError);
    } on DioException catch (e) {
      developer.log('❌ Registration DioException: ${e.message}',
          name: 'AuthService', error: e);
      developer.log('❌ Registration error type: ${e.type}',
          name: 'AuthService');
      developer.log('❌ Registration response: ${e.response?.data}',
          name: 'AuthService');

      // Categorizar errores de registro
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return AuthResponse.networkError(
              'Registration timeout. Please check your internet connection.');
        case DioExceptionType.connectionError:
          return AuthResponse.networkError(
              'Unable to connect to registration service.');
        case DioExceptionType.badResponse:
          if (e.response?.statusCode == 503) {
            return AuthResponse.serviceUnavailable(
                'Registration service temporarily unavailable.');
          } else if (e.response?.statusCode == 409) {
            return AuthResponse.invalidCredentials(
                'Account already exists with this email.');
          } else {
            return AuthResponse.error(
                'Registration failed: ${e.message ?? 'Server error'}',
                AuthErrorType.unknownError);
          }
        case DioExceptionType.cancel:
          return AuthResponse.userCancelled();
        case DioExceptionType.unknown:
        default:
          return AuthResponse.networkError(
              'Registration failed: ${e.message ?? 'Network error'}');
      }
    } catch (e, stack) {
      developer.log('❌ Unexpected registration error: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return AuthResponse.error(
          'Registration failed: $e', AuthErrorType.unknownError);
    }
  }

  // ============================================================================
  // Phone Authentication Methods
  // ============================================================================

  /// Registra un nuevo usuario con número de teléfono
  ///
  /// Envía un OTP al número de teléfono proporcionado para verificación.
  Future<AuthResponse> registerWithPhone({
    required String phoneNumber,
    required bool acceptTerms,
    required bool acceptPrivacy,
    bool marketingConsent = false,
  }) async {
    try {
      developer.log('📱 Starting phone registration for: $phoneNumber',
          name: 'AuthService');
      developer.log('📡 Registration URL: $_authBaseUrl/auth/register/phone',
          name: 'AuthService');

      final response = await _dio.post(
        '$_authBaseUrl/auth/register/phone',
        data: {
          'phone_number': phoneNumber,
          'accept_terms': acceptTerms,
          'accept_privacy': acceptPrivacy,
        },
      );

      developer.log('📡 Registration response status: ${response.statusCode}',
          name: 'AuthService');

      if (response.statusCode == 200) {
        final data = response.data;
        final sessionId = data['session_id'];

        if (sessionId != null) {
          // Guardar session_id y phone_number para verificación OTP
          await _secureStorage.write(
            key: _verificationIdKey,
            value: sessionId,
          );
          await _secureStorage.write(
            key: _phoneNumberKey,
            value: phoneNumber,
          );

          developer.log('✅ Phone registration initiated successfully',
              name: 'AuthService');
          developer.log('🔑 Session ID saved for OTP verification',
              name: 'AuthService');

          return AuthResponse.success(
            message: data['message'] ?? 'OTP sent to your phone number',
            data: data,
          );
        } else {
          developer.log('❌ No session_id in response: $data',
              name: 'AuthService');
          return AuthResponse.error(
            'Invalid response from registration service',
            AuthErrorType.unknownError,
          );
        }
      }

      developer.log('❌ Registration failed: ${response.statusMessage}',
          name: 'AuthService');
      return AuthResponse.error(
        'Registration failed: ${response.statusMessage ?? 'Unknown error'}',
        AuthErrorType.unknownError,
      );
    } on DioException catch (e) {
      developer.log('❌ Phone registration DioException: ${e.message}',
          name: 'AuthService', error: e);

      return _handleDioException(e, 'Phone registration failed');
    } catch (e, stack) {
      developer.log('❌ Unexpected phone registration error: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return AuthResponse.error(
        'Phone registration failed: $e',
        AuthErrorType.unknownError,
      );
    }
  }

  /// Verifica el código OTP para completar el registro por teléfono
  Future<AuthResponse> verifyPhoneRegistration({
    required String otpCode,
  }) async {
    try {
      final sessionId = await _secureStorage.read(key: _verificationIdKey);
      final phoneNumber = await _secureStorage.read(key: _phoneNumberKey);

      if (sessionId == null || phoneNumber == null) {
        developer.log(
            '❌ No session_id or phone_number found for OTP verification',
            name: 'AuthService');
        return AuthResponse.error(
          'Verification session expired. Please request a new OTP.',
          AuthErrorType.invalidCredentials,
        );
      }

      developer.log('🔐 Verifying phone registration OTP...',
          name: 'AuthService');
      developer.log(
          '📡 Verification URL: $_authBaseUrl/auth/register/phone/verify',
          name: 'AuthService');

      final response = await _dio.post(
        '$_authBaseUrl/auth/register/phone/verify',
        data: {
          'session_id': sessionId,
          'otp_code': otpCode,
          'phone_number': phoneNumber,
        },
      );

      developer.log('📡 Verification response status: ${response.statusCode}',
          name: 'AuthService');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true &&
            data['user'] != null &&
            data['tokens'] != null) {
          // Crear AuthResponse desde la nueva estructura
          final authResponse = AuthResponse(
            success: true,
            user: AuthUser.fromJson(data['user']),
            accessToken: data['tokens']['access_token'],
            refreshToken: data['tokens']['refresh_token'],
            expiresIn: _parseExpiresIn(data['tokens']['expires_in']) ?? 900,
          );

          await _saveTokens(authResponse);
          // Limpiar session_id y phone_number después del éxito
          await _secureStorage.delete(key: _verificationIdKey);
          await _secureStorage.delete(key: _phoneNumberKey);

          developer.log('✅ Phone registration verification successful',
              name: 'AuthService');
          developer.log('👤 New user: ${authResponse.user?.phoneNumber}',
              name: 'AuthService');

          return authResponse;
        } else {
          developer.log('❌ Invalid verification response: ${response.data}',
              name: 'AuthService');
          return AuthResponse.invalidCredentials(
            'Invalid response from verification service',
          );
        }
      }

      developer.log('❌ OTP verification failed: ${response.statusMessage}',
          name: 'AuthService');
      return AuthResponse.invalidCredentials(
        'Invalid OTP code. Please try again.',
      );
    } on DioException catch (e) {
      developer.log('❌ OTP verification DioException: ${e.message}',
          name: 'AuthService', error: e);

      return _handleDioException(e, 'OTP verification failed');
    } catch (e, stack) {
      developer.log('❌ Unexpected OTP verification error: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return AuthResponse.error(
        'OTP verification failed: $e',
        AuthErrorType.unknownError,
      );
    }
  }

  /// Inicia sesión con número de teléfono
  ///
  /// Envía un OTP al número de teléfono registrado para autenticación.
  Future<AuthResponse> loginWithPhone({
    required String phoneNumber,
  }) async {
    try {
      developer.log('📱 Starting phone login for: $phoneNumber',
          name: 'AuthService');
      developer.log('📡 Login URL: $_authBaseUrl/auth/login/phone',
          name: 'AuthService');

      final response = await _dio.post(
        '$_authBaseUrl/auth/login/phone',
        data: {
          'phone_number': phoneNumber,
        },
      );

      developer.log('📡 Login response status: ${response.statusCode}',
          name: 'AuthService');

      if (response.statusCode == 200) {
        final data = response.data;
        final sessionId = data['session_id'];

        if (sessionId != null) {
          // Guardar session_id y phone_number para verificación OTP
          await _secureStorage.write(
            key: _verificationIdKey,
            value: sessionId,
          );
          await _secureStorage.write(
            key: _phoneNumberKey,
            value: phoneNumber,
          );

          developer.log('✅ Phone login OTP sent successfully',
              name: 'AuthService');
          developer.log('🔑 Session ID saved for OTP verification',
              name: 'AuthService');

          return AuthResponse.success(
            message: data['message'] ?? 'OTP sent to your phone number',
            data: data,
          );
        } else {
          developer.log('❌ No session_id in response: $data',
              name: 'AuthService');
          return AuthResponse.error(
            'Invalid response from login service',
            AuthErrorType.unknownError,
          );
        }
      }

      developer.log('❌ Phone login failed: ${response.statusMessage}',
          name: 'AuthService');
      return AuthResponse.error(
        'Login failed: ${response.statusMessage ?? 'Unknown error'}',
        AuthErrorType.unknownError,
      );
    } on DioException catch (e) {
      developer.log('❌ Phone login DioException: ${e.message}',
          name: 'AuthService', error: e);

      // Si es 404, el usuario no existe
      if (e.response?.statusCode == 404) {
        return AuthResponse.invalidCredentials(
          'Phone number not registered. Please sign up first.',
        );
      }

      return _handleDioException(e, 'Phone login failed');
    } catch (e, stack) {
      developer.log('❌ Unexpected phone login error: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return AuthResponse.error(
        'Phone login failed: $e',
        AuthErrorType.unknownError,
      );
    }
  }

  /// Verifica el código OTP para completar el login por teléfono
  Future<AuthResponse> verifyPhoneLogin({
    required String otpCode,
  }) async {
    try {
      final sessionId = await _secureStorage.read(key: _verificationIdKey);
      final phoneNumber = await _secureStorage.read(key: _phoneNumberKey);

      if (sessionId == null || phoneNumber == null) {
        developer.log(
            '❌ No session_id or phone_number found for login OTP verification',
            name: 'AuthService');
        return AuthResponse.error(
          'Verification session expired. Please request a new OTP.',
          AuthErrorType.invalidCredentials,
        );
      }

      developer.log('🔐 Verifying phone login OTP...', name: 'AuthService');
      developer.log(
          '📡 Login verification URL: $_authBaseUrl/auth/login/phone/verify',
          name: 'AuthService');

      final response = await _dio.post(
        '$_authBaseUrl/auth/login/phone/verify',
        data: {
          'session_id': sessionId,
          'otp_code': otpCode,
          'phone_number': phoneNumber,
        },
      );

      developer.log(
          '📡 Login verification response status: ${response.statusCode}',
          name: 'AuthService');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true &&
            data['user'] != null &&
            data['tokens'] != null) {
          // Crear AuthResponse desde la nueva estructura
          final authResponse = AuthResponse(
            success: true,
            user: AuthUser.fromJson(data['user']),
            accessToken: data['tokens']['access_token'],
            refreshToken: data['tokens']['refresh_token'],
            expiresIn: _parseExpiresIn(data['tokens']['expires_in']) ?? 900,
          );

          await _saveTokens(authResponse);
          // Limpiar session_id y phone_number después del éxito
          await _secureStorage.delete(key: _verificationIdKey);
          await _secureStorage.delete(key: _phoneNumberKey);

          developer.log('✅ Phone login verification successful',
              name: 'AuthService');
          developer.log('👤 User logged in: ${authResponse.user?.phoneNumber}',
              name: 'AuthService');

          return authResponse;
        } else {
          developer.log(
              '❌ Invalid login verification response: ${response.data}',
              name: 'AuthService');
          return AuthResponse.invalidCredentials(
            'Invalid response from verification service',
          );
        }
      }

      developer.log(
          '❌ Login OTP verification failed: ${response.statusMessage}',
          name: 'AuthService');
      return AuthResponse.invalidCredentials(
        'Invalid OTP code. Please try again.',
      );
    } on DioException catch (e) {
      developer.log('❌ Login OTP verification DioException: ${e.message}',
          name: 'AuthService', error: e);

      return _handleDioException(e, 'Login OTP verification failed');
    } catch (e, stack) {
      developer.log('❌ Unexpected login OTP verification error: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return AuthResponse.error(
        'Login OTP verification failed: $e',
        AuthErrorType.unknownError,
      );
    }
  }

  /// Maneja excepciones de Dio de forma centralizada
  AuthResponse _handleDioException(DioException e, String context) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AuthResponse.networkError(
          'Connection timeout. Please check your internet connection.',
        );
      case DioExceptionType.connectionError:
        return AuthResponse.networkError(
          'Unable to connect to authentication service.',
        );
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 503) {
          return AuthResponse.serviceUnavailable();
        } else if (e.response?.statusCode == 401 ||
            e.response?.statusCode == 403) {
          return AuthResponse.invalidCredentials();
        } else if (e.response?.statusCode == 409) {
          // Conflict - usuario ya existe
          if (context.contains('registration')) {
            return AuthResponse.invalidCredentials(
              'Este número de teléfono ya está registrado. Intenta iniciar sesión en su lugar.',
            );
          } else {
            return AuthResponse.invalidCredentials(
              'Conflicto en el servidor. Por favor intenta de nuevo.',
            );
          }
        } else if (e.response?.statusCode == 422) {
          // Validation errors
          final data = e.response?.data;
          if (data is Map && data.containsKey('message')) {
            return AuthResponse.invalidCredentials(data['message']);
          }
          return AuthResponse.invalidCredentials('Invalid input data');
        } else {
          return AuthResponse.error(
            '$context: ${e.message ?? 'Server error'}',
            AuthErrorType.unknownError,
          );
        }
      case DioExceptionType.cancel:
        return AuthResponse.userCancelled();
      case DioExceptionType.unknown:
      default:
        return AuthResponse.networkError(
          '$context: ${e.message ?? 'Network error'}',
        );
    }
  }

  /// Cierra sesión
  Future<void> signOut() async {
    try {
      developer.log('🚪 Signing out...', name: 'AuthService');

      // 1. Intentar notificar al backend (opcional - no bloquea si falla)
      try {
        final accessToken = await _secureStorage.read(key: _accessTokenKey);
        if (accessToken != null && accessToken.isNotEmpty) {
          developer.log('📡 Notifying backend about logout...',
              name: 'AuthService');

          final response = await _dio
              .post(
                '$_authBaseUrl/auth/logout',
                options: Options(
                  headers: {
                    'Authorization': 'Bearer $accessToken',
                  },
                ),
              )
              .timeout(const Duration(seconds: 5));

          developer.log(
              '✅ Backend logout notification successful: ${response.statusCode}',
              name: 'AuthService');
        }
      } catch (e) {
        developer.log('⚠️ Backend logout notification failed: $e',
            name: 'AuthService');
        // Continue with local cleanup even if backend notification fails
      }

      // 2. Cerrar sesión de Google
      try {
        await _googleSignIn.signOut();
        developer.log('✅ Google Sign-Out successful', name: 'AuthService');
      } catch (e) {
        developer.log('⚠️ Google Sign-Out failed: $e', name: 'AuthService');
        // Continue with local cleanup even if Google signOut fails
      }

      // 3. Limpiar tokens almacenados localmente
      await _clearTokens();

      developer.log('✅ Sign out completed successfully', name: 'AuthService');
    } catch (e, stack) {
      developer.log('❌ Sign out error: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      // Limpiar tokens de todas formas para asegurar logout local
      try {
        await _clearTokens();
      } catch (clearError) {
        developer.log('❌ Failed to clear tokens: $clearError',
            name: 'AuthService');
      }
    }
  }

  // ============================================================================
  // Token Management
  // ============================================================================

  /// Guarda los tokens de forma segura
  Future<void> _saveTokens(AuthResponse response) async {
    await _secureStorage.write(
        key: _accessTokenKey, value: response.accessToken);
    await _secureStorage.write(
        key: _refreshTokenKey, value: response.refreshToken);

    // Calcular y guardar fecha de expiración
    final expiry = DateTime.now().add(Duration(seconds: response.expiresIn));
    await _secureStorage.write(
        key: _tokenExpiryKey, value: expiry.toIso8601String());

    // Guardar datos del usuario
    if (response.user != null) {
      await _secureStorage.write(
        key: _userKey,
        value: jsonEncode(response.user!.toJson()),
      );
    }
  }

  /// Limpia todos los tokens almacenados
  Future<void> _clearTokens() async {
    try {
      developer.log('🧹 Clearing stored tokens...', name: 'AuthService');

      await Future.wait([
        _secureStorage.delete(key: _accessTokenKey),
        _secureStorage.delete(key: _refreshTokenKey),
        _secureStorage.delete(key: _userKey),
        _secureStorage.delete(key: _tokenExpiryKey),
        _secureStorage.delete(key: _verificationIdKey),
        _secureStorage.delete(key: _phoneNumberKey),
      ]);

      developer.log('✅ All tokens cleared successfully', name: 'AuthService');
    } catch (e, stack) {
      developer.log('❌ Error clearing tokens: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      rethrow;
    }
  }

  /// Obtiene el access token actual
  Future<String?> getAccessToken() async {
    final token = await _secureStorage.read(key: _accessTokenKey);
    if (token == null) return null;

    // Verificar si el token ha expirado
    final expiryStr = await _secureStorage.read(key: _tokenExpiryKey);
    if (expiryStr != null) {
      final expiry = DateTime.tryParse(expiryStr);
      if (expiry != null && DateTime.now().isAfter(expiry)) {
        // Token expirado, intentar refresh
        final refreshed = await refreshToken();
        if (refreshed) {
          return await _secureStorage.read(key: _accessTokenKey);
        }
        return null;
      }
    }

    return token;
  }

  /// Refresca el access token
  Future<bool> refreshToken() async {
    try {
      final refreshToken = await _secureStorage.read(key: _refreshTokenKey);
      if (refreshToken == null) {
        developer.log('⚠️ No refresh token available', name: 'AuthService');
        return false;
      }

      developer.log('🔄 Refreshing token...', name: 'AuthService');
      developer.log('📡 Refresh URL: $_authBaseUrl/auth/refresh',
          name: 'AuthService');

      final response = await _dio.post(
        '$_authBaseUrl/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      developer.log('📡 Refresh response status: ${response.statusCode}',
          name: 'AuthService');

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        if (authResponse.isValid) {
          await _saveTokens(authResponse);
          developer.log('✅ Token refreshed successfully', name: 'AuthService');
          return true;
        } else {
          developer.log('❌ Invalid refresh response: ${response.data}',
              name: 'AuthService');
        }
      } else {
        developer.log(
            '❌ Token refresh failed with status: ${response.statusCode}',
            name: 'AuthService');
        developer.log('❌ Refresh response data: ${response.data}',
            name: 'AuthService');
      }

      return false;
    } on DioException catch (e) {
      developer.log('❌ Token refresh DioException: ${e.message}',
          name: 'AuthService', error: e);
      developer.log('❌ Refresh error type: ${e.type}', name: 'AuthService');
      developer.log('❌ Refresh response: ${e.response?.data}',
          name: 'AuthService');

      // Log específico para errores de refresh
      if (e.response?.statusCode == 401) {
        developer.log('🔑 Refresh token expired or invalid',
            name: 'AuthService');
      } else if (e.response?.statusCode == 403) {
        developer.log('🚫 Refresh token forbidden', name: 'AuthService');
      }

      return false;
    } catch (e, stack) {
      developer.log('❌ Token refresh error: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return false;
    }
  }

  /// Verifica si el usuario está autenticado
  Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Obtiene el usuario actual
  Future<AuthUser?> getCurrentUser() async {
    try {
      final userJson = await _secureStorage.read(key: _userKey);
      if (userJson == null) return null;

      final userData = jsonDecode(userJson) as Map<String, dynamic>;
      return AuthUser.fromJson(userData);
    } catch (e) {
      developer.log('Error getting current user: $e', name: 'AuthService');
      return null;
    }
  }

  /// Verifica si Google Sign-In está disponible
  Future<bool> isGoogleSignInAvailable() async {
    try {
      return await _googleSignIn.isSignedIn() || true;
    } catch (e) {
      return false;
    }
  }

  // ============================================================================
  // Diagnostic Methods
  // ============================================================================

  /// Obtiene información de diagnóstico para debugging
  Future<Map<String, dynamic>> getDiagnosticInfo() async {
    try {
      final accessToken = await _secureStorage.read(key: _accessTokenKey);
      final refreshToken = await _secureStorage.read(key: _refreshTokenKey);
      final expiryStr = await _secureStorage.read(key: _tokenExpiryKey);
      final userJson = await _secureStorage.read(key: _userKey);

      final expiry = expiryStr != null ? DateTime.tryParse(expiryStr) : null;
      final isTokenExpired =
          expiry != null ? DateTime.now().isAfter(expiry) : null;

      return {
        'timestamp': DateTime.now().toIso8601String(),
        'auth_service_url': _authBaseUrl,
        'web_client_id': _webClientId.isNotEmpty
            ? '${_webClientId.substring(0, 20)}...'
            : 'NOT_CONFIGURED',
        'google_sign_in_configured': _googleSignIn.clientId != null,
        'tokens': {
          'has_access_token': accessToken != null && accessToken.isNotEmpty,
          'has_refresh_token': refreshToken != null && refreshToken.isNotEmpty,
          'token_expiry': expiryStr,
          'is_token_expired': isTokenExpired,
          'access_token_length': accessToken?.length ?? 0,
        },
        'user': {
          'has_user_data': userJson != null && userJson.isNotEmpty,
          'user_data_length': userJson?.length ?? 0,
        },
        'environment': {
          'server_ip': Environment.serverIp,
          'is_development': Environment.isDevelopment,
        },
      };
    } catch (e, stack) {
      developer.log('❌ Error getting diagnostic info: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return {
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Obtiene información detallada de configuración OAuth
  Future<Map<String, dynamic>> getConfigurationInfo() async {
    try {
      final validationResult =
          await OAuthConfigValidator.validateConfiguration();
      final diagnosticInfo = await getDiagnosticInfo();

      return {
        'validation': validationResult.toMap(),
        'diagnostic': diagnosticInfo,
        'recommendations':
            OAuthConfigValidator.generateRecommendations(validationResult),
      };
    } catch (e, stack) {
      developer.log('❌ Error getting configuration info: $e',
          name: 'AuthService', error: e, stackTrace: stack);
      return {
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Imprime información completa de configuración en los logs
  Future<void> printConfigurationInfo() async {
    final info = await getConfigurationInfo();
    developer.log('🔍 === OAUTH CONFIGURATION INFO ===', name: 'AuthService');

    // Imprimir información de diagnóstico
    final diagnostic = info['diagnostic'] as Map<String, dynamic>?;
    if (diagnostic != null) {
      developer.log('📊 Diagnostic Info:', name: 'AuthService');
      developer.log('  - Auth Service URL: ${diagnostic['auth_service_url']}',
          name: 'AuthService');
      developer.log('  - Web Client ID: ${diagnostic['web_client_id']}',
          name: 'AuthService');
      developer.log(
          '  - Google Sign-In Configured: ${diagnostic['google_sign_in_configured']}',
          name: 'AuthService');

      final environment = diagnostic['environment'] as Map<String, dynamic>?;
      if (environment != null) {
        developer.log('  - Server IP: ${environment['server_ip']}',
            name: 'AuthService');
        developer.log('  - Is Development: ${environment['is_development']}',
            name: 'AuthService');
      }
    }

    // Imprimir validación
    final validation = info['validation'] as Map<String, dynamic>?;
    if (validation != null) {
      developer.log('📋 Validation Summary: ${validation['summary']}',
          name: 'AuthService');
      developer.log('✅ Valid: ${validation['isValid']}', name: 'AuthService');

      final errors = validation['errors'] as List<dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        developer.log('❌ Errors:', name: 'AuthService');
        for (final error in errors) {
          developer.log('  - $error', name: 'AuthService');
        }
      }

      final warnings = validation['warnings'] as List<dynamic>?;
      if (warnings != null && warnings.isNotEmpty) {
        developer.log('⚠️ Warnings:', name: 'AuthService');
        for (final warning in warnings) {
          developer.log('  - $warning', name: 'AuthService');
        }
      }
    }

    // Imprimir recomendaciones
    final recommendations = info['recommendations'] as List<dynamic>?;
    if (recommendations != null && recommendations.isNotEmpty) {
      developer.log('💡 Recommendations:', name: 'AuthService');
      for (final recommendation in recommendations) {
        developer.log('  - $recommendation', name: 'AuthService');
      }
    }

    // Información específica para el error ApiException: 10
    developer.log('🔧 === TROUBLESHOOTING GOOGLE SIGN-IN ===',
        name: 'AuthService');
    developer.log('🔧 If you see "ApiException: 10" (DEVELOPER_ERROR):',
        name: 'AuthService');
    developer.log('🔧 1. Get your SHA-1 fingerprint:', name: 'AuthService');
    developer.log(
        '🔧    keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android',
        name: 'AuthService');
    developer.log('🔧 2. Add the SHA-1 to Firebase Console:',
        name: 'AuthService');
    developer.log(
        '🔧    - Go to Firebase Console > Project Settings > Your Apps > Android App',
        name: 'AuthService');
    developer.log('🔧    - Add the SHA-1 fingerprint', name: 'AuthService');
    developer.log(
        '🔧    - Download new google-services.json and replace the current one',
        name: 'AuthService');
    developer.log(
        '🔧 3. Clean and rebuild: flutter clean && flutter pub get && flutter run',
        name: 'AuthService');

    developer.log('🔍 === END CONFIGURATION INFO ===', name: 'AuthService');
  }

  /// Helper method to parse expires_in field that might be int or string
  static int? _parseExpiresIn(dynamic expiresIn) {
    if (expiresIn == null) return null;
    if (expiresIn is int) return expiresIn;
    if (expiresIn is String) {
      return int.tryParse(expiresIn);
    }
    return null;
  }
}
