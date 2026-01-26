/// Scalping Providers
///
/// Riverpod providers for scalping opportunity analysis, signals,
/// and bot management
library;

import 'dart:async';
import 'dart:developer' as developer;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/scalping_opportunity.dart';
import '../services/scalping_notification_service.dart';
import '../services/scalping_cache_service.dart';
import 'services_provider.dart';

part 'scalping_provider.g.dart';

/// Parameters for scalping opportunity analysis
class ScalpingOpportunityParams {
  final String exchange;
  final String pair;

  const ScalpingOpportunityParams({
    required this.exchange,
    required this.pair,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScalpingOpportunityParams &&
          runtimeType == other.runtimeType &&
          exchange == other.exchange &&
          pair == other.pair;

  @override
  int get hashCode => exchange.hashCode ^ pair.hashCode;
}

/// Provider for scalping opportunity analysis
///
/// Analyzes market conditions for scalping opportunities with
/// periodic refresh and quality filtering.
///
/// Requirements: 8.2, 8.3
@riverpod
class ScalpingOpportunityProvider extends _$ScalpingOpportunityProvider {
  Timer? _refreshTimer;
  int _retryCount = 0;
  static const int _maxRetries = 3;
  static const Duration _refreshInterval = Duration(seconds: 30);

  @override
  Future<ScalpingOpportunity?> build(ScalpingOpportunityParams params) async {
    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    return _fetchOpportunity(params);
  }

  /// Fetch scalping opportunity with retry logic and caching
  Future<ScalpingOpportunity?> _fetchOpportunity(
      ScalpingOpportunityParams params) async {
    // Try to get from cache first (stale-while-revalidate)
    final cacheService = ScalpingCacheService();
    final cached = cacheService.getCachedOpportunity(
      params.exchange,
      params.pair,
    );

    // Return cached data immediately if available
    if (cached != null) {
      developer.log(
        'Returning cached opportunity for ${params.pair}',
        name: 'ScalpingOpportunityProvider',
      );
      // Fetch fresh data in background
      _fetchFreshOpportunity(params);
      return cached;
    }

    // No cache, fetch fresh data
    return _fetchFreshOpportunity(params);
  }

  /// Fetch fresh opportunity data from backend
  Future<ScalpingOpportunity?> _fetchFreshOpportunity(
      ScalpingOpportunityParams params) async {
    try {
      developer.log(
        'Analyzing scalping opportunity for ${params.pair} on ${params.exchange}',
        name: 'ScalpingOpportunityProvider',
      );

      final mcpService = ref.read(mcpServiceProvider);
      final result = await mcpService.analyzeScalpingOpportunity(
        exchange: params.exchange,
        pair: params.pair,
      );

      // Parse the opportunity from result
      final opportunityData = result['opportunity'] as Map<String, dynamic>?;
      if (opportunityData == null) {
        developer.log(
          'No scalping opportunity found',
          name: 'ScalpingOpportunityProvider',
        );
        return null;
      }

      final opportunity = ScalpingOpportunity.fromJsonSafe(opportunityData);

      // Cache the result
      final cacheService = ScalpingCacheService();
      await cacheService.cacheOpportunity(
        params.exchange,
        params.pair,
        opportunity,
      );

      _retryCount = 0; // Reset retry count on success
      _setupAutoRefresh(params);

      developer.log(
        'Scalping opportunity analyzed: score ${opportunity.opportunityScore}',
        name: 'ScalpingOpportunityProvider',
      );

      // Notify if opportunity is excellent (score >= 9)
      if (opportunity.isExcellentOpportunity) {
        ScalpingNotificationService().notifyExcellentOpportunity(opportunity);
      } else if (opportunity.isGoodOpportunity) {
        // Optionally notify for good opportunities too
        // ScalpingNotificationService().notifyGoodOpportunity(opportunity);
      }

      return opportunity;
    } catch (e) {
      developer.log(
        'Error analyzing scalping opportunity: $e',
        name: 'ScalpingOpportunityProvider',
        error: e,
      );

      // Retry logic with exponential backoff
      if (_retryCount < _maxRetries) {
        _retryCount++;
        final delay = Duration(seconds: _retryCount * 2);
        developer.log(
          'Retrying in ${delay.inSeconds}s (attempt $_retryCount/$_maxRetries)',
          name: 'ScalpingOpportunityProvider',
        );
        await Future.delayed(delay);
        return _fetchFreshOpportunity(params);
      }

      rethrow;
    }
  }

  /// Setup automatic refresh timer (every 30 seconds for scalping)
  void _setupAutoRefresh(ScalpingOpportunityParams params) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      refresh(params);
    });
  }

  /// Manually refresh opportunity
  Future<void> refresh(ScalpingOpportunityParams params) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchOpportunity(params));
  }

  /// Check if current opportunity is good (score >= 8.0)
  bool get isGoodOpportunity => state.value?.isGoodOpportunity ?? false;

  /// Check if current opportunity is excellent (score >= 9.0)
  bool get isExcellentOpportunity =>
      state.value?.isExcellentOpportunity ?? false;

  /// Check if current opportunity has high confidence
  bool get hasHighConfidence => state.value?.hasHighConfidence ?? false;

  /// Check if current opportunity has favorable risk/reward
  bool get hasFavorableRiskReward =>
      state.value?.hasFavorableRiskReward ?? false;

  /// Get opportunity quality
  OpportunityQuality? get quality => state.value?.quality;
}

/// Parameters for scalping signals
class ScalpingSignalsParams {
  final String exchange;
  final String pair;
  final double? minScore;

  const ScalpingSignalsParams({
    required this.exchange,
    required this.pair,
    this.minScore,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScalpingSignalsParams &&
          runtimeType == other.runtimeType &&
          exchange == other.exchange &&
          pair == other.pair &&
          minScore == other.minScore;

  @override
  int get hashCode =>
      exchange.hashCode ^ pair.hashCode ^ (minScore?.hashCode ?? 0);
}

/// Provider for scalping signals
///
/// Retrieves real-time scalping signals with automatic refresh.
///
/// Requirements: 8.5
@riverpod
class ScalpingSignalsProvider extends _$ScalpingSignalsProvider {
  Timer? _refreshTimer;
  int _retryCount = 0;
  static const int _maxRetries = 3;
  static const Duration _refreshInterval = Duration(seconds: 15);

  @override
  Future<List<ScalpingSignal>> build(ScalpingSignalsParams params) async {
    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    return _fetchSignals(params);
  }

  Future<List<ScalpingSignal>> _fetchSignals(
      ScalpingSignalsParams params) async {
    // Try cache first (stale-while-revalidate)
    final cacheService = ScalpingCacheService();
    final cached = cacheService.getCachedSignals(
      params.exchange,
      params.pair,
    );

    if (cached != null) {
      developer.log(
        'Returning cached signals for ${params.pair}',
        name: 'ScalpingSignalsProvider',
      );
      // Fetch fresh data in background
      _fetchFreshSignals(params);
      return cached;
    }

    return _fetchFreshSignals(params);
  }

  Future<List<ScalpingSignal>> _fetchFreshSignals(
      ScalpingSignalsParams params) async {
    try {
      developer.log(
        'Fetching scalping signals for ${params.pair}',
        name: 'ScalpingSignalsProvider',
      );

      final mcpService = ref.read(mcpServiceProvider);
      final result = await mcpService.getScalpingSignals(
        exchange: params.exchange,
        pair: params.pair,
        minScore: params.minScore ?? 0.0,
      );

      final signalsData = result['signals'] as List? ?? [];
      final signals = signalsData
          .map((s) => ScalpingSignal.fromJson(s as Map<String, dynamic>))
          .toList();

      // Cache the results
      final cacheService = ScalpingCacheService();
      await cacheService.cacheSignals(
        params.exchange,
        params.pair,
        signals,
      );

      _retryCount = 0;
      _setupAutoRefresh(params);

      developer.log(
        'Fetched ${signals.length} scalping signals',
        name: 'ScalpingSignalsProvider',
      );

      return signals;
    } catch (e) {
      developer.log(
        'Error fetching scalping signals: $e',
        name: 'ScalpingSignalsProvider',
        error: e,
      );

      if (_retryCount < _maxRetries) {
        _retryCount++;
        final delay = Duration(seconds: _retryCount * 2);
        await Future.delayed(delay);
        return _fetchFreshSignals(params);
      }

      rethrow;
    }
  }

  void _setupAutoRefresh(ScalpingSignalsParams params) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      refresh(params);
    });
  }

  Future<void> refresh(ScalpingSignalsParams params) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchSignals(params));
  }

  /// Get long signals only
  List<ScalpingSignal> getLongSignals() {
    return state.value?.where((signal) => signal.isLong).toList() ?? [];
  }

  /// Get short signals only
  List<ScalpingSignal> getShortSignals() {
    return state.value?.where((signal) => signal.isShort).toList() ?? [];
  }

  /// Get good signals only (score >= 8.0)
  List<ScalpingSignal> getGoodSignals() {
    return state.value?.where((signal) => signal.isGoodSignal).toList() ?? [];
  }

  /// Get signals sorted by score
  List<ScalpingSignal> getSignalsSortedByScore() {
    final signals = state.value;
    if (signals == null) return [];

    return [...signals]..sort((a, b) => b.score.compareTo(a.score));
  }

  /// Get most recent signal
  ScalpingSignal? getMostRecentSignal() {
    final signals = state.value;
    if (signals == null || signals.isEmpty) return null;

    return signals
        .reduce((a, b) => a.generatedAt.isAfter(b.generatedAt) ? a : b);
  }
}

/// Parameters for scalping bot
class ScalpingBotParams {
  final String exchange;
  final String pair;

  const ScalpingBotParams({
    required this.exchange,
    required this.pair,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScalpingBotParams &&
          runtimeType == other.runtimeType &&
          exchange == other.exchange &&
          pair == other.pair;

  @override
  int get hashCode => exchange.hashCode ^ pair.hashCode;
}

/// Provider for scalping bot status
///
/// Manages scalping bot state and provides control methods.
///
/// Requirements: 8.6, 8.8
@riverpod
class ScalpingBotStatusProvider extends _$ScalpingBotStatusProvider {
  Timer? _refreshTimer;
  static const Duration _refreshInterval = Duration(seconds: 5);

  @override
  Future<Map<String, dynamic>> build(ScalpingBotParams params) async {
    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    return _fetchStatus(params);
  }

  Future<Map<String, dynamic>> _fetchStatus(ScalpingBotParams params) async {
    // Try cache first
    final cacheService = ScalpingCacheService();
    final cached = cacheService.getCachedBotStatus(
      params.exchange,
      params.pair,
    );

    if (cached != null) {
      developer.log(
        'Returning cached bot status for ${params.pair}',
        name: 'ScalpingBotStatusProvider',
      );
      // Fetch fresh in background
      _fetchFreshStatus(params);
      return cached;
    }

    return _fetchFreshStatus(params);
  }

  Future<Map<String, dynamic>> _fetchFreshStatus(
      ScalpingBotParams params) async {
    try {
      final mcpService = ref.read(mcpServiceProvider);
      final status = await mcpService.getScalpingBotStatus(
        exchange: params.exchange,
        pair: params.pair,
      );

      // Cache the status
      final cacheService = ScalpingCacheService();
      await cacheService.cacheBotStatus(
        params.exchange,
        params.pair,
        status,
      );

      // Setup auto-refresh if bot is running
      final isRunning = status['running'] as bool? ?? false;
      if (isRunning) {
        _setupAutoRefresh(params);
      } else {
        _refreshTimer?.cancel();
      }

      return status;
    } catch (e) {
      developer.log(
        'Error fetching scalping bot status: $e',
        name: 'ScalpingBotStatusProvider',
        error: e,
      );
      rethrow;
    }
  }

  void _setupAutoRefresh(ScalpingBotParams params) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      refresh(params);
    });
  }

  Future<void> refresh(ScalpingBotParams params) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchStatus(params));
  }

  /// Start the scalping bot
  Future<void> start({
    required ScalpingBotConfig config,
  }) async {
    try {
      developer.log(
        'Starting scalping bot for ${config.symbol}',
        name: 'ScalpingBotStatusProvider',
      );

      // Save config to cache for persistence
      final cacheService = ScalpingCacheService();
      await cacheService.saveBotConfig(
        config.exchange,
        config.symbol,
        config,
      );

      final mcpService = ref.read(mcpServiceProvider);
      await mcpService.startScalpingBot(
        exchange: config.exchange,
        pair: config.symbol,
        maxPositionSize: config.maxPositionSize,
        minProfitPercent: config.minProfitPercent,
        maxLossPercent: config.maxLossPercent,
      );

      // Refresh status after starting
      final params = ScalpingBotParams(
        exchange: config.exchange,
        pair: config.symbol,
      );
      await refresh(params);

      developer.log(
        'Scalping bot started successfully',
        name: 'ScalpingBotStatusProvider',
      );

      // Notify bot started
      ScalpingNotificationService().notifyBotStarted(config.symbol);
    } catch (e) {
      developer.log(
        'Error starting scalping bot: $e',
        name: 'ScalpingBotStatusProvider',
        error: e,
      );

      // Notify error
      ScalpingNotificationService().notifyBotError(
        symbol: config.symbol,
        error: e.toString(),
      );

      rethrow;
    }
  }

  /// Stop the scalping bot
  Future<void> stop(ScalpingBotParams params) async {
    try {
      developer.log(
        'Stopping scalping bot for ${params.pair}',
        name: 'ScalpingBotStatusProvider',
      );

      final mcpService = ref.read(mcpServiceProvider);
      await mcpService.stopScalpingBot(
        exchange: params.exchange,
        pair: params.pair,
      );

      // Refresh status after stopping
      await refresh(params);

      developer.log(
        'Scalping bot stopped successfully',
        name: 'ScalpingBotStatusProvider',
      );

      // Notify bot stopped
      ScalpingNotificationService().notifyBotStopped(params.pair);
    } catch (e) {
      developer.log(
        'Error stopping scalping bot: $e',
        name: 'ScalpingBotStatusProvider',
        error: e,
      );

      // Notify error
      ScalpingNotificationService().notifyBotError(
        symbol: params.pair,
        error: e.toString(),
      );

      rethrow;
    }
  }

  /// Check if bot is running
  bool get isRunning => state.value?['running'] as bool? ?? false;

  /// Get bot uptime
  String? get uptime => state.value?['uptime'] as String?;

  /// Get active trades count
  int get activeTrades => state.value?['active_trades'] as int? ?? 0;

  /// Get total trades count
  int get totalTrades => state.value?['total_trades'] as int? ?? 0;

  /// Get win rate
  double get winRate => (state.value?['win_rate'] as num?)?.toDouble() ?? 0.0;

  /// Get total P&L
  double get totalPnl => (state.value?['total_pnl'] as num?)?.toDouble() ?? 0.0;
}

/// Provider for scalping bot metrics
///
/// Provides real-time metrics for active scalping bot.
///
/// Requirements: 8.7
@riverpod
class ScalpingBotMetricsProvider extends _$ScalpingBotMetricsProvider {
  Timer? _refreshTimer;
  static const Duration _refreshInterval = Duration(seconds: 2);

  @override
  Future<Map<String, dynamic>> build(ScalpingBotParams params) async {
    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    return _fetchMetrics(params);
  }

  Future<Map<String, dynamic>> _fetchMetrics(ScalpingBotParams params) async {
    // Try cache first
    final cacheService = ScalpingCacheService();
    final cached = cacheService.getCachedBotMetrics(
      params.exchange,
      params.pair,
    );

    if (cached != null) {
      developer.log(
        'Returning cached bot metrics for ${params.pair}',
        name: 'ScalpingBotMetricsProvider',
      );
      // Fetch fresh in background
      _fetchFreshMetrics(params);
      return cached;
    }

    return _fetchFreshMetrics(params);
  }

  Future<Map<String, dynamic>> _fetchFreshMetrics(
      ScalpingBotParams params) async {
    try {
      final mcpService = ref.read(mcpServiceProvider);
      final status = await mcpService.getScalpingBotStatus(
        exchange: params.exchange,
        pair: params.pair,
      );

      // Extract metrics from status
      final metrics = {
        'total_trades': status['total_trades'] ?? 0,
        'active_trades': status['active_trades'] ?? 0,
        'win_rate': status['win_rate'] ?? 0.0,
        'total_pnl': status['total_pnl'] ?? 0.0,
        'daily_pnl': status['daily_pnl'] ?? 0.0,
        'avg_profit': status['avg_profit'] ?? 0.0,
        'avg_loss': status['avg_loss'] ?? 0.0,
        'avg_duration_seconds': status['avg_duration_seconds'] ?? 0,
        'last_trade_time': status['last_trade_time'],
        'running': status['running'] ?? false,
      };

      // Cache the metrics
      final cacheService = ScalpingCacheService();
      await cacheService.cacheBotMetrics(
        params.exchange,
        params.pair,
        metrics,
      );

      // Setup auto-refresh if bot is running
      final isRunning = metrics['running'] as bool;
      if (isRunning) {
        _setupAutoRefresh(params);
      } else {
        _refreshTimer?.cancel();
      }

      return metrics;
    } catch (e) {
      developer.log(
        'Error fetching scalping bot metrics: $e',
        name: 'ScalpingBotMetricsProvider',
        error: e,
      );
      rethrow;
    }
  }

  void _setupAutoRefresh(ScalpingBotParams params) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      refresh(params);
    });
  }

  Future<void> refresh(ScalpingBotParams params) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchMetrics(params));
  }

  /// Get total trades
  int get totalTrades => state.value?['total_trades'] as int? ?? 0;

  /// Get active trades
  int get activeTrades => state.value?['active_trades'] as int? ?? 0;

  /// Get win rate
  double get winRate => (state.value?['win_rate'] as num?)?.toDouble() ?? 0.0;

  /// Get total P&L
  double get totalPnl => (state.value?['total_pnl'] as num?)?.toDouble() ?? 0.0;

  /// Get daily P&L
  double get dailyPnl => (state.value?['daily_pnl'] as num?)?.toDouble() ?? 0.0;

  /// Get average profit
  double get avgProfit =>
      (state.value?['avg_profit'] as num?)?.toDouble() ?? 0.0;

  /// Get average loss
  double get avgLoss => (state.value?['avg_loss'] as num?)?.toDouble() ?? 0.0;

  /// Get average trade duration in seconds
  int get avgDurationSeconds =>
      state.value?['avg_duration_seconds'] as int? ?? 0;

  /// Get last trade time
  DateTime? get lastTradeTime {
    final timeStr = state.value?['last_trade_time'] as String?;
    if (timeStr == null) return null;
    try {
      return DateTime.parse(timeStr);
    } catch (e) {
      return null;
    }
  }

  /// Check if bot is running
  bool get isRunning => state.value?['running'] as bool? ?? false;
}

/// Provider for executing scalping trades
///
/// Handles quick trade execution for scalping opportunities.
///
/// Requirements: 8.4
@riverpod
class ScalpingTradeExecutionProvider extends _$ScalpingTradeExecutionProvider {
  @override
  Future<Map<String, dynamic>?> build() async {
    return null;
  }

  /// Execute a scalping trade
  Future<void> executeTrade({
    required String exchange,
    required String pair,
    required String direction,
    required double entryPrice,
    required double targetPrice,
    required double stopLoss,
    required double positionSize,
  }) async {
    try {
      developer.log(
        'Executing scalping trade: $direction $pair at $entryPrice',
        name: 'ScalpingTradeExecution',
      );

      state = const AsyncValue.loading();

      final mcpService = ref.read(mcpServiceProvider);
      final result = await mcpService.executeScalpingTrade(
        exchange: exchange,
        pair: pair,
        direction: direction,
        amount: positionSize,
        entryPrice: entryPrice,
        targetPrice: targetPrice,
        stopLoss: stopLoss,
      );

      state = AsyncValue.data(result);

      developer.log(
        'Scalping trade executed successfully',
        name: 'ScalpingTradeExecution',
      );

      // Notify trade executed
      ScalpingNotificationService().notifyTradeExecuted(
        symbol: pair,
        direction: direction,
        entryPrice: entryPrice,
      );
    } catch (e) {
      developer.log(
        'Error executing scalping trade: $e',
        name: 'ScalpingTradeExecution',
        error: e,
      );
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  /// Get last execution result
  Map<String, dynamic>? get lastResult => state.value;

  /// Check if execution was successful
  bool get wasSuccessful => state.value?['success'] as bool? ?? false;

  /// Get order ID from last execution
  String? get orderId => state.value?['order_id'] as String?;

  /// Get error message if execution failed
  String? get errorMessage => state.value?['error'] as String?;
}
