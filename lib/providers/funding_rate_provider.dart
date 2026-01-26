/// Funding Rate Provider
///
/// Provides funding rate information with WebSocket real-time updates
/// Enhanced with caching and improved error handling (Task 26, 27)
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:async';
import 'dart:developer' as developer;
import '../models/funding_rate.dart';
import '../services/funding_rate_service.dart';
import '../utils/error_handler.dart';
import '../utils/performance_utils.dart';
import 'services_provider.dart';

part 'funding_rate_provider.g.dart';

/// Global cache for funding rates
final _fundingRateCache = CacheManager<String, FundingRate>(
  defaultTTL: const Duration(minutes: 2), // Shorter TTL for real-time data
);

/// Provider for Funding Rate Service
@riverpod
FundingRateService fundingRateService(FundingRateServiceRef ref) {
  final mcpService = ref.watch(mcpServiceProvider);
  return FundingRateService(mcpService);
}

/// Provider for Funding Rate
///
/// Fetches current funding rate for a trading pair
///
/// Parameters:
/// - exchange: Exchange name (default: 'kucoin')
/// - pair: Trading pair symbol (e.g., 'BTC-USDT')
///
/// Example:
/// ```dart
/// final fundingRateAsync = ref.watch(
///   fundingRateProvider(exchange: 'kucoin', pair: 'BTC-USDT'),
/// );
/// ```
@riverpod
Future<FundingRate> fundingRate(
  FundingRateRef ref, {
  required String exchange,
  required String pair,
}) async {
  // Task 27.1: Check cache first
  final cacheKey = '${exchange}_$pair';
  final cached = _fundingRateCache.get(cacheKey);
  if (cached != null) {
    developer.log(
      'Returning cached funding rate for $pair on $exchange',
      name: 'FundingRateProvider',
    );
    return cached;
  }

  // Task 26: Enhanced error handling with retry logic
  try {
    developer.log(
      'Fetching funding rate for $pair on $exchange',
      name: 'FundingRateProvider',
    );

    final service = ref.watch(fundingRateServiceProvider);

    // Task 26.2: Use retry logic
    final fundingRate = await ErrorHandler.withRetry(
      operation: () => service.getFundingRate(
        exchange: exchange,
        pair: pair,
      ),
      maxAttempts: 3,
      initialDelay: const Duration(seconds: 1),
    );

    // Cache the result
    _fundingRateCache.set(cacheKey, fundingRate);

    developer.log(
      'Funding rate loaded: ${fundingRate.currentRatePercent.toStringAsFixed(4)}%',
      name: 'FundingRateProvider',
    );

    return fundingRate;
  } catch (e, stackTrace) {
    // Task 26.3: User-friendly error messages
    final classified = ErrorHandler.classify(e);
    developer.log(
      'Error fetching funding rate: ${classified.userMessage}',
      name: 'FundingRateProvider',
      error: e,
      stackTrace: stackTrace,
    );
    rethrow;
  }
}

/// State notifier for managing funding rate with WebSocket updates
///
/// Provides:
/// - Real-time funding rate updates via WebSocket
/// - Manual refresh capability
/// - Alert management
/// - Historical data access
@riverpod
class FundingRateController extends _$FundingRateController {
  String _exchange = 'kucoin';
  String _pair = 'BTC-USDT';
  Timer? _refreshTimer;
  StreamSubscription? _wsSubscription;

  @override
  Future<FundingRate> build({
    required String exchange,
    required String pair,
  }) async {
    _exchange = exchange;
    _pair = pair;

    // Setup periodic refresh (every 5 minutes)
    _setupPeriodicRefresh();

    // Setup WebSocket subscription for real-time updates
    _setupWebSocketUpdates();

    // Cleanup on dispose
    ref.onDispose(() {
      _refreshTimer?.cancel();
      _wsSubscription?.cancel();
    });

    return _fetchFundingRate();
  }

  /// Fetch funding rate from service
  Future<FundingRate> _fetchFundingRate() async {
    try {
      final service = ref.read(fundingRateServiceProvider);
      return await service.getFundingRate(
        exchange: _exchange,
        pair: _pair,
      );
    } catch (e) {
      developer.log(
        'Error fetching funding rate: $e',
        name: 'FundingRateController',
        error: e,
      );
      rethrow;
    }
  }

  /// Setup periodic refresh every 5 minutes
  void _setupPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => refresh(),
    );
  }

  /// Setup WebSocket subscription for real-time updates
  void _setupWebSocketUpdates() {
    // TODO: Implement WebSocket subscription when WebSocket service is ready
    // This would subscribe to funding rate updates and update state automatically
    developer.log(
      'WebSocket updates for funding rate not yet implemented',
      name: 'FundingRateController',
    );
  }

  /// Refresh funding rate manually
  Future<void> refresh() async {
    developer.log(
      'Refreshing funding rate for $_pair on $_exchange',
      name: 'FundingRateController',
    );

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchFundingRate());
  }

  /// Create funding rate alert
  Future<String> createAlert({
    required double threshold,
    FundingAlertType type = FundingAlertType.absolute,
  }) async {
    try {
      developer.log(
        'Creating funding rate alert: threshold=$threshold, type=${type.value}',
        name: 'FundingRateController',
      );

      final service = ref.read(fundingRateServiceProvider);
      final alertId = await service.createFundingRateAlert(
        exchange: _exchange,
        pair: _pair,
        threshold: threshold,
        type: type,
      );

      developer.log(
        'Funding rate alert created: $alertId',
        name: 'FundingRateController',
      );

      return alertId;
    } catch (e) {
      developer.log(
        'Error creating funding rate alert: $e',
        name: 'FundingRateController',
        error: e,
      );
      rethrow;
    }
  }

  /// Get current exchange
  String get currentExchange => _exchange;

  /// Get current pair
  String get currentPair => _pair;

  /// Check if currently loading
  bool get isLoading => state.isLoading;

  /// Check if has error
  bool get hasError => state.hasError;

  /// Check if has data
  bool get hasData => state.hasValue;
}

/// Provider for funding rate alerts
///
/// Fetches all funding rate alerts for a user
@riverpod
Future<List<FundingRateAlert>> fundingRateAlerts(
  FundingRateAlertsRef ref, {
  String? exchange,
  String? pair,
}) async {
  try {
    developer.log(
      'Fetching funding rate alerts',
      name: 'FundingRateAlertsProvider',
    );

    final service = ref.watch(fundingRateServiceProvider);
    final alerts = await service.getFundingRateAlerts(
      exchange: exchange,
      pair: pair,
    );

    developer.log(
      'Loaded ${alerts.length} funding rate alerts',
      name: 'FundingRateAlertsProvider',
    );

    return alerts;
  } catch (e, stackTrace) {
    developer.log(
      'Error fetching funding rate alerts: $e',
      name: 'FundingRateAlertsProvider',
      error: e,
      stackTrace: stackTrace,
    );
    rethrow;
  }
}

/// Provider for historical funding rates
///
/// Fetches historical funding rate data for analysis
@riverpod
Future<List<FundingRate>> historicalFundingRates(
  HistoricalFundingRatesRef ref, {
  required String exchange,
  required String pair,
  DateTime? startTime,
  DateTime? endTime,
  int limit = 100,
}) async {
  try {
    developer.log(
      'Fetching historical funding rates for $pair on $exchange',
      name: 'HistoricalFundingRatesProvider',
    );

    final service = ref.watch(fundingRateServiceProvider);
    final rates = await service.getHistoricalFundingRates(
      exchange: exchange,
      pair: pair,
      startTime: startTime,
      endTime: endTime,
      limit: limit,
    );

    developer.log(
      'Loaded ${rates.length} historical funding rates',
      name: 'HistoricalFundingRatesProvider',
    );

    return rates;
  } catch (e, stackTrace) {
    developer.log(
      'Error fetching historical funding rates: $e',
      name: 'HistoricalFundingRatesProvider',
      error: e,
      stackTrace: stackTrace,
    );
    rethrow;
  }
}

/// Provider for average funding rate
///
/// Calculates average funding rate over a period
@riverpod
Future<double> averageFundingRate(
  AverageFundingRateRef ref, {
  required String exchange,
  required String pair,
  int days = 7,
}) async {
  try {
    developer.log(
      'Calculating average funding rate for $pair on $exchange (last $days days)',
      name: 'AverageFundingRateProvider',
    );

    final service = ref.watch(fundingRateServiceProvider);
    final avgRate = await service.getAverageFundingRate(
      exchange: exchange,
      pair: pair,
      days: days,
    );

    developer.log(
      'Average funding rate: ${(avgRate * 100).toStringAsFixed(4)}%',
      name: 'AverageFundingRateProvider',
    );

    return avgRate;
  } catch (e, stackTrace) {
    developer.log(
      'Error calculating average funding rate: $e',
      name: 'AverageFundingRateProvider',
      error: e,
      stackTrace: stackTrace,
    );
    rethrow;
  }
}

/// Provider for funding rate summary
///
/// Provides a summary of funding rate information for quick display
@riverpod
Future<FundingRateSummary> fundingRateSummary(
  FundingRateSummaryRef ref, {
  required String exchange,
  required String pair,
}) async {
  final currentRate = await ref.watch(
    fundingRateProvider(exchange: exchange, pair: pair).future,
  );

  final avgRate = await ref.watch(
    averageFundingRateProvider(exchange: exchange, pair: pair, days: 7).future,
  );

  return FundingRateSummary(
    currentRate: currentRate.currentRate,
    currentRatePercent: currentRate.currentRatePercent,
    predictedRate: currentRate.predictedRate,
    direction: currentRate.direction,
    severity: currentRate.severity,
    averageRate7d: avgRate,
    timeUntilFunding: currentRate.timeUntilFunding,
    isHigh: currentRate.isHigh,
    isExtreme: currentRate.isExtreme,
  );
}

/// Funding rate summary model
class FundingRateSummary {
  final double currentRate;
  final double currentRatePercent;
  final double predictedRate;
  final FundingDirection direction;
  final FundingSeverity severity;
  final double averageRate7d;
  final Duration timeUntilFunding;
  final bool isHigh;
  final bool isExtreme;

  const FundingRateSummary({
    required this.currentRate,
    required this.currentRatePercent,
    required this.predictedRate,
    required this.direction,
    required this.severity,
    required this.averageRate7d,
    required this.timeUntilFunding,
    required this.isHigh,
    required this.isExtreme,
  });

  /// Check if funding rate is favorable for longs
  bool get isFavorableForLongs => currentRate < 0;

  /// Check if funding rate is favorable for shorts
  bool get isFavorableForShorts => currentRate > 0;

  /// Get recommendation text
  String get recommendation {
    if (isExtreme) {
      return direction == FundingDirection.longsPayShorts
          ? 'Funding rate extremadamente alto - Considerar posiciones short'
          : 'Funding rate extremadamente bajo - Considerar posiciones long';
    } else if (isHigh) {
      return direction == FundingDirection.longsPayShorts
          ? 'Funding rate alto - Longs pagan a shorts'
          : 'Funding rate bajo - Shorts pagan a longs';
    } else {
      return 'Funding rate normal';
    }
  }

  /// Get hours until funding
  int get hoursUntilFunding => timeUntilFunding.inHours;

  /// Get minutes until funding (remainder after hours)
  int get minutesUntilFunding => timeUntilFunding.inMinutes % 60;
}

/// Provider for multiple funding rates
///
/// Fetches funding rates for multiple pairs in parallel
@riverpod
Future<Map<String, FundingRate>> multipleFundingRates(
  MultipleFundingRatesRef ref, {
  required String exchange,
  required List<String> pairs,
}) async {
  try {
    developer.log(
      'Fetching funding rates for ${pairs.length} pairs on $exchange',
      name: 'MultipleFundingRatesProvider',
    );

    final service = ref.watch(fundingRateServiceProvider);

    // Fetch all funding rates in parallel
    final futures = pairs.map((pair) => service.getFundingRate(
          exchange: exchange,
          pair: pair,
        ));

    final rates = await Future.wait(futures);

    // Create map of pair -> funding rate
    final ratesMap = <String, FundingRate>{};
    for (var i = 0; i < pairs.length; i++) {
      ratesMap[pairs[i]] = rates[i];
    }

    developer.log(
      'Loaded funding rates for ${ratesMap.length} pairs',
      name: 'MultipleFundingRatesProvider',
    );

    return ratesMap;
  } catch (e, stackTrace) {
    developer.log(
      'Error fetching multiple funding rates: $e',
      name: 'MultipleFundingRatesProvider',
      error: e,
      stackTrace: stackTrace,
    );
    rethrow;
  }
}
