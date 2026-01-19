import 'dart:async';
import 'package:logger/logger.dart';
import '../models/price_alert.dart';
import '../models/ai_alert.dart';
import '../services/mcp_service.dart';

/// Servicio para gestionar alertas en tiempo real
class AlertService {
  static final AlertService _instance = AlertService._internal();
  factory AlertService() => _instance;
  AlertService._internal();

  final Logger _logger = Logger();
  final MCPService _mcpService = MCPService();

  // Stream controllers
  final _priceAlertsController = StreamController<List<PriceAlert>>.broadcast();
  final _aiAlertsController = StreamController<List<AIAlert>>.broadcast();
  final _alertTriggeredController = StreamController<PriceAlert>.broadcast();
  final _aiAlertReceivedController = StreamController<AIAlert>.broadcast();

  // Streams públicos
  Stream<List<PriceAlert>> get priceAlertsStream =>
      _priceAlertsController.stream;
  Stream<List<AIAlert>> get aiAlertsStream => _aiAlertsController.stream;
  Stream<PriceAlert> get alertTriggeredStream =>
      _alertTriggeredController.stream;
  Stream<AIAlert> get aiAlertReceivedStream =>
      _aiAlertReceivedController.stream;

  // Estado interno
  final List<PriceAlert> _priceAlerts = [];
  final List<AIAlert> _aiAlerts = [];
  final Map<String, double> _lastPrices = {};
  bool _isInitialized = false;
  Timer? _monitoringTimer;

  /// Inicializa el servicio de alertas
  Future<void> initialize() async {
    if (_isInitialized) {
      _logger.i('AlertService ya está inicializado');
      return;
    }

    try {
      // Cargar alertas existentes
      await _loadExistingAlerts();

      // Configurar monitoreo de precios
      await _setupPriceMonitoring();

      // Configurar recepción de alertas de IA
      await _setupAIAlertReceiver();

      _isInitialized = true;
      _logger.i('AlertService inicializado correctamente');
    } catch (e, stackTrace) {
      _logger.e('Error al inicializar AlertService',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Crea una nueva alerta de precio
  Future<PriceAlert> createPriceAlert({
    required String symbol,
    required String exchange,
    required AlertType type,
    required double targetPrice,
    required AlertCondition condition,
    String? message,
  }) async {
    try {
      final alert = PriceAlert(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        symbol: symbol,
        exchange: exchange,
        type: type,
        targetPrice: targetPrice,
        condition: condition,
        createdAt: DateTime.now(),
        message: message,
      );

      // Enviar al backend
      await _mcpService.callTool(
        toolName: 'create_price_alert',
        arguments: alert.toJson(),
      );

      // Agregar localmente
      _priceAlerts.add(alert);
      _priceAlertsController.add(List.from(_priceAlerts));

      _logger.i('Alerta de precio creada: ${alert.description}');
      return alert;
    } catch (e, stackTrace) {
      _logger.e('Error al crear alerta de precio',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Elimina una alerta de precio
  Future<void> deletePriceAlert(String alertId) async {
    try {
      // Eliminar del backend
      await _mcpService.callTool(
        toolName: 'delete_price_alert',
        arguments: {'alert_id': alertId},
      );

      // Eliminar localmente
      _priceAlerts.removeWhere((alert) => alert.id == alertId);
      _priceAlertsController.add(List.from(_priceAlerts));

      _logger.i('Alerta de precio eliminada: $alertId');
    } catch (e, stackTrace) {
      _logger.e('Error al eliminar alerta de precio',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Activa/desactiva una alerta de precio
  Future<void> togglePriceAlert(String alertId, bool isActive) async {
    try {
      // Actualizar en el backend
      await _mcpService.callTool(
        toolName: 'update_price_alert',
        arguments: {
          'alert_id': alertId,
          'is_active': isActive,
        },
      );

      // Actualizar localmente
      final index = _priceAlerts.indexWhere((alert) => alert.id == alertId);
      if (index != -1) {
        _priceAlerts[index] = _priceAlerts[index].copyWith(isActive: isActive);
        _priceAlertsController.add(List.from(_priceAlerts));
      }

      _logger.i(
          'Alerta de precio ${isActive ? 'activada' : 'desactivada'}: $alertId');
    } catch (e, stackTrace) {
      _logger.e('Error al actualizar alerta de precio',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Marca una alerta de IA como leída
  Future<void> markAIAlertAsRead(String alertId) async {
    try {
      // Actualizar en el backend
      await _mcpService.callTool(
        toolName: 'mark_ai_alert_read',
        arguments: {'alert_id': alertId},
      );

      // Actualizar localmente
      final index = _aiAlerts.indexWhere((alert) => alert.id == alertId);
      if (index != -1) {
        _aiAlerts[index] = _aiAlerts[index].copyWith(isRead: true);
        _aiAlertsController.add(List.from(_aiAlerts));
      }

      _logger.d('Alerta de IA marcada como leída: $alertId');
    } catch (e, stackTrace) {
      _logger.e('Error al marcar alerta de IA como leída',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Obtiene alertas de precio activas
  List<PriceAlert> getActivePriceAlerts() {
    return _priceAlerts
        .where((alert) => alert.isActive && alert.triggeredAt == null)
        .toList();
  }

  /// Obtiene alertas de IA no leídas
  List<AIAlert> getUnreadAIAlerts() {
    return _aiAlerts
        .where((alert) => !alert.isRead && !alert.isExpired)
        .toList();
  }

  /// Obtiene estadísticas de alertas
  Map<String, dynamic> getAlertStats() {
    final activePriceAlerts = getActivePriceAlerts().length;
    final triggeredPriceAlerts =
        _priceAlerts.where((a) => a.triggeredAt != null).length;
    final unreadAIAlerts = getUnreadAIAlerts().length;
    final totalAIAlerts = _aiAlerts.length;

    return {
      'active_price_alerts': activePriceAlerts,
      'triggered_price_alerts': triggeredPriceAlerts,
      'unread_ai_alerts': unreadAIAlerts,
      'total_ai_alerts': totalAIAlerts,
      'total_price_alerts': _priceAlerts.length,
    };
  }

  /// Carga alertas existentes del backend
  Future<void> _loadExistingAlerts() async {
    try {
      // Cargar alertas de precio
      final priceAlertsResult = await _mcpService.callTool(
        toolName: 'get_price_alerts',
        arguments: {},
      );

      if (priceAlertsResult['alerts'] != null) {
        final alertsList = priceAlertsResult['alerts'] as List<dynamic>;
        _priceAlerts.clear();
        _priceAlerts.addAll(
          alertsList
              .map((json) => PriceAlert.fromJson(json as Map<String, dynamic>)),
        );
        _priceAlertsController.add(List.from(_priceAlerts));
      }

      // Cargar alertas de IA
      final aiAlertsResult = await _mcpService.callTool(
        toolName: 'get_ai_alerts',
        arguments: {'limit': 50},
      );

      if (aiAlertsResult['alerts'] != null) {
        final alertsList = aiAlertsResult['alerts'] as List<dynamic>;
        _aiAlerts.clear();
        _aiAlerts.addAll(
          alertsList
              .map((json) => AIAlert.fromJson(json as Map<String, dynamic>)),
        );
        _aiAlertsController.add(List.from(_aiAlerts));
      }

      _logger.i(
          'Alertas cargadas: ${_priceAlerts.length} precio, ${_aiAlerts.length} IA');
    } catch (e, stackTrace) {
      _logger.e('Error al cargar alertas existentes',
          error: e, stackTrace: stackTrace);
      // No relanzar para permitir que el servicio se inicialice
    }
  }

  /// Configura el monitoreo de precios para alertas
  Future<void> _setupPriceMonitoring() async {
    try {
      // Configurar timer para verificar alertas cada 5 segundos
      _monitoringTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        _checkPriceAlerts();
      });

      _logger.i('Monitoreo de precios configurado');
    } catch (e, stackTrace) {
      _logger.e('Error al configurar monitoreo de precios',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Configura la recepción de alertas de IA
  Future<void> _setupAIAlertReceiver() async {
    try {
      // Configurar WebSocket para recibir alertas de IA en tiempo real
      // Esto se conectaría al stream de WebSocket cuando esté disponible

      // Por ahora, configurar polling cada 30 segundos para alertas de IA
      Timer.periodic(const Duration(seconds: 30), (_) {
        _checkForNewAIAlerts();
      });

      _logger.i('Receptor de alertas de IA configurado');
    } catch (e, stackTrace) {
      _logger.e('Error al configurar receptor de alertas de IA',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Verifica alertas de precio contra precios actuales
  Future<void> _checkPriceAlerts() async {
    try {
      final activeAlerts = getActivePriceAlerts();
      if (activeAlerts.isEmpty) return;

      // Obtener símbolos únicos
      final symbols = activeAlerts.map((a) => a.symbol).toSet();

      for (final symbol in symbols) {
        try {
          // Obtener precio actual
          final tickerResult = await _mcpService.getTicker(symbol: symbol);
          final currentPrice = (tickerResult['price'] as num?)?.toDouble();

          if (currentPrice == null) continue;

          _lastPrices[symbol] = currentPrice;

          // Verificar alertas para este símbolo
          final symbolAlerts = activeAlerts.where((a) => a.symbol == symbol);

          for (final alert in symbolAlerts) {
            if (alert.shouldTrigger(currentPrice)) {
              await _triggerPriceAlert(alert, currentPrice);
            }
          }
        } catch (e) {
          _logger.w('Error al verificar precio para $symbol: $e');
        }
      }
    } catch (e, stackTrace) {
      _logger.e('Error al verificar alertas de precio',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Dispara una alerta de precio
  Future<void> _triggerPriceAlert(PriceAlert alert, double currentPrice) async {
    try {
      final triggeredAlert = alert.copyWith(
        triggeredAt: DateTime.now(),
        isActive: false,
      );

      // Actualizar en el backend
      await _mcpService.callTool(
        toolName: 'trigger_price_alert',
        arguments: {
          'alert_id': alert.id,
          'triggered_price': currentPrice,
          'triggered_at': DateTime.now().toIso8601String(),
        },
      );

      // Actualizar localmente
      final index = _priceAlerts.indexWhere((a) => a.id == alert.id);
      if (index != -1) {
        _priceAlerts[index] = triggeredAlert;
        _priceAlertsController.add(List.from(_priceAlerts));
      }

      // Emitir evento
      _alertTriggeredController.add(triggeredAlert);

      _logger.i(
          'Alerta de precio disparada: ${alert.description} a \$${currentPrice.toStringAsFixed(4)}');
    } catch (e, stackTrace) {
      _logger.e('Error al disparar alerta de precio',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Verifica nuevas alertas de IA
  Future<void> _checkForNewAIAlerts() async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'get_recent_ai_alerts',
        arguments: {
          'since': DateTime.now()
              .subtract(const Duration(minutes: 1))
              .toIso8601String(),
        },
      );

      if (result['alerts'] != null) {
        final alertsList = result['alerts'] as List<dynamic>;

        for (final alertJson in alertsList) {
          final alert = AIAlert.fromJson(alertJson as Map<String, dynamic>);

          // Verificar si ya existe
          if (!_aiAlerts.any((a) => a.id == alert.id)) {
            _aiAlerts.insert(0, alert);
            _aiAlertReceivedController.add(alert);
          }
        }

        if (alertsList.isNotEmpty) {
          _aiAlertsController.add(List.from(_aiAlerts));
          _logger.i('Nuevas alertas de IA recibidas: ${alertsList.length}');
        }
      }
    } catch (e, stackTrace) {
      _logger.e('Error al verificar nuevas alertas de IA',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Limpia recursos
  void dispose() {
    _monitoringTimer?.cancel();
    _priceAlertsController.close();
    _aiAlertsController.close();
    _alertTriggeredController.close();
    _aiAlertReceivedController.close();
    _isInitialized = false;
  }
}
