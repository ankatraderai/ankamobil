/// Pattern Recognition Providers
///
/// Riverpod providers for pattern detection, support/resistance levels,
/// and trading signals
library;

import 'dart:async';
import 'dart:developer' as developer;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/pattern_detection.dart';
import 'services_provider.dart';

part 'pattern_recognition_provider.g.dart';

/// Parameters for pattern detection
class PatternDetectionParams {
  final String exchange;
  final String pair;
  final String timeframe;
  final int? lookbackPeriods;

  const PatternDetectionParams({
    required this.exchange,
    required this.pair,
    required this.timeframe,
    this.lookbackPeriods,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PatternDetectionParams &&
          runtimeType == other.runtimeType &&
          exchange == other.exchange &&
          pair == other.pair &&
          timeframe == other.timeframe &&
          lookbackPeriods == other.lookbackPeriods;

  @override
  int get hashCode =>
      exchange.hashCode ^
      pair.hashCode ^
      timeframe.hashCode ^
      (lookbackPeriods?.hashCode ?? 0);
}

/// Provider for pattern detection
///
/// Detects technical patterns on charts with automatic refresh
/// and error handling with retry logic.
///
/// Requirements: 7.1
@riverpod
class PatternDetectionProvider extends _$PatternDetectionProvider {
  Timer? _refreshTimer;
  int _retryCount = 0;
  static const int _maxRetries = 3;
  static const Duration _refreshInterval = Duration(minutes: 5);

  @override
  Future<List<PatternDetection>> build(PatternDetectionParams params) async {
    // Cancel timer when provider is disposed
    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    return _fetchPatterns(params);
  }

  /// Fetch patterns with retry logic
  Future<List<PatternDetection>> _fetchPatterns(
      PatternDetectionParams params) async {
    try {
      developer.log(
        'Fetching patterns for ${params.pair} on ${params.exchange}',
        name: 'PatternDetectionProvider',
      );

      final service = ref.read(patternRecognitionServiceProvider);
      final patterns = await service.detectPatterns(
        exchange: params.exchange,
        pair: params.pair,
        timeframe: params.timeframe,
        lookbackPeriods: params.lookbackPeriods,
      );

      _retryCount = 0; // Reset retry count on success

      // Setup auto-refresh
      _setupAutoRefresh(params);

      developer.log(
        'Fetched ${patterns.length} patterns',
        name: 'PatternDetectionProvider',
      );

      return patterns;
    } catch (e) {
      developer.log(
        'Error fetching patterns: $e',
        name: 'PatternDetectionProvider',
        error: e,
      );

      // Retry logic with exponential backoff
      if (_retryCount < _maxRetries) {
        _retryCount++;
        final delay = Duration(seconds: _retryCount * 2);
        developer.log(
          'Retrying in ${delay.inSeconds}s (attempt $_retryCount/$_maxRetries)',
          name: 'PatternDetectionProvider',
        );
        await Future.delayed(delay);
        return await _fetchPatterns(params);
      }

      rethrow;
    }
  }

  /// Setup automatic refresh timer
  void _setupAutoRefresh(PatternDetectionParams params) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      refresh(params);
    });
  }

  /// Manually refresh patterns
  Future<void> refresh(PatternDetectionParams params) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchPatterns(params));
  }

  /// Filter patterns by confidence level
  List<PatternDetection> filterByConfidence(double minConfidence) {
    return state.value
            ?.where((pattern) => pattern.confidence >= minConfidence)
            .toList() ??
        [];
  }

  /// Get high confidence patterns only
  List<PatternDetection> getHighConfidencePatterns() {
    return filterByConfidence(0.7);
  }

  /// Filter patterns by type
  List<PatternDetection> filterByType(String patternType) {
    return state.value
            ?.where((pattern) =>
                pattern.patternType.toLowerCase() == patternType.toLowerCase())
            .toList() ??
        [];
  }

  /// Filter patterns by category
  List<PatternDetection> filterByCategory(PatternCategory category) {
    return state.value
            ?.where((pattern) => pattern.category == category)
            .toList() ??
        [];
  }

  /// Get completed patterns
  List<PatternDetection> getCompletedPatterns() {
    return state.value?.where((pattern) => pattern.isComplete).toList() ?? [];
  }

  /// Get bullish patterns
  List<PatternDetection> getBullishPatterns() {
    return state.value?.where((pattern) => pattern.isBullish).toList() ?? [];
  }

  /// Get bearish patterns
  List<PatternDetection> getBearishPatterns() {
    return state.value?.where((pattern) => pattern.isBearish).toList() ?? [];
  }
}

/// Parameters for support/resistance detection
class SupportResistanceParams {
  final String exchange;
  final String pair;
  final String timeframe;
  final int? lookbackPeriods;
  final int? minTouches;

  const SupportResistanceParams({
    required this.exchange,
    required this.pair,
    required this.timeframe,
    this.lookbackPeriods,
    this.minTouches,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SupportResistanceParams &&
          runtimeType == other.runtimeType &&
          exchange == other.exchange &&
          pair == other.pair &&
          timeframe == other.timeframe &&
          lookbackPeriods == other.lookbackPeriods &&
          minTouches == other.minTouches;

  @override
  int get hashCode =>
      exchange.hashCode ^
      pair.hashCode ^
      timeframe.hashCode ^
      (lookbackPeriods?.hashCode ?? 0) ^
      (minTouches?.hashCode ?? 0);
}

/// Provider for support and resistance levels
///
/// Detects key price levels with automatic refresh and filtering.
///
/// Requirements: 7.3
@riverpod
class SupportResistanceProvider extends _$SupportResistanceProvider {
  Timer? _refreshTimer;
  int _retryCount = 0;
  static const int _maxRetries = 3;
  static const Duration _refreshInterval = Duration(minutes: 10);

  @override
  Future<List<SupportResistanceLevel>> build(
      SupportResistanceParams params) async {
    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    return _fetchLevels(params);
  }

  /// Fetch levels with retry logic
  Future<List<SupportResistanceLevel>> _fetchLevels(
      SupportResistanceParams params) async {
    try {
      developer.log(
        'Fetching support/resistance levels for ${params.pair}',
        name: 'SupportResistanceProvider',
      );

      final service = ref.read(patternRecognitionServiceProvider);
      final levels = await service.detectLevels(
        exchange: params.exchange,
        pair: params.pair,
        timeframe: params.timeframe,
        lookbackPeriods: params.lookbackPeriods,
        minTouches: params.minTouches,
      );

      _retryCount = 0;
      _setupAutoRefresh(params);

      developer.log(
        'Fetched ${levels.length} support/resistance levels',
        name: 'SupportResistanceProvider',
      );

      return levels;
    } catch (e) {
      developer.log(
        'Error fetching support/resistance levels: $e',
        name: 'SupportResistanceProvider',
        error: e,
      );

      if (_retryCount < _maxRetries) {
        _retryCount++;
        final delay = Duration(seconds: _retryCount * 2);
        await Future.delayed(delay);
        return _fetchLevels(params);
      }

      rethrow;
    }
  }

  void _setupAutoRefresh(SupportResistanceParams params) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      refresh(params);
    });
  }

  Future<void> refresh(SupportResistanceParams params) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchLevels(params));
  }

  /// Get support levels only
  List<SupportResistanceLevel> getSupportLevels() {
    return state.value
            ?.where((level) => level.type == LevelType.support)
            .toList() ??
        [];
  }

  /// Get resistance levels only
  List<SupportResistanceLevel> getResistanceLevels() {
    return state.value
            ?.where((level) => level.type == LevelType.resistance)
            .toList() ??
        [];
  }

  /// Get strong levels only
  List<SupportResistanceLevel> getStrongLevels() {
    return state.value?.where((level) => level.isStrong).toList() ?? [];
  }

  /// Get levels near current price
  List<SupportResistanceLevel> getLevelsNearPrice(
    double currentPrice,
    double percentRange,
  ) {
    return state.value?.where((level) {
          final diff = (level.price - currentPrice).abs();
          final percentDiff = (diff / currentPrice) * 100;
          return percentDiff <= percentRange;
        }).toList() ??
        [];
  }

  /// Get nearest support level below price
  SupportResistanceLevel? getNearestSupportBelow(double currentPrice) {
    final supports = getSupportLevels()
        .where((level) => level.price < currentPrice)
        .toList()
      ..sort((a, b) => b.price.compareTo(a.price));
    return supports.isNotEmpty ? supports.first : null;
  }

  /// Get nearest resistance level above price
  SupportResistanceLevel? getNearestResistanceAbove(double currentPrice) {
    final resistances = getResistanceLevels()
        .where((level) => level.price > currentPrice)
        .toList()
      ..sort((a, b) => a.price.compareTo(b.price));
    return resistances.isNotEmpty ? resistances.first : null;
  }
}

/// Parameters for trading signals
class TradingSignalsParams {
  final String exchange;
  final String pair;
  final String timeframe;
  final double? minConfidence;
  final bool? includePatterns;
  final bool? includeLevels;

  const TradingSignalsParams({
    required this.exchange,
    required this.pair,
    required this.timeframe,
    this.minConfidence,
    this.includePatterns,
    this.includeLevels,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TradingSignalsParams &&
          runtimeType == other.runtimeType &&
          exchange == other.exchange &&
          pair == other.pair &&
          timeframe == other.timeframe &&
          minConfidence == other.minConfidence &&
          includePatterns == other.includePatterns &&
          includeLevels == other.includeLevels;

  @override
  int get hashCode =>
      exchange.hashCode ^
      pair.hashCode ^
      timeframe.hashCode ^
      (minConfidence?.hashCode ?? 0) ^
      (includePatterns?.hashCode ?? 0) ^
      (includeLevels?.hashCode ?? 0);
}

/// Provider for trading signals
///
/// Generates actionable trading signals from patterns and levels.
///
/// Requirements: 7.5
@riverpod
class TradingSignalsProvider extends _$TradingSignalsProvider {
  Timer? _refreshTimer;
  int _retryCount = 0;
  static const int _maxRetries = 3;
  static const Duration _refreshInterval = Duration(minutes: 3);

  @override
  Future<List<TradingSignal>> build(TradingSignalsParams params) async {
    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    return _fetchSignals(params);
  }

  Future<List<TradingSignal>> _fetchSignals(TradingSignalsParams params) async {
    try {
      developer.log(
        'Fetching trading signals for ${params.pair}',
        name: 'TradingSignalsProvider',
      );

      final service = ref.read(patternRecognitionServiceProvider);
      final signals = await service.generateSignals(
        exchange: params.exchange,
        pair: params.pair,
        timeframe: params.timeframe,
        minConfidence: params.minConfidence,
        includePatterns: params.includePatterns,
        includeLevels: params.includeLevels,
      );

      _retryCount = 0;
      _setupAutoRefresh(params);

      developer.log(
        'Fetched ${signals.length} trading signals',
        name: 'TradingSignalsProvider',
      );

      return signals;
    } catch (e) {
      developer.log(
        'Error fetching trading signals: $e',
        name: 'TradingSignalsProvider',
        error: e,
      );

      if (_retryCount < _maxRetries) {
        _retryCount++;
        final delay = Duration(seconds: _retryCount * 2);
        await Future.delayed(delay);
        return _fetchSignals(params);
      }

      rethrow;
    }
  }

  void _setupAutoRefresh(TradingSignalsParams params) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      refresh(params);
    });
  }

  Future<void> refresh(TradingSignalsParams params) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchSignals(params));
  }

  /// Get buy signals only
  List<TradingSignal> getBuySignals() {
    return state.value?.where((signal) => signal.isBuy).toList() ?? [];
  }

  /// Get sell signals only
  List<TradingSignal> getSellSignals() {
    return state.value?.where((signal) => signal.isSell).toList() ?? [];
  }

  /// Get strong signals only
  List<TradingSignal> getStrongSignals() {
    return state.value?.where((signal) => signal.isStrong).toList() ?? [];
  }

  /// Get signals with good risk/reward
  List<TradingSignal> getGoodRiskRewardSignals() {
    return state.value?.where((signal) => signal.hasGoodRiskReward).toList() ??
        [];
  }

  /// Filter signals by direction
  List<TradingSignal> filterByDirection(SignalDirection direction) {
    return state.value
            ?.where((signal) => signal.direction == direction)
            .toList() ??
        [];
  }

  /// Filter signals by minimum strength
  List<TradingSignal> filterByStrength(double minStrength) {
    return state.value
            ?.where((signal) => signal.strength >= minStrength)
            .toList() ??
        [];
  }

  /// Get most recent signal
  TradingSignal? getMostRecentSignal() {
    final signals = state.value;
    if (signals == null || signals.isEmpty) return null;

    return signals
        .reduce((a, b) => a.generatedAt.isAfter(b.generatedAt) ? a : b);
  }

  /// Get signals sorted by strength
  List<TradingSignal> getSignalsSortedByStrength() {
    final signals = state.value;
    if (signals == null) return [];

    return [...signals]..sort((a, b) => b.strength.compareTo(a.strength));
  }
}

/// Provider for pattern notification subscriptions
///
/// Manages subscriptions to pattern completion notifications.
@riverpod
class PatternNotificationSubscription
    extends _$PatternNotificationSubscription {
  @override
  Future<String?> build() async {
    return null;
  }

  /// Subscribe to pattern notifications
  Future<void> subscribe({
    required String exchange,
    required String pair,
    List<String>? patternTypes,
    double? minConfidence,
  }) async {
    try {
      developer.log(
        'Subscribing to pattern notifications for $pair',
        name: 'PatternNotificationSubscription',
      );

      final service = ref.read(patternRecognitionServiceProvider);
      final subscriptionId = await service.subscribeToPatternNotifications(
        exchange: exchange,
        pair: pair,
        patternTypes: patternTypes,
        minConfidence: minConfidence,
      );

      state = AsyncValue.data(subscriptionId);

      developer.log(
        'Subscribed to pattern notifications: $subscriptionId',
        name: 'PatternNotificationSubscription',
      );
    } catch (e) {
      developer.log(
        'Error subscribing to pattern notifications: $e',
        name: 'PatternNotificationSubscription',
        error: e,
      );
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Unsubscribe from pattern notifications
  Future<void> unsubscribe() async {
    final subscriptionId = state.value;
    if (subscriptionId == null) return;

    try {
      developer.log(
        'Unsubscribing from pattern notifications: $subscriptionId',
        name: 'PatternNotificationSubscription',
      );

      final service = ref.read(patternRecognitionServiceProvider);
      await service.unsubscribeFromPatternNotifications(
        subscriptionId: subscriptionId,
      );

      state = const AsyncValue.data(null);

      developer.log(
        'Unsubscribed from pattern notifications',
        name: 'PatternNotificationSubscription',
      );
    } catch (e) {
      developer.log(
        'Error unsubscribing from pattern notifications: $e',
        name: 'PatternNotificationSubscription',
        error: e,
      );
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Check if subscribed
  bool get isSubscribed => state.value != null;
}

/// Provider for pattern statistics
@riverpod
Future<Map<String, dynamic>> patternStatistics(
  PatternStatisticsRef ref, {
  String? exchange,
  String? pair,
  String? timeframe,
  DateTime? startDate,
  DateTime? endDate,
}) async {
  developer.log(
    'Fetching pattern statistics',
    name: 'patternStatisticsProvider',
  );

  final service = ref.read(patternRecognitionServiceProvider);
  return service.getPatternStatistics(
    exchange: exchange,
    pair: pair,
    timeframe: timeframe,
    startDate: startDate,
    endDate: endDate,
  );
}

/// Provider for recommended patterns
@riverpod
Future<List<PatternDetection>> recommendedPatterns(
  RecommendedPatternsRef ref, {
  required String exchange,
  required String pair,
  required String timeframe,
  int limit = 5,
}) async {
  developer.log(
    'Fetching recommended patterns for $pair',
    name: 'recommendedPatternsProvider',
  );

  final service = ref.read(patternRecognitionServiceProvider);
  return service.getRecommendedPatterns(
    exchange: exchange,
    pair: pair,
    timeframe: timeframe,
    limit: limit,
  );
}
