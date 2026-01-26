/// Pattern Detection Models
///
/// Models for technical pattern recognition, support/resistance levels,
/// and trading signals generation
library;

import '../utils/logging_service.dart';

/// Detected technical pattern on a chart
class PatternDetection {
  /// Type of pattern detected (e.g., 'head_and_shoulders', 'double_top')
  final String patternType;

  /// Confidence level (0.0 - 1.0)
  final double confidence;

  /// Timestamp when pattern was detected
  final DateTime detectedAt;

  /// Key points that form the pattern
  final List<PatternPoint> points;

  /// Human-readable description of the pattern
  final String? description;

  /// Trading signal associated with this pattern
  final TradingSignal? signal;

  /// Pattern completion percentage (0.0 - 1.0)
  final double? completionPercent;

  /// Expected target price if pattern completes
  final double? targetPrice;

  /// Invalidation price (pattern fails if price reaches this)
  final double? invalidationPrice;

  /// Timeframe where pattern was detected
  final String? timeframe;

  const PatternDetection({
    required this.patternType,
    required this.confidence,
    required this.detectedAt,
    required this.points,
    this.description,
    this.signal,
    this.completionPercent,
    this.targetPrice,
    this.invalidationPrice,
    this.timeframe,
  });

  /// Check if pattern has high confidence (> 0.7)
  bool get hasHighConfidence => confidence > 0.7;

  /// Check if pattern is complete
  bool get isComplete => completionPercent != null && completionPercent! >= 1.0;

  /// Check if pattern is bullish
  bool get isBullish => signal?.direction == SignalDirection.buy;

  /// Check if pattern is bearish
  bool get isBearish => signal?.direction == SignalDirection.sell;

  /// Get pattern category
  PatternCategory get category {
    final type = patternType.toLowerCase();
    if (type.contains('reversal') ||
        type.contains('head') ||
        type.contains('double')) {
      return PatternCategory.reversal;
    }
    if (type.contains('continuation') ||
        type.contains('flag') ||
        type.contains('pennant')) {
      return PatternCategory.continuation;
    }
    if (type.contains('triangle') || type.contains('wedge')) {
      return PatternCategory.consolidation;
    }
    return PatternCategory.other;
  }

  factory PatternDetection.fromJson(Map<String, dynamic> json) {
    return PatternDetection(
      patternType: json['pattern_type'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      detectedAt: DateTime.parse(json['detected_at'] as String),
      points: (json['points'] as List)
          .map((p) => PatternPoint.fromJson(p as Map<String, dynamic>))
          .toList(),
      description: json['description'] as String?,
      signal: json['signal'] != null
          ? TradingSignal.fromJson(json['signal'] as Map<String, dynamic>)
          : null,
      completionPercent: (json['completion_percent'] as num?)?.toDouble(),
      targetPrice: (json['target_price'] as num?)?.toDouble(),
      invalidationPrice: (json['invalidation_price'] as num?)?.toDouble(),
      timeframe: json['timeframe'] as String?,
    );
  }

  factory PatternDetection.fromJsonSafe(Map<String, dynamic> json) {
    try {
      if (json.isEmpty) {
        LoggingService.warning('PatternDetection: Received empty JSON');
        return PatternDetection.empty();
      }

      final pattern = PatternDetection(
        patternType: json['pattern_type'] as String? ?? 'unknown',
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
        detectedAt: json['detected_at'] != null
            ? DateTime.parse(json['detected_at'] as String)
            : DateTime.now(),
        points: (json['points'] as List?)
                ?.map((p) => PatternPoint.fromJson(p as Map<String, dynamic>))
                .toList() ??
            [],
        description: json['description'] as String?,
        signal: json['signal'] != null
            ? TradingSignal.fromJson(json['signal'] as Map<String, dynamic>)
            : null,
        completionPercent: (json['completion_percent'] as num?)?.toDouble(),
        targetPrice: (json['target_price'] as num?)?.toDouble(),
        invalidationPrice: (json['invalidation_price'] as num?)?.toDouble(),
        timeframe: json['timeframe'] as String?,
      );

      LoggingService.info('PatternDetection parsed: ${pattern.patternType}');
      return pattern;
    } catch (e) {
      LoggingService.error('Error parsing PatternDetection',
          error: e, context: {'rawJson': json});
      return PatternDetection.empty();
    }
  }

  factory PatternDetection.empty() {
    return PatternDetection(
      patternType: 'unknown',
      confidence: 0.0,
      detectedAt: DateTime.now(),
      points: [],
    );
  }

  bool get isEmpty => patternType == 'unknown' && points.isEmpty;

  Map<String, dynamic> toJson() {
    return {
      'pattern_type': patternType,
      'confidence': confidence,
      'detected_at': detectedAt.toIso8601String(),
      'points': points.map((p) => p.toJson()).toList(),
      if (description != null) 'description': description,
      if (signal != null) 'signal': signal!.toJson(),
      if (completionPercent != null) 'completion_percent': completionPercent,
      if (targetPrice != null) 'target_price': targetPrice,
      if (invalidationPrice != null) 'invalidation_price': invalidationPrice,
      if (timeframe != null) 'timeframe': timeframe,
    };
  }

  @override
  String toString() {
    return 'PatternDetection('
        'type: $patternType, '
        'confidence: ${(confidence * 100).toStringAsFixed(1)}%, '
        'points: ${points.length}'
        ')';
  }
}

/// A point that forms part of a pattern
class PatternPoint {
  /// Timestamp of this point
  final DateTime timestamp;

  /// Price at this point
  final double price;

  /// Role of this point in the pattern (e.g., 'head', 'shoulder', 'neckline')
  final String role;

  /// Volume at this point (optional)
  final double? volume;

  const PatternPoint({
    required this.timestamp,
    required this.price,
    required this.role,
    this.volume,
  });

  factory PatternPoint.fromJson(Map<String, dynamic> json) {
    return PatternPoint(
      timestamp: DateTime.parse(json['timestamp'] as String),
      price: (json['price'] as num).toDouble(),
      role: json['role'] as String,
      volume: (json['volume'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'price': price,
      'role': role,
      if (volume != null) 'volume': volume,
    };
  }
}

/// Support or resistance level
class SupportResistanceLevel {
  /// Price level
  final double price;

  /// Strength of the level (0.0 - 1.0)
  final double strength;

  /// Type of level (support or resistance)
  final LevelType type;

  /// Number of times price touched this level
  final int touches;

  /// Timestamp when level was identified
  final DateTime? identifiedAt;

  /// Timeframe where level is significant
  final String? timeframe;

  /// Whether level has been broken
  final bool? isBroken;

  const SupportResistanceLevel({
    required this.price,
    required this.strength,
    required this.type,
    required this.touches,
    this.identifiedAt,
    this.timeframe,
    this.isBroken,
  });

  /// Check if level is strong (strength > 0.7)
  bool get isStrong => strength > 0.7;

  /// Check if level is weak (strength < 0.3)
  bool get isWeak => strength < 0.3;

  /// Check if level has multiple touches (> 2)
  bool get hasMultipleTouches => touches > 2;

  factory SupportResistanceLevel.fromJson(Map<String, dynamic> json) {
    return SupportResistanceLevel(
      price: (json['price'] as num).toDouble(),
      strength: (json['strength'] as num).toDouble(),
      type: LevelType.fromString(json['type'] as String),
      touches: json['touches'] as int,
      identifiedAt: json['identified_at'] != null
          ? DateTime.parse(json['identified_at'] as String)
          : null,
      timeframe: json['timeframe'] as String?,
      isBroken: json['is_broken'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'price': price,
      'strength': strength,
      'type': type.value,
      'touches': touches,
      if (identifiedAt != null)
        'identified_at': identifiedAt!.toIso8601String(),
      if (timeframe != null) 'timeframe': timeframe,
      if (isBroken != null) 'is_broken': isBroken,
    };
  }

  @override
  String toString() {
    return 'SupportResistanceLevel('
        'price: $price, '
        'type: ${type.displayName}, '
        'strength: ${(strength * 100).toStringAsFixed(0)}%, '
        'touches: $touches'
        ')';
  }
}

/// Type of support/resistance level
enum LevelType {
  support('support', 'Support', 'Price floor'),
  resistance('resistance', 'Resistance', 'Price ceiling');

  const LevelType(this.value, this.displayName, this.description);

  final String value;
  final String displayName;
  final String description;

  static LevelType fromString(String value) {
    return LevelType.values.firstWhere(
      (type) => type.value == value.toLowerCase(),
      orElse: () => LevelType.support,
    );
  }

  /// Color for UI display (as hex value)
  int get colorValue {
    switch (this) {
      case LevelType.support:
        return 0xFF4CAF50; // Green
      case LevelType.resistance:
        return 0xFFF44336; // Red
    }
  }
}

/// Trading signal generated from patterns and levels
class TradingSignal {
  /// Unique identifier
  final String id;

  /// Trading pair symbol
  final String symbol;

  /// Signal direction (buy/sell)
  final SignalDirection direction;

  /// Signal strength (0.0 - 1.0)
  final double strength;

  /// Recommended entry price
  final double entryPrice;

  /// Stop loss price
  final double? stopLoss;

  /// Take profit targets
  final List<double>? takeProfitTargets;

  /// Timestamp when signal was generated
  final DateTime generatedAt;

  /// Timeframe for this signal
  final String timeframe;

  /// Reason/description for the signal
  final String? reason;

  /// Risk/reward ratio
  final double? riskRewardRatio;

  /// Expected duration of the trade
  final Duration? expectedDuration;

  /// Confidence level (0.0 - 1.0)
  final double? confidence;

  const TradingSignal({
    required this.id,
    required this.symbol,
    required this.direction,
    required this.strength,
    required this.entryPrice,
    this.stopLoss,
    this.takeProfitTargets,
    required this.generatedAt,
    required this.timeframe,
    this.reason,
    this.riskRewardRatio,
    this.expectedDuration,
    this.confidence,
  });

  /// Check if signal is strong (strength > 0.7)
  bool get isStrong => strength > 0.7;

  /// Check if signal is buy
  bool get isBuy => direction == SignalDirection.buy;

  /// Check if signal is sell
  bool get isSell => direction == SignalDirection.sell;

  /// Check if signal has good risk/reward (> 2.0)
  bool get hasGoodRiskReward =>
      riskRewardRatio != null && riskRewardRatio! > 2.0;

  /// Check if signal is weak (strength < 0.5)
  bool get isWeak => strength < 0.5;

  /// Check if signal has stop loss
  bool get hasStopLoss => stopLoss != null;

  /// Check if signal has take profit targets
  bool get hasTakeProfitTargets =>
      takeProfitTargets != null && takeProfitTargets!.isNotEmpty;

  /// Check if signal has favorable risk/reward (> 1.5)
  bool get hasFavorableRiskReward =>
      riskRewardRatio != null && riskRewardRatio! > 1.5;

  /// Get signal quality based on strength
  SignalQuality get quality {
    if (strength >= 0.8) return SignalQuality.excellent;
    if (strength >= 0.7) return SignalQuality.good;
    if (strength >= 0.5) return SignalQuality.moderate;
    return SignalQuality.weak;
  }

  /// Calculate potential profit percentage
  double? calculatePotentialProfitPercent() {
    if (!hasTakeProfitTargets) return null;
    final target = takeProfitTargets!.first;
    return ((target - entryPrice) / entryPrice * 100).abs();
  }

  /// Calculate potential loss percentage
  double? calculatePotentialLossPercent() {
    if (!hasStopLoss) return null;
    return ((stopLoss! - entryPrice) / entryPrice * 100).abs();
  }

  factory TradingSignal.fromJson(Map<String, dynamic> json) {
    return TradingSignal(
      id: json['id'] as String? ?? '',
      symbol: json['symbol'] as String,
      direction: SignalDirection.fromString(json['direction'] as String),
      strength: (json['strength'] as num).toDouble(),
      entryPrice: (json['entry_price'] as num).toDouble(),
      stopLoss: (json['stop_loss'] as num?)?.toDouble(),
      takeProfitTargets: (json['take_profit_targets'] as List?)
          ?.map((t) => (t as num).toDouble())
          .toList(),
      generatedAt: DateTime.parse(json['generated_at'] as String),
      timeframe: json['timeframe'] as String,
      reason: json['reason'] as String?,
      riskRewardRatio: (json['risk_reward_ratio'] as num?)?.toDouble(),
      expectedDuration: json['expected_duration_minutes'] != null
          ? Duration(minutes: json['expected_duration_minutes'] as int)
          : null,
      confidence: (json['confidence'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'direction': direction.value,
      'strength': strength,
      'entry_price': entryPrice,
      if (stopLoss != null) 'stop_loss': stopLoss,
      if (takeProfitTargets != null) 'take_profit_targets': takeProfitTargets,
      'generated_at': generatedAt.toIso8601String(),
      'timeframe': timeframe,
      if (reason != null) 'reason': reason,
      if (riskRewardRatio != null) 'risk_reward_ratio': riskRewardRatio,
      if (expectedDuration != null)
        'expected_duration_minutes': expectedDuration!.inMinutes,
      if (confidence != null) 'confidence': confidence,
    };
  }

  @override
  String toString() {
    return 'TradingSignal('
        'symbol: $symbol, '
        'direction: ${direction.displayName}, '
        'strength: ${(strength * 100).toStringAsFixed(0)}%, '
        'entry: $entryPrice'
        ')';
  }
}

/// Signal direction enum
enum SignalDirection {
  buy('buy', 'Buy', 'Long position'),
  sell('sell', 'Sell', 'Short position'),
  neutral('neutral', 'Neutral', 'No clear direction');

  const SignalDirection(this.value, this.displayName, this.description);

  final String value;
  final String displayName;
  final String description;

  static SignalDirection fromString(String value) {
    return SignalDirection.values.firstWhere(
      (direction) => direction.value == value.toLowerCase(),
      orElse: () => SignalDirection.neutral,
    );
  }

  /// Color for UI display (as hex value)
  int get colorValue {
    switch (this) {
      case SignalDirection.buy:
        return 0xFF4CAF50; // Green
      case SignalDirection.sell:
        return 0xFFF44336; // Red
      case SignalDirection.neutral:
        return 0xFF9E9E9E; // Grey
    }
  }
}

/// Pattern category classification
enum PatternCategory {
  reversal('Reversal', 'Trend reversal patterns'),
  continuation('Continuation', 'Trend continuation patterns'),
  consolidation('Consolidation', 'Consolidation patterns'),
  other('Other', 'Other patterns');

  const PatternCategory(this.displayName, this.description);

  final String displayName;
  final String description;
}

/// Signal quality classification
enum SignalQuality {
  excellent('Excellent', 0xFF4CAF50), // Green
  good('Good', 0xFF8BC34A), // Light Green
  moderate('Moderate', 0xFFFFC107), // Amber
  weak('Weak', 0xFFFF9800); // Orange

  const SignalQuality(this.displayName, this.colorValue);

  final String displayName;
  final int colorValue;
}
