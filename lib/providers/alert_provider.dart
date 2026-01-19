import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import '../models/price_alert.dart';
import '../models/ai_alert.dart';
import '../models/alert_config.dart' as config;
import '../services/alert_service.dart';

/// Provider del servicio de alertas
final alertServiceProvider = Provider<AlertService>((ref) {
  return AlertService();
});

/// Estado de las alertas de precio
class PriceAlertsState {
  final List<PriceAlert> alerts;
  final bool isLoading;
  final String? error;

  const PriceAlertsState({
    this.alerts = const [],
    this.isLoading = false,
    this.error,
  });

  PriceAlertsState copyWith({
    List<PriceAlert>? alerts,
    bool? isLoading,
    String? error,
  }) {
    return PriceAlertsState(
      alerts: alerts ?? this.alerts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Obtiene alertas activas
  List<PriceAlert> get activeAlerts {
    return alerts
        .where((alert) => alert.isActive && alert.triggeredAt == null)
        .toList();
  }

  /// Obtiene alertas disparadas
  List<PriceAlert> get triggeredAlerts {
    return alerts.where((alert) => alert.triggeredAt != null).toList();
  }

  /// Obtiene contador de alertas activas
  int get activeCount => activeAlerts.length;

  /// Obtiene contador de alertas disparadas
  int get triggeredCount => triggeredAlerts.length;
}

/// Notifier para alertas de precio
class PriceAlertsNotifier extends StateNotifier<PriceAlertsState> {
  PriceAlertsNotifier(this._alertService, this._logger)
      : super(const PriceAlertsState()) {
    _initialize();
  }

  final AlertService _alertService;
  final Logger _logger;

  /// Inicializa el notifier
  Future<void> _initialize() async {
    state = state.copyWith(isLoading: true);

    try {
      // Inicializar el servicio de alertas
      await _alertService.initialize();

      // Escuchar cambios en las alertas
      _alertService.priceAlertsStream.listen((alerts) {
        state = state.copyWith(alerts: alerts, isLoading: false);
      });

      state = state.copyWith(isLoading: false);
    } catch (e, stackTrace) {
      _logger.e('Error al inicializar alertas de precio',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Error al inicializar: $e',
      );
    }
  }

  /// Crea una nueva alerta de precio
  Future<void> createAlert({
    required String symbol,
    required String exchange,
    required AlertType type,
    required double targetPrice,
    required AlertCondition condition,
    String? message,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _alertService.createPriceAlert(
        symbol: symbol,
        exchange: exchange,
        type: type,
        targetPrice: targetPrice,
        condition: condition,
        message: message,
      );

      state = state.copyWith(isLoading: false);
      _logger.i('Alerta de precio creada para $symbol');
    } catch (e, stackTrace) {
      _logger.e('Error al crear alerta de precio',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Error al crear alerta: $e',
      );
    }
  }

  /// Elimina una alerta de precio
  Future<void> deleteAlert(String alertId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _alertService.deletePriceAlert(alertId);
      state = state.copyWith(isLoading: false);
      _logger.i('Alerta de precio eliminada: $alertId');
    } catch (e, stackTrace) {
      _logger.e('Error al eliminar alerta de precio',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Error al eliminar alerta: $e',
      );
    }
  }

  /// Activa/desactiva una alerta
  Future<void> toggleAlert(String alertId, bool isActive) async {
    try {
      await _alertService.togglePriceAlert(alertId, isActive);
      _logger.i('Alerta ${isActive ? 'activada' : 'desactivada'}: $alertId');
    } catch (e, stackTrace) {
      _logger.e('Error al cambiar estado de alerta',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(error: 'Error al cambiar estado: $e');
    }
  }

  /// Limpia el error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Estado de las alertas de IA
class AIAlertsState {
  final List<AIAlert> alerts;
  final bool isLoading;
  final String? error;

  const AIAlertsState({
    this.alerts = const [],
    this.isLoading = false,
    this.error,
  });

  AIAlertsState copyWith({
    List<AIAlert>? alerts,
    bool? isLoading,
    String? error,
  }) {
    return AIAlertsState(
      alerts: alerts ?? this.alerts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Obtiene alertas no leídas
  List<AIAlert> get unreadAlerts {
    return alerts.where((alert) => !alert.isRead && !alert.isExpired).toList();
  }

  /// Obtiene alertas por severidad
  List<AIAlert> getBySeverity(AIAlertSeverity severity) {
    return alerts
        .where((alert) => alert.severity == severity && !alert.isExpired)
        .toList();
  }

  /// Obtiene contador de alertas no leídas
  int get unreadCount => unreadAlerts.length;

  /// Obtiene alertas críticas no leídas
  List<AIAlert> get criticalUnreadAlerts {
    return unreadAlerts
        .where((alert) => alert.severity == AIAlertSeverity.critical)
        .toList();
  }
}

/// Notifier para alertas de IA
class AIAlertsNotifier extends StateNotifier<AIAlertsState> {
  AIAlertsNotifier(this._alertService, this._logger)
      : super(const AIAlertsState()) {
    _initialize();
  }

  final AlertService _alertService;
  final Logger _logger;

  /// Inicializa el notifier
  Future<void> _initialize() async {
    state = state.copyWith(isLoading: true);

    try {
      // Escuchar cambios en las alertas de IA
      _alertService.aiAlertsStream.listen((alerts) {
        state = state.copyWith(alerts: alerts, isLoading: false);
      });

      state = state.copyWith(isLoading: false);
    } catch (e, stackTrace) {
      _logger.e('Error al inicializar alertas de IA',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Error al inicializar: $e',
      );
    }
  }

  /// Marca una alerta como leída
  Future<void> markAsRead(String alertId) async {
    try {
      await _alertService.markAIAlertAsRead(alertId);
      _logger.d('Alerta de IA marcada como leída: $alertId');
    } catch (e, stackTrace) {
      _logger.e('Error al marcar alerta como leída',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(error: 'Error al marcar como leída: $e');
    }
  }

  /// Marca todas las alertas como leídas
  Future<void> markAllAsRead() async {
    try {
      final unreadAlerts = state.unreadAlerts;
      for (final alert in unreadAlerts) {
        await _alertService.markAIAlertAsRead(alert.id);
      }
      _logger.i('Todas las alertas de IA marcadas como leídas');
    } catch (e, stackTrace) {
      _logger.e('Error al marcar todas como leídas',
          error: e, stackTrace: stackTrace);
      state = state.copyWith(error: 'Error al marcar todas como leídas: $e');
    }
  }

  /// Limpia el error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider para alertas de precio
final priceAlertsProvider =
    StateNotifierProvider<PriceAlertsNotifier, PriceAlertsState>((ref) {
  final alertService = ref.watch(alertServiceProvider);
  return PriceAlertsNotifier(alertService, Logger());
});

/// Provider para alertas de IA
final aiAlertsProvider =
    StateNotifierProvider<AIAlertsNotifier, AIAlertsState>((ref) {
  final alertService = ref.watch(alertServiceProvider);
  return AIAlertsNotifier(alertService, Logger());
});

/// Provider para el stream de alertas disparadas
final alertTriggeredProvider = StreamProvider<PriceAlert>((ref) {
  final alertService = ref.watch(alertServiceProvider);
  return alertService.alertTriggeredStream;
});

/// Provider para el stream de nuevas alertas de IA
final aiAlertReceivedProvider = StreamProvider<AIAlert>((ref) {
  final alertService = ref.watch(alertServiceProvider);
  return alertService.aiAlertReceivedStream;
});

/// Provider para estadísticas de alertas
final alertStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final priceAlertsState = ref.watch(priceAlertsProvider);
  final aiAlertsState = ref.watch(aiAlertsProvider);

  return {
    'active_price_alerts': priceAlertsState.activeCount,
    'triggered_price_alerts': priceAlertsState.triggeredCount,
    'unread_ai_alerts': aiAlertsState.unreadCount,
    'total_price_alerts': priceAlertsState.alerts.length,
    'total_ai_alerts': aiAlertsState.alerts.length,
    'critical_ai_alerts': aiAlertsState.criticalUnreadAlerts.length,
  };
});

/// Provider para verificar si hay alertas críticas
final hasCriticalAlertsProvider = Provider<bool>((ref) {
  final aiAlertsState = ref.watch(aiAlertsProvider);
  return aiAlertsState.criticalUnreadAlerts.isNotEmpty;
});

/// Provider for alert configuration
final alertConfigProvider = FutureProvider<config.AlertConfig>((ref) async {
  // Return default configuration - this should be implemented based on your needs
  return config.AlertConfig(
    enabled: true,
    telegramToken: null,
    telegramChatId: null,
    pushNotificationsEnabled: true,
    emailEnabled: false,
    emailAddress: null,
    rules: [],
    createdAt: DateTime.now(),
    updatedAt: null,
  );
});

/// Provider for alert configurator
final alertConfiguratorProvider =
    StateNotifierProvider<AlertConfiguratorNotifier, Map<String, dynamic>>(
        (ref) {
  return AlertConfiguratorNotifier();
});

class AlertConfiguratorNotifier extends StateNotifier<Map<String, dynamic>> {
  AlertConfiguratorNotifier() : super({});

  void updateConfig(Map<String, dynamic> config) {
    state = {...state, ...config};
  }

  void resetConfig() {
    state = {};
  }

  Future<void> configureAlerts(Map<String, dynamic> config) async {
    state = {...state, ...config};
    // Here you would typically save to backend
    await Future.delayed(
        const Duration(milliseconds: 500)); // Simulate API call
  }
}

/// Provider for alert rule manager
final alertRuleManagerProvider =
    StateNotifierProvider<AlertRuleManagerNotifier, List<Map<String, dynamic>>>(
        (ref) {
  return AlertRuleManagerNotifier();
});

class AlertRuleManagerNotifier
    extends StateNotifier<List<Map<String, dynamic>>> {
  AlertRuleManagerNotifier() : super([]);

  void addRule(Map<String, dynamic> rule) {
    state = [...state, rule];
  }

  void removeRule(int index) {
    final newState = List<Map<String, dynamic>>.from(state);
    if (index >= 0 && index < newState.length) {
      newState.removeAt(index);
      state = newState;
    }
  }

  void updateRule(int index, Map<String, dynamic> rule) {
    final newState = List<Map<String, dynamic>>.from(state);
    if (index >= 0 && index < newState.length) {
      newState[index] = rule;
      state = newState;
    }
  }

  Future<void> deleteRule(String ruleId) async {
    final newState = state.where((rule) => rule['id'] != ruleId).toList();
    state = newState;
    // Here you would typically call backend API
    await Future.delayed(
        const Duration(milliseconds: 300)); // Simulate API call
  }
}

/// Provider for active alerts
final activeAlertsProvider = FutureProvider<List<dynamic>>((ref) async {
  final priceAlerts = ref.watch(priceAlertsProvider);
  final aiAlerts = ref.watch(aiAlertsProvider);

  return [
    ...priceAlerts.activeAlerts,
    ...aiAlerts.unreadAlerts,
  ];
});

/// Provider for alert history
final alertHistoryProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final priceAlerts = ref.watch(priceAlertsProvider);
  final aiAlerts = ref.watch(aiAlertsProvider);

  // Combine triggered price alerts and read AI alerts as history
  final history = <Map<String, dynamic>>[];

  for (final alert in priceAlerts.triggeredAlerts) {
    history.add({
      'type': 'price',
      'id': alert.id,
      'symbol': alert.symbol,
      'message': alert.message ?? 'Price alert triggered',
      'timestamp': alert.triggeredAt,
      'severity': 'info',
    });
  }

  for (final alert in aiAlerts.alerts.where((a) => a.isRead)) {
    history.add({
      'type': 'ai',
      'id': alert.id,
      'message': alert.message,
      'timestamp': alert.createdAt,
      'severity': alert.severity.name,
    });
  }

  // Sort by timestamp descending
  history.sort((a, b) =>
      (b['timestamp'] as DateTime).compareTo(a['timestamp'] as DateTime));

  return history;
});

/// Provider for alert acknowledger
final alertAcknowledgerProvider =
    StateNotifierProvider<AlertAcknowledgerNotifier, bool>((ref) {
  return AlertAcknowledgerNotifier(ref);
});

class AlertAcknowledgerNotifier extends StateNotifier<bool> {
  AlertAcknowledgerNotifier(this.ref) : super(false);

  final Ref ref;

  Future<void> acknowledgeAlert(String alertId, String type) async {
    state = true;
    try {
      if (type == 'ai') {
        await ref.read(aiAlertsProvider.notifier).markAsRead(alertId);
      }
      // For price alerts, you might want to implement acknowledgment logic
    } finally {
      state = false;
    }
  }
}

/// Provider for alert dismisser
final alertDismisserProvider =
    StateNotifierProvider<AlertDismisserNotifier, bool>((ref) {
  return AlertDismisserNotifier(ref);
});

class AlertDismisserNotifier extends StateNotifier<bool> {
  AlertDismisserNotifier(this.ref) : super(false);

  final Ref ref;

  Future<void> dismissAlert(String alertId, String type) async {
    state = true;
    try {
      if (type == 'price') {
        await ref.read(priceAlertsProvider.notifier).deleteAlert(alertId);
      } else if (type == 'ai') {
        await ref.read(aiAlertsProvider.notifier).markAsRead(alertId);
      }
    } finally {
      state = false;
    }
  }
}

/// Provider for alert tester
final alertTesterProvider =
    StateNotifierProvider<AlertTesterNotifier, Map<String, dynamic>>((ref) {
  return AlertTesterNotifier();
});

class AlertTesterNotifier extends StateNotifier<Map<String, dynamic>> {
  AlertTesterNotifier()
      : super({'isLoading': false, 'result': null, 'error': null});

  Future<void> testAlert(Map<String, dynamic> alertConfig) async {
    state = {'isLoading': true, 'result': null, 'error': null};

    try {
      // Simulate alert testing
      await Future.delayed(const Duration(seconds: 2));

      // Mock test result
      final result = {
        'success': true,
        'message': 'Alert configuration is valid',
        'estimatedTriggerTime': DateTime.now().add(const Duration(minutes: 5)),
      };

      state = {'isLoading': false, 'result': result, 'error': null};
    } catch (e) {
      state = {'isLoading': false, 'result': null, 'error': e.toString()};
    }
  }

  Future<void> testConfig(Map<String, dynamic> config) async {
    await testAlert(config);
  }

  void clearResult() {
    state = {'isLoading': false, 'result': null, 'error': null};
  }
}
