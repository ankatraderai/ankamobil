/// Modelo de usuario autenticado
///
/// Representa un usuario autenticado en el sistema con información
/// del proveedor OAuth y nivel de acceso.
class AuthUser {
  final String id;
  final String email;
  final String? phoneNumber;
  final String? name;
  final String? picture;
  final String provider;
  final String? tenantId;
  final int level;
  final DateTime? createdAt;

  const AuthUser({
    required this.id,
    required this.email,
    this.phoneNumber,
    this.name,
    this.picture,
    required this.provider,
    this.tenantId,
    this.level = 1,
    this.createdAt,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phone_number'] as String?,
      name: json['name'] as String?,
      picture: json['picture'] as String?,
      provider: json['provider'] as String? ?? 'unknown',
      tenantId: json['tenant_id'] as String?,
      level: _parseLevel(json['level']) ?? 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  /// Helper method to parse level field that might be int or string
  static int? _parseLevel(dynamic level) {
    if (level == null) return null;
    if (level is int) return level;
    if (level is String) {
      return int.tryParse(level);
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (name != null) 'name': name,
      if (picture != null) 'picture': picture,
      'provider': provider,
      if (tenantId != null) 'tenant_id': tenantId,
      'level': level,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  /// Nombre para mostrar (nombre o email)
  String get displayName => name ?? email.split('@').first;

  /// Iniciales para avatar
  String get initials {
    if (name != null && name!.isNotEmpty) {
      final parts = name!.split(' ');
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return name![0].toUpperCase();
    }
    return email[0].toUpperCase();
  }

  /// Verifica si tiene nivel mínimo
  bool hasMinimumLevel(int minLevel) => level >= minLevel;

  /// Verifica si es usuario premium (nivel 3+)
  bool get isPremium => level >= 3;

  /// Verifica si es admin (nivel 4+)
  bool get isAdmin => level >= 4;

  AuthUser copyWith({
    String? id,
    String? email,
    String? name,
    String? picture,
    String? provider,
    String? tenantId,
    int? level,
    DateTime? createdAt,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      picture: picture ?? this.picture,
      provider: provider ?? this.provider,
      tenantId: tenantId ?? this.tenantId,
      level: level ?? this.level,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'AuthUser(id: $id, email: $email, name: $name, provider: $provider, level: $level)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthUser && other.id == id && other.email == email;
  }

  @override
  int get hashCode => id.hashCode ^ email.hashCode;
}

/// Respuesta de autenticación del backend
class AuthResponse {
  final bool success;
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final String tokenType;
  final AuthUser? user;
  final String? error;
  final AuthErrorType? errorType;

  const AuthResponse({
    required this.success,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    this.tokenType = 'Bearer',
    this.user,
    this.error,
    this.errorType,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] as bool? ?? false,
      accessToken: json['access_token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? '',
      expiresIn: json['expires_in'] as int? ?? 900,
      tokenType: json['token_type'] as String? ?? 'Bearer',
      user: json['user'] != null
          ? AuthUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      error: json['error'] as String?,
    );
  }

  factory AuthResponse.error(String message, [AuthErrorType? errorType]) {
    return AuthResponse(
      success: false,
      accessToken: '',
      refreshToken: '',
      expiresIn: 0,
      error: message,
      errorType: errorType ?? AuthErrorType.unknownError,
    );
  }

  /// Crea una respuesta de error específica para cancelación de usuario
  factory AuthResponse.userCancelled() {
    return AuthResponse.error(
      'Sign-in was cancelled by the user',
      AuthErrorType.userCancelled,
    );
  }

  /// Crea una respuesta de error específica para errores de red
  factory AuthResponse.networkError([String? message]) {
    return AuthResponse.error(
      message ??
          'Network connection failed. Please check your internet connection and try again.',
      AuthErrorType.networkError,
    );
  }

  /// Crea una respuesta de error específica para servicio no disponible
  factory AuthResponse.serviceUnavailable([String? message]) {
    return AuthResponse.error(
      message ??
          'Authentication service is temporarily unavailable. Please try again later.',
      AuthErrorType.serviceUnavailable,
    );
  }

  /// Crea una respuesta de error específica para credenciales inválidas
  factory AuthResponse.invalidCredentials([String? message]) {
    return AuthResponse.error(
      message ?? 'Invalid credentials provided. Please try signing in again.',
      AuthErrorType.invalidCredentials,
    );
  }

  /// Crea una respuesta de error específica para token expirado
  factory AuthResponse.tokenExpired([String? message]) {
    return AuthResponse.error(
      message ?? 'Your session has expired. Please sign in again.',
      AuthErrorType.tokenExpired,
    );
  }

  /// Crea una respuesta de éxito con mensaje personalizado
  factory AuthResponse.success({
    String? message,
    Map<String, dynamic>? data,
  }) {
    return AuthResponse(
      success: true,
      accessToken: '',
      refreshToken: '',
      expiresIn: 0,
      error: message,
    );
  }

  /// Crea una respuesta de error de configuración
  factory AuthResponse.configurationError(String message) {
    return AuthResponse.error(
      message,
      AuthErrorType.configurationError,
    );
  }

  bool get isValid => success && accessToken.isNotEmpty;

  /// Obtiene un mensaje de error amigable para el usuario
  String get userFriendlyMessage {
    switch (errorType) {
      case AuthErrorType.userCancelled:
        return 'Sign-in was cancelled. You can try again anytime.';
      case AuthErrorType.networkError:
        return 'Connection problem. Please check your internet and try again.';
      case AuthErrorType.serviceUnavailable:
        return 'Service temporarily unavailable. Please try again in a few minutes.';
      case AuthErrorType.invalidCredentials:
        return 'Authentication failed. Please try signing in again.';
      case AuthErrorType.tokenExpired:
        return 'Your session expired. Please sign in again.';
      case AuthErrorType.configurationError:
        return 'Configuration error. Please contact support if this persists.';
      case AuthErrorType.unknownError:
      case null:
        return error ?? 'An unexpected error occurred. Please try again.';
    }
  }
}

/// Tipo de error de autenticación
enum AuthErrorType {
  networkError,
  configurationError,
  userCancelled,
  serviceUnavailable,
  invalidCredentials,
  tokenExpired,
  unknownError,
}

/// Estado de autenticación
enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}
