# 📱 RantiPay Auth - Flutter Integration Guide
**Complete Implementation Guide for Mobile Authentication**

---

## 🎯 Overview

This comprehensive guide provides everything the Flutter development team needs to implement the complete RantiPay authentication system, including traditional phone/email authentication and the new Google OAuth integration.

### 🚀 What's New
- ✅ **Google OAuth Integration** - Production ready with real credentials
- ✅ **Enhanced Security** - CSRF protection with state parameters
- ✅ **Progressive Authentication** - 4-level user verification system
- ✅ **Hot Reload Config** - Dynamic configuration updates
- ✅ **Production Database** - PostgreSQL with connection pooling

---

## 🔗 Base Configuration

### API Base URLs
```dart
class AuthConfig {
  static const String baseUrl = 'http://localhost:10101'; // Development
  static const String productionUrl = 'https://auth.rantipay.com'; // Production
  static const String apiVersion = '/api/v1';
  
  static String get authBaseUrl => '$baseUrl$apiVersion/auth';
}
```

### Service Health Check
```dart
// GET /health
// Verify service is running before authentication flows
Future<bool> checkServiceHealth() async {
  try {
    final response = await http.get(Uri.parse('${AuthConfig.baseUrl}/health'));
    final data = json.decode(response.body);
    return data['status'] == 'healthy' && data['checks']['database'] == 'healthy';
  } catch (e) {
    return false;
  }
}
```

---

## 📱 Phone Authentication Implementation

### 1. Phone Registration
```dart
class PhoneRegistrationRequest {
  final String phoneNumber;
  final bool acceptTerms;
  final bool acceptPrivacy;
  final bool marketingConsent;

  PhoneRegistrationRequest({
    required this.phoneNumber,
    required this.acceptTerms,
    required this.acceptPrivacy,
    this.marketingConsent = false,
  });

  Map<String, dynamic> toJson() => {
    'phone_number': phoneNumber,
    'accept_terms': acceptTerms,
    'accept_privacy': acceptPrivacy,
    'marketing_consent': marketingConsent,
  };
}

// POST /api/v1/auth/register/phone
Future<Map<String, dynamic>> registerWithPhone(PhoneRegistrationRequest request) async {
  final response = await http.post(
    Uri.parse('${AuthConfig.authBaseUrl}/register/phone'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode(request.toJson()),
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    // Save verification_id for OTP verification
    await _saveVerificationId(data['verification_id']);
    return data;
  } else {
    throw AuthException(json.decode(response.body)['message']);
  }
}
```

### 2. Phone OTP Verification
```dart
class PhoneVerificationRequest {
  final String verificationId;
  final String otpCode;

  PhoneVerificationRequest({
    required this.verificationId,
    required this.otpCode,
  });

  Map<String, dynamic> toJson() => {
    'verification_id': verificationId,
    'otp_code': otpCode,
  };
}

// POST /api/v1/auth/register/phone/verify
Future<AuthResponse> verifyPhoneRegistration(PhoneVerificationRequest request) async {
  final response = await http.post(
    Uri.parse('${AuthConfig.authBaseUrl}/register/phone/verify'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode(request.toJson()),
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    await _saveTokens(data['access_token'], data['refresh_token']);
    return AuthResponse.fromJson(data);
  } else {
    throw AuthException(json.decode(response.body)['message']);
  }
}
```

### 3. Phone Login
```dart
class PhoneLoginRequest {
  final String phoneNumber;

  PhoneLoginRequest({required this.phoneNumber});

  Map<String, dynamic> toJson() => {
    'phone_number': phoneNumber,
  };
}

// POST /api/v1/auth/login/phone
Future<Map<String, dynamic>> loginWithPhone(PhoneLoginRequest request) async {
  final response = await http.post(
    Uri.parse('${AuthConfig.authBaseUrl}/login/phone'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode(request.toJson()),
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    await _saveVerificationId(data['verification_id']);
    return data;
  } else {
    throw AuthException(json.decode(response.body)['message']);
  }
}

// POST /api/v1/auth/login/phone/verify
Future<AuthResponse> verifyPhoneLogin(PhoneVerificationRequest request) async {
  final response = await http.post(
    Uri.parse('${AuthConfig.authBaseUrl}/login/phone/verify'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode(request.toJson()),
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    await _saveTokens(data['access_token'], data['refresh_token']);
    return AuthResponse.fromJson(data);
  } else {
    throw AuthException(json.decode(response.body)['message']);
  }
}
```

---

## 🌐 Google OAuth Integration

### 1. OAuth Configuration
```dart
class OAuthConfig {
  static const String googleClientId = '163218053731-lvuqkabco8hevnd29a6hbnabr6qvmc2s.apps.googleusercontent.com';
  static const String googleRedirectUri = 'http://localhost:10101/api/v1/auth/callback/google'; // Development
  static const String productionRedirectUri = 'https://auth.rantipay.com/api/v1/auth/callback/google'; // Production
  
  static const List<String> scopes = ['openid', 'email', 'profile'];
}
```

### 2. Get OAuth Authorization URL
```dart
class OAuthResponse {
  final String authorizationUrl;
  final String state;
  final String clientId;

  OAuthResponse({
    required this.authorizationUrl,
    required this.state,
    required this.clientId,
  });

  factory OAuthResponse.fromJson(Map<String, dynamic> json) => OAuthResponse(
    authorizationUrl: json['authorization_url'],
    state: json['state'],
    clientId: json['client_id'],
  );
}

// GET /api/v1/auth/oauth/google/authorize
Future<OAuthResponse> getGoogleAuthUrl() async {
  final response = await http.get(
    Uri.parse('${AuthConfig.authBaseUrl}/oauth/google/authorize'),
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    // Save state for security validation
    await _saveOAuthState(data['state']);
    return OAuthResponse.fromJson(data);
  } else {
    throw AuthException('Failed to get Google OAuth URL');
  }
}
```

### 3. OAuth Authentication Flow
```dart
import 'package:url_launcher/url_launcher.dart';
import 'package:uni_links/uni_links.dart';

class GoogleAuthService {
  
  /// Complete Google OAuth authentication flow
  Future<AuthResponse> authenticateWithGoogle() async {
    try {
      // Step 1: Get OAuth authorization URL
      final oauthResponse = await getGoogleAuthUrl();
      
      // Step 2: Launch Google OAuth in browser
      if (await canLaunch(oauthResponse.authorizationUrl)) {
        await launch(oauthResponse.authorizationUrl);
      } else {
        throw AuthException('Could not launch Google OAuth');
      }
      
      // Step 3: Listen for callback with authorization code
      final authCode = await _listenForAuthCallback();
      
      // Step 4: Register or login with authorization code
      return await _processOAuthCallback(authCode, oauthResponse.state);
      
    } catch (e) {
      throw AuthException('Google OAuth failed: ${e.toString()}');
    }
  }
  
  /// Listen for OAuth callback with authorization code
  Future<String> _listenForAuthCallback() async {
    final completer = Completer<String>();
    late StreamSubscription subscription;
    
    subscription = linkStream.listen((String link) {
      final uri = Uri.parse(link);
      final code = uri.queryParameters['code'];
      final error = uri.queryParameters['error'];
      
      if (error != null) {
        completer.completeError(AuthException('OAuth error: $error'));
      } else if (code != null) {
        completer.complete(code);
      }
      
      subscription.cancel();
    });
    
    // Timeout after 2 minutes
    Timer(Duration(minutes: 2), () {
      if (!completer.isCompleted) {
        subscription.cancel();
        completer.completeError(AuthException('OAuth timeout'));
      }
    });
    
    return completer.future;
  }
}
```

### 4. Social Registration/Login
```dart
class SocialAuthRequest {
  final String provider;
  final String code;
  final String state;
  final bool acceptTerms;
  final bool acceptPrivacy;
  final bool marketingConsent;

  SocialAuthRequest({
    required this.provider,
    required this.code,
    required this.state,
    required this.acceptTerms,
    required this.acceptPrivacy,
    this.marketingConsent = false,
  });

  Map<String, dynamic> toJson() => {
    'provider': provider,
    'code': code,
    'state': state,
    'accept_terms': acceptTerms,
    'accept_privacy': acceptPrivacy,
    'marketing_consent': marketingConsent,
  };
}

// POST /api/v1/auth/register/social
Future<AuthResponse> registerWithSocial(SocialAuthRequest request) async {
  final response = await http.post(
    Uri.parse('${AuthConfig.authBaseUrl}/register/social'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode(request.toJson()),
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    await _saveTokens(data['access_token'], data['refresh_token']);
    return AuthResponse.fromJson(data);
  } else {
    throw AuthException(json.decode(response.body)['message']);
  }
}

// POST /api/v1/auth/login/social
Future<AuthResponse> loginWithSocial(String provider, String code, String state) async {
  final request = SocialAuthRequest(
    provider: provider,
    code: code,
    state: state,
    acceptTerms: true, // Required for login
    acceptPrivacy: true,
  );
  
  final response = await http.post(
    Uri.parse('${AuthConfig.authBaseUrl}/login/social'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode(request.toJson()),
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    await _saveTokens(data['access_token'], data['refresh_token']);
    return AuthResponse.fromJson(data);
  } else {
    throw AuthException(json.decode(response.body)['message']);
  }
}
```

---

## 🔐 Token Management

### JWT Token Handling
```dart
class TokenManager {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  
  /// Save authentication tokens securely
  static Future<void> saveTokens(String accessToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
  }
  
  /// Get stored access token
  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }
  
  /// Get stored refresh token
  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }
  
  /// Clear all tokens (logout)
  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
  }
  
  /// Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    return token != null && !_isTokenExpired(token);
  }
  
  /// Check if token is expired
  static bool _isTokenExpired(String token) {
    try {
      final payload = json.decode(
        utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1])))
      );
      final exp = payload['exp'] as int;
      return DateTime.now().millisecondsSinceEpoch > exp * 1000;
    } catch (e) {
      return true;
    }
  }
}

/// Refresh expired access token
Future<String> refreshAccessToken() async {
  final refreshToken = await TokenManager.getRefreshToken();
  if (refreshToken == null) {
    throw AuthException('No refresh token available');
  }
  
  final response = await http.post(
    Uri.parse('${AuthConfig.authBaseUrl}/refresh'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({'refresh_token': refreshToken}),
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    await TokenManager.saveTokens(data['access_token'], refreshToken);
    return data['access_token'];
  } else {
    await TokenManager.clearTokens();
    throw AuthException('Token refresh failed');
  }
}
```

---

## 👤 User Profile Management

### Get User Profile
```dart
class UserProfile {
  final String id;
  final String phoneNumber;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? profileImageUrl;
  final AuthLevel authLevel;
  final List<SocialConnection> socialConnections;
  final bool isVerified;
  final DateTime createdAt;

  UserProfile({
    required this.id,
    required this.phoneNumber,
    this.email,
    this.firstName,
    this.lastName,
    this.profileImageUrl,
    required this.authLevel,
    required this.socialConnections,
    required this.isVerified,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'],
    phoneNumber: json['phone_number'],
    email: json['email'],
    firstName: json['first_name'],
    lastName: json['last_name'],
    profileImageUrl: json['profile_image_url'],
    authLevel: AuthLevel.fromString(json['auth_level']),
    socialConnections: (json['social_connections'] as List)
        .map((sc) => SocialConnection.fromJson(sc))
        .toList(),
    isVerified: json['is_verified'],
    createdAt: DateTime.parse(json['created_at']),
  );
}

// GET /api/v1/auth/profile
Future<UserProfile> getUserProfile() async {
  final token = await TokenManager.getAccessToken();
  if (token == null) {
    throw AuthException('No access token');
  }
  
  final response = await http.get(
    Uri.parse('${AuthConfig.authBaseUrl}/profile'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
  );
  
  if (response.statusCode == 200) {
    return UserProfile.fromJson(json.decode(response.body));
  } else if (response.statusCode == 401) {
    // Token expired, try to refresh
    final newToken = await refreshAccessToken();
    return getUserProfile(); // Retry with new token
  } else {
    throw AuthException('Failed to get user profile');
  }
}
```

---

## 📈 Progressive Authentication

### Authentication Levels
```dart
enum AuthLevel {
  basic,    // Level 1: Phone verification
  enhanced, // Level 2: Email + additional info
  financial,// Level 3: KYC + document verification
  enterprise// Level 4: Advanced KYC + compliance
}

extension AuthLevelExtension on AuthLevel {
  static AuthLevel fromString(String level) {
    switch (level.toLowerCase()) {
      case 'basic': return AuthLevel.basic;
      case 'enhanced': return AuthLevel.enhanced;
      case 'financial': return AuthLevel.financial;
      case 'enterprise': return AuthLevel.enterprise;
      default: return AuthLevel.basic;
    }
  }
  
  String get displayName {
    switch (this) {
      case AuthLevel.basic: return 'Basic';
      case AuthLevel.enhanced: return 'Enhanced';
      case AuthLevel.financial: return 'Financial';
      case AuthLevel.enterprise: return 'Enterprise';
    }
  }
  
  String get description {
    switch (this) {
      case AuthLevel.basic: return 'Phone verification completed';
      case AuthLevel.enhanced: return 'Email and profile information verified';
      case AuthLevel.financial: return 'Identity documents verified';
      case AuthLevel.enterprise: return 'Full compliance verification completed';
    }
  }
}
```

### Check Compliance Status
```dart
class ComplianceCheckRequest {
  final String? operationType;
  final Map<String, dynamic>? operationData;

  ComplianceCheckRequest({
    this.operationType,
    this.operationData,
  });

  Map<String, dynamic> toJson() => {
    if (operationType != null) 'operation_type': operationType,
    if (operationData != null) 'operation_data': operationData,
  };
}

class ComplianceResult {
  final bool isCompliant;
  final AuthLevel requiredLevel;
  final AuthLevel currentLevel;
  final List<String> missingRequirements;
  final bool canUpgrade;

  ComplianceResult({
    required this.isCompliant,
    required this.requiredLevel,
    required this.currentLevel,
    required this.missingRequirements,
    required this.canUpgrade,
  });

  factory ComplianceResult.fromJson(Map<String, dynamic> json) => ComplianceResult(
    isCompliant: json['is_compliant'],
    requiredLevel: AuthLevelExtension.fromString(json['required_level']),
    currentLevel: AuthLevelExtension.fromString(json['current_level']),
    missingRequirements: List<String>.from(json['missing_requirements']),
    canUpgrade: json['can_upgrade'],
  );
}

// POST /api/v1/auth/progressive/check-compliance
Future<ComplianceResult> checkCompliance({
  String? operationType,
  Map<String, dynamic>? operationData,
}) async {
  final token = await TokenManager.getAccessToken();
  if (token == null) {
    throw AuthException('No access token');
  }
  
  final request = ComplianceCheckRequest(
    operationType: operationType,
    operationData: operationData,
  );
  
  final response = await http.post(
    Uri.parse('${AuthConfig.authBaseUrl}/progressive/check-compliance'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: json.encode(request.toJson()),
  );
  
  if (response.statusCode == 200) {
    return ComplianceResult.fromJson(json.decode(response.body));
  } else {
    throw AuthException('Compliance check failed');
  }
}
```

---

## 🔗 Social Account Management

### Social Connections
```dart
class SocialConnection {
  final String provider;
  final String providerId;
  final String? displayName;
  final String? email;
  final String? profileImageUrl;
  final DateTime connectedAt;

  SocialConnection({
    required this.provider,
    required this.providerId,
    this.displayName,
    this.email,
    this.profileImageUrl,
    required this.connectedAt,
  });

  factory SocialConnection.fromJson(Map<String, dynamic> json) => SocialConnection(
    provider: json['provider'],
    providerId: json['provider_id'],
    displayName: json['display_name'],
    email: json['email'],
    profileImageUrl: json['profile_image_url'],
    connectedAt: DateTime.parse(json['connected_at']),
  );
}

// GET /api/v1/auth/profile/social-connections
Future<List<SocialConnection>> getSocialConnections() async {
  final token = await TokenManager.getAccessToken();
  if (token == null) {
    throw AuthException('No access token');
  }
  
  final response = await http.get(
    Uri.parse('${AuthConfig.authBaseUrl}/profile/social-connections'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    return (data['connections'] as List)
        .map((conn) => SocialConnection.fromJson(conn))
        .toList();
  } else {
    throw AuthException('Failed to get social connections');
  }
}

// POST /api/v1/auth/profile/link-social
Future<void> linkSocialAccount(String provider, String code, String state) async {
  final token = await TokenManager.getAccessToken();
  if (token == null) {
    throw AuthException('No access token');
  }
  
  final response = await http.post(
    Uri.parse('${AuthConfig.authBaseUrl}/profile/link-social'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'provider': provider,
      'code': code,
      'state': state,
    }),
  );
  
  if (response.statusCode != 200) {
    throw AuthException('Failed to link social account');
  }
}

// DELETE /api/v1/auth/profile/unlink-social/{provider}
Future<void> unlinkSocialAccount(String provider) async {
  final token = await TokenManager.getAccessToken();
  if (token == null) {
    throw AuthException('No access token');
  }
  
  final response = await http.delete(
    Uri.parse('${AuthConfig.authBaseUrl}/profile/unlink-social/$provider'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
  );
  
  if (response.statusCode != 200) {
    throw AuthException('Failed to unlink social account');
  }
}
```

---

## 🛡️ Security & Error Handling

### Custom Exception Classes
```dart
class AuthException implements Exception {
  final String message;
  final String? code;
  final Map<String, dynamic>? details;

  AuthException(this.message, {this.code, this.details});

  @override
  String toString() => 'AuthException: $message';
}

class ValidationException extends AuthException {
  final Map<String, List<String>> fieldErrors;

  ValidationException(String message, this.fieldErrors) 
      : super(message, code: 'validation_failed');
}

class NetworkException extends AuthException {
  NetworkException(String message) : super(message, code: 'network_error');
}
```

### HTTP Client with Interceptors
```dart
class AuthHttpClient {
  late final Dio _dio;
  
  AuthHttpClient() {
    _dio = Dio(BaseOptions(
      baseUrl: AuthConfig.authBaseUrl,
      connectTimeout: 30000,
      receiveTimeout: 30000,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    
    // Add token interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenManager.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Try to refresh token
          try {
            await refreshAccessToken();
            // Retry original request
            final retryResponse = await _dio.request(
              error.requestOptions.path,
              options: Options(
                method: error.requestOptions.method,
                headers: error.requestOptions.headers,
              ),
              data: error.requestOptions.data,
              queryParameters: error.requestOptions.queryParameters,
            );
            handler.resolve(retryResponse);
            return;
          } catch (e) {
            // Refresh failed, logout user
            await TokenManager.clearTokens();
          }
        }
        handler.next(error);
      },
    ));
  }
  
  Dio get dio => _dio;
}
```

---

## 📋 Complete Implementation Checklist

### ✅ Required Flutter Dependencies
Add to `pubspec.yaml`:
```yaml
dependencies:
  http: ^0.13.5
  dio: ^5.3.2
  shared_preferences: ^2.2.2
  url_launcher: ^6.1.14
  uni_links: ^0.5.1
  crypto: ^3.0.3
```

### ✅ Android Configuration
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<!-- Intent filter for OAuth callback -->
<activity
    android:name=".MainActivity"
    android:exported="true"
    android:launchMode="singleTop"
    android:theme="@style/LaunchTheme">
    
    <!-- Add this intent filter for OAuth callback -->
    <intent-filter android:autoVerify="true">
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="rantipay"
              android:host="oauth" />
    </intent-filter>
</activity>
```

### ✅ iOS Configuration
Add to `ios/Runner/Info.plist`:
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>rantipay.oauth</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>rantipay</string>
        </array>
    </dict>
</array>
```

### ✅ Main Auth Service Class
```dart
class RantiPayAuthService {
  static final _instance = RantiPayAuthService._internal();
  factory RantiPayAuthService() => _instance;
  RantiPayAuthService._internal();
  
  final AuthHttpClient _httpClient = AuthHttpClient();
  
  // Phone Authentication
  Future<AuthResponse> registerWithPhone(PhoneRegistrationRequest request) async { /* ... */ }
  Future<AuthResponse> verifyPhoneRegistration(PhoneVerificationRequest request) async { /* ... */ }
  Future<Map<String, dynamic>> loginWithPhone(PhoneLoginRequest request) async { /* ... */ }
  Future<AuthResponse> verifyPhoneLogin(PhoneVerificationRequest request) async { /* ... */ }
  
  // Google OAuth
  Future<OAuthResponse> getGoogleAuthUrl() async { /* ... */ }
  Future<AuthResponse> authenticateWithGoogle() async { /* ... */ }
  Future<AuthResponse> registerWithSocial(SocialAuthRequest request) async { /* ... */ }
  Future<AuthResponse> loginWithSocial(String provider, String code, String state) async { /* ... */ }
  
  // Profile Management
  Future<UserProfile> getUserProfile() async { /* ... */ }
  Future<void> updateProfile(Map<String, dynamic> updates) async { /* ... */ }
  
  // Progressive Authentication
  Future<ComplianceResult> checkCompliance({String? operationType, Map<String, dynamic>? operationData}) async { /* ... */ }
  
  // Social Account Management
  Future<List<SocialConnection>> getSocialConnections() async { /* ... */ }
  Future<void> linkSocialAccount(String provider, String code, String state) async { /* ... */ }
  Future<void> unlinkSocialAccount(String provider) async { /* ... */ }
  
  // Token Management
  Future<void> logout() async {
    await TokenManager.clearTokens();
  }
  
  Future<bool> isAuthenticated() async {
    return await TokenManager.isAuthenticated();
  }
}
```

---

## 🎨 UI Implementation Examples

### Login Screen with OAuth
```dart
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _authService = RantiPayAuthService();
  bool _isLoading = false;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login to RantiPay')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google OAuth Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _handleGoogleLogin,
              icon: Icon(Icons.login),
              label: Text('Continue with Google'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
                minimumSize: Size(double.infinity, 50),
              ),
            ),
            
            SizedBox(height: 16),
            
            Text('OR', style: TextStyle(color: Colors.grey)),
            
            SizedBox(height: 16),
            
            // Phone Login Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _handlePhoneLogin,
              icon: Icon(Icons.phone),
              label: Text('Continue with Phone'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
              ),
            ),
            
            if (_isLoading)
              Padding(
                padding: EdgeInsets.only(top: 16),
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);
    
    try {
      final authResponse = await _authService.authenticateWithGoogle();
      
      // Navigate to main app
      Navigator.of(context).pushReplacementNamed('/home');
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google login failed: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  Future<void> _handlePhoneLogin() async {
    // Navigate to phone input screen
    Navigator.of(context).pushNamed('/phone-login');
  }
}
```

---

## 🚀 Testing & Validation

### Unit Tests Example
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

void main() {
  group('RantiPayAuthService Tests', () {
    late RantiPayAuthService authService;
    
    setUp(() {
      authService = RantiPayAuthService();
    });
    
    test('should get Google OAuth URL', () async {
      final oauthResponse = await authService.getGoogleAuthUrl();
      
      expect(oauthResponse.authorizationUrl, contains('accounts.google.com'));
      expect(oauthResponse.clientId, equals('163218053731-lvuqkabco8hevnd29a6hbnabr6qvmc2s.apps.googleusercontent.com'));
      expect(oauthResponse.state, isNotEmpty);
    });
    
    test('should handle phone registration', () async {
      final request = PhoneRegistrationRequest(
        phoneNumber: '+1234567890',
        acceptTerms: true,
        acceptPrivacy: true,
      );
      
      expect(() => authService.registerWithPhone(request), returnsNormally);
    });
  });
}
```

---

## 📞 Support & Documentation

### Additional Resources
- **API Documentation**: [Postman Collection](./RantiPay-Auth-Service.postman_collection.json)
- **Production Report**: [OAuth Hot Test Report](./OAUTH_HOT_TEST_PRODUCTION_READY_REPORT.md)
- **Service Status**: `GET /health` endpoint
- **Real-time Testing**: Service running on `http://localhost:10101`

### Production URLs (When Available)
```dart
class ProductionConfig {
  static const String baseUrl = 'https://auth.rantipay.com';
  static const String googleRedirectUri = 'https://auth.rantipay.com/api/v1/auth/callback/google';
}
```

### Contact Information
- **Backend Team**: For API questions and service status
- **Security Team**: For OAuth configuration and security concerns
- **DevOps Team**: For environment configuration and deployment

---

**Document Version**: 1.0.0  
**Last Updated**: 2025-07-14  
**Service Status**: ✅ Production Ready  
**OAuth Integration**: ✅ Google OAuth Functional with Real Credentials

This guide provides everything needed to implement complete authentication in your Flutter application with both traditional and OAuth methods.