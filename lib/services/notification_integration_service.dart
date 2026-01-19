import 'package:logger/logger.dart';
import '../services/mcp_service.dart';
import '../services/api_client.dart';
import '../models/push_notification.dart';

/// Servicio para integrar notificaciones push con el backend
class NotificationIntegrationService {
  static final NotificationIntegrationService _instance =
      NotificationIntegrationService._internal();
  factory NotificationIntegrationService() => _instance;
  NotificationIntegrationService._internal();

  final Logger _logger = Logger();
  final MCPService _mcpService = MCPService();

  String? _currentToken;
  bool _isConfigured = false;

  /// Obtiene el token actual
  String? get currentToken => _currentToken;

  /// Verifica si está configurado
  bool get isConfigured => _isConfigured;

  /// Registra el token FCM en el backend
  Future<void> registerFCMToken(String token) async {
    try {
      _logger.i(
          'Registrando token FCM en el backend: ${token.substring(0, 20)}...');

      // Enviar token al backend usando MCP
      await _sendTokenToMCP(token);

      // También enviar a la API REST si está disponible
      await _sendTokenToAPI(token);

      _currentToken = token;
      _logger.i('Token FCM registrado exitosamente');
    } catch (e, stackTrace) {
      _logger.e('Error al registrar token FCM',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Configura las notificaciones en el backend
  Future<void> configureBackendNotifications({
    required String fcmServerKey,
    bool enabled = true,
    List<String> enabledTopics = const [],
  }) async {
    try {
      _logger.i('Configurando notificaciones en el backend');

      // Configurar usando MCP
      final result = await _mcpService.configureNotifications(
        fcmServerKey: fcmServerKey,
        enabled: enabled,
      );

      _logger.i('Configuración de notificaciones completada: $result');
      _isConfigured = true;

      // Suscribirse a topics por defecto si están habilitados
      if (enabled && enabledTopics.isNotEmpty) {
        await _subscribeToDefaultTopics(enabledTopics);
      }
    } catch (e, stackTrace) {
      _logger.e('Error al configurar notificaciones',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Envía una notificación de prueba
  Future<void> sendTestNotification() async {
    try {
      if (_currentToken == null) {
        throw Exception('Token FCM no disponible');
      }

      _logger.i('Enviando notificación de prueba');

      // Usar MCP para enviar notificación de prueba
      await _mcpService.sendTestNotification(_currentToken!);

      _logger.i('Notificación de prueba enviada');
    } catch (e, stackTrace) {
      _logger.e('Error al enviar notificación de prueba',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Actualiza las preferencias de notificaciones del usuario
  Future<void> updateNotificationPreferences({
    required Map<String, bool> topicPreferences,
  }) async {
    try {
      _logger.i('Actualizando preferencias de notificaciones');

      // Enviar preferencias al backend
      await _updatePreferencesInBackend(topicPreferences);

      _logger.i('Preferencias de notificaciones actualizadas');
    } catch (e, stackTrace) {
      _logger.e('Error al actualizar preferencias',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Procesa notificaciones recibidas para análisis
  Future<void> processReceivedNotification(
      PushNotification notification) async {
    try {
      _logger.i('Procesando notificación recibida: ${notification.title}');

      // Enviar estadísticas de notificación al backend
      await _sendNotificationStats(notification);

      // Procesar acciones específicas según el tipo
      await _handleNotificationActions(notification);
    } catch (e, stackTrace) {
      _logger.e('Error al procesar notificación',
          error: e, stackTrace: stackTrace);
      // No relanzar el error para no interrumpir el flujo de notificaciones
    }
  }

  /// Envía el token al servicio MCP
  Future<void> _sendTokenToMCP(String token) async {
    try {
      // Usar el método específico del MCP service
      final result = await _mcpService.registerFCMToken(token);
      _logger.d('Token enviado a MCP: $result');
    } catch (e) {
      _logger.w('Error al enviar token a MCP: $e');
      // No relanzar para permitir fallback a API
    }
  }

  /// Envía el token a la API REST
  Future<void> _sendTokenToAPI(String token) async {
    try {
      // Usar el API client para enviar el token
      final apiClient = ApiClient();

      final response = await apiClient.post(
        '/user/fcm-token',
        data: {
          'fcm_token': token,
          'platform': 'flutter',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      _logger.d('Token enviado a API: $response');
    } catch (e) {
      _logger.w('Error al enviar token a API: $e');
      // No relanzar si MCP funcionó
    }
  }

  /// Suscribe a topics por defecto
  Future<void> _subscribeToDefaultTopics(List<String> topics) async {
    for (final topic in topics) {
      try {
        await _mcpService.callTool(
          toolName: 'subscribe_to_topic',
          arguments: {
            'topic': topic,
            'token': _currentToken,
          },
        );
        _logger.i('Suscrito al topic: $topic');
      } catch (e) {
        _logger.w('Error al suscribirse al topic $topic: $e');
      }
    }
  }

  /// Actualiza preferencias en el backend
  Future<void> _updatePreferencesInBackend(
      Map<String, bool> preferences) async {
    try {
      await _mcpService.callTool(
        toolName: 'update_notification_preferences',
        arguments: {
          'preferences': preferences,
          'token': _currentToken,
        },
      );
    } catch (e) {
      _logger.w('Error al actualizar preferencias en MCP: $e');

      // Fallback a API REST
      try {
        final apiClient = ApiClient();
        await apiClient.post(
          '/user/notification-preferences',
          data: {
            'preferences': preferences,
            'fcm_token': _currentToken,
          },
        );
      } catch (apiError) {
        _logger.e('Error al actualizar preferencias en API: $apiError');
        rethrow;
      }
    }
  }

  /// Envía estadísticas de notificación
  Future<void> _sendNotificationStats(PushNotification notification) async {
    try {
      await _mcpService.callTool(
        toolName: 'track_notification_received',
        arguments: {
          'notification_id': notification.id,
          'type': notification.type.name,
          'timestamp': notification.timestamp.toIso8601String(),
          'opened': true,
        },
      );
    } catch (e) {
      _logger.w('Error al enviar estadísticas de notificación: $e');
    }
  }

  /// Maneja acciones específicas de notificaciones
  Future<void> _handleNotificationActions(PushNotification notification) async {
    switch (notification.type) {
      case NotificationType.priceAlert:
        await _handlePriceAlert(notification);
        break;
      case NotificationType.tradeExecution:
        await _handleTradeExecution(notification);
        break;
      case NotificationType.positionUpdate:
        await _handlePositionUpdate(notification);
        break;
      case NotificationType.systemAlert:
        await _handleSystemAlert(notification);
        break;
      default:
        _logger
            .d('No hay acción específica para el tipo: ${notification.type}');
    }
  }

  /// Maneja alertas de precio
  Future<void> _handlePriceAlert(PushNotification notification) async {
    try {
      // Actualizar datos de precio en caché
      // Notificar a providers relevantes
      _logger.i('Procesando alerta de precio: ${notification.title}');
    } catch (e) {
      _logger.w('Error al manejar alerta de precio: $e');
    }
  }

  /// Maneja ejecuciones de trade
  Future<void> _handleTradeExecution(PushNotification notification) async {
    try {
      // Actualizar posiciones y balance
      // Refrescar datos de trading
      _logger.i('Procesando ejecución de trade: ${notification.title}');
    } catch (e) {
      _logger.w('Error al manejar ejecución de trade: $e');
    }
  }

  /// Maneja actualizaciones de posición
  Future<void> _handlePositionUpdate(PushNotification notification) async {
    try {
      // Actualizar datos de posiciones
      _logger.i('Procesando actualización de posición: ${notification.title}');
    } catch (e) {
      _logger.w('Error al manejar actualización de posición: $e');
    }
  }

  /// Maneja alertas del sistema
  Future<void> _handleSystemAlert(PushNotification notification) async {
    try {
      // Procesar alertas críticas del sistema
      _logger.i('Procesando alerta del sistema: ${notification.title}');
    } catch (e) {
      _logger.w('Error al manejar alerta del sistema: $e');
    }
  }

  /// Limpia recursos
  void dispose() {
    _currentToken = null;
    _isConfigured = false;
  }
}
