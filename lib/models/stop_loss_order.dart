/// Advanced stop-loss order management models
///
/// Provides comprehensive stop-loss functionality including:
/// - Fixed, trailing, and percentage-based stop-losses
/// - Advanced order templates and presets
/// - Risk management integration
/// - Real-time monitoring and alerts
library;

/// Advanced stop-loss order with comprehensive configuration
class AdvancedStopLossOrder {
  final String id;
  final String symbol;
  final String side; // 'long' or 'short'
  final StopLossType type;
  final double triggerPrice;
  final double? trailingDistance;
  final double? trailingPercent;
  final StopLossCondition condition;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? triggeredAt;
  final DateTime? executedAt;
  final StopLossStatus status;
  final double? executionPrice;
  final String? executionOrderId;
  final Map<String, dynamic>? metadata;

  const AdvancedStopLossOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.type,
    required this.triggerPrice,
    this.trailingDistance,
    this.trailingPercent,
    required this.condition,
    required this.isActive,
    required this.createdAt,
    this.triggeredAt,
    this.executedAt,
    required this.status,
    this.executionPrice,
    this.executionOrderId,
    this.metadata,
  });

  factory AdvancedStopLossOrder.fromJson(Map<String, dynamic> json) {
    return AdvancedStopLossOrder(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: json['side'] as String,
      type: StopLossType.fromString(json['type'] as String),
      triggerPrice: (json['trigger_price'] as num).toDouble(),
      trailingDistance: (json['trailing_distance'] as num?)?.toDouble(),
      trailingPercent: (json['trailing_percent'] as num?)?.toDouble(),
      condition: StopLossCondition.fromString(json['condition'] as String),
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      triggeredAt: json['triggered_at'] != null
          ? DateTime.parse(json['triggered_at'] as String)
          : null,
      executedAt: json['executed_at'] != null
          ? DateTime.parse(json['executed_at'] as String)
          : null,
      status: StopLossStatus.fromString(json['status'] as String),
      executionPrice: (json['execution_price'] as num?)?.toDouble(),
      executionOrderId: json['execution_order_id'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'side': side,
      'type': type.value,
      'trigger_price': triggerPrice,
      'trailing_distance': trailingDistance,
      'trailing_percent': trailingPercent,
      'condition': condition.value,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'triggered_at': triggeredAt?.toIso8601String(),
      'executed_at': executedAt?.toIso8601String(),
      'status': status.value,
      'execution_price': executionPrice,
      'execution_order_id': executionOrderId,
      'metadata': metadata,
    };
  }

  /// Whether this is a trailing stop-loss
  bool get isTrailing => type == StopLossType.trailing;

  /// Whether this stop-loss has been triggered
  bool get isTriggered =>
      status == StopLossStatus.triggered || status == StopLossStatus.executed;

  /// Whether this stop-loss has been executed
  bool get isExecuted => status == StopLossStatus.executed;

  /// Whether this stop-loss is pending execution
  bool get isPending => status == StopLossStatus.pending;

  /// Whether this stop-loss has been cancelled
  bool get isCancelled => status == StopLossStatus.cancelled;

  /// Time since creation
  Duration get age => DateTime.now().difference(createdAt);

  /// Creates a copy with updated values
  AdvancedStopLossOrder copyWith({
    String? id,
    String? symbol,
    String? side,
    StopLossType? type,
    double? triggerPrice,
    double? trailingDistance,
    double? trailingPercent,
    StopLossCondition? condition,
    bool? isActive,
    DateTime? createdAt,
    DateTime? triggeredAt,
    DateTime? executedAt,
    StopLossStatus? status,
    double? executionPrice,
    String? executionOrderId,
    Map<String, dynamic>? metadata,
  }) {
    return AdvancedStopLossOrder(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      side: side ?? this.side,
      type: type ?? this.type,
      triggerPrice: triggerPrice ?? this.triggerPrice,
      trailingDistance: trailingDistance ?? this.trailingDistance,
      trailingPercent: trailingPercent ?? this.trailingPercent,
      condition: condition ?? this.condition,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      triggeredAt: triggeredAt ?? this.triggeredAt,
      executedAt: executedAt ?? this.executedAt,
      status: status ?? this.status,
      executionPrice: executionPrice ?? this.executionPrice,
      executionOrderId: executionOrderId ?? this.executionOrderId,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// Stop-loss order types with advanced configurations
enum StopLossType {
  fixed('fixed', 'Fixed Price', 'Stop at exact price'),
  trailing('trailing', 'Trailing Stop', 'Follow price with distance'),
  percentage('percentage', 'Percentage Based', 'Stop at percentage loss'),
  atr('atr', 'ATR Based', 'Based on Average True Range'),
  volatility('volatility', 'Volatility Based', 'Based on price volatility'),
  timeBasedTrailing(
      'time_based_trailing', 'Time-Based Trailing', 'Trailing with time decay');

  const StopLossType(this.value, this.displayName, this.description);

  final String value;
  final String displayName;
  final String description;

  static StopLossType fromString(String value) {
    return StopLossType.values.firstWhere(
      (type) => type.value == value.toLowerCase(),
      orElse: () => StopLossType.fixed,
    );
  }
}

/// Stop-loss trigger conditions
enum StopLossCondition {
  markPrice('mark_price', 'Mark Price', 'Trigger on mark price'),
  lastPrice('last_price', 'Last Price', 'Trigger on last traded price'),
  indexPrice('index_price', 'Index Price', 'Trigger on index price'),
  bidAsk('bid_ask', 'Bid/Ask', 'Trigger on bid/ask spread');

  const StopLossCondition(this.value, this.displayName, this.description);

  final String value;
  final String displayName;
  final String description;

  static StopLossCondition fromString(String value) {
    return StopLossCondition.values.firstWhere(
      (condition) => condition.value == value.toLowerCase(),
      orElse: () => StopLossCondition.markPrice,
    );
  }
}

/// Stop-loss order status
enum StopLossStatus {
  pending('pending', 'Pending', 'Waiting for trigger'),
  triggered('triggered', 'Triggered', 'Condition met, executing'),
  executed('executed', 'Executed', 'Successfully executed'),
  cancelled('cancelled', 'Cancelled', 'Cancelled by user'),
  expired('expired', 'Expired', 'Expired without trigger'),
  failed('failed', 'Failed', 'Execution failed');

  const StopLossStatus(this.value, this.displayName, this.description);

  final String value;
  final String displayName;
  final String description;

  static StopLossStatus fromString(String value) {
    return StopLossStatus.values.firstWhere(
      (status) => status.value == value.toLowerCase(),
      orElse: () => StopLossStatus.pending,
    );
  }

  /// Color for UI display
  int get colorValue {
    switch (this) {
      case StopLossStatus.pending:
        return 0xFF2196F3; // Blue
      case StopLossStatus.triggered:
        return 0xFFFF9800; // Orange
      case StopLossStatus.executed:
        return 0xFF4CAF50; // Green
      case StopLossStatus.cancelled:
        return 0xFF9E9E9E; // Grey
      case StopLossStatus.expired:
        return 0xFF795548; // Brown
      case StopLossStatus.failed:
        return 0xFFF44336; // Red
    }
  }
}

/// Stop-loss template for quick setup
class StopLossTemplate {
  final String id;
  final String name;
  final String description;
  final StopLossType type;
  final double? defaultTrailingPercent;
  final double? defaultTrailingDistance;
  final StopLossCondition defaultCondition;
  final Map<String, dynamic> parameters;
  final bool isBuiltIn;

  const StopLossTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.defaultTrailingPercent,
    this.defaultTrailingDistance,
    required this.defaultCondition,
    required this.parameters,
    required this.isBuiltIn,
  });

  factory StopLossTemplate.fromJson(Map<String, dynamic> json) {
    return StopLossTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      type: StopLossType.fromString(json['type'] as String),
      defaultTrailingPercent:
          (json['default_trailing_percent'] as num?)?.toDouble(),
      defaultTrailingDistance:
          (json['default_trailing_distance'] as num?)?.toDouble(),
      defaultCondition:
          StopLossCondition.fromString(json['default_condition'] as String),
      parameters: json['parameters'] as Map<String, dynamic>,
      isBuiltIn: json['is_built_in'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.value,
      'default_trailing_percent': defaultTrailingPercent,
      'default_trailing_distance': defaultTrailingDistance,
      'default_condition': defaultCondition.value,
      'parameters': parameters,
      'is_built_in': isBuiltIn,
    };
  }

  /// Built-in templates for common strategies
  static List<StopLossTemplate> get builtInTemplates => [
        const StopLossTemplate(
          id: 'conservative_trailing',
          name: 'Conservative Trailing',
          description: '2% trailing stop for conservative risk management',
          type: StopLossType.trailing,
          defaultTrailingPercent: 2.0,
          defaultCondition: StopLossCondition.markPrice,
          parameters: {'risk_level': 'low'},
          isBuiltIn: true,
        ),
        const StopLossTemplate(
          id: 'aggressive_trailing',
          name: 'Aggressive Trailing',
          description: '0.5% trailing stop for active trading',
          type: StopLossType.trailing,
          defaultTrailingPercent: 0.5,
          defaultCondition: StopLossCondition.lastPrice,
          parameters: {'risk_level': 'high'},
          isBuiltIn: true,
        ),
        const StopLossTemplate(
          id: 'fixed_5_percent',
          name: 'Fixed 5% Loss',
          description: 'Fixed stop at 5% loss from entry',
          type: StopLossType.percentage,
          defaultCondition: StopLossCondition.markPrice,
          parameters: {'loss_percent': 5.0, 'risk_level': 'medium'},
          isBuiltIn: true,
        ),
        const StopLossTemplate(
          id: 'atr_based',
          name: 'ATR Based Stop',
          description: 'Stop based on Average True Range (2x ATR)',
          type: StopLossType.atr,
          defaultCondition: StopLossCondition.markPrice,
          parameters: {'atr_multiplier': 2.0, 'atr_period': 14},
          isBuiltIn: true,
        ),
      ];
}

/// Response from stop-loss operations
class StopLossResponse {
  final bool success;
  final String message;
  final AdvancedStopLossOrder? order;
  final Map<String, dynamic>? details;

  const StopLossResponse({
    required this.success,
    required this.message,
    this.order,
    this.details,
  });

  factory StopLossResponse.fromJson(Map<String, dynamic> json) {
    return StopLossResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      order: json['order'] != null
          ? AdvancedStopLossOrder.fromJson(
              json['order'] as Map<String, dynamic>)
          : null,
      details: json['details'] as Map<String, dynamic>?,
    );
  }
}

/// Stop-loss analytics and metrics
class StopLossAnalytics {
  final int totalOrders;
  final int activeOrders;
  final int executedOrders;
  final int cancelledOrders;
  final double successRate;
  final double averageSlippage;
  final Duration averageExecutionTime;
  final Map<StopLossType, int> ordersByType;
  final Map<String, double> performanceBySymbol;

  const StopLossAnalytics({
    required this.totalOrders,
    required this.activeOrders,
    required this.executedOrders,
    required this.cancelledOrders,
    required this.successRate,
    required this.averageSlippage,
    required this.averageExecutionTime,
    required this.ordersByType,
    required this.performanceBySymbol,
  });

  factory StopLossAnalytics.fromJson(Map<String, dynamic> json) {
    return StopLossAnalytics(
      totalOrders: json['total_orders'] as int,
      activeOrders: json['active_orders'] as int,
      executedOrders: json['executed_orders'] as int,
      cancelledOrders: json['cancelled_orders'] as int,
      successRate: (json['success_rate'] as num).toDouble(),
      averageSlippage: (json['average_slippage'] as num).toDouble(),
      averageExecutionTime:
          Duration(milliseconds: json['average_execution_time_ms'] as int),
      ordersByType: Map<StopLossType, int>.fromEntries(
        (json['orders_by_type'] as Map<String, dynamic>).entries.map(
              (e) => MapEntry(StopLossType.fromString(e.key), e.value as int),
            ),
      ),
      performanceBySymbol: Map<String, double>.fromEntries(
        (json['performance_by_symbol'] as Map<String, dynamic>).entries.map(
              (e) => MapEntry(e.key, (e.value as num).toDouble()),
            ),
      ),
    );
  }
}
