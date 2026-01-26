/// Advanced Metrics Provider
///
/// Provides advanced portfolio metrics with period selection and error handling
/// Enhanced with caching and improved error handling (Task 26, 27)
library;

import 'dart:core';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:developer' as developer;
import '../models/advanced_metrics.dart';
import '../utils/error_handler.dart';
import '../utils/performance_utils.dart';
import 'services_provider.dart';

part 'advanced_metrics_provider.g.dart';

/// Global cache for advanced metrics
final _metricsCache = CacheManager<String, AdvancedMetrics>(
  defaultTTL: const Duration(minutes: 5),
);

/// Provider for Advanced Portfolio Metrics
///
/// Fetches advanced metrics including Sharpe ratio, VaR, Calmar ratio, etc.
/// Supports period selection and automatic error handling with retry logic.
///
/// Parameters:
/// - exchange: Exchange name (default: 'kucoin')
/// - periodDays: Analysis period in days (default: 30)
///
/// Example:
/// ```dart
/// final metricsAsync = ref.watch(
///   advancedMetricsProvider(exchange: 'kucoin', periodDays: 30),
/// );
/// ```
@riverpod
Future<AdvancedMetrics> advancedMetrics(
  AdvancedMetricsRef ref, {
  String exchange = 'kucoin',
  int periodDays = 30,
}) async {
  // Task 27.1: Check cache first
  final cacheKey = '${exchange}_$periodDays';
  final cached = _metricsCache.get(cacheKey);
  if (cached != null) {
    developer.log(
      'Returning cached metrics for $exchange (period: $periodDays days)',
      name: 'AdvancedMetricsProvider',
    );
    return cached;
  }

  // Task 26: Enhanced error handling with retry logic
  try {
    developer.log(
      'Fetching advanced metrics for $exchange (period: $periodDays days)',
      name: 'AdvancedMetricsProvider',
    );

    final mcpService = ref.watch(mcpServiceProvider);

    // Task 26.2: Use retry logic with exponential backoff
    final result = await ErrorHandler.withRetry(
      operation: () => mcpService.getAdvancedPortfolioMetrics(
        exchange: exchange,
        periodDays: periodDays,
      ),
      maxAttempts: 3,
      initialDelay: const Duration(seconds: 1),
    );

    final metrics = AdvancedMetrics.fromJsonSafe(result);

    // Cache the result
    _metricsCache.set(cacheKey, metrics);

    developer.log(
      'Advanced metrics loaded: Sharpe=${metrics.sharpeRatio.toStringAsFixed(2)}, '
      'WinRate=${metrics.winRate.toStringAsFixed(1)}%',
      name: 'AdvancedMetricsProvider',
    );

    return metrics;
  } catch (e, stackTrace) {
    // Task 26.3: User-friendly error messages
    final classified = ErrorHandler.classify(e);
    developer.log(
      'Error fetching advanced metrics: ${classified.userMessage}',
      name: 'AdvancedMetricsProvider',
      error: e,
      stackTrace: stackTrace,
    );
    rethrow;
  }
}

/// State notifier for managing advanced metrics with period selection
///
/// Provides methods for:
/// - Changing analysis period
/// - Refreshing metrics
/// - Error handling with retry
@riverpod
class AdvancedMetricsController extends _$AdvancedMetricsController {
  String _exchange = 'kucoin';
  int _periodDays = 30;
  int _retryCount = 0;
  static const int _maxRetries = 3;

  @override
  Future<AdvancedMetrics> build({
    String exchange = 'kucoin',
    int periodDays = 30,
  }) async {
    _exchange = exchange;
    _periodDays = periodDays;
    _retryCount = 0;

    return _fetchMetrics();
  }

  /// Fetch metrics with retry logic
  Future<AdvancedMetrics> _fetchMetrics() async {
    try {
      final mcpService = ref.read(mcpServiceProvider);

      final result = await mcpService.getAdvancedPortfolioMetrics(
        exchange: _exchange,
        periodDays: _periodDays,
      );

      _retryCount = 0; // Reset retry count on success
      return AdvancedMetrics.fromJsonSafe(result);
    } catch (e) {
      developer.log(
        'Error fetching metrics (attempt ${_retryCount + 1}/$_maxRetries): $e',
        name: 'AdvancedMetricsController',
        error: e,
      );

      if (_retryCount < _maxRetries) {
        _retryCount++;
        // Exponential backoff: 1s, 2s, 4s
        await Future.delayed(Duration(seconds: 1 << (_retryCount - 1)));
        return _fetchMetrics();
      }

      rethrow;
    }
  }

  /// Change analysis period and refresh metrics
  Future<void> changePeriod(int newPeriodDays) async {
    if (newPeriodDays == _periodDays) return;

    developer.log(
      'Changing period from $_periodDays to $newPeriodDays days',
      name: 'AdvancedMetricsController',
    );

    _periodDays = newPeriodDays;
    _retryCount = 0;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchMetrics());
  }

  /// Change exchange and refresh metrics
  Future<void> changeExchange(String newExchange) async {
    if (newExchange == _exchange) return;

    developer.log(
      'Changing exchange from $_exchange to $newExchange',
      name: 'AdvancedMetricsController',
    );

    _exchange = newExchange;
    _retryCount = 0;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchMetrics());
  }

  /// Refresh metrics with current settings
  Future<void> refresh() async {
    developer.log(
      'Refreshing metrics for $_exchange (period: $_periodDays days)',
      name: 'AdvancedMetricsController',
    );

    _retryCount = 0;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchMetrics());
  }

  /// Retry after error
  Future<void> retry() async {
    developer.log(
      'Retrying metrics fetch',
      name: 'AdvancedMetricsController',
    );

    _retryCount = 0;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchMetrics());
  }

  /// Get current period
  int get currentPeriod => _periodDays;

  /// Get current exchange
  String get currentExchange => _exchange;

  /// Check if currently loading
  bool get isLoading => state.isLoading;

  /// Check if has error
  bool get hasError => state.hasError;

  /// Check if has data
  bool get hasData => state.hasValue;
}

/// Provider for available period options
@riverpod
List<PeriodOption> availablePeriods(AvailablePeriodsRef ref) {
  return [
    const PeriodOption(days: 7, label: '7 días', description: 'Última semana'),
    const PeriodOption(
        days: 14, label: '14 días', description: 'Últimas 2 semanas'),
    const PeriodOption(days: 30, label: '30 días', description: 'Último mes'),
    const PeriodOption(
        days: 60, label: '60 días', description: 'Últimos 2 meses'),
    const PeriodOption(
        days: 90, label: '90 días', description: 'Últimos 3 meses'),
    const PeriodOption(
        days: 180, label: '180 días', description: 'Últimos 6 meses'),
    const PeriodOption(days: 365, label: '365 días', description: 'Último año'),
  ];
}

/// Period option model
class PeriodOption {
  final int days;
  final String label;
  final String description;

  const PeriodOption({
    required this.days,
    required this.label,
    required this.description,
  });

  @override
  bool operator ==(covariant PeriodOption other) {
    if (identical(this, other)) return true;
    return days == other.days;
  }

  @override
  int get hashCode => days.hashCode;
}

/// Provider for metrics summary
///
/// Provides a quick summary of key metrics for display in cards
@riverpod
Future<MetricsSummary> metricsSummary(
  MetricsSummaryRef ref, {
  String exchange = 'kucoin',
  int periodDays = 30,
}) async {
  final metrics = await ref.watch(
    advancedMetricsProvider(exchange: exchange, periodDays: periodDays).future,
  );

  return MetricsSummary(
    sharpeRatio: metrics.sharpeRatio,
    winRate: metrics.winRate,
    profitFactor: metrics.profitFactor,
    maxDrawdown: metrics.maxDrawdownPercent,
    performanceRating: metrics.performanceRating,
    riskLevel: metrics.riskLevel,
  );
}

/// Metrics summary model for quick display
class MetricsSummary {
  final double sharpeRatio;
  final double winRate;
  final double profitFactor;
  final double maxDrawdown;
  final PerformanceRating performanceRating;
  final RiskLevel riskLevel;

  const MetricsSummary({
    required this.sharpeRatio,
    required this.winRate,
    required this.profitFactor,
    required this.maxDrawdown,
    required this.performanceRating,
    required this.riskLevel,
  });

  /// Check if overall performance is good
  bool get isGoodPerformance =>
      performanceRating == PerformanceRating.excellent ||
      performanceRating == PerformanceRating.good;

  /// Check if risk is acceptable
  bool get isAcceptableRisk =>
      riskLevel == RiskLevel.low || riskLevel == RiskLevel.medium;

  /// Get overall health status
  HealthStatus get healthStatus {
    if (isGoodPerformance && isAcceptableRisk) {
      return HealthStatus.healthy;
    } else if (isGoodPerformance || isAcceptableRisk) {
      return HealthStatus.warning;
    } else {
      return HealthStatus.critical;
    }
  }
}

/// Health status enum
enum HealthStatus {
  healthy,
  warning,
  critical,
}
