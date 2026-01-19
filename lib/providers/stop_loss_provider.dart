import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stop_loss_order.dart';
import '../services/stop_loss_service.dart';
import '../providers/services_provider.dart';

/// State for stop-loss management
class StopLossState {
  final List<AdvancedStopLossOrder> orders;
  final List<StopLossTemplate> templates;
  final bool isLoading;
  final String? error;
  final DateTime? lastUpdated;

  const StopLossState({
    this.orders = const [],
    this.templates = const [],
    this.isLoading = false,
    this.error,
    this.lastUpdated,
  });

  StopLossState copyWith({
    List<AdvancedStopLossOrder>? orders,
    List<StopLossTemplate>? templates,
    bool? isLoading,
    String? error,
    DateTime? lastUpdated,
  }) {
    return StopLossState(
      orders: orders ?? this.orders,
      templates: templates ?? this.templates,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Active stop-loss orders
  List<AdvancedStopLossOrder> get activeOrders {
    return orders.where((o) => o.status == StopLossStatus.pending).toList();
  }

  /// Triggered stop-loss orders
  List<AdvancedStopLossOrder> get triggeredOrders {
    return orders.where((o) => o.status == StopLossStatus.triggered).toList();
  }

  /// Executed stop-loss orders
  List<AdvancedStopLossOrder> get executedOrders {
    return orders.where((o) => o.status == StopLossStatus.executed).toList();
  }

  /// Cancelled stop-loss orders
  List<AdvancedStopLossOrder> get cancelledOrders {
    return orders.where((o) => o.status == StopLossStatus.cancelled).toList();
  }

  /// Trailing stop-loss orders
  List<AdvancedStopLossOrder> get trailingOrders {
    return orders.where((o) => o.isTrailing).toList();
  }

  /// Orders by symbol
  Map<String, List<AdvancedStopLossOrder>> get ordersBySymbol {
    final Map<String, List<AdvancedStopLossOrder>> result = {};
    for (final order in orders) {
      result.putIfAbsent(order.symbol, () => []).add(order);
    }
    return result;
  }

  /// Built-in templates
  List<StopLossTemplate> get builtInTemplates {
    return templates.where((t) => t.isBuiltIn).toList();
  }

  /// Custom templates
  List<StopLossTemplate> get customTemplates {
    return templates.where((t) => !t.isBuiltIn).toList();
  }
}

/// Notifier for stop-loss state management
class StopLossNotifier extends StateNotifier<StopLossState> {
  final StopLossService _stopLossService;

  StopLossNotifier(this._stopLossService) : super(const StopLossState());

  /// Loads all stop-loss orders
  Future<void> loadStopLossOrders({
    String? symbol,
    String? side,
    StopLossStatus? status,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final orders = await _stopLossService.getStopLossOrders(
        symbol: symbol,
        side: side,
        status: status,
        exchange: exchange,
      );

      state = state.copyWith(
        orders: orders,
        isLoading: false,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Loads stop-loss templates
  Future<void> loadStopLossTemplates() async {
    try {
      final templates = await _stopLossService.getStopLossTemplates();
      state = state.copyWith(templates: templates);
    } catch (e) {
      // If backend doesn't support templates, use built-in ones
      state = state.copyWith(templates: StopLossTemplate.builtInTemplates);
    }
  }

  /// Creates a new stop-loss order
  Future<bool> createStopLossOrder({
    required String symbol,
    required String side,
    required StopLossType type,
    required double triggerPrice,
    double? trailingDistance,
    double? trailingPercent,
    StopLossCondition condition = StopLossCondition.markPrice,
    Map<String, dynamic>? metadata,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _stopLossService.createStopLossOrder(
        symbol: symbol,
        side: side,
        type: type,
        triggerPrice: triggerPrice,
        trailingDistance: trailingDistance,
        trailingPercent: trailingPercent,
        condition: condition,
        metadata: metadata,
        exchange: exchange,
      );

      if (response.success) {
        // Reload orders to get updated data
        await loadStopLossOrders(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Creates stop-loss order from template
  Future<bool> createFromTemplate({
    required String templateId,
    required String symbol,
    required String side,
    required double entryPrice,
    Map<String, dynamic>? overrides,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _stopLossService.createFromTemplate(
        templateId: templateId,
        symbol: symbol,
        side: side,
        entryPrice: entryPrice,
        overrides: overrides,
        exchange: exchange,
      );

      if (response.success) {
        await loadStopLossOrders(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Updates an existing stop-loss order
  Future<bool> updateStopLossOrder({
    required String orderId,
    double? newTriggerPrice,
    double? newTrailingDistance,
    double? newTrailingPercent,
    bool? isActive,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _stopLossService.updateStopLossOrder(
        orderId: orderId,
        newTriggerPrice: newTriggerPrice,
        newTrailingDistance: newTrailingDistance,
        newTrailingPercent: newTrailingPercent,
        isActive: isActive,
        exchange: exchange,
      );

      if (response.success) {
        await loadStopLossOrders(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Cancels a stop-loss order
  Future<bool> cancelStopLossOrder({
    required String orderId,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _stopLossService.cancelStopLossOrder(
        orderId: orderId,
        exchange: exchange,
      );

      if (response.success) {
        await loadStopLossOrders(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Creates a custom stop-loss template
  Future<bool> createStopLossTemplate({
    required String name,
    required String description,
    required StopLossType type,
    double? defaultTrailingPercent,
    double? defaultTrailingDistance,
    StopLossCondition defaultCondition = StopLossCondition.markPrice,
    Map<String, dynamic>? parameters,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final template = await _stopLossService.createStopLossTemplate(
        name: name,
        description: description,
        type: type,
        defaultTrailingPercent: defaultTrailingPercent,
        defaultTrailingDistance: defaultTrailingDistance,
        defaultCondition: defaultCondition,
        parameters: parameters,
      );

      // Add the new template to the current list
      final updatedTemplates = [...state.templates, template];
      state = state.copyWith(
        templates: updatedTemplates,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Cancels all stop-loss orders for a symbol
  Future<bool> cancelAllStopLossOrders({
    String? symbol,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final results = await _stopLossService.cancelAllStopLossOrders(
        symbol: symbol,
        exchange: exchange,
      );

      // Check if any operations succeeded
      final hasSuccesses = results.any((r) => r.success);

      if (hasSuccesses) {
        await loadStopLossOrders(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to cancel all orders',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Updates trailing distance for all trailing stops
  Future<bool> updateAllTrailingStops({
    required double newTrailingPercent,
    String? symbol,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final results = await _stopLossService.updateAllTrailingStops(
        newTrailingPercent: newTrailingPercent,
        symbol: symbol,
        exchange: exchange,
      );

      if (results.isNotEmpty) {
        await loadStopLossOrders(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'No trailing stops to update',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Refreshes stop-loss data
  Future<void> refresh({String exchange = 'kucoin'}) async {
    await Future.wait([
      loadStopLossOrders(exchange: exchange),
      loadStopLossTemplates(),
    ]);
  }

  /// Clears any error state
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for stop-loss service
final stopLossServiceProvider = Provider<StopLossService>((ref) {
  final dio = ref.watch(dioProvider);
  return StopLossService(dio);
});

/// Provider for stop-loss state
final stopLossProvider =
    StateNotifierProvider<StopLossNotifier, StopLossState>((ref) {
  final service = ref.watch(stopLossServiceProvider);
  return StopLossNotifier(service);
});

/// Provider for stop-loss analytics
final stopLossAnalyticsProvider =
    FutureProvider.family<StopLossAnalytics, String?>((ref, symbol) async {
  final service = ref.watch(stopLossServiceProvider);
  return service.getStopLossAnalytics(symbol: symbol);
});

/// Provider for optimal stop-loss calculation
final optimalStopLossProvider =
    FutureProvider.family<double, Map<String, dynamic>>((ref, params) async {
  final service = ref.watch(stopLossServiceProvider);
  return service.calculateOptimalStopLoss(
    symbol: params['symbol'] as String,
    side: params['side'] as String,
    entryPrice: params['entryPrice'] as double,
    riskPercent: params['riskPercent'] as double,
    type: params['type'] as StopLossType? ?? StopLossType.percentage,
  );
});
