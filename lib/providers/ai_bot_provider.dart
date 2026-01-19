import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../models/bot_status.dart';
import '../models/bot_config.dart';
import '../models/positions_response.dart';
import '../models/websocket_event.dart';
import '../models/trading_position.dart';
import '../services/ai_bot_service.dart';
import '../services/logging_service.dart';
import '../utils/retry_helper.dart';
import '../utils/error_handler.dart';
import '../exceptions/trading_api_exceptions.dart';
import 'api_client_provider.dart';
import 'services_provider.dart' as services;

/// Estado del bot de IA
class AIBotState {
  final BotStatus? status;
  final BotConfig? config;
  final PositionsResponse? positions;
  final bool isLoading;
  final String? error;
  final TradingApiException? lastException;
  final DateTime? lastUpdated;
  final int retryCount;

  const AIBotState({
    this.status,
    this.config,
    this.positions,
    this.isLoading = false,
    this.error,
    this.lastException,
    this.lastUpdated,
    this.retryCount = 0,
  });

  AIBotState copyWith({
    BotStatus? status,
    BotConfig? config,
    PositionsResponse? positions,
    bool? isLoading,
    String? error,
    TradingApiException? lastException,
    DateTime? lastUpdated,
    int? retryCount,
  }) {
    return AIBotState(
      status: status ?? this.status,
      config: config ?? this.config,
      positions: positions ?? this.positions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastException: lastException,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      retryCount: retryCount ?? this.retryCount,
    );
  }

  /// Whether the last error is recoverable
  bool get canRetry => lastException?.isRecoverable ?? false;

  /// User-friendly error message
  String? get userFriendlyError => lastException?.userFriendlyMessage ?? error;
}

/// Provider del servicio AIBot
final aiBotServiceProvider = Provider<AIBotService>((ref) {
  final dio = ref.watch(dioProvider);
  return AIBotService(dio);
});

/// Provider del estado del bot con WebSocket integration
final aiBotProvider = StateNotifierProvider<AIBotNotifier, AIBotState>((ref) {
  final service = ref.watch(aiBotServiceProvider);
  return AIBotNotifier(service, ref);
});

/// Notifier para gestionar el estado del bot
class AIBotNotifier extends StateNotifier<AIBotState> {
  final AIBotService _service;
  final Ref _ref;
  Timer? _autoRefreshTimer;
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<Metrics>? _metricsSubscription;

  AIBotNotifier(this._service, this._ref) : super(const AIBotState()) {
    _initializeWebSocketStreams();
    loadAll();
  }

  /// Initialize WebSocket streams for real-time updates
  void _initializeWebSocketStreams() {
    LoggingService.instance.info(
      'Initializing WebSocket streams for AI Bot',
      tag: 'AIBotProvider',
    );

    // Subscribe to position updates
    _positionSubscription =
        _ref.read(services.websocketServiceProvider).positionUpdates.listen(
      (position) {
        _handlePositionUpdate(position);
      },
      onError: (error) {
        LoggingService.instance.error(
          'WebSocket position update error: $error',
          tag: 'AIBotProvider',
        );
      },
    );

    // Subscribe to metrics updates
    _metricsSubscription =
        _ref.read(services.websocketServiceProvider).metricsUpdates.listen(
      (metrics) {
        _handleMetricsUpdate(metrics);
      },
      onError: (error) {
        LoggingService.instance.error(
          'WebSocket metrics update error: $error',
          tag: 'AIBotProvider',
        );
      },
    );

    // Ensure WebSocket connection is active
    _ref.read(services.websocketServiceProvider).connect();

    // Subscribe to relevant channels
    _ref
        .read(services.websocketServiceProvider)
        .subscribe(['positions', 'metrics']);
  }

  /// Handle real-time position updates from WebSocket
  void _handlePositionUpdate(Position position) {
    LoggingService.instance.debug(
      'Received position update: ${position.symbol} - ${position.unrealizedPnl}',
      tag: 'AIBotProvider',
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

      // Update state with new positions
      state = state.copyWith(
        positions: PositionsResponse(
          positions: updatedPositions,
          totalPositions: updatedPositions.length,
          totalPnL: totalPnL,
          totalPnLPercent: totalPnLPercent,
          totalValue: totalValue,
          timestamp: DateTime.now(),
        ),
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Convert WebSocket Position to TradingPosition
  TradingPosition _convertWebSocketPosition(Position position) {
    // Calculate PnL percentage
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
      marketType: 'futures', // Default to futures, could be enhanced
      openedAt: position.openTime,
      pnl: position.unrealizedPnl,
      pnlPercent: pnlPercent,
      stopLoss: position.stopLoss,
      takeProfit: position.takeProfit,
      liquidationPrice: null, // Not available in WebSocket Position
      exchange: null, // Not available in WebSocket Position
    );
  }

  /// Handle real-time metrics updates from WebSocket
  void _handleMetricsUpdate(Metrics metrics) {
    LoggingService.instance.debug(
      'Received metrics update: ${metrics.totalPnl} PnL, ${metrics.winRate}% win rate',
      tag: 'AIBotProvider',
    );

    // Metrics updates can be used to trigger status refreshes or update derived data
    // For now, we'll just log them and potentially trigger a status refresh
    if (state.status != null) {
      // Update last updated time to show fresh data
      state = state.copyWith(lastUpdated: DateTime.now());
    }
  }

  /// Carga todos los datos del bot
  Future<void> loadAll() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      lastException: null,
      retryCount: 0,
    );

    LoggingService.instance.info(
      'Loading all bot data',
      tag: 'AIBotProvider',
    );

    try {
      await Future.wait([
        _loadStatusWithRetry(),
        _loadConfigWithRetry(),
        _loadPositionsWithRetry(),
      ]);

      state = state.copyWith(
        isLoading: false,
        lastUpdated: DateTime.now(),
      );

      LoggingService.instance.info(
        'Successfully loaded all bot data',
        tag: 'AIBotProvider',
      );
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      LoggingService.instance.error(
        'Failed to load bot data',
        tag: 'AIBotProvider',
        error: e,
      );

      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        lastException: exception,
      );
    }
  }

  /// Carga el estado del bot
  Future<void> loadStatus() async {
    try {
      final status = await _service.getStatus();
      state = state.copyWith(
        status: status,
        isLoading: false,
        error: null,
        lastException: null,
      );
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      LoggingService.instance.error(
        'Failed to load bot status',
        tag: 'AIBotProvider',
        error: e,
      );

      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        lastException: exception,
      );
    }
  }

  /// Carga el estado del bot con retry
  Future<void> _loadStatusWithRetry() async {
    return RetryHelper.execute(
      () => _service.getStatus(),
      maxRetries: 2,
      shouldRetry: (error) =>
          error is NetworkException || error is TimeoutException,
    ).then((status) {
      state = state.copyWith(
        status: status,
        error: null,
        lastException: null,
      );
    });
  }

  /// Carga la configuración del bot
  Future<void> loadConfig() async {
    try {
      final config = await _service.getConfig();
      state = state.copyWith(
        config: config,
        error: null,
        lastException: null,
      );
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      LoggingService.instance.error(
        'Failed to load bot config',
        tag: 'AIBotProvider',
        error: e,
      );

      state = state.copyWith(
        error: errorMessage,
        lastException: exception,
      );
    }
  }

  /// Carga la configuración del bot con retry
  Future<void> _loadConfigWithRetry() async {
    return RetryHelper.execute(
      () => _service.getConfig(),
      maxRetries: 2,
      shouldRetry: (error) =>
          error is NetworkException || error is TimeoutException,
    ).then((config) {
      state = state.copyWith(
        config: config,
        error: null,
        lastException: null,
      );
    });
  }

  /// Carga las posiciones del bot
  Future<void> loadPositions() async {
    try {
      final positions = await _service.getPositions();
      state = state.copyWith(
        positions: positions,
        error: null,
        lastException: null,
      );
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      LoggingService.instance.error(
        'Failed to load bot positions',
        tag: 'AIBotProvider',
        error: e,
      );

      state = state.copyWith(
        error: errorMessage,
        lastException: exception,
      );
    }
  }

  /// Carga las posiciones del bot con retry
  Future<void> _loadPositionsWithRetry() async {
    return RetryHelper.execute(
      () => _service.getPositions(),
      maxRetries: 2,
      shouldRetry: (error) =>
          error is NetworkException || error is TimeoutException,
    ).then((positions) {
      state = state.copyWith(
        positions: positions,
        error: null,
        lastException: null,
      );
    });
  }

  /// Inicia el bot
  Future<bool> startBot() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      lastException: null,
    );

    LoggingService.instance.info(
      'Starting bot',
      tag: 'AIBotProvider',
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
          tag: 'AIBotProvider',
        );
        await loadStatus();
        return true;
      } else {
        LoggingService.instance.warning(
          'Bot start failed',
          tag: 'AIBotProvider',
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
        tag: 'AIBotProvider',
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

  /// Detiene el bot
  Future<bool> stopBot() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      lastException: null,
    );

    LoggingService.instance.info(
      'Stopping bot',
      tag: 'AIBotProvider',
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
          tag: 'AIBotProvider',
        );
        await loadStatus();
        return true;
      } else {
        LoggingService.instance.warning(
          'Bot stop failed',
          tag: 'AIBotProvider',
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
        tag: 'AIBotProvider',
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

  /// Actualiza la configuración del bot
  Future<bool> updateConfig(BotConfig config) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      lastException: null,
    );

    LoggingService.instance.info(
      'Updating bot config',
      tag: 'AIBotProvider',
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
        tag: 'AIBotProvider',
      );

      state = state.copyWith(
        config: updatedConfig,
        isLoading: false,
        error: null,
        lastException: null,
      );
      return true;
    } catch (e) {
      final exception = e is TradingApiException ? e : null;
      final errorMessage = getErrorMessage(e);

      LoggingService.instance.error(
        'Failed to update bot config',
        tag: 'AIBotProvider',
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

  /// Inicia auto-refresh de posiciones usando WebSocket
  void startAutoRefresh({Duration interval = const Duration(seconds: 60)}) {
    stopAutoRefresh();

    // Start reduced polling for status/config (WebSocket handles positions)
    // Increased interval from 30s to 60s since WebSocket provides real-time updates
    _autoRefreshTimer = Timer.periodic(interval, (_) {
      loadStatus(); // Status updates via polling (less frequent)
      loadConfig(); // Config updates via polling (less frequent)
      // Position updates now handled by WebSocket streams
    });

    LoggingService.instance.info(
      'Auto-refresh started for AI Bot (WebSocket-enhanced, 60s interval)',
      tag: 'AIBotProvider',
    );
  }

  /// Detiene auto-refresh y WebSocket subscriptions
  void stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;

    LoggingService.instance.info(
      'Auto-refresh stopped for AI Bot (WebSocket-enhanced)',
      tag: 'AIBotProvider',
    );
  }

  /// Refresca todos los datos
  Future<void> refresh() async {
    await loadAll();
  }

  /// Retry the last failed operation
  Future<void> retryLastOperation() async {
    if (!canRetry) return;

    final currentRetryCount = state.retryCount + 1;
    state = state.copyWith(
      retryCount: currentRetryCount,
      isLoading: true,
      error: null,
    );

    LoggingService.instance.info(
      'Retrying last operation (attempt $currentRetryCount)',
      tag: 'AIBotProvider',
    );

    await loadAll();
  }

  /// Whether retry is available
  bool get canRetry => state.canRetry && state.retryCount < 3;

  @override
  void dispose() {
    stopAutoRefresh();
    _positionSubscription?.cancel();
    _metricsSubscription?.cancel();
    super.dispose();
  }
}
