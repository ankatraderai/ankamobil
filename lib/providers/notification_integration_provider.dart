import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import '../services/notification_integration_service.dart';
import '../models/push_notification.dart';
import 'firebase_messaging_provider.dart';

/// Provider del servicio de integración de notificaciones
final notificationIntegrationServiceProvider =
    Provider<NotificationIntegrationService>((ref) {
  return NotificationIntegrationService();
});

/// Estado de la integración de notificaciones
class NotificationIntegrationState {
  final bool isConfigured;
  final bool isLoading;
  final String? error;
  final String? currentToken;
  final Map<String, bool> topicPreferences;

  const NotificationIntegrationState({
    this.isConfigured = false,
    this.isLoading = false,
    this.error,
    this.currentToken,
    this.topicPreferences = const {},
  });

  NotificationIntegrationState copyWith({
    bool? isConfigured,
    bool? isLoading,
    String? error,
    String? currentToken,
    Map<String, bool>? topicPreferences,
  }) {
    return NotificationIntegrationState(
      isConfigured: isConfigured ?? this.isConfigured,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentToken: currentToken ?? this.currentToken,
      topicPreferences: topicPreferences ?? this.topicPreferences,
    );
  }
}

/// Notifier para gestionar la integración de notificaciones
class NotificationIntegrationNotifier
    extends StateNotifier<NotificationIntegrationState> {
  NotificationIntegrationNotifier(this._service, this._logger)
      : super(const NotificationIntegrationState());

  final NotificationIntegrationService _service;
  final Logger _logger;

  /// Inicializa la integración de notificaciones
  Future<void> initialize() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // La inicialización se maneja automáticamente cuando se recibe un token
      _logger.i('Integración de notificaciones inicializada');
      state = state.copyWith(isLoading: false);
    } catch (e, stackTrace) {
      _logger.e('Error al inicializar integración',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Error al inicializar: $e',
      );
    }
  }

  /// Registra un token FCM
  Future<void> registerToken(String token) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.registerFCMToken(token);
      state = state.copyWith(
        isLoading: false,
        currentToken: token,
      );
      _logger.i('Token registrado exitosamente');
    } catch (e, stackTrace) {
      _logger.e('Error al registrar token', error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Error al registrar token: $e',
      );
    }
  }

  /// Configura las notificaciones en el backend
  Future<void> configureBackend({
    required String fcmServerKey,
    bool enabled = true,
    List<String> enabledTopics = const [],
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.configureBackendNotifications(
        fcmServerKey: fcmServerKey,
        enabled: enabled,
        enabledTopics: enabledTopics,
      );

      state = state.copyWith(
        isLoading: false,
        isConfigured: true,
      );
      _logger.i('Backend configurado exitosamente');
    } catch (e, stackTrace) {
      _logger.e('Error al configurar backend',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Error al configurar backend: $e',
      );
    }
  }

  /// Actualiza las preferencias de notificaciones
  Future<void> updatePreferences(Map<String, bool> preferences) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.updateNotificationPreferences(
        topicPreferences: preferences,
      );

      state = state.copyWith(
        isLoading: false,
        topicPreferences: preferences,
      );
      _logger.i('Preferencias actualizadas exitosamente');
    } catch (e, stackTrace) {
      _logger.e('Error al actualizar preferencias',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Error al actualizar preferencias: $e',
      );
    }
  }

  /// Envía una notificación de prueba
  Future<void> sendTestNotification() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.sendTestNotification();
      state = state.copyWith(isLoading: false);
      _logger.i('Notificación de prueba enviada');
    } catch (e, stackTrace) {
      _logger.e('Error al enviar notificación de prueba',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Error al enviar notificación de prueba: $e',
      );
    }
  }

  /// Procesa una notificación recibida
  Future<void> processNotification(PushNotification notification) async {
    try {
      await _service.processReceivedNotification(notification);
      _logger.i('Notificación procesada: ${notification.title}');
    } catch (e, stackTrace) {
      _logger.e('Error al procesar notificación',
          error: e, stackTrace: stackTrace);
      // No actualizar el estado para no interrumpir el flujo
    }
  }

  /// Limpia el error
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Obtiene el estado de configuración
  bool get isConfigured => _service.isConfigured;

  /// Obtiene el token actual
  String? get currentToken => _service.currentToken;
}

/// Provider del notifier de integración
final notificationIntegrationProvider = StateNotifierProvider<
    NotificationIntegrationNotifier, NotificationIntegrationState>((ref) {
  final service = ref.watch(notificationIntegrationServiceProvider);
  final notifier = NotificationIntegrationNotifier(service, Logger());

  // Escuchar cambios en el token FCM
  ref.listen(fcmTokenProvider, (previous, next) {
    next.whenData((token) {
      if (token != null) {
        notifier.registerToken(token);
      }
    });
  });

  // Escuchar notificaciones recibidas para procesarlas
  ref.listen(notificationsStreamProvider, (previous, next) {
    next.whenData((notification) {
      notifier.processNotification(notification);
    });
  });

  return notifier;
});

/// Provider para verificar si la integración está lista
final integrationReadyProvider = Provider<bool>((ref) {
  final integrationState = ref.watch(notificationIntegrationProvider);
  final fcmInitialized = ref.watch(fcmInitializationProvider);

  return fcmInitialized.value == true &&
      integrationState.currentToken != null &&
      !integrationState.isLoading;
});

/// Provider para obtener estadísticas de notificaciones
final notificationStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final notificationsState = ref.watch(notificationsProvider);
  final integrationState = ref.watch(notificationIntegrationProvider);

  return {
    'total_notifications': notificationsState.notifications.length,
    'unread_count': notificationsState.unreadCount,
    'is_configured': integrationState.isConfigured,
    'has_token': integrationState.currentToken != null,
    'topic_preferences': integrationState.topicPreferences,
  };
});
