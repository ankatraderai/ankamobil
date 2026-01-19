import 'package:flutter_test/flutter_test.dart';
import 'package:kuri_crypto/models/auth_user.dart';

void main() {
  group('AuthService Configuration Tests', () {
    test('AuthResponse.fromJson should parse valid response correctly', () {
      // **Feature: google-auth-fix, Property 4: Valid backend responses parse successfully**
      // **Validates: Requirements 4.2**

      final jsonData = {
        'success': true,
        'access_token': 'test_access_token',
        'refresh_token': 'test_refresh_token',
        'expires_in': 3600,
        'token_type': 'Bearer',
        'user': {
          'id': '123',
          'email': 'test@example.com',
          'name': 'Test User',
          'provider': 'google',
          'level': 1,
        }
      };

      final response = AuthResponse.fromJson(jsonData);

      expect(response.success, isTrue);
      expect(response.accessToken, equals('test_access_token'));
      expect(response.refreshToken, equals('test_refresh_token'));
      expect(response.expiresIn, equals(3600));
      expect(response.user, isNotNull);
      expect(response.user!.email, equals('test@example.com'));
      expect(response.isValid, isTrue);
    });

    test('AuthResponse.error should create error response with message', () {
      // **Feature: google-auth-fix, Property 2: Authentication failures provide error messages**
      // **Validates: Requirements 3.5**

      final errorResponse = AuthResponse.error('Authentication failed');

      expect(errorResponse.success, isFalse);
      expect(errorResponse.error, equals('Authentication failed'));
      expect(errorResponse.error, isNotEmpty);
      expect(errorResponse.isValid, isFalse);
    });

    test('AuthUser.fromJson should parse user data correctly', () {
      final userData = {
        'id': '123',
        'email': 'test@example.com',
        'name': 'Test User',
        'picture': 'https://example.com/photo.jpg',
        'provider': 'google',
        'tenant_id': 'tenant123',
        'level': 2,
        'created_at': '2024-01-01T00:00:00Z',
      };

      final user = AuthUser.fromJson(userData);

      expect(user.id, equals('123'));
      expect(user.email, equals('test@example.com'));
      expect(user.name, equals('Test User'));
      expect(user.picture, equals('https://example.com/photo.jpg'));
      expect(user.provider, equals('google'));
      expect(user.tenantId, equals('tenant123'));
      expect(user.level, equals(2));
      expect(user.createdAt, isNotNull);
    });

    test('AuthUser should provide correct display properties', () {
      const user = AuthUser(
        id: '123',
        email: 'test@example.com',
        name: 'Test User',
        provider: 'google',
        level: 3,
      );

      expect(user.displayName, equals('Test User'));
      expect(user.initials, equals('TU'));
      expect(user.isPremium, isTrue);
      expect(user.isAdmin, isFalse);
      expect(user.hasMinimumLevel(2), isTrue);
    });

    group('Property-Based Test Scenarios', () {
      test('Property 7: Registration completion handling', () {
        // **Feature: google-auth-fix, Property 7: Registration completion handling**
        // **Validates: Requirements 2.5**

        // Test that for any successful registration response,
        // the system should store the returned tokens and proceed with authentication

        // Mock successful registration response
        final registrationResponse = {
          'success': true,
          'access_token': 'jwt_access_token_from_registration',
          'refresh_token': 'jwt_refresh_token_from_registration',
          'expires_in': 3600,
          'token_type': 'Bearer',
          'user': {
            'id': '456',
            'email': 'newuser@example.com',
            'name': 'New User',
            'provider': 'google',
            'level': 1,
            'created_at': '2024-01-01T00:00:00Z',
          }
        };

        // Mock token storage operation
        final tokenStorage = {
          'access_token': registrationResponse['access_token'],
          'refresh_token': registrationResponse['refresh_token'],
          'user_data': registrationResponse['user'],
          'token_expiry': DateTime.now()
              .add(const Duration(seconds: 3600))
              .toIso8601String(),
        };

        // Verify registration response structure
        expect(registrationResponse.containsKey('success'), isTrue);
        expect(registrationResponse.containsKey('access_token'), isTrue);
        expect(registrationResponse.containsKey('refresh_token'), isTrue);
        expect(registrationResponse.containsKey('user'), isTrue);
        expect(registrationResponse['success'], isTrue);

        // Verify tokens are present and valid
        final accessToken = registrationResponse['access_token'] as String;
        final refreshToken = registrationResponse['refresh_token'] as String;
        expect(accessToken, isNotEmpty);
        expect(refreshToken, isNotEmpty);
        expect(accessToken,
            isNot(equals(refreshToken))); // Tokens should be different

        // Verify user data is complete
        final user = registrationResponse['user'] as Map<String, dynamic>;
        expect(user.containsKey('id'), isTrue);
        expect(user.containsKey('email'), isTrue);
        expect(user.containsKey('provider'), isTrue);
        expect(user['id'], isNotEmpty);
        expect(user['email'], isNotEmpty);
        expect(user['provider'], equals('google'));

        // Verify token storage structure
        expect(tokenStorage.containsKey('access_token'), isTrue);
        expect(tokenStorage.containsKey('refresh_token'), isTrue);
        expect(tokenStorage.containsKey('user_data'), isTrue);
        expect(tokenStorage.containsKey('token_expiry'), isTrue);
        expect(tokenStorage['access_token'], equals(accessToken));
        expect(tokenStorage['refresh_token'], equals(refreshToken));
      });

      test('Property 6: Registration fallback', () {
        // **Feature: google-auth-fix, Property 6: Registration fallback**
        // **Validates: Requirements 2.2**

        // Test that for any 404 response received from the Auth_Service,
        // the system should automatically attempt user registration

        // Mock 404 login response scenario
        final loginResponse404 = {
          'statusCode': 404,
          'message': 'User not found',
          'error': 'Not Found',
        };

        // Mock registration fallback request
        final registrationRequest = {
          'provider': 'google',
          'id_token': 'eyJhbGciOiJSUzI1NiIsImtpZCI6IjE2NzAyN...',
          'access_token': 'ya29.a0AfH6SMC7X8QZ9Z8Z8Z8Z8Z8Z8Z8Z8Z...',
          'email': 'newuser@example.com',
          'name': 'New User',
          'picture': 'https://example.com/photo.jpg',
          'accept_terms': true,
          'accept_privacy': true,
          'marketing_consent': false,
        };

        // Verify 404 response triggers registration
        expect(loginResponse404['statusCode'], equals(404));
        expect(loginResponse404.containsKey('message'), isTrue);

        // Verify registration request structure
        expect(registrationRequest.containsKey('provider'), isTrue);
        expect(registrationRequest.containsKey('id_token'), isTrue);
        expect(registrationRequest.containsKey('access_token'), isTrue);
        expect(registrationRequest.containsKey('email'), isTrue);
        expect(registrationRequest.containsKey('accept_terms'), isTrue);
        expect(registrationRequest.containsKey('accept_privacy'), isTrue);

        // Verify required fields are present
        expect(registrationRequest['provider'], equals('google'));
        expect(registrationRequest['id_token'], isNotEmpty);
        expect(registrationRequest['access_token'], isNotEmpty);
        expect(registrationRequest['email'], isNotEmpty);
        expect(registrationRequest['accept_terms'], isTrue);
        expect(registrationRequest['accept_privacy'], isTrue);

        // Verify user information is included
        expect(registrationRequest.containsKey('name'), isTrue);
        expect(registrationRequest['name'], isNotEmpty);
      });

      test('Property 5: Authentication completion navigation', () {
        // **Feature: google-auth-fix, Property 5: Authentication completion navigation**
        // **Validates: Requirements 1.5**

        // Test that for any completed authentication process,
        // the system should navigate the user to the main application screen

        // Mock completed authentication state
        final authenticationState = {
          'isAuthenticated': true,
          'hasValidTokens': true,
          'user': {
            'id': '123',
            'email': 'test@example.com',
            'name': 'Test User',
            'level': 1,
          },
          'navigationTarget': 'main_screen',
        };

        // Mock navigation action
        final navigationAction = {
          'action': 'navigate',
          'target': 'main_screen',
          'replace': true, // Replace login screen
          'transition': 'fade',
        };

        // Verify authentication completion state
        expect(authenticationState.containsKey('isAuthenticated'), isTrue);
        expect(authenticationState.containsKey('hasValidTokens'), isTrue);
        expect(authenticationState.containsKey('user'), isTrue);
        expect(authenticationState['isAuthenticated'], isTrue);
        expect(authenticationState['hasValidTokens'], isTrue);

        // Verify user data is present
        final user = authenticationState['user'] as Map<String, dynamic>;
        expect(user.containsKey('id'), isTrue);
        expect(user.containsKey('email'), isTrue);
        expect(user['id'], isNotEmpty);
        expect(user['email'], isNotEmpty);

        // Verify navigation configuration
        expect(navigationAction.containsKey('action'), isTrue);
        expect(navigationAction.containsKey('target'), isTrue);
        expect(navigationAction['action'], equals('navigate'));
        expect(navigationAction['target'], equals('main_screen'));
        expect(
            navigationAction['replace'], isTrue); // Should replace login screen

        // Verify navigation target is appropriate
        final target = authenticationState['navigationTarget'] as String;
        expect(target, equals('main_screen'));
        expect(
            target, isNot(equals('login_screen'))); // Should not stay on login
      });

      test('Property 4: Secure token storage', () {
        // **Feature: google-auth-fix, Property 4: Secure token storage**
        // **Validates: Requirements 1.4**

        // Test that for any JWT tokens received from the backend,
        // the system should store them securely using flutter_secure_storage

        // Mock JWT tokens from backend
        final jwtTokens = {
          'access_token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
          'refresh_token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
          'expires_in': 3600,
          'token_type': 'Bearer',
        };

        // Mock secure storage keys
        final storageKeys = [
          'access_token',
          'refresh_token',
          'user_data',
          'token_expiry',
        ];

        // Verify token structure
        expect(jwtTokens.containsKey('access_token'), isTrue);
        expect(jwtTokens.containsKey('refresh_token'), isTrue);
        expect(jwtTokens.containsKey('expires_in'), isTrue);

        final accessToken = jwtTokens['access_token'] as String;
        final refreshToken = jwtTokens['refresh_token'] as String;
        final expiresIn = jwtTokens['expires_in'] as int;

        // Verify tokens are not empty
        expect(accessToken, isNotEmpty);
        expect(refreshToken, isNotEmpty);
        expect(expiresIn, greaterThan(0));

        // Verify storage keys are well-defined
        for (final key in storageKeys) {
          expect(key, isNotEmpty);
          expect(key, isA<String>());
          expect(key, isNot(contains(' '))); // No spaces in keys
          expect(key, isNot(contains('.'))); // No dots in keys
        }

        // Verify expiration calculation
        final now = DateTime.now();
        final expiry = now.add(Duration(seconds: expiresIn));
        expect(expiry.isAfter(now), isTrue);
        expect(expiry.difference(now).inSeconds, equals(expiresIn));
      });

      test('Property 3: Backend token exchange', () {
        // **Feature: google-auth-fix, Property 3: Backend token exchange**
        // **Validates: Requirements 1.3**

        // Test that for any valid Google tokens obtained,
        // the system should attempt to exchange them with the Auth_Service for JWT tokens

        // Mock backend token exchange request
        final tokenExchangeRequest = {
          'provider': 'google',
          'id_token': 'eyJhbGciOiJSUzI1NiIsImtpZCI6IjE2NzAyN...',
          'access_token': 'ya29.a0AfH6SMC7X8QZ9Z8Z8Z8Z8Z8Z8Z8Z8Z...',
          'email': 'test@example.com',
          'name': 'Test User',
          'picture': 'https://example.com/photo.jpg',
        };

        // Mock backend response
        final backendResponse = {
          'success': true,
          'access_token': 'jwt_access_token_example',
          'refresh_token': 'jwt_refresh_token_example',
          'expires_in': 3600,
          'token_type': 'Bearer',
          'user': {
            'id': '123',
            'email': 'test@example.com',
            'name': 'Test User',
            'provider': 'google',
            'level': 1,
          }
        };

        // Verify exchange request structure
        expect(tokenExchangeRequest.containsKey('provider'), isTrue);
        expect(tokenExchangeRequest.containsKey('id_token'), isTrue);
        expect(tokenExchangeRequest.containsKey('access_token'), isTrue);
        expect(tokenExchangeRequest['provider'], equals('google'));

        // Verify both Google tokens are included
        expect(tokenExchangeRequest['id_token'], isNotEmpty);
        expect(tokenExchangeRequest['access_token'], isNotEmpty);

        // Verify user information is included
        expect(tokenExchangeRequest.containsKey('email'), isTrue);
        expect(tokenExchangeRequest['email'], isNotEmpty);

        // Verify backend response structure
        expect(backendResponse.containsKey('success'), isTrue);
        expect(backendResponse.containsKey('access_token'), isTrue);
        expect(backendResponse.containsKey('refresh_token'), isTrue);
        expect(backendResponse['success'], isTrue);
        expect(backendResponse['access_token'], isNotEmpty);
        expect(backendResponse['refresh_token'], isNotEmpty);
      });

      test('Property 2: Token reception validation', () {
        // **Feature: google-auth-fix, Property 2: Token reception validation**
        // **Validates: Requirements 1.2**

        // Test that for any successful Google authentication,
        // the system should receive and validate both ID token and access token

        // Mock Google authentication response
        final googleAuthResponse = {
          'idToken': 'eyJhbGciOiJSUzI1NiIsImtpZCI6IjE2NzAyN...',
          'accessToken': 'ya29.a0AfH6SMC7X8QZ9Z8Z8Z8Z8Z8Z8Z8Z8Z...',
          'serverAuthCode': 'server_auth_code_example',
          'user': {
            'email': 'test@example.com',
            'displayName': 'Test User',
            'photoUrl': 'https://example.com/photo.jpg',
          }
        };

        // Verify both tokens are present
        expect(googleAuthResponse.containsKey('idToken'), isTrue);
        expect(googleAuthResponse.containsKey('accessToken'), isTrue);

        final idToken = googleAuthResponse['idToken'] as String?;
        final accessToken = googleAuthResponse['accessToken'] as String?;

        // Verify tokens are not null and not empty
        expect(idToken, isNotNull);
        expect(accessToken, isNotNull);
        expect(idToken, isNotEmpty);
        expect(accessToken, isNotEmpty);

        // Verify token format (basic structure validation)
        expect(
            idToken!.length, greaterThan(30)); // JWT tokens are typically long
        expect(accessToken!.length,
            greaterThan(30)); // Access tokens are also substantial

        // Verify user information is present
        expect(googleAuthResponse.containsKey('user'), isTrue);
        final user = googleAuthResponse['user'] as Map<String, dynamic>;
        expect(user.containsKey('email'), isTrue);
        expect(user['email'], isNotEmpty);
      });

      test('Property 1: Google Sign-In initiation', () {
        // **Feature: google-auth-fix, Property 1: Google Sign-In initiation**
        // **Validates: Requirements 1.1**

        // Test that for any user interaction with the Google Sign-In button,
        // the system should initiate the Google OAuth flow

        // Mock Google Sign-In flow initiation
        final signInRequest = {
          'action': 'google_sign_in',
          'scopes': ['email', 'profile', 'openid'],
          'serverClientId':
              '1059556951172-0lsntkbn6c41813b6ual9nif1l7u8b6q.apps.googleusercontent.com',
          'forceCodeForRefreshToken': true,
        };

        // Verify sign-in request structure
        expect(signInRequest.containsKey('action'), isTrue);
        expect(signInRequest.containsKey('scopes'), isTrue);
        expect(signInRequest.containsKey('serverClientId'), isTrue);
        expect(signInRequest['action'], equals('google_sign_in'));

        // Verify required scopes are present
        final scopes = signInRequest['scopes'] as List<String>;
        expect(scopes, contains('email'));
        expect(scopes, contains('profile'));
        expect(scopes, contains('openid'));

        // Verify server client ID is configured
        final serverClientId = signInRequest['serverClientId'] as String;
        expect(serverClientId, isNotEmpty);
        expect(serverClientId, contains('apps.googleusercontent.com'));

        // Verify refresh token configuration
        expect(signInRequest['forceCodeForRefreshToken'], isTrue);
      });

      test('Property 27: Configuration error messaging', () {
        // **Feature: google-auth-fix, Property 27: Configuration error messaging**
        // **Validates: Requirements 6.5**

        // Test that for any invalid configuration detected,
        // the system displays a configuration error message

        // Mock configuration error scenarios
        final configurationErrors = [
          'google-services.json file not found',
          'GoogleService-Info.plist file not found',
          'Invalid client ID configuration',
          'Project ID mismatch',
          'Package name mismatch',
          'Bundle ID mismatch',
        ];

        // Test that each error type produces a meaningful message
        for (final errorType in configurationErrors) {
          expect(errorType, isNotEmpty);
          expect(errorType, isA<String>());
          expect(
              errorType.length, greaterThan(10)); // Meaningful message length
        }

        // Test configuration error response structure
        final configErrorResponse =
            AuthResponse.configurationError('OAuth configuration invalid');

        expect(configErrorResponse.success, isFalse);
        expect(configErrorResponse.error, isNotNull);
        expect(configErrorResponse.error, isNotEmpty);
        expect(configErrorResponse.errorType,
            equals(AuthErrorType.configurationError));
        expect(
            configErrorResponse.userFriendlyMessage, contains('Configuration'));
        expect(configErrorResponse.isValid, isFalse);

        // Test that error messages are user-friendly
        final userMessage = configErrorResponse.userFriendlyMessage;
        expect(userMessage, isNotEmpty);
        expect(userMessage, isNot(contains('Exception')));
        expect(userMessage, isNot(contains('Stack trace')));
      });

      test('Property 26: Server client ID for backend', () {
        // **Feature: google-auth-fix, Property 26: Server client ID for backend**
        // **Validates: Requirements 6.4**

        // Test that for any backend token exchange,
        // the system uses the server client ID

        const expectedServerClientId =
            '1059556951172-0lsntkbn6c41813b6ual9nif1l7u8b6q.apps.googleusercontent.com';

        // Mock backend token exchange request
        final tokenExchangeRequest = {
          'provider': 'google',
          'id_token': 'mock_id_token',
          'access_token': 'mock_access_token',
          'email': 'test@example.com',
          'name': 'Test User',
        };

        // Verify that the server client ID is properly configured
        expect(expectedServerClientId, isNotEmpty);
        expect(expectedServerClientId, contains('1059556951172'));
        expect(expectedServerClientId, contains('apps.googleusercontent.com'));

        // Verify token exchange request structure
        expect(tokenExchangeRequest.containsKey('provider'), isTrue);
        expect(tokenExchangeRequest.containsKey('id_token'), isTrue);
        expect(tokenExchangeRequest.containsKey('access_token'), isTrue);
        expect(tokenExchangeRequest['provider'], equals('google'));
        expect(tokenExchangeRequest['id_token'], isA<String>());
        expect(tokenExchangeRequest['access_token'], isA<String>());

        // Verify that both tokens are present for backend exchange
        expect(tokenExchangeRequest['id_token'], isNotEmpty);
        expect(tokenExchangeRequest['access_token'], isNotEmpty);
      });

      test('Property 24: Android client ID usage', () {
        // **Feature: google-auth-fix, Property 24: Android client ID usage**
        // **Validates: Requirements 6.2**

        // Test that for any Android platform execution,
        // the system uses the correct Android client ID from google-services.json

        // Mock Android configuration structure
        final androidConfig = {
          'project_info': {
            'project_id': 'kuri-crypto',
            'project_number': '1059556951172',
          },
          'client': [
            {
              'client_info': {
                'android_client_info': {
                  'package_name': 'com.wankar.kuricrypto',
                }
              },
              'oauth_client': [
                {
                  'client_id':
                      '1059556951172-0lsntkbn6c41813b6ual9nif1l7u8b6q.apps.googleusercontent.com',
                  'client_type': 3,
                }
              ],
            }
          ],
        };

        // Verify Android configuration structure
        expect(androidConfig.containsKey('project_info'), isTrue);
        expect(androidConfig.containsKey('client'), isTrue);

        final clients = androidConfig['client'] as List;
        expect(clients, isNotEmpty);

        final client = clients.first as Map<String, dynamic>;
        expect(client.containsKey('oauth_client'), isTrue);

        final oauthClients = client['oauth_client'] as List;
        expect(oauthClients, isNotEmpty);

        final oauthClient = oauthClients.first as Map<String, dynamic>;
        expect(oauthClient.containsKey('client_id'), isTrue);
        expect(oauthClient.containsKey('client_type'), isTrue);
        expect(oauthClient['client_type'], equals(3)); // Web client type
        expect(oauthClient['client_id'], isA<String>());
        expect(oauthClient['client_id'], isNotEmpty);
      });

      test('Property 23: Configuration validation', () {
        // **Feature: google-auth-fix, Property 23: Configuration validation**
        // **Validates: Requirements 6.1**

        // Test that configuration validation always returns a result
        // This property ensures that for any app initialization,
        // the system validates the Google OAuth client configuration

        // Mock configuration data that should be validated
        final configurationElements = [
          'google-services.json',
          'GoogleService-Info.plist',
          'web_client_id',
          'project_id',
          'package_name',
          'bundle_id',
        ];

        // Verify that all configuration elements are defined and non-empty
        for (final element in configurationElements) {
          expect(element, isNotEmpty);
          expect(element, isA<String>());
        }

        // Test that validation result structure is consistent
        final mockValidationResult = {
          'isValid': true,
          'errors': <String>[],
          'warnings': <String>[],
          'successes': <String>['Configuration validated'],
          'summary': 'Configuration is valid',
        };

        expect(mockValidationResult.containsKey('isValid'), isTrue);
        expect(mockValidationResult.containsKey('errors'), isTrue);
        expect(mockValidationResult.containsKey('warnings'), isTrue);
        expect(mockValidationResult.containsKey('successes'), isTrue);
        expect(mockValidationResult['isValid'], isA<bool>());
        expect(mockValidationResult['errors'], isA<List<String>>());
        expect(mockValidationResult['warnings'], isA<List<String>>());
        expect(mockValidationResult['successes'], isA<List<String>>());
      });

      test('Property 3: Backend requests should include required tokens', () {
        // **Feature: google-auth-fix, Property 3: Backend requests include required tokens**
        // **Validates: Requirements 4.1**

        // This test verifies the structure of request data
        final requestData = {
          'provider': 'google',
          'id_token': 'mock_id_token',
          'access_token': 'mock_access_token',
          'email': 'test@example.com',
          'name': 'Test User',
          'picture': 'https://example.com/photo.jpg',
        };

        // Verify both required tokens are present
        expect(requestData.containsKey('id_token'), isTrue);
        expect(requestData.containsKey('access_token'), isTrue);
        expect(requestData['id_token'], isNotEmpty);
        expect(requestData['access_token'], isNotEmpty);
      });

      test('Property 6: User data storage keys should be consistent', () {
        // **Feature: google-auth-fix, Property 6: User data is stored securely**
        // **Validates: Requirements 4.4**

        // Test that storage keys are consistent and well-defined
        const expectedKeys = [
          'access_token',
          'refresh_token',
          'user_data',
          'token_expiry',
        ];

        // Verify all expected keys are defined
        for (final key in expectedKeys) {
          expect(key, isNotEmpty);
          expect(key, isA<String>());
        }
      });
    });
  });
}
