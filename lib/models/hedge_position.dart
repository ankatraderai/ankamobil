/// Represents a hedge position that can contain both LONG and SHORT positions
/// for the same symbol, allowing for advanced hedging strategies.
class HedgePosition {
  final String symbol;
  final HedgePositionSide? longPosition;
  final HedgePositionSide? shortPosition;
  final DateTime createdAt;
  final DateTime updatedAt;
  final HedgeStrategy strategy;
  final double targetHedgeRatio;
  final double currentHedgeRatio;
  final bool isActive;

  const HedgePosition({
    required this.symbol,
    this.longPosition,
    this.shortPosition,
    required this.createdAt,
    required this.updatedAt,
    required this.strategy,
    required this.targetHedgeRatio,
    required this.currentHedgeRatio,
    required this.isActive,
  });

  factory HedgePosition.fromJson(Map<String, dynamic> json) {
    return HedgePosition(
      symbol: json['symbol'] as String,
      longPosition: json['long_position'] != null
          ? HedgePositionSide.fromJson(
              json['long_position'] as Map<String, dynamic>)
          : null,
      shortPosition: json['short_position'] != null
          ? HedgePositionSide.fromJson(
              json['short_position'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      strategy: HedgeStrategy.fromString(json['strategy'] as String),
      targetHedgeRatio: (json['target_hedge_ratio'] as num).toDouble(),
      currentHedgeRatio: (json['current_hedge_ratio'] as num).toDouble(),
      isActive: json['is_active'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'long_position': longPosition?.toJson(),
      'short_position': shortPosition?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'strategy': strategy.value,
      'target_hedge_ratio': targetHedgeRatio,
      'current_hedge_ratio': currentHedgeRatio,
      'is_active': isActive,
    };
  }

  /// Whether this hedge position has both long and short positions
  bool get isFullyHedged => longPosition != null && shortPosition != null;

  /// Whether this hedge position has only one side
  bool get isPartiallyHedged =>
      (longPosition != null) != (shortPosition != null);

  /// Total unrealized PnL from both positions
  double get totalUnrealizedPnl {
    final longPnl = longPosition?.unrealizedPnl ?? 0.0;
    final shortPnl = shortPosition?.unrealizedPnl ?? 0.0;
    return longPnl + shortPnl;
  }

  /// Total realized PnL from both positions
  double get totalRealizedPnl {
    final longPnl = longPosition?.realizedPnl ?? 0.0;
    final shortPnl = shortPosition?.realizedPnl ?? 0.0;
    return longPnl + shortPnl;
  }

  /// Total PnL (realized + unrealized)
  double get totalPnl => totalUnrealizedPnl + totalRealizedPnl;

  /// Total margin used by both positions
  double get totalMargin {
    final longMargin = longPosition?.margin ?? 0.0;
    final shortMargin = shortPosition?.margin ?? 0.0;
    return longMargin + shortMargin;
  }

  /// Whether the hedge ratio is within acceptable range
  bool get isHedgeRatioOptimal {
    final difference = (currentHedgeRatio - targetHedgeRatio).abs();
    return difference <= 0.1; // 10% tolerance
  }

  /// Risk level based on hedge effectiveness
  HedgeRiskLevel get riskLevel {
    if (!isActive) return HedgeRiskLevel.inactive;
    if (!isFullyHedged) return HedgeRiskLevel.high;
    if (!isHedgeRatioOptimal) return HedgeRiskLevel.medium;
    return HedgeRiskLevel.low;
  }

  /// Creates a copy with updated values
  HedgePosition copyWith({
    String? symbol,
    HedgePositionSide? longPosition,
    HedgePositionSide? shortPosition,
    DateTime? createdAt,
    DateTime? updatedAt,
    HedgeStrategy? strategy,
    double? targetHedgeRatio,
    double? currentHedgeRatio,
    bool? isActive,
  }) {
    return HedgePosition(
      symbol: symbol ?? this.symbol,
      longPosition: longPosition ?? this.longPosition,
      shortPosition: shortPosition ?? this.shortPosition,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      strategy: strategy ?? this.strategy,
      targetHedgeRatio: targetHedgeRatio ?? this.targetHedgeRatio,
      currentHedgeRatio: currentHedgeRatio ?? this.currentHedgeRatio,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Represents one side of a hedge position (either LONG or SHORT)
class HedgePositionSide {
  final String side; // 'long' or 'short'
  final double size;
  final double entryPrice;
  final double currentPrice;
  final double unrealizedPnl;
  final double realizedPnl;
  final int leverage;
  final double margin;
  final String marginMode;
  final double liquidationPrice;
  final double pnlPercent;
  final DateTime entryTime;
  final StopLossOrder? stopLoss;
  final TakeProfitOrder? takeProfit;

  const HedgePositionSide({
    required this.side,
    required this.size,
    required this.entryPrice,
    required this.currentPrice,
    required this.unrealizedPnl,
    required this.realizedPnl,
    required this.leverage,
    required this.margin,
    required this.marginMode,
    required this.liquidationPrice,
    required this.pnlPercent,
    required this.entryTime,
    this.stopLoss,
    this.takeProfit,
  });

  factory HedgePositionSide.fromJson(Map<String, dynamic> json) {
    return HedgePositionSide(
      side: json['side'] as String,
      size: (json['size'] as num).toDouble(),
      entryPrice: (json['entry_price'] as num).toDouble(),
      currentPrice: (json['current_price'] as num).toDouble(),
      unrealizedPnl: (json['unrealized_pnl'] as num).toDouble(),
      realizedPnl: (json['realized_pnl'] as num?)?.toDouble() ?? 0.0,
      leverage: json['leverage'] as int,
      margin: (json['margin'] as num).toDouble(),
      marginMode: json['margin_mode'] as String,
      liquidationPrice: (json['liquidation_price'] as num).toDouble(),
      pnlPercent: (json['pnl_percent'] as num).toDouble(),
      entryTime: DateTime.parse(json['entry_time'] as String),
      stopLoss: json['stop_loss'] != null
          ? StopLossOrder.fromJson(json['stop_loss'] as Map<String, dynamic>)
          : null,
      takeProfit: json['take_profit'] != null
          ? TakeProfitOrder.fromJson(
              json['take_profit'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'side': side,
      'size': size,
      'entry_price': entryPrice,
      'current_price': currentPrice,
      'unrealized_pnl': unrealizedPnl,
      'realized_pnl': realizedPnl,
      'leverage': leverage,
      'margin': margin,
      'margin_mode': marginMode,
      'liquidation_price': liquidationPrice,
      'pnl_percent': pnlPercent,
      'entry_time': entryTime.toIso8601String(),
      if (stopLoss != null) 'stop_loss': stopLoss!.toJson(),
      if (takeProfit != null) 'take_profit': takeProfit!.toJson(),
    };
  }

  bool get isLong => side.toLowerCase() == 'long';
  bool get isShort => side.toLowerCase() == 'short';
  bool get isProfit => unrealizedPnl > 0;
  bool get isLoss => unrealizedPnl < 0;
  bool get hasStopLoss => stopLoss != null;
  bool get hasTakeProfit => takeProfit != null;
}

/// Stop-loss order configuration
class StopLossOrder {
  final double triggerPrice;
  final StopLossType type;
  final double? trailingDistance;
  final bool isActive;
  final DateTime createdAt;

  const StopLossOrder({
    required this.triggerPrice,
    required this.type,
    this.trailingDistance,
    required this.isActive,
    required this.createdAt,
  });

  factory StopLossOrder.fromJson(Map<String, dynamic> json) {
    return StopLossOrder(
      triggerPrice: (json['trigger_price'] as num).toDouble(),
      type: StopLossType.fromString(json['type'] as String),
      trailingDistance: (json['trailing_distance'] as num?)?.toDouble(),
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trigger_price': triggerPrice,
      'type': type.value,
      'trailing_distance': trailingDistance,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// Take-profit order configuration
class TakeProfitOrder {
  final double targetPrice;
  final double? partialClosePercent;
  final bool isActive;
  final DateTime createdAt;

  const TakeProfitOrder({
    required this.targetPrice,
    this.partialClosePercent,
    required this.isActive,
    required this.createdAt,
  });

  factory TakeProfitOrder.fromJson(Map<String, dynamic> json) {
    return TakeProfitOrder(
      targetPrice: (json['target_price'] as num).toDouble(),
      partialClosePercent: (json['partial_close_percent'] as num?)?.toDouble(),
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'target_price': targetPrice,
      'partial_close_percent': partialClosePercent,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// Hedge strategy types
enum HedgeStrategy {
  deltaNeutral('delta_neutral', 'Delta Neutral'),
  pairTrading('pair_trading', 'Pair Trading'),
  longShortEquity('long_short_equity', 'Long/Short Equity'),
  marketNeutral('market_neutral', 'Market Neutral'),
  arbitrage('arbitrage', 'Arbitrage'),
  custom('custom', 'Custom');

  const HedgeStrategy(this.value, this.displayName);

  final String value;
  final String displayName;

  static HedgeStrategy fromString(String value) {
    return HedgeStrategy.values.firstWhere(
      (strategy) => strategy.value == value.toLowerCase(),
      orElse: () => HedgeStrategy.custom,
    );
  }
}

/// Stop-loss order types
enum StopLossType {
  fixed('fixed', 'Fixed Price'),
  trailing('trailing', 'Trailing Stop'),
  percentage('percentage', 'Percentage Based');

  const StopLossType(this.value, this.displayName);

  final String value;
  final String displayName;

  static StopLossType fromString(String value) {
    return StopLossType.values.firstWhere(
      (type) => type.value == value.toLowerCase(),
      orElse: () => StopLossType.fixed,
    );
  }
}

/// Risk levels for hedge positions
enum HedgeRiskLevel {
  low('low', 'Low Risk', 0xFF4CAF50),
  medium('medium', 'Medium Risk', 0xFFFF9800),
  high('high', 'High Risk', 0xFFF44336),
  inactive('inactive', 'Inactive', 0xFF9E9E9E);

  const HedgeRiskLevel(this.value, this.displayName, this.colorValue);

  final String value;
  final String displayName;
  final int colorValue;
}

/// Response from hedge position operations
class HedgePositionResponse {
  final bool success;
  final String message;
  final HedgePosition? position;
  final Map<String, dynamic>? details;

  const HedgePositionResponse({
    required this.success,
    required this.message,
    this.position,
    this.details,
  });

  factory HedgePositionResponse.fromJson(Map<String, dynamic> json) {
    return HedgePositionResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      position: json['position'] != null
          ? HedgePosition.fromJson(json['position'] as Map<String, dynamic>)
          : null,
      details: json['details'] as Map<String, dynamic>?,
    );
  }
}
