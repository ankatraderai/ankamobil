import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../models/bot_status.dart';
import '../models/bot_config.dart';
import '../models/positions_response.dart';
import '../models/websocket_event.dart';
import '../models/trading_position.dart';
import '../services/ai_bot_service.dart';
import '../services/optimized_data_flow_service.dart';
import '../services/logging_service.dart';
import '../utils/retry_helper.dart';
import '../utils/error_handler.dart';
import '../exceptions/trading_api_exceptions.dart';
import 'services_provider.dart' as services;
import 'optimized_data_flow_provider.dart';
import 'websocket_provider.dart';

/// Enhanced AI Bot State with optimized data flow
class EnhancedAIBotState {
  final BotStatus? status;
  final BotConfig? config;
  final PositionsResponse? positions;
  final bool isLoading;
  final String? error;
  final TradingApiException? lastException;
  final DateTime? lastUpdated;
  final int retryCount;
  final DataFreshness statusFreshness;
  final DataFreshness configFreshness;
  final DataFreshness positionsFreshness;
  final OptimizedDataFlowStats? performanceStats;

  const EnhancedAIBotState({
    this.status,
    this.config,
    this.positions,
    this.isLoading = false,
    this.error,
    this.lastException,
    this.lastUpdated,
    this.retryCount = 0,
    this.statusFreshness = DataFreshness.stale,
    this.configFreshness = DataFreshness.stale,
    this.positionsFreshness = DataFreshness.stale,
    this.performanceStats,
  });

  EnhancedAIBotState copyWith({
    BotStatus? status,
    BotConfig? config,
    PositionsResponse? positions,
    bool? isLoading,
    String? error,
    TradingApiException? lastException,
    DateTime? lastUpdated,
    int? retryCount,
    DataFreshness? statusFreshness,
    DataFreshness? configFreshness,
    DataFreshness? positionsFreshness,
    OptimizedDataFlowStats? performanceStats,
  }) {
    return EnhancedAIBotState(
      status: status ?? this.status,
      config: config ?? this.config,
      positions: positions ?? this.positions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastException: lastException,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      retryCount: retryCount ?? this.retryCount,
      statusFreshness: statusFreshness ?? this.statusFreshness,
      configFreshness: configFreshness ?? this.configFreshness,
      positionsFreshness: positionsFreshness ?? this.positionsFreshness,
      performanceStats: performanceStats ?? this.performanceStats,
    );
  }

  /// Whether the last error is recoverable
  bool get canRetry => lastException?.isRecoverable ?? false;

  /// User-friendly error message
  String? get userFriendlyError => lastException?.userFriendlyMessage ?? error;

  /// Check if all data is fresh
  bool get isAllDataFresh =>
      statusFreshness == DataFreshness.fresh &&
      configFreshness == DataFreshness.fresh &&
      positionsFreshness == DataFreshness.fresh;

  /// Check if any data is stale
  bool get hasStaleData =>
      statusFreshness == DataFreshness.stale ||
      configFreshness == DataFreshness.stale ||
      positionsFreshness == DataFreshness.stale;
}

/// Enhanced AI Bot Provider with optimized data flow
final enhancedAiBotProvider =
    StateNotifierProvider<EnhancedAIBotNotifier, EnhancedAIBotState>((ref) {
  final service = ref.watch(services.aiBotServiceProvider);
  final optimizedService = ref.watch(optimizedDataFlowServiceProvider);
  return EnhancedAIBotNotifier(service, optimizedService, ref);
});

/// Enhanced AI Bot Notifier with intelligent data management
class EnhancedAIBotNotifier extends StateNotifier<EnhancedAIBotState> {
  final AIBotService _service;
  final OptimizedDataFlowService _optimizedService;
  final Ref _ref;
  Timer? _intelligentRefreshTimer;
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<Metrics>? _metricsSubscription;
  StreamSubscription<WebSocketConnectionState>? _connectionSubscription;

  EnhancedAIBotNotifier(this._service, this._optimizedService, this._ref)
      : super(const EnhancedAIBotState()) {
    _initializeIntelligentStreams();
    loadAllOptimized();
  }

  /// Initialize intelligent WebSocket streams with optimized data flow
  void _initializeIntelligentStreams() {
    LoggingService.instance.info(
      'Initializing intelligent WebSocket streams for Enhanced AI Bot',
      tag: 'EnhancedAIBotProvider',
    );

    // Subscribe to position updates with intelligent handling
    _positionSubscription =
        _ref.read(services.websocketServiceProvider).positionUpdates.listen(
      (position) {
        _handleIntelligentPositionUpdate(position);
      },
      onError: (error) {
        LoggingService.instance.error(
          'WebSocket position update error: $error',
          tag: 'EnhancedAIBotProvider',
        );
      },
    );

    // Subscribe to metrics updates
    _metricsSubscription =
        _ref.read(services.websocketServiceProvider).metricsUpdates.listen(
      (metrics) {
        _handleIntelligentMetricsUpdate(metrics);
      },
      onError: (error) {
        LoggingService.instance.error(
          'WebSocket metrics update error: $error',
          tag: 'EnhancedAIBotProvider',
        );
      },
    );

    // Subscribe to connection state changes
    _connectionSubscription = _ref
        .read(services.websocketServiceProvider)
        .connectionStateStream
        .listen(
      (connectionState) {
        _handleConnectionStateChange(connectionState);
      },
    );

    // Ensure WebSocket connection is active
    _ref.read(services.websocketServiceProvider).connect();
    _ref
        .read(services.websocketServiceProvider)
        .subscribe(['positions', 'metrics']);
  }

  /// Handle intelligent position updates with freshness tracking
  void _handleIntelligentPositionUpdate(Position position) {
    LoggingService.instance.debug(
      'Intelligent position update: ${position.symbol} - ${position.unrealizedPnl}',
      tag: 'EnhancedAIBotProvider',
    );

    // Update positions in state if we have existing positions data
    if (state.positions != null) {
      final updatedPositions =
          List<TradingPosition>.from(state.positions!.positions);

      // Convert WebSocket Position to TradingPosition
      final tradingPosition = _convertWebSocketPosition(position);

      // Find and update existing position or add new one
      final existingIndex =
          updatedPositions.indexWhere((p) => p.id == position.id);
      if (existingIndex != -1) {
        updatedPositions[existingIndex] = tradingPosition;
      } else {
        updatedPositions.add(tradingPosition);
      }

      // Calculate totals
      final totalPnL = updatedPositions.fold(0.0, (sum, p) => sum + p.pnl);
      final totalValue =
          updatedPositions.fold(0.0, (sum, p) => sum + p.totalValue);
      final totalPnLPercent =
          totalValue > 0 ? (totalPnL / totalValue) * 100 : 0.0;

      // Update state with fresh positions and real-time freshness
      state = state.copyWith(
        positions: PositionsResponse(
          positions: updatedPositions,
          totalPositions: updatedPositions.length,
          totalPnL: totalPnL,
          totalPnLPercent: totalPnLPercent,
          totalValue: totalValue,
          timestamp: DateTime.now(),
        ),
        positionsFreshness: DataFreshness.realtime,
        lastUpdated: DateTime.now(),
      );

      // Update freshness monitor
      _ref
          .read(dataFreshnessMonitorProvider.notifier)
          .updateFreshness('bot_positions', DataFreshness.realtime);
    }
  }

  /// Handle intelligent metrics updates
  void _handleIntelligentMetricsUpdate(Metrics metrics) {
    LoggingService.instance.debug(
      'Intelligent metrics update: ${metrics.totalPnl} PnL, ${metrics.winRate}% win rate',
      tag: 'EnhancedAIBotProvider',
    );

    // Update performance stats
    final performanceStats = _optimizedService.getPerformanceStats();
    state = state.copyWith(
      performanceStats: performanceStats,
      lastUpdated: DateTime.now(),
    );
  }

  /// Handle connection state changes and adjust refresh strategy
  void _handleConnectionStateChange(WebSocketConnectionState connectionState) {
    LoggingService.instance.info(
      'Connection state changed: ${connectionState.displayName}',
      tag: 'EnhancedAIBotProvider',
    );

    // Adjust refresh intervals based on connection state
    _adjustRefreshStrategy(connectionState);

    // Update performance stats
    final performanceStats = _optimizedService.getPerformanceStats();
    state = state.copyWith(performanceStats: performanceStats);
  }

  /// Adjust refresh strategy based on connection state
  void _adjustRefreshStrategy(WebSocketConnectionState connectionState) {
    final intervalsNotifier =
        _ref.read(optimizedRefreshIntervalsProvider.notifier);

    if (connectionState == WebSocketConnectionState.connected) {
      // WebSocket connected - use optimized intervals
      intervalsNotifier.updateForConnectionState(connectionState);
      _startIntelligentRefresh(const Duration(minutes: 2));
    } else {
      // WebSocket disconnected - use fallback intervals
      intervalsNotifier.updateForConnectionState(connectionState);
      _startIntelligentRefresh(const Duration(seconds: 30));

      // Add critical data to prefetch queue
      _ref
          .read(backgroundPrefetchQueueProvider.notifier)
          .addToPrefetch('bot_status');
      _ref
          .read(backgroundPrefetchQueueProvider.notifier)
          .addToPrefetch('bot_positions');
    }
  }

  /// Convert WebSocket Position to TradingPosition
  TradingPosition _convertWebSocketPosition(Position position) {
    final pnlPercent = position.entryPrice > 0
        ? (position.unrealizedPnl / (position.entryPrice * position.size)) * 100
        : 0.0;

    return TradingPosition(
      id: position.id,
      symbol: position.symbol,
      side: position.side,
      entryPrice: position.entryPrice,
      currentPrice: position.currentPrice,
      size: position.size,
      leverage: position.leverage,
      marketType: 'futures',
      openedAt: position.openTime,
      pnl: position.unrealizedPnl,
      pnlPercent: pnlPercent,
      stopLoss: position.stopLoss,
      takeProfit: position.takeProfit,
      liquidationPrice: null,
      exchange: null,
    );
  }

  /// Load all data using optimized data flow
  Future<void> loadAllOptimized() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      lastException: null,
      retryCount: 0,
    );

    LoggingService.instance.info(
      'Loading all bot data with optimized data flow',
      tag: 'EnhancedAIBotProvider',
    );

    try {
      // Load data with appropriate freshness requirements
      await Future.wait([
        _loadStatusOptimized(),
        _loadConfigOptimized(),
        _loadPositionsOptimized(),
      ]);

      // Update performance stats
      final performanceStats = _optimizedService.getPerformanceStats();

      state = state.copyWith(
        isLoading: false,
        lastUpdated: DateTime.now(),
        performanceStats: performanceStats,
      );

      LoggingService.instance.info(
        'Successfully loaded all bot data with optimized flow',
        tag: 'EnhancedAIBotProvider',
        context: {
          'cache_hit_rate': performanceStats.cacheHitRate,
          'websocket_updates': performanceStats.websocketUpdates,
        },
      );
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      LoggingService.instance.error(
        'Failed to load bot data with optimized flow',
        tag: 'EnhancedAIBotProvider',
        error: e,
      );

      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        lastException: exception,
      );
    }
  }

  /// Load status using optimized data flow
  Future<void> _loadStatusOptimized() async {
    try {
      final status = await _optimizedService.getBotStatus(
        requiredFreshness: DataFreshness.fresh,
      );

      state = state.copyWith(
        status: status,
        statusFreshness: DataFreshness.fresh,
        error: null,
        lastException: null,
      );

      _ref
          .read(dataFreshnessMonitorProvider.notifier)
          .updateFreshness('bot_status', DataFreshness.fresh);
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      state = state.copyWith(
        error: errorMessage,
        lastException: exception,
        statusFreshness: DataFreshness.stale,
      );

      _ref
          .read(dataFreshnessMonitorProvider.notifier)
          .updateFreshness('bot_status', DataFreshness.stale);
    }
  }

  /// Load config using optimized data flow
  Future<void> _loadConfigOptimized() async {
    try {
      final config = await _optimizedService.getBotConfig(
        requiredFreshness: DataFreshness.acceptable,
      );

      state = state.copyWith(
        config: config,
        configFreshness: DataFreshness.acceptable,
        error: null,
        lastException: null,
      );

      _ref
          .read(dataFreshnessMonitorProvider.notifier)
          .updateFreshness('bot_config', DataFreshness.acceptable);
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      state = state.copyWith(
        error: errorMessage,
        lastException: exception,
        configFreshness: DataFreshness.stale,
      );

      _ref
          .read(dataFreshnessMonitorProvider.notifier)
          .updateFreshness('bot_config', DataFreshness.stale);
    }
  }

  /// Load positions using optimized data flow
  Future<void> _loadPositionsOptimized() async {
    try {
      final positions = await _optimizedService.getBotPositions(
        requiredFreshness: DataFreshness.fresh,
      );

      state = state.copyWith(
        positions: positions,
        positionsFreshness: DataFreshness.fresh,
        error: null,
        lastException: null,
      );

      _ref
          .read(dataFreshnessMonitorProvider.notifier)
          .updateFreshness('bot_positions', DataFreshness.fresh);
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      state = state.copyWith(
        error: errorMessage,
        lastException: exception,
        positionsFreshness: DataFreshness.stale,
      );

      _ref
          .read(dataFreshnessMonitorProvider.notifier)
          .updateFreshness('bot_positions', DataFreshness.stale);
    }
  }

  /// Start intelligent auto-refresh with optimized intervals
  void startIntelligentRefresh({Duration? customInterval}) {
    stopIntelligentRefresh();

    final interval = customInterval ?? const Duration(minutes: 2);

    _startIntelligentRefresh(interval);

    LoggingService.instance.info(
      'Intelligent auto-refresh started for Enhanced AI Bot (${interval.inSeconds}s interval)',
      tag: 'EnhancedAIBotProvider',
    );
  }

  /// Internal method to start intelligent refresh
  void _startIntelligentRefresh(Duration interval) {
    _intelligentRefreshTimer?.cancel();

    _intelligentRefreshTimer = Timer.periodic(interval, (_) async {
      // Only refresh data that's not fresh from WebSocket
      final freshnessMonitorNotifier =
          _ref.read(dataFreshnessMonitorProvider.notifier);

      // Refresh status if not fresh enough
      if (!freshnessMonitorNotifier.isFreshEnough(
          'bot_status', DataFreshness.fresh)) {
        await _loadStatusOptimized();
      }

      // Refresh config if not acceptable
      if (!freshnessMonitorNotifier.isFreshEnough(
          'bot_config', DataFreshness.acceptable)) {
        await _loadConfigOptimized();
      }

      // Refresh positions only if WebSocket is not providing real-time updates
      final connectionState = _ref.read(websocketConnectionStateProvider);
      if (connectionState != WebSocketConnectionState.connected) {
        await _loadPositionsOptimized();
      }

      // Update performance stats
      final performanceStats = _optimizedService.getPerformanceStats();
      state = state.copyWith(performanceStats: performanceStats);
    });
  }

  /// Stop intelligent auto-refresh
  void stopIntelligentRefresh() {
    _intelligentRefreshTimer?.cancel();
    _intelligentRefreshTimer = null;

    LoggingService.instance.info(
      'Intelligent auto-refresh stopped for Enhanced AI Bot',
      tag: 'EnhancedAIBotProvider',
    );
  }

  /// Start bot with optimized error handling
  Future<bool> startBot() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      lastException: null,
    );

    LoggingService.instance.info(
      'Starting bot with enhanced error handling',
      tag: 'EnhancedAIBotProvider',
    );

    try {
      final response = await RetryHelper.execute(
        () => _service.start(),
        maxRetries: 2,
        shouldRetry: (error) =>
            error is NetworkException || error is TimeoutException,
      );

      if (response.success) {
        LoggingService.instance.info(
          'Bot started successfully',
          tag: 'EnhancedAIBotProvider',
        );
        await _loadStatusOptimized();
        return true;
      } else {
        LoggingService.instance.warning(
          'Bot start failed',
          tag: 'EnhancedAIBotProvider',
          context: {'message': response.message},
        );
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      LoggingService.instance.error(
        'Failed to start bot',
        tag: 'EnhancedAIBotProvider',
        error: e,
      );

      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        lastException: exception,
      );
      return false;
    }
  }

  /// Stop bot with optimized error handling
  Future<bool> stopBot() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      lastException: null,
    );

    LoggingService.instance.info(
      'Stopping bot with enhanced error handling',
      tag: 'EnhancedAIBotProvider',
    );

    try {
      final response = await RetryHelper.execute(
        () => _service.stop(),
        maxRetries: 2,
        shouldRetry: (error) =>
            error is NetworkException || error is TimeoutException,
      );

      if (response.success) {
        LoggingService.instance.info(
          'Bot stopped successfully',
          tag: 'EnhancedAIBotProvider',
        );
        await _loadStatusOptimized();
        return true;
      } else {
        LoggingService.instance.warning(
          'Bot stop failed',
          tag: 'EnhancedAIBotProvider',
          context: {'message': response.message},
        );
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      LoggingService.instance.error(
        'Failed to stop bot',
        tag: 'EnhancedAIBotProvider',
        error: e,
      );

      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        lastException: exception,
      );
      return false;
    }
  }

  /// Update config with optimized caching
  Future<bool> updateConfig(BotConfig config) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      lastException: null,
    );

    LoggingService.instance.info(
      'Updating bot config with optimized caching',
      tag: 'EnhancedAIBotProvider',
      context: config.toJson(),
    );

    try {
      final updatedConfig = await RetryHelper.execute(
        () => _service.updateConfig(config),
        maxRetries: 2,
        shouldRetry: (error) =>
            error is NetworkException || error is TimeoutException,
      );

      LoggingService.instance.info(
        'Bot config updated successfully',
        tag: 'EnhancedAIBotProvider',
      );

      state = state.copyWith(
        config: updatedConfig,
        configFreshness: DataFreshness.fresh,
        isLoading: false,
        error: null,
        lastException: null,
      );

      // Update freshness monitor
      _ref
          .read(dataFreshnessMonitorProvider.notifier)
          .updateFreshness('bot_config', DataFreshness.fresh);

      return true;
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      LoggingService.instance.error(
        'Failed to update bot config',
        tag: 'EnhancedAIBotProvider',
        error: e,
      );

      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        lastException: exception,
      );
      return false;
    }
  }

  /// Refresh all data with optimized flow
  Future<void> refresh() async {
    await loadAllOptimized();
  }

  /// Retry last operation with intelligent backoff
  Future<void> retryLastOperation() async {
    if (!canRetry) return;

    final currentRetryCount = state.retryCount + 1;
    state = state.copyWith(
      retryCount: currentRetryCount,
      isLoading: true,
      error: null,
    );

    LoggingService.instance.info(
      'Retrying last operation with intelligent backoff (attempt $currentRetryCount)',
      tag: 'EnhancedAIBotProvider',
    );

    await loadAllOptimized();
  }

  /// Whether retry is available
  bool get canRetry => state.canRetry && state.retryCount < 3;

  @override
  void dispose() {
    stopIntelligentRefresh();
    _positionSubscription?.cancel();
    _metricsSubscription?.cancel();
    _connectionSubscription?.cancel();
    super.dispose();
  }
}
