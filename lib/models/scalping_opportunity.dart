/// Scalping Opportunity Model
///
/// Represents a scalping trading opportunity with entry/exit parameters
library;

import '../utils/logging_service.dart';

/// Scalping opportunity analysis result
class ScalpingOpportunity {
  /// Opportunity score (0.0 - 10.0)
  final double opportunityScore;

  /// Trading direction ('long' or 'short')
  final String direction;

  /// Recommended entry price
  final double entryPrice;

  /// Target price for profit taking
  final double targetPrice;

  /// Stop loss price
  final double stopLoss;

  /// Expected profit percentage
  final double expectedProfitPercent;

  /// Risk/reward ratio
  final double riskRewardRatio;

  /// Confidence level ('low', 'medium', 'high')
  final String confidence;

  /// Factors contributing to this opportunity
  final List<String> factors;

  /// Timestamp when opportunity was identified
  final DateTime timestamp;

  /// Trading pair symbol
  final String? symbol;

  /// Exchange name
  final String? exchange;

  /// Timeframe for this opportunity
  final String? timeframe;

  /// Expected duration in minutes
  final int? expectedDurationMinutes;

  /// Current market volatility
  final double? volatility;

  /// Current spread percentage
  final double? spreadPercent;

  /// Volume analysis score (0.0 - 1.0)
  final double? volumeScore;

  /// Momentum indicator score (0.0 - 1.0)
  final double? momentumScore;

  const ScalpingOpportunity({
    required this.opportunityScore,
    required this.direction,
    required this.entryPrice,
    required this.targetPrice,
    required this.stopLoss,
    required this.expectedProfitPercent,
    required this.riskRewardRatio,
    required this.confidence,
    required this.factors,
    required this.timestamp,
    this.symbol,
    this.exchange,
    this.timeframe,
    this.expectedDurationMinutes,
    this.volatility,
    this.spreadPercent,
    this.volumeScore,
    this.momentumScore,
  });

  /// Check if this is a good opportunity (score >= 8.0)
  bool get isGoodOpportunity => opportunityScore >= 8.0;

  /// Check if this is an excellent opportunity (score >= 9.0)
  bool get isExcellentOpportunity => opportunityScore >= 9.0;

  /// Check if this is a marginal opportunity (score < 6.0)
  bool get isMarginalOpportunity => opportunityScore < 6.0;

  /// Check if direction is long
  bool get isLong => direction.toLowerCase() == 'long';

  /// Check if direction is short
  bool get isShort => direction.toLowerCase() == 'short';

  /// Check if confidence is high
  bool get hasHighConfidence => confidence.toLowerCase() == 'high';

  /// Check if risk/reward is favorable (> 2.0)
  bool get hasFavorableRiskReward => riskRewardRatio > 2.0;

  /// Check if spread is acceptable (< 0.1%)
  bool get hasAcceptableSpread => spreadPercent == null || spreadPercent! < 0.1;

  /// Get opportunity quality level
  OpportunityQuality get quality {
    if (opportunityScore >= 9.0) return OpportunityQuality.excellent;
    if (opportunityScore >= 8.0) return OpportunityQuality.good;
    if (opportunityScore >= 6.0) return OpportunityQuality.fair;
    return OpportunityQuality.poor;
  }

  /// Get confidence level enum
  ConfidenceLevel get confidenceLevel {
    switch (confidence.toLowerCase()) {
      case 'high':
        return ConfidenceLevel.high;
      case 'medium':
        return ConfidenceLevel.medium;
      case 'low':
        return ConfidenceLevel.low;
      default:
        return ConfidenceLevel.medium;
    }
  }

  /// Calculate potential profit amount
  double calculatePotentialProfit(double positionSize) {
    return positionSize * (expectedProfitPercent / 100);
  }

  /// Calculate potential loss amount
  double calculatePotentialLoss(double positionSize) {
    final lossPercent = ((entryPrice - stopLoss).abs() / entryPrice) * 100;
    return positionSize * (lossPercent / 100);
  }

  /// Get expected duration as Duration
  Duration? get expectedDuration => expectedDurationMinutes != null
      ? Duration(minutes: expectedDurationMinutes!)
      : null;

  factory ScalpingOpportunity.fromJson(Map<String, dynamic> json) {
    return ScalpingOpportunity(
      opportunityScore: _parseDouble(json['opportunity_score']),
      direction: json['direction'] as String? ?? 'long',
      entryPrice: _parseDouble(json['entry_price']),
      targetPrice: _parseDouble(json['target_price']),
      stopLoss: _parseDouble(json['stop_loss']),
      expectedProfitPercent: _parseDouble(json['expected_profit_percent']),
      riskRewardRatio: _parseDouble(json['risk_reward_ratio']),
      confidence: json['confidence'] as String? ?? 'medium',
      factors:
          (json['factors'] as List?)?.map((f) => f.toString()).toList() ?? [],
      timestamp: _parseDateTime(json['timestamp']),
      symbol: json['symbol'] as String?,
      exchange: json['exchange'] as String?,
      timeframe: json['timeframe'] as String?,
      expectedDurationMinutes:
          _parseIntOptional(json['expected_duration_minutes']),
      volatility: _parseDoubleOptional(json['volatility']),
      spreadPercent: _parseDoubleOptional(json['spread_percent']),
      volumeScore: _parseDoubleOptional(json['volume_score']),
      momentumScore: _parseDoubleOptional(json['momentum_score']),
    );
  }

  factory ScalpingOpportunity.fromJsonSafe(Map<String, dynamic> json) {
    try {
      if (json.isEmpty) {
        LoggingService.warning('ScalpingOpportunity: Received empty JSON');
        return ScalpingOpportunity.empty();
      }

      final opportunity = ScalpingOpportunity(
        opportunityScore: _parseDouble(json['opportunity_score']),
        direction: json['direction'] as String? ?? 'long',
        entryPrice: _parseDouble(json['entry_price']),
        targetPrice: _parseDouble(json['target_price']),
        stopLoss: _parseDouble(json['stop_loss']),
        expectedProfitPercent: _parseDouble(json['expected_profit_percent']),
        riskRewardRatio: _parseDouble(json['risk_reward_ratio']),
        confidence: json['confidence'] as String? ?? 'medium',
        factors:
            (json['factors'] as List?)?.map((f) => f.toString()).toList() ?? [],
        timestamp: _parseDateTime(json['timestamp']),
        symbol: json['symbol'] as String?,
        exchange: json['exchange'] as String?,
        timeframe: json['timeframe'] as String?,
        expectedDurationMinutes:
            _parseIntOptional(json['expected_duration_minutes']),
        volatility: _parseDoubleOptional(json['volatility']),
        spreadPercent: _parseDoubleOptional(json['spread_percent']),
        volumeScore: _parseDoubleOptional(json['volume_score']),
        momentumScore: _parseDoubleOptional(json['momentum_score']),
      );

      LoggingService.info(
          'ScalpingOpportunity parsed: score=${opportunity.opportunityScore}');
      return opportunity;
    } catch (e) {
      LoggingService.error('Error parsing ScalpingOpportunity',
          error: e, context: {'rawJson': json});
      return ScalpingOpportunity.empty();
    }
  }

  factory ScalpingOpportunity.empty() {
    return ScalpingOpportunity(
      opportunityScore: 0.0,
      direction: 'long',
      entryPrice: 0.0,
      targetPrice: 0.0,
      stopLoss: 0.0,
      expectedProfitPercent: 0.0,
      riskRewardRatio: 0.0,
      confidence: 'low',
      factors: [],
      timestamp: DateTime.now(),
    );
  }

  bool get isEmpty => opportunityScore == 0.0 && entryPrice == 0.0;

  Map<String, dynamic> toJson() {
    return {
      'opportunity_score': opportunityScore,
      'direction': direction,
      'entry_price': entryPrice,
      'target_price': targetPrice,
      'stop_loss': stopLoss,
      'expected_profit_percent': expectedProfitPercent,
      'risk_reward_ratio': riskRewardRatio,
      'confidence': confidence,
      'factors': factors,
      'timestamp': timestamp.toIso8601String(),
      if (symbol != null) 'symbol': symbol,
      if (exchange != null) 'exchange': exchange,
      if (timeframe != null) 'timeframe': timeframe,
      if (expectedDurationMinutes != null)
        'expected_duration_minutes': expectedDurationMinutes,
      if (volatility != null) 'volatility': volatility,
      if (spreadPercent != null) 'spread_percent': spreadPercent,
      if (volumeScore != null) 'volume_score': volumeScore,
      if (momentumScore != null) 'momentum_score': momentumScore,
    };
  }

  ScalpingOpportunity copyWith({
    double? opportunityScore,
    String? direction,
    double? entryPrice,
    double? targetPrice,
    double? stopLoss,
    double? expectedProfitPercent,
    double? riskRewardRatio,
    String? confidence,
    List<String>? factors,
    DateTime? timestamp,
    String? symbol,
    String? exchange,
    String? timeframe,
    int? expectedDurationMinutes,
    double? volatility,
    double? spreadPercent,
    double? volumeScore,
    double? momentumScore,
  }) {
    return ScalpingOpportunity(
      opportunityScore: opportunityScore ?? this.opportunityScore,
      direction: direction ?? this.direction,
      entryPrice: entryPrice ?? this.entryPrice,
      targetPrice: targetPrice ?? this.targetPrice,
      stopLoss: stopLoss ?? this.stopLoss,
      expectedProfitPercent:
          expectedProfitPercent ?? this.expectedProfitPercent,
      riskRewardRatio: riskRewardRatio ?? this.riskRewardRatio,
      confidence: confidence ?? this.confidence,
      factors: factors ?? this.factors,
      timestamp: timestamp ?? this.timestamp,
      symbol: symbol ?? this.symbol,
      exchange: exchange ?? this.exchange,
      timeframe: timeframe ?? this.timeframe,
      expectedDurationMinutes:
          expectedDurationMinutes ?? this.expectedDurationMinutes,
      volatility: volatility ?? this.volatility,
      spreadPercent: spreadPercent ?? this.spreadPercent,
      volumeScore: volumeScore ?? this.volumeScore,
      momentumScore: momentumScore ?? this.momentumScore,
    );
  }

  // Helper parsing methods
  static double _parseDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  static double? _parseDoubleOptional(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _parseIntOptional(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  @override
  String toString() {
    return 'ScalpingOpportunity('
        'score: ${opportunityScore.toStringAsFixed(1)}, '
        'direction: $direction, '
        'entry: $entryPrice, '
        'target: $targetPrice, '
        'confidence: $confidence'
        ')';
  }
}

/// Opportunity quality classification
enum OpportunityQuality {
  excellent('Excellent', 'Outstanding opportunity'),
  good('Good', 'Good opportunity'),
  fair('Fair', 'Fair opportunity'),
  poor('Poor', 'Poor opportunity');

  const OpportunityQuality(this.displayName, this.description);

  final String displayName;
  final String description;

  /// Color for UI display (as hex value)
  int get colorValue {
    switch (this) {
      case OpportunityQuality.excellent:
        return 0xFF4CAF50; // Green
      case OpportunityQuality.good:
        return 0xFF8BC34A; // Light Green
      case OpportunityQuality.fair:
        return 0xFFFF9800; // Orange
      case OpportunityQuality.poor:
        return 0xFFF44336; // Red
    }
  }
}

/// Confidence level classification
enum ConfidenceLevel {
  high('High', 'High confidence'),
  medium('Medium', 'Medium confidence'),
  low('Low', 'Low confidence');

  const ConfidenceLevel(this.displayName, this.description);

  final String displayName;
  final String description;

  /// Color for UI display (as hex value)
  int get colorValue {
    switch (this) {
      case ConfidenceLevel.high:
        return 0xFF4CAF50; // Green
      case ConfidenceLevel.medium:
        return 0xFFFF9800; // Orange
      case ConfidenceLevel.low:
        return 0xFFF44336; // Red
    }
  }
}

/// Scalping signal for quick trades
class ScalpingSignal {
  final String id;
  final String symbol;
  final String exchange;
  final String direction;
  final double entryPrice;
  final double targetPrice;
  final double stopLoss;
  final double score;
  final DateTime generatedAt;
  final String? reason;

  const ScalpingSignal({
    required this.id,
    required this.symbol,
    required this.exchange,
    required this.direction,
    required this.entryPrice,
    required this.targetPrice,
    required this.stopLoss,
    required this.score,
    required this.generatedAt,
    this.reason,
  });

  bool get isLong => direction.toLowerCase() == 'long';
  bool get isShort => direction.toLowerCase() == 'short';
  bool get isGoodSignal => score >= 8.0;

  factory ScalpingSignal.fromJson(Map<String, dynamic> json) {
    return ScalpingSignal(
      id: json['id'] as String? ?? '',
      symbol: json['symbol'] as String,
      exchange: json['exchange'] as String,
      direction: json['direction'] as String,
      entryPrice: (json['entry_price'] as num).toDouble(),
      targetPrice: (json['target_price'] as num).toDouble(),
      stopLoss: (json['stop_loss'] as num).toDouble(),
      score: (json['score'] as num).toDouble(),
      generatedAt: DateTime.parse(json['generated_at'] as String),
      reason: json['reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'exchange': exchange,
      'direction': direction,
      'entry_price': entryPrice,
      'target_price': targetPrice,
      'stop_loss': stopLoss,
      'score': score,
      'generated_at': generatedAt.toIso8601String(),
      if (reason != null) 'reason': reason,
    };
  }
}

/// Scalping bot configuration
class ScalpingBotConfig {
  final String symbol;
  final String exchange;
  final double maxPositionSize;
  final double minProfitPercent;
  final double maxLossPercent;
  final int maxConcurrentTrades;
  final bool enabled;

  const ScalpingBotConfig({
    required this.symbol,
    required this.exchange,
    required this.maxPositionSize,
    required this.minProfitPercent,
    required this.maxLossPercent,
    required this.maxConcurrentTrades,
    required this.enabled,
  });

  factory ScalpingBotConfig.fromJson(Map<String, dynamic> json) {
    return ScalpingBotConfig(
      symbol: json['symbol'] as String,
      exchange: json['exchange'] as String,
      maxPositionSize: (json['max_position_size'] as num).toDouble(),
      minProfitPercent: (json['min_profit_percent'] as num).toDouble(),
      maxLossPercent: (json['max_loss_percent'] as num).toDouble(),
      maxConcurrentTrades: json['max_concurrent_trades'] as int,
      enabled: json['enabled'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'exchange': exchange,
      'max_position_size': maxPositionSize,
      'min_profit_percent': minProfitPercent,
      'max_loss_percent': maxLossPercent,
      'max_concurrent_trades': maxConcurrentTrades,
      'enabled': enabled,
    };
  }
}
