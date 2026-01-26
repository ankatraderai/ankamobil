/// Trailing Stop Template Model
///
/// Simplified model for trailing stop templates management
/// Note: More comprehensive stop-loss models are available in stop_loss_order.dart
library;

/// Trailing stop template for quick application to positions
class TrailingStopTemplate {
  /// Unique identifier
  final String id;

  /// Template name
  final String name;

  /// Trail amount (percentage or fixed value depending on type)
  final double trailAmount;

  /// Trail type (percentage or fixed)
  final TrailType trailType;

  /// Optional description
  final String? description;

  /// When template was created
  final DateTime createdAt;

  /// Last time template was used
  final DateTime? lastUsed;

  /// Number of times template has been used
  final int? usageCount;

  /// Whether this is a built-in template
  final bool isBuiltIn;

  /// Additional parameters
  final Map<String, dynamic>? parameters;

  const TrailingStopTemplate({
    required this.id,
    required this.name,
    required this.trailAmount,
    required this.trailType,
    this.description,
    required this.createdAt,
    this.lastUsed,
    this.usageCount,
    this.isBuiltIn = false,
    this.parameters,
  });

  /// Check if template has been used recently (within 7 days)
  bool get isRecentlyUsed {
    if (lastUsed == null) return false;
    return DateTime.now().difference(lastUsed!).inDays < 7;
  }

  /// Check if template is frequently used (> 10 times)
  bool get isFrequentlyUsed => usageCount != null && usageCount! > 10;

  /// Get trail amount as percentage string
  String get trailAmountDisplay {
    if (trailType == TrailType.percentage) {
      return '${trailAmount.toStringAsFixed(2)}%';
    }
    return trailAmount.toStringAsFixed(2);
  }

  factory TrailingStopTemplate.fromJson(Map<String, dynamic> json) {
    return TrailingStopTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      trailAmount: (json['trail_amount'] as num).toDouble(),
      trailType: TrailType.fromString(json['trail_type'] as String),
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastUsed: json['last_used'] != null
          ? DateTime.parse(json['last_used'] as String)
          : null,
      usageCount: json['usage_count'] as int?,
      isBuiltIn: json['is_built_in'] as bool? ?? false,
      parameters: json['parameters'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'trail_amount': trailAmount,
      'trail_type': trailType.value,
      if (description != null) 'description': description,
      'created_at': createdAt.toIso8601String(),
      if (lastUsed != null) 'last_used': lastUsed!.toIso8601String(),
      if (usageCount != null) 'usage_count': usageCount,
      'is_built_in': isBuiltIn,
      if (parameters != null) 'parameters': parameters,
    };
  }

  TrailingStopTemplate copyWith({
    String? id,
    String? name,
    double? trailAmount,
    TrailType? trailType,
    String? description,
    DateTime? createdAt,
    DateTime? lastUsed,
    int? usageCount,
    bool? isBuiltIn,
    Map<String, dynamic>? parameters,
  }) {
    return TrailingStopTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      trailAmount: trailAmount ?? this.trailAmount,
      trailType: trailType ?? this.trailType,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      lastUsed: lastUsed ?? this.lastUsed,
      usageCount: usageCount ?? this.usageCount,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      parameters: parameters ?? this.parameters,
    );
  }

  /// Built-in templates for common use cases
  static List<TrailingStopTemplate> get builtInTemplates => [
        TrailingStopTemplate(
          id: 'conservative_2pct',
          name: 'Conservative 2%',
          trailAmount: 2.0,
          trailType: TrailType.percentage,
          description: 'Conservative trailing stop at 2% below peak',
          createdAt: DateTime.now(),
          isBuiltIn: true,
        ),
        TrailingStopTemplate(
          id: 'moderate_1pct',
          name: 'Moderate 1%',
          trailAmount: 1.0,
          trailType: TrailType.percentage,
          description: 'Moderate trailing stop at 1% below peak',
          createdAt: DateTime.now(),
          isBuiltIn: true,
        ),
        TrailingStopTemplate(
          id: 'aggressive_05pct',
          name: 'Aggressive 0.5%',
          trailAmount: 0.5,
          trailType: TrailType.percentage,
          description: 'Aggressive trailing stop at 0.5% below peak',
          createdAt: DateTime.now(),
          isBuiltIn: true,
        ),
        TrailingStopTemplate(
          id: 'scalping_03pct',
          name: 'Scalping 0.3%',
          trailAmount: 0.3,
          trailType: TrailType.percentage,
          description: 'Tight trailing stop for scalping at 0.3%',
          createdAt: DateTime.now(),
          isBuiltIn: true,
        ),
      ];

  @override
  String toString() {
    return 'TrailingStopTemplate('
        'name: $name, '
        'trailAmount: $trailAmountDisplay, '
        'type: ${trailType.displayName}'
        ')';
  }
}

/// Trail type enum
enum TrailType {
  percentage('percentage', 'Percentage', 'Trail by percentage'),
  fixed('fixed', 'Fixed', 'Trail by fixed amount');

  const TrailType(this.value, this.displayName, this.description);

  final String value;
  final String displayName;
  final String description;

  static TrailType fromString(String value) {
    return TrailType.values.firstWhere(
      (type) => type.value == value.toLowerCase(),
      orElse: () => TrailType.percentage,
    );
  }
}

/// Trailing stop status for active positions
class TrailingStopStatus {
  /// Position or order ID
  final String positionId;

  /// Trading pair symbol
  final String symbol;

  /// Current price
  final double currentPrice;

  /// Current trigger price (trailing stop level)
  final double triggerPrice;

  /// Peak price reached since activation
  final double peakPrice;

  /// Trail amount
  final double trailAmount;

  /// Trail type
  final TrailType trailType;

  /// Status of the trailing stop
  final TrailingStopState state;

  /// When trailing stop was activated
  final DateTime activatedAt;

  /// Last update timestamp
  final DateTime lastUpdated;

  /// Template ID if created from template
  final String? templateId;

  const TrailingStopStatus({
    required this.positionId,
    required this.symbol,
    required this.currentPrice,
    required this.triggerPrice,
    required this.peakPrice,
    required this.trailAmount,
    required this.trailType,
    required this.state,
    required this.activatedAt,
    required this.lastUpdated,
    this.templateId,
  });

  /// Distance from current price to trigger price
  double get distanceToTrigger => currentPrice - triggerPrice;

  /// Distance as percentage
  double get distanceToTriggerPercent =>
      (distanceToTrigger / currentPrice) * 100;

  /// Check if close to trigger (within 0.5%)
  bool get isCloseToTrigger => distanceToTriggerPercent < 0.5;

  /// Check if very close to trigger (within 0.2%)
  bool get isVeryCloseToTrigger => distanceToTriggerPercent < 0.2;

  factory TrailingStopStatus.fromJson(Map<String, dynamic> json) {
    return TrailingStopStatus(
      positionId: json['position_id'] as String,
      symbol: json['symbol'] as String,
      currentPrice: (json['current_price'] as num).toDouble(),
      triggerPrice: (json['trigger_price'] as num).toDouble(),
      peakPrice: (json['peak_price'] as num).toDouble(),
      trailAmount: (json['trail_amount'] as num).toDouble(),
      trailType: TrailType.fromString(json['trail_type'] as String),
      state: TrailingStopState.fromString(json['state'] as String),
      activatedAt: DateTime.parse(json['activated_at'] as String),
      lastUpdated: DateTime.parse(json['last_updated'] as String),
      templateId: json['template_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'position_id': positionId,
      'symbol': symbol,
      'current_price': currentPrice,
      'trigger_price': triggerPrice,
      'peak_price': peakPrice,
      'trail_amount': trailAmount,
      'trail_type': trailType.value,
      'state': state.value,
      'activated_at': activatedAt.toIso8601String(),
      'last_updated': lastUpdated.toIso8601String(),
      if (templateId != null) 'template_id': templateId,
    };
  }

  @override
  String toString() {
    return 'TrailingStopStatus('
        'symbol: $symbol, '
        'current: $currentPrice, '
        'trigger: $triggerPrice, '
        'state: ${state.displayName}'
        ')';
  }
}

/// Trailing stop state enum
enum TrailingStopState {
  active('active', 'Active', 'Trailing stop is active'),
  triggered('triggered', 'Triggered', 'Stop has been triggered'),
  cancelled('cancelled', 'Cancelled', 'Stop was cancelled'),
  expired('expired', 'Expired', 'Stop has expired');

  const TrailingStopState(this.value, this.displayName, this.description);

  final String value;
  final String displayName;
  final String description;

  static TrailingStopState fromString(String value) {
    return TrailingStopState.values.firstWhere(
      (state) => state.value == value.toLowerCase(),
      orElse: () => TrailingStopState.active,
    );
  }

  /// Color for UI display (as hex value)
  int get colorValue {
    switch (this) {
      case TrailingStopState.active:
        return 0xFF4CAF50; // Green
      case TrailingStopState.triggered:
        return 0xFFFF9800; // Orange
      case TrailingStopState.cancelled:
        return 0xFF9E9E9E; // Grey
      case TrailingStopState.expired:
        return 0xFF795548; // Brown
    }
  }
}
