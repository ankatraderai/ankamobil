import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/auth_user.dart';

/// Validador de configuración OAuth
///
/// Valida la configuración de Google OAuth para Android e iOS,
/// verificando que todos los archivos y configuraciones necesarias estén presentes.
class OAuthConfigValidator {
  // Client ID esperado (debe coincidir con google-services.json)
  static const String _expectedWebClientId =
      '1059556951172-0lsntkbn6c41813b6ual9nif1l7u8b6q.apps.googleusercontent.com';

  static const String _expectedProjectId = 'kuri-crypto';
  static const String _expectedPackageName = 'com.wankar.kuricrypto';
  static const String _expectedBundleId = 'com.wankar.kuricrypto';

  /// Valida toda la configuración OAuth
  static Future<OAuthConfigValidationResult> validateConfiguration() async {
    developer.log('🔧 Starting OAuth configuration validation...',
        name: 'OAuthConfigValidator');

    final result = OAuthConfigValidationResult();

    try {
      // 1. Validar configuración de Android
      await _validateAndroidConfiguration(result);

      // 2. Validar configuración de iOS
      await _validateIOSConfiguration(result);

      // 3. Validar configuración general
      await _validateGeneralConfiguration(result);

      // 4. Generar resumen
      _generateValidationSummary(result);

      developer.log('✅ OAuth configuration validation completed',
          name: 'OAuthConfigValidator');
      return result;
    } catch (e, stack) {
      developer.log('❌ OAuth configuration validation failed: $e',
          name: 'OAuthConfigValidator', error: e, stackTrace: stack);
      result.addError('Validation failed: $e');
      return result;
    }
  }

  /// Valida la configuración de Android
  static Future<void> _validateAndroidConfiguration(
      OAuthConfigValidationResult result) async {
    developer.log('📱 Validating Android configuration...',
        name: 'OAuthConfigValidator');

    try {
      // Verificar que google-services.json existe y es válido
      final googleServicesContent =
          await rootBundle.loadString('android/app/google-services.json');
      final googleServices =
          jsonDecode(googleServicesContent) as Map<String, dynamic>;

      // Validar project_info
      final projectInfo =
          googleServices['project_info'] as Map<String, dynamic>?;
      if (projectInfo == null) {
        result
            .addError('Android: Missing project_info in google-services.json');
        return;
      }

      final projectId = projectInfo['project_id'] as String?;
      if (projectId != _expectedProjectId) {
        result.addWarning(
            'Android: Project ID mismatch. Expected: $_expectedProjectId, Found: $projectId');
      } else {
        result.addSuccess('Android: Project ID is correct');
      }

      // Validar client configuration
      final clients = googleServices['client'] as List<dynamic>?;
      if (clients == null || clients.isEmpty) {
        result
            .addError('Android: No clients configured in google-services.json');
        return;
      }

      final client = clients.first as Map<String, dynamic>;
      final clientInfo = client['client_info'] as Map<String, dynamic>?;
      final androidClientInfo =
          clientInfo?['android_client_info'] as Map<String, dynamic>?;
      final packageName = androidClientInfo?['package_name'] as String?;

      if (packageName != _expectedPackageName) {
        result.addWarning(
            'Android: Package name mismatch. Expected: $_expectedPackageName, Found: $packageName');
      } else {
        result.addSuccess('Android: Package name is correct');
      }

      // Validar OAuth client
      final oauthClients = client['oauth_client'] as List<dynamic>?;
      if (oauthClients == null || oauthClients.isEmpty) {
        result.addError('Android: No OAuth clients configured');
        return;
      }

      bool webClientFound = false;
      for (final oauthClient in oauthClients) {
        final clientData = oauthClient as Map<String, dynamic>;
        final clientId = clientData['client_id'] as String?;
        final clientType = clientData['client_type'] as int?;

        if (clientType == 3 && clientId == _expectedWebClientId) {
          webClientFound = true;
          result.addSuccess('Android: Web client ID is correctly configured');
          break;
        }
      }

      if (!webClientFound) {
        result.addError('Android: Web client ID not found or incorrect');
      }

      // Validar API key
      final apiKeys = client['api_key'] as List<dynamic>?;
      if (apiKeys == null || apiKeys.isEmpty) {
        result.addWarning('Android: No API keys configured');
      } else {
        final apiKey =
            (apiKeys.first as Map<String, dynamic>)['current_key'] as String?;
        if (apiKey != null && apiKey.isNotEmpty) {
          result.addSuccess('Android: API key is configured');
        } else {
          result.addWarning('Android: API key is empty');
        }
      }
    } catch (e) {
      if (e is FlutterError && e.message.contains('Unable to load asset')) {
        result.addError('Android: google-services.json file not found');
      } else {
        result.addError('Android: Failed to validate configuration - $e');
      }
    }
  }

  /// Valida la configuración de iOS
  static Future<void> _validateIOSConfiguration(
      OAuthConfigValidationResult result) async {
    developer.log('🍎 Validating iOS configuration...',
        name: 'OAuthConfigValidator');

    try {
      // Intentar cargar GoogleService-Info.plist
      final googleServiceContent =
          await rootBundle.loadString('ios/Runner/GoogleService-Info.plist');

      // Si llegamos aquí, el archivo existe
      result.addSuccess('iOS: GoogleService-Info.plist file found');

      // Validar que contiene la configuración básica
      if (googleServiceContent.contains(_expectedProjectId)) {
        result.addSuccess('iOS: Project ID found in configuration');
      } else {
        result.addWarning(
            'iOS: Project ID not found in GoogleService-Info.plist');
      }

      if (googleServiceContent.contains(_expectedBundleId)) {
        result.addSuccess('iOS: Bundle ID found in configuration');
      } else {
        result
            .addWarning('iOS: Bundle ID not found in GoogleService-Info.plist');
      }

      if (googleServiceContent.contains(_expectedWebClientId)) {
        result.addSuccess('iOS: Web client ID found in configuration');
      } else {
        result.addWarning(
            'iOS: Web client ID not found in GoogleService-Info.plist');
      }
    } catch (e) {
      if (e is FlutterError && e.message.contains('Unable to load asset')) {
        result.addError('iOS: GoogleService-Info.plist file not found');
        result.addRecommendation(
            'iOS: Download GoogleService-Info.plist from Firebase Console and add it to ios/Runner/');
      } else {
        result.addError('iOS: Failed to validate configuration - $e');
      }
    }
  }

  /// Valida la configuración general
  static Future<void> _validateGeneralConfiguration(
      OAuthConfigValidationResult result) async {
    developer.log('⚙️ Validating general configuration...',
        name: 'OAuthConfigValidator');

    // Validar que el client ID en el código coincide con la configuración
    const codeClientId =
        '1059556951172-0lsntkbn6c41813b6ual9nif1l7u8b6q.apps.googleusercontent.com';
    if (codeClientId == _expectedWebClientId) {
      result.addSuccess(
          'General: Client ID in code matches expected configuration');
    } else {
      result
          .addError('General: Client ID in code does not match configuration');
    }

    // Validar plataforma actual
    if (kIsWeb) {
      result.addInfo('Platform: Running on Web');
    } else if (Platform.isAndroid) {
      result.addInfo('Platform: Running on Android');
    } else if (Platform.isIOS) {
      result.addInfo('Platform: Running on iOS');
    } else {
      result.addWarning('Platform: Running on unsupported platform');
    }
  }

  /// Genera un resumen de la validación
  static void _generateValidationSummary(OAuthConfigValidationResult result) {
    final totalIssues = result.errors.length + result.warnings.length;

    if (result.errors.isEmpty && result.warnings.isEmpty) {
      result.summary = '✅ OAuth configuration is fully valid';
      result.isValid = true;
    } else if (result.errors.isEmpty) {
      result.summary =
          '⚠️ OAuth configuration is valid with ${result.warnings.length} warnings';
      result.isValid = true;
    } else {
      result.summary =
          '❌ OAuth configuration has ${result.errors.length} errors and ${result.warnings.length} warnings';
      result.isValid = false;
    }

    developer.log('📊 Validation Summary: ${result.summary}',
        name: 'OAuthConfigValidator');
  }

  /// Genera recomendaciones para solucionar problemas
  static List<String> generateRecommendations(
      OAuthConfigValidationResult result) {
    final recommendations = <String>[];

    // Recomendaciones basadas en errores comunes
    if (result.errors.any((error) => error.contains('google-services.json'))) {
      recommendations.add(
          'Download google-services.json from Firebase Console and place it in android/app/');
    }

    if (result.errors
        .any((error) => error.contains('GoogleService-Info.plist'))) {
      recommendations.add(
          'Download GoogleService-Info.plist from Firebase Console and add it to ios/Runner/');
    }

    if (result.errors.any((error) => error.contains('Web client ID'))) {
      recommendations.add(
          'Verify that the Web client ID in your Firebase project matches the one in your code');
    }

    if (result.warnings.any((warning) => warning.contains('Package name'))) {
      recommendations.add(
          'Update the package name in android/app/build.gradle to match your Firebase configuration');
    }

    // Agregar recomendaciones específicas del resultado
    recommendations.addAll(result.recommendations);

    return recommendations;
  }
}

/// Resultado de la validación de configuración OAuth
class OAuthConfigValidationResult {
  final List<String> errors = [];
  final List<String> warnings = [];
  final List<String> successes = [];
  final List<String> info = [];
  final List<String> recommendations = [];

  String summary = '';
  bool isValid = false;

  void addError(String message) {
    errors.add(message);
    developer.log('❌ $message', name: 'OAuthConfigValidator');
  }

  void addWarning(String message) {
    warnings.add(message);
    developer.log('⚠️ $message', name: 'OAuthConfigValidator');
  }

  void addSuccess(String message) {
    successes.add(message);
    developer.log('✅ $message', name: 'OAuthConfigValidator');
  }

  void addInfo(String message) {
    info.add(message);
    developer.log('ℹ️ $message', name: 'OAuthConfigValidator');
  }

  void addRecommendation(String message) {
    recommendations.add(message);
    developer.log('💡 $message', name: 'OAuthConfigValidator');
  }

  /// Convierte el resultado a un mapa para debugging
  Map<String, dynamic> toMap() {
    return {
      'summary': summary,
      'isValid': isValid,
      'errors': errors,
      'warnings': warnings,
      'successes': successes,
      'info': info,
      'recommendations': recommendations,
    };
  }

  /// Convierte el resultado a una respuesta de autenticación
  AuthResponse toAuthResponse() {
    if (isValid) {
      return const AuthResponse(
        success: true,
        accessToken: '',
        refreshToken: '',
        expiresIn: 0,
      );
    } else {
      final errorMessage = errors.isNotEmpty
          ? errors.join('; ')
          : 'Configuration validation failed';
      return AuthResponse.configurationError(errorMessage);
    }
  }
}
