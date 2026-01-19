import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';

/// Estado de autenticación
class AuthState {
  final AuthStatus status;
  final AuthUser? user;
  final String? error;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
    this.isLoading = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? error,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;
  bool get isUnauthenticated => status == AuthStatus.unauthenticated;
  bool get hasError => error != null && error!.isNotEmpty;
}

/// Notifier para manejar el estado de autenticación
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState()) {
    _checkAuthStatus();
  }

  /// Verifica el estado de autenticación al iniciar
  Future<void> _checkAuthStatus() async {
    state = state.copyWith(isLoading: true);

    try {
      final isAuthenticated = await _authService.isAuthenticated();

      if (isAuthenticated) {
        final user = await _authService.getCurrentUser();
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
          isLoading: false,
        );
      } else {
        state = const AuthState(
          status: AuthStatus.unauthenticated,
          isLoading: false,
        );
      }
    } catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  /// Inicia sesión con Google
  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _authService.signInWithGoogle();

      if (response.isValid && response.user != null) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: response.user,
          isLoading: false,
        );
        return true;
      } else {
        state = AuthState(
          status: AuthStatus.unauthenticated,
          error: response.error ?? 'Authentication failed',
          isLoading: false,
        );
        return false;
      }
    } catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        error: e.toString(),
        isLoading: false,
      );
      return false;
    }
  }

  /// Cierra sesión
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);

    try {
      await _authService.signOut();
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
    } catch (e) {
      // Aún así marcar como no autenticado
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  /// Limpia el error actual
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Establece el usuario autenticado
  void setUser(AuthUser? user) {
    if (user != null) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
        isLoading: false,
      );
    } else {
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
    }
  }

  /// Refresca el token
  Future<bool> refreshToken() async {
    return await _authService.refreshToken();
  }
}

/// Provider del servicio de autenticación
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService.instance;
});

/// Provider del estado de autenticación
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

/// Provider para verificar si está autenticado
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.isAuthenticated;
});

/// Provider del usuario actual
final currentUserProvider = Provider<AuthUser?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.user;
});

/// Provider del access token actual
final accessTokenProvider = FutureProvider<String?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.getAccessToken();
});
