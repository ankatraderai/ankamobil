/// Funding Rate Model
///
/// Represents funding rate information for perpetual futures contracts
library;

import '../utils/logging_service.dart';

/// Funding rate information for a trading pair
class FundingRate {
  /// Trading pair symbol (e.g., 'BTC-USDT')
  final String symbol;

  /// Exchange name (e.g., 'kucoin', 'binance')
  final String exchange;

  /// Current funding rate as decimal (e.g., 0.0001 = 0.01%)
  final double currentRate;

  /// Predicted next funding rate
  final double predictedRate;

  /// Timestamp of next funding settlement
  final DateTime nextFundingTime;

  /// Time remaining until next funding
  final Duration timeUntilFunding;

  /// Direction of funding (who pays whom)
  final FundingDirection direction;

  /// Timestamp when this data was retrieved
  final DateTime timestamp;

  /// Historical average funding rate (optional)
  final double? historicalAvgRate;

  /// Funding interval in hours (typically 8 hours)
  final int? fundingIntervalHours;

  /// Annual funding rate projection
  final double? annualizedRate;

  const FundingRate({
    required this.symbol,
    required this.exchange,
    required this.currentRate,
    required this.predictedRate,
    required this.nextFundingTime,
    required this.timeUntilFunding,
    required this.direction,
    required this.timestamp,
    this.historicalAvgRate,
    this.fundingIntervalHours,
    this.annualizedRate,
  });

  /// Get funding rate as percentage
  double get currentRatePercent => currentRate * 100;

  /// Get predicted rate as percentage
  double get predictedRatePercent => predictedRate * 100;

  /// Get historical average as percentage
  double? get historicalAvgRatePercent =>
      historicalAvgRate != null ? historicalAvgRate! * 100 : null;

  /// Get annualized rate as percentage
  double? get annualizedRatePercent =>
      annualizedRate != null ? annualizedRate! * 100 : null;

  /// Check if funding rate is positive (longs pay shorts)
  bool get isPositive => currentRate > 0;

  /// Check if funding rate is negative (shorts pay longs)
  bool get isNegative => currentRate < 0;

  /// Check if funding rate is neutral (close to zero)
  bool get isNeutral => currentRate.abs() < 0.00001;

  /// Check if funding rate is high (> 0.01% or < -0.01%)
  bool get isHigh => currentRate.abs() > 0.0001;

  /// Check if funding rate is extreme (> 0.05% or < -0.05%)
  bool get isExtreme => currentRate.abs() > 0.0005;

  /// Get direction text in Spanish
  String get directionText {
    switch (direction) {
      case FundingDirection.longsPayShorts:
        return 'Longs pagan a Shorts';
      case FundingDirection.shortsPaysLongs:
        return 'Shorts pagan a Longs';
      case FundingDirection.neutral:
        return 'Neutral';
    }
  }

  /// Get direction text in English
  String get directionTextEn {
    switch (direction) {
      case FundingDirection.longsPayShorts:
        return 'Longs pay Shorts';
      case FundingDirection.shortsPaysLongs:
        return 'Shorts pay Longs';
      case FundingDirection.neutral:
        return 'Neutral';
    }
  }

  /// Get funding severity level
  FundingSeverity get severity {
    final absRate = currentRate.abs();
    if (absRate < 0.00005) return FundingSeverity.veryLow;
    if (absRate < 0.0001) return FundingSeverity.low;
    if (absRate < 0.0003) return FundingSeverity.medium;
    if (absRate < 0.0005) return FundingSeverity.high;
    return FundingSeverity.veryHigh;
  }

  /// Create FundingRate from JSON
  factory FundingRate.fromJson(Map<String, dynamic> json) {
    final currentRate = _parseDouble(json['current_rate']);

    // Calculate time until funding
    final nextFundingTime = _parseDateTime(json['next_funding_time']);
    final timeUntilFunding = nextFundingTime.difference(DateTime.now());

    // Determine direction based on rate
    final direction = _determineFundingDirection(currentRate);

    return FundingRate(
      symbol: json['symbol'] as String? ?? '',
      exchange: json['exchange'] as String? ?? '',
      currentRate: currentRate,
      predictedRate: _parseDouble(json['predicted_rate']),
      nextFundingTime: nextFundingTime,
      timeUntilFunding: timeUntilFunding,
      direction: direction,
      timestamp: _parseDateTime(json['timestamp']),
      historicalAvgRate: _parseDoubleOptional(json['historical_avg_rate']),
      fundingIntervalHours: _parseIntOptional(json['funding_interval_hours']),
      annualizedRate: _parseDoubleOptional(json['annualized_rate']),
    );
  }

  /// Create FundingRate from JSON with enhanced error handling and logging
  factory FundingRate.fromJsonSafe(Map<String, dynamic> json) {
    try {
      if (json.isEmpty) {
        LoggingService.warning('FundingRate: Received empty JSON response');
        return FundingRate.empty();
      }

      final currentRate = _parseDouble(json['current_rate']);
      final nextFundingTime = _parseDateTime(json['next_funding_time']);
      final timeUntilFunding = nextFundingTime.difference(DateTime.now());
      final direction = _determineFundingDirection(currentRate);

      final fundingRate = FundingRate(
        symbol: json['symbol'] as String? ?? '',
        exchange: json['exchange'] as String? ?? '',
        currentRate: currentRate,
        predictedRate: _parseDouble(json['predicted_rate']),
        nextFundingTime: nextFundingTime,
        timeUntilFunding: timeUntilFunding,
        direction: direction,
        timestamp: _parseDateTime(json['timestamp']),
        historicalAvgRate: _parseDoubleOptional(json['historical_avg_rate']),
        fundingIntervalHours: _parseIntOptional(json['funding_interval_hours']),
        annualizedRate: _parseDoubleOptional(json['annualized_rate']),
      );

      LoggingService.info('FundingRate parsed successfully: '
          '${fundingRate.symbol} rate=${fundingRate.currentRatePercent.toStringAsFixed(4)}%');

      return fundingRate;
    } catch (e, stack) {
      LoggingService.error('Error parsing FundingRate',
          error: e, stackTrace: stack, context: {'rawJson': json});
      return FundingRate.empty();
    }
  }

  /// Create empty funding rate for error cases
  factory FundingRate.empty() {
    return FundingRate(
      symbol: '',
      exchange: '',
      currentRate: 0.0,
      predictedRate: 0.0,
      nextFundingTime: DateTime.now().add(const Duration(hours: 8)),
      timeUntilFunding: const Duration(hours: 8),
      direction: FundingDirection.neutral,
      timestamp: DateTime.now(),
    );
  }

  /// Check if this is an empty funding rate object
  bool get isEmpty => symbol.isEmpty && currentRate == 0.0;

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'exchange': exchange,
      'current_rate': currentRate,
      'predicted_rate': predictedRate,
      'next_funding_time': nextFundingTime.toIso8601String(),
      'time_until_funding_seconds': timeUntilFunding.inSeconds,
      'direction': direction.value,
      'timestamp': timestamp.toIso8601String(),
      if (historicalAvgRate != null) 'historical_avg_rate': historicalAvgRate,
      if (fundingIntervalHours != null)
        'funding_interval_hours': fundingIntervalHours,
      if (annualizedRate != null) 'annualized_rate': annualizedRate,
    };
  }

  /// Create a copy with modified fields
  FundingRate copyWith({
    String? symbol,
    String? exchange,
    double? currentRate,
    double? predictedRate,
    DateTime? nextFundingTime,
    Duration? timeUntilFunding,
    FundingDirection? direction,
    DateTime? timestamp,
    double? historicalAvgRate,
    int? fundingIntervalHours,
    double? annualizedRate,
  }) {
    return FundingRate(
      symbol: symbol ?? this.symbol,
      exchange: exchange ?? this.exchange,
      currentRate: currentRate ?? this.currentRate,
      predictedRate: predictedRate ?? this.predictedRate,
      nextFundingTime: nextFundingTime ?? this.nextFundingTime,
      timeUntilFunding: timeUntilFunding ?? this.timeUntilFunding,
      direction: direction ?? this.direction,
      timestamp: timestamp ?? this.timestamp,
      historicalAvgRate: historicalAvgRate ?? this.historicalAvgRate,
      fundingIntervalHours: fundingIntervalHours ?? this.fundingIntervalHours,
      annualizedRate: annualizedRate ?? this.annualizedRate,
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

  static FundingDirection _determineFundingDirection(double rate) {
    if (rate > 0.00001) return FundingDirection.longsPayShorts;
    if (rate < -0.00001) return FundingDirection.shortsPaysLongs;
    return FundingDirection.neutral;
  }

  @override
  String toString() {
    return 'FundingRate('
        'symbol: $symbol, '
        'currentRate: ${currentRatePercent.toStringAsFixed(4)}%, '
        'direction: ${direction.displayName}, '
        'nextFunding: ${timeUntilFunding.inHours}h ${timeUntilFunding.inMinutes % 60}m'
        ')';
  }
}

/// Funding direction enum
enum FundingDirection {
  longsPayShorts(
      'longs_pay_shorts', 'Longs Pay Shorts', 'Positive funding rate'),
  shortsPaysLongs(
      'shorts_pay_longs', 'Shorts Pay Longs', 'Negative funding rate'),
  neutral('neutral', 'Neutral', 'Near-zero funding rate');

  const FundingDirection(this.value, this.displayName, this.description);

  final String value;
  final String displayName;
  final String description;

  static FundingDirection fromString(String value) {
    return FundingDirection.values.firstWhere(
      (direction) => direction.value == value.toLowerCase(),
      orElse: () => FundingDirection.neutral,
    );
  }

  /// Color for UI display (as hex value)
  int get colorValue {
    switch (this) {
      case FundingDirection.longsPayShorts:
        return 0xFFF44336; // Red (longs pay)
      case FundingDirection.shortsPaysLongs:
        return 0xFF4CAF50; // Green (shorts pay)
      case FundingDirection.neutral:
        return 0xFF9E9E9E; // Grey
    }
  }
}

/// Funding severity level
enum FundingSeverity {
  veryLow('Very Low', 'Minimal funding impact'),
  low('Low', 'Low funding impact'),
  medium('Medium', 'Moderate funding impact'),
  high('High', 'High funding impact'),
  veryHigh('Very High', 'Extreme funding impact');

  const FundingSeverity(this.displayName, this.description);

  final String displayName;
  final String description;

  /// Color for UI display (as hex value)
  int get colorValue {
    switch (this) {
      case FundingSeverity.veryLow:
        return 0xFF4CAF50; // Green
      case FundingSeverity.low:
        return 0xFF8BC34A; // Light Green
      case FundingSeverity.medium:
        return 0xFFFF9800; // Orange
      case FundingSeverity.high:
        return 0xFFFF5722; // Deep Orange
      case FundingSeverity.veryHigh:
        return 0xFFF44336; // Red
    }
  }
}

/// Funding rate alert configuration
class FundingRateAlert {
  final String id;
  final String symbol;
  final String exchange;
  final double threshold;
  final FundingAlertType type;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastTriggered;

  const FundingRateAlert({
    required this.id,
    required this.symbol,
    required this.exchange,
    required this.threshold,
    required this.type,
    required this.isActive,
    required this.createdAt,
    this.lastTriggered,
  });

  factory FundingRateAlert.fromJson(Map<String, dynamic> json) {
    return FundingRateAlert(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      exchange: json['exchange'] as String,
      threshold: (json['threshold'] as num).toDouble(),
      type: FundingAlertType.fromString(json['type'] as String),
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastTriggered: json['last_triggered'] != null
          ? DateTime.parse(json['last_triggered'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'exchange': exchange,
      'threshold': threshold,
      'type': type.value,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      if (lastTriggered != null)
        'last_triggered': lastTriggered!.toIso8601String(),
    };
  }
}

/// Funding rate alert type
enum FundingAlertType {
  above('above', 'Above Threshold'),
  below('below', 'Below Threshold'),
  absolute('absolute', 'Absolute Value');

  const FundingAlertType(this.value, this.displayName);

  final String value;
  final String displayName;

  static FundingAlertType fromString(String value) {
    return FundingAlertType.values.firstWhere(
      (type) => type.value == value.toLowerCase(),
      orElse: () => FundingAlertType.absolute,
    );
  }
}
