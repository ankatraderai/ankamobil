/// Advanced Portfolio Metrics Model
///
/// Provides comprehensive portfolio performance metrics including
/// risk-adjusted returns, drawdown analysis, and Value at Risk (VaR)
library;

import '../utils/logging_service.dart';

/// Advanced portfolio metrics with risk-adjusted performance indicators
class AdvancedMetrics {
  /// Sharpe ratio - risk-adjusted return metric
  final double sharpeRatio;

  /// Calmar ratio - return vs maximum drawdown
  final double calmarRatio;

  /// Sortino ratio - return vs downside deviation
  final double sortinoRatio;

  /// Maximum drawdown as percentage
  final double maxDrawdownPercent;

  /// Value at Risk at 95% confidence level
  final double var95;

  /// Value at Risk at 99% confidence level
  final double var99;

  /// Win rate as percentage (0-100)
  final double winRate;

  /// Profit factor (gross profit / gross loss)
  final double profitFactor;

  /// Total number of trades in analysis period
  final int totalTrades;

  /// Analysis period in days
  final int analysisPeriodDays;

  /// Timestamp when metrics were calculated
  final DateTime timestamp;

  /// Expected shortfall (Conditional VaR) at 95%
  final double? expectedShortfall95;

  /// Expected shortfall (Conditional VaR) at 99%
  final double? expectedShortfall99;

  /// Maximum consecutive wins
  final int? maxConsecutiveWins;

  /// Maximum consecutive losses
  final int? maxConsecutiveLosses;

  /// Average trade duration in hours
  final double? avgTradeDurationHours;

  /// Recovery factor (net profit / max drawdown)
  final double? recoveryFactor;

  const AdvancedMetrics({
    required this.sharpeRatio,
    required this.calmarRatio,
    required this.sortinoRatio,
    required this.maxDrawdownPercent,
    required this.var95,
    required this.var99,
    required this.winRate,
    required this.profitFactor,
    required this.totalTrades,
    required this.analysisPeriodDays,
    required this.timestamp,
    this.expectedShortfall95,
    this.expectedShortfall99,
    this.maxConsecutiveWins,
    this.maxConsecutiveLosses,
    this.avgTradeDurationHours,
    this.recoveryFactor,
  });

  /// Check if Sharpe ratio indicates good performance (> 1.0)
  bool get hasGoodSharpeRatio => sharpeRatio > 1.0;

  /// Check if Sharpe ratio indicates excellent performance (> 2.0)
  bool get hasExcellentSharpeRatio => sharpeRatio > 2.0;

  /// Check if win rate is above 50%
  bool get hasPositiveWinRate => winRate > 50.0;

  /// Check if profit factor is above 1.0 (profitable)
  bool get isProfitable => profitFactor > 1.0;

  /// Check if drawdown is acceptable (< 20%)
  bool get hasAcceptableDrawdown => maxDrawdownPercent < 20.0;

  /// Get risk level based on VaR 95%
  RiskLevel get riskLevel {
    final absVar = var95.abs();
    if (absVar < 5.0) return RiskLevel.low;
    if (absVar < 10.0) return RiskLevel.medium;
    if (absVar < 20.0) return RiskLevel.high;
    return RiskLevel.veryHigh;
  }

  /// Get performance rating based on multiple metrics
  PerformanceRating get performanceRating {
    int score = 0;

    if (hasGoodSharpeRatio) score += 2;
    if (hasExcellentSharpeRatio) score += 1;
    if (hasPositiveWinRate) score += 1;
    if (isProfitable) score += 2;
    if (hasAcceptableDrawdown) score += 1;

    if (score >= 6) return PerformanceRating.excellent;
    if (score >= 4) return PerformanceRating.good;
    if (score >= 2) return PerformanceRating.fair;
    return PerformanceRating.poor;
  }

  /// Create AdvancedMetrics from JSON
  factory AdvancedMetrics.fromJson(Map<String, dynamic> json) {
    return AdvancedMetrics(
      sharpeRatio: _parseDouble(json['sharpe_ratio']),
      calmarRatio: _parseDouble(json['calmar_ratio']),
      sortinoRatio: _parseDouble(json['sortino_ratio']),
      maxDrawdownPercent: _parseDouble(json['max_drawdown_percent']),
      var95: _parseDouble(json['var_95']),
      var99: _parseDouble(json['var_99']),
      winRate: _parseDouble(json['win_rate']),
      profitFactor: _parseDouble(json['profit_factor']),
      totalTrades: _parseInt(json['total_trades']),
      analysisPeriodDays: _parseInt(json['analysis_period_days']),
      timestamp: _parseDateTime(json['timestamp']),
      expectedShortfall95: _parseDoubleOptional(json['expected_shortfall_95']),
      expectedShortfall99: _parseDoubleOptional(json['expected_shortfall_99']),
      maxConsecutiveWins: _parseIntOptional(json['max_consecutive_wins']),
      maxConsecutiveLosses: _parseIntOptional(json['max_consecutive_losses']),
      avgTradeDurationHours:
          _parseDoubleOptional(json['avg_trade_duration_hours']),
      recoveryFactor: _parseDoubleOptional(json['recovery_factor']),
    );
  }

  /// Create AdvancedMetrics from JSON with enhanced error handling and logging
  ///
  /// This method provides safe parsing with detailed logging for debugging
  /// backend integration issues. It will never throw an exception, instead
  /// returning an empty metrics object if parsing fails completely.
  factory AdvancedMetrics.fromJsonSafe(Map<String, dynamic> json) {
    try {
      // Log the raw JSON for debugging (Task 3.2)
      if (json.isEmpty) {
        LoggingService.warning('AdvancedMetrics: Received empty JSON response');
        return AdvancedMetrics.empty();
      }

      // Parse with detailed logging
      final metrics = AdvancedMetrics(
        sharpeRatio: _parseDouble(json['sharpe_ratio']),
        calmarRatio: _parseDouble(json['calmar_ratio']),
        sortinoRatio: _parseDouble(json['sortino_ratio']),
        maxDrawdownPercent: _parseDouble(json['max_drawdown_percent']),
        var95: _parseDouble(json['var_95']),
        var99: _parseDouble(json['var_99']),
        winRate: _parseDouble(json['win_rate']),
        profitFactor: _parseDouble(json['profit_factor']),
        totalTrades: _parseInt(json['total_trades']),
        analysisPeriodDays:
            _parseInt(json['analysis_period_days'] ?? json['period_days']),
        timestamp: _parseDateTime(json['timestamp']),
        expectedShortfall95:
            _parseDoubleOptional(json['expected_shortfall_95']),
        expectedShortfall99:
            _parseDoubleOptional(json['expected_shortfall_99']),
        maxConsecutiveWins: _parseIntOptional(json['max_consecutive_wins']),
        maxConsecutiveLosses: _parseIntOptional(json['max_consecutive_losses']),
        avgTradeDurationHours:
            _parseDoubleOptional(json['avg_trade_duration_hours']),
        recoveryFactor: _parseDoubleOptional(json['recovery_factor']),
      );

      LoggingService.info('AdvancedMetrics parsed successfully: '
          'Sharpe=${metrics.sharpeRatio.toStringAsFixed(2)}, '
          'WinRate=${metrics.winRate.toStringAsFixed(1)}%');

      return metrics;
    } catch (e, stack) {
      // Log error with full details (Task 3.2)
      LoggingService.error('Error parsing AdvancedMetrics',
          error: e, stackTrace: stack, context: {'rawJson': json});

      // Return empty metrics instead of throwing (Task 3.3)
      return AdvancedMetrics.empty();
    }
  }

  /// Create empty metrics for error cases
  ///
  /// Returns a metrics object with all values set to zero/defaults.
  /// Useful when backend data is unavailable or parsing fails.
  factory AdvancedMetrics.empty() {
    return AdvancedMetrics(
      sharpeRatio: 0.0,
      calmarRatio: 0.0,
      sortinoRatio: 0.0,
      maxDrawdownPercent: 0.0,
      var95: 0.0,
      var99: 0.0,
      winRate: 0.0,
      profitFactor: 0.0,
      totalTrades: 0,
      analysisPeriodDays: 0,
      timestamp: DateTime.now(),
    );
  }

  /// Check if this is an empty metrics object
  bool get isEmpty =>
      sharpeRatio == 0.0 &&
      calmarRatio == 0.0 &&
      sortinoRatio == 0.0 &&
      totalTrades == 0;

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'sharpe_ratio': sharpeRatio,
      'calmar_ratio': calmarRatio,
      'sortino_ratio': sortinoRatio,
      'max_drawdown_percent': maxDrawdownPercent,
      'var_95': var95,
      'var_99': var99,
      'win_rate': winRate,
      'profit_factor': profitFactor,
      'total_trades': totalTrades,
      'analysis_period_days': analysisPeriodDays,
      'timestamp': timestamp.toIso8601String(),
      if (expectedShortfall95 != null)
        'expected_shortfall_95': expectedShortfall95,
      if (expectedShortfall99 != null)
        'expected_shortfall_99': expectedShortfall99,
      if (maxConsecutiveWins != null)
        'max_consecutive_wins': maxConsecutiveWins,
      if (maxConsecutiveLosses != null)
        'max_consecutive_losses': maxConsecutiveLosses,
      if (avgTradeDurationHours != null)
        'avg_trade_duration_hours': avgTradeDurationHours,
      if (recoveryFactor != null) 'recovery_factor': recoveryFactor,
    };
  }

  /// Create a copy with modified fields
  AdvancedMetrics copyWith({
    double? sharpeRatio,
    double? calmarRatio,
    double? sortinoRatio,
    double? maxDrawdownPercent,
    double? var95,
    double? var99,
    double? winRate,
    double? profitFactor,
    int? totalTrades,
    int? analysisPeriodDays,
    DateTime? timestamp,
    double? expectedShortfall95,
    double? expectedShortfall99,
    int? maxConsecutiveWins,
    int? maxConsecutiveLosses,
    double? avgTradeDurationHours,
    double? recoveryFactor,
  }) {
    return AdvancedMetrics(
      sharpeRatio: sharpeRatio ?? this.sharpeRatio,
      calmarRatio: calmarRatio ?? this.calmarRatio,
      sortinoRatio: sortinoRatio ?? this.sortinoRatio,
      maxDrawdownPercent: maxDrawdownPercent ?? this.maxDrawdownPercent,
      var95: var95 ?? this.var95,
      var99: var99 ?? this.var99,
      winRate: winRate ?? this.winRate,
      profitFactor: profitFactor ?? this.profitFactor,
      totalTrades: totalTrades ?? this.totalTrades,
      analysisPeriodDays: analysisPeriodDays ?? this.analysisPeriodDays,
      timestamp: timestamp ?? this.timestamp,
      expectedShortfall95: expectedShortfall95 ?? this.expectedShortfall95,
      expectedShortfall99: expectedShortfall99 ?? this.expectedShortfall99,
      maxConsecutiveWins: maxConsecutiveWins ?? this.maxConsecutiveWins,
      maxConsecutiveLosses: maxConsecutiveLosses ?? this.maxConsecutiveLosses,
      avgTradeDurationHours:
          avgTradeDurationHours ?? this.avgTradeDurationHours,
      recoveryFactor: recoveryFactor ?? this.recoveryFactor,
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

  static int _parseInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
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
    return 'AdvancedMetrics('
        'sharpeRatio: ${sharpeRatio.toStringAsFixed(2)}, '
        'calmarRatio: ${calmarRatio.toStringAsFixed(2)}, '
        'winRate: ${winRate.toStringAsFixed(1)}%, '
        'profitFactor: ${profitFactor.toStringAsFixed(2)}, '
        'maxDrawdown: ${maxDrawdownPercent.toStringAsFixed(1)}%'
        ')';
  }
}

/// Risk level classification based on VaR
enum RiskLevel {
  low('Low', 'Low risk portfolio'),
  medium('Medium', 'Moderate risk portfolio'),
  high('High', 'High risk portfolio'),
  veryHigh('Very High', 'Very high risk portfolio');

  const RiskLevel(this.displayName, this.description);

  final String displayName;
  final String description;

  /// Color for UI display (as hex value)
  int get colorValue {
    switch (this) {
      case RiskLevel.low:
        return 0xFF4CAF50; // Green
      case RiskLevel.medium:
        return 0xFFFF9800; // Orange
      case RiskLevel.high:
        return 0xFFFF5722; // Deep Orange
      case RiskLevel.veryHigh:
        return 0xFFF44336; // Red
    }
  }
}

/// Performance rating classification
enum PerformanceRating {
  excellent('Excellent', 'Outstanding performance'),
  good('Good', 'Good performance'),
  fair('Fair', 'Fair performance'),
  poor('Poor', 'Poor performance');

  const PerformanceRating(this.displayName, this.description);

  final String displayName;
  final String description;

  /// Color for UI display (as hex value)
  int get colorValue {
    switch (this) {
      case PerformanceRating.excellent:
        return 0xFF4CAF50; // Green
      case PerformanceRating.good:
        return 0xFF8BC34A; // Light Green
      case PerformanceRating.fair:
        return 0xFFFF9800; // Orange
      case PerformanceRating.poor:
        return 0xFFF44336; // Red
    }
  }
}
