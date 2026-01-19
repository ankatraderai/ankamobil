/// Optimized Data Flow Service
///
/// Provides intelligent real-time data management with:
/// - WebSocket-first data updates with polling fallback
/// - Smart caching with TTL and invalidation
/// - Background prefetching for commonly accessed data
/// - Optimized refresh intervals based on data type
/// - Connection-aware data strategies
library;

import 'dart:async';
import '../models/websocket_event.dart';
import '../models/bot_status.dart';
import '../models/bot_config.dart';
import '../models/positions_response.dart';
import '../models/comprehensive_analysis.dart';
import '../models/portfolio.dart';
import '../services/websocket_service.dart';
import '../services/cache_service.dart';
import '../services/ai_bot_service.dart';
import '../services/portfolio_service.dart';
import '../services/comprehensive_analysis_service.dart';
import '../services/logging_service.dart';

/// Data source priority for intelligent data fetching
enum DataSourcePriority {
  websocket, // Real-time WebSocket data (highest priority)
  cache, // Cached data (medium priority)
  api, // Fresh API data (lowest priority, highest latency)
}

/// Data freshness levels
enum DataFreshness {
  realtime, // < 1 second old
  fresh, // < 30 seconds old
  acceptable, // < 5 minutes old
  stale, // > 5 minutes old
}

/// Optimized refresh intervals based on data type and connection state
class OptimizedRefreshIntervals {
  // WebSocket connected intervals (reduced polling)
  static const Duration botStatusWebSocketConnected = Duration(minutes: 2);
  static const Duration botConfigWebSocketConnected = Duration(minutes: 5);
  static const Duration portfolioWebSocketConnected = Duration(minutes: 1);
  static const Duration analysisWebSocketConnected = Duration(minutes: 3);

  // WebSocket disconnected intervals (increased polling)
  static const Duration botStatusWebSocketDisconnected = Duration(seconds: 30);
  static const Duration botConfigWebSocketDisconnected = Duration(minutes: 2);
  static const Duration portfolioWebSocketDisconnected = Duration(seconds: 15);
  static const Duration analysisWebSocketDisconnected = Duration(minutes: 1);

  // Background prefetch intervals
  static const Duration backgroundPrefetch = Duration(minutes: 10);
  static const Duration criticalDataPrefetch = Duration(minutes: 5);
}

/// Optimized Data Flow Service
class OptimizedDataFlowService {
  static OptimizedDataFlowService? _instance;
  static OptimizedDataFlowService get instance =>
      _instance ??= OptimizedDataFlowService._();

  OptimizedDataFlowService._();

  // Services
  late final WebSocketService _wsService;
  late final CacheService _cacheService;
  late final AIBotService _botService;
  late final PortfolioService _portfolioService;
  late final ComprehensiveAnalysisService _analysisService;

  // Timers for background operations
  Timer? _backgroundPrefetchTimer;
  Timer? _cacheCleanupTimer;
  Timer? _connectionMonitorTimer;

  // Stream subscriptions
  StreamSubscription<WebSocketConnectionState>? _connectionSubscription;
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<Metrics>? _metricsSubscription;

  // State tracking
  bool _isInitialized = false;
  WebSocketConnectionState _connectionState =
      WebSocketConnectionState.disconnected;
  final Map<String, DateTime> _lastFetchTimes = {};
  final Map<String, int> _fetchCounts = {};
  final Set<String> _prefetchQueue = {};

  // Performance metrics
  int _cacheHits = 0;
  int _cacheMisses = 0;
  int _websocketUpdates = 0;
  int _apiCalls = 0;

  /// Initialize the optimized data flow service
  Future<void> initialize({
    required WebSocketService wsService,
    required AIBotService botService,
    required PortfolioService portfolioService,
    required ComprehensiveAnalysisService analysisService,
  }) async {
    if (_isInitialized) return;

    _wsService = wsService;
    _cacheService = CacheService.instance;
    _botService = botService;
    _portfolioService = portfolioService;
    _analysisService = analysisService;

    await _cacheService.initialize();
    _setupWebSocketStreams();
    _startBackgroundOperations();

    _isInitialized = true;

    LoggingService.instance.info(
      'Optimized Data Flow Service initialized',
      tag: 'OptimizedDataFlow',
    );
  }

  /// Setup WebSocket streams for real-time updates
  void _setupWebSocketStreams() {
    // Monitor connection state
    _connectionSubscription = _wsService.connectionStateStream.listen(
      (state) {
        _connectionState = state;
        _onConnectionStateChanged(state);
      },
    );

    // Subscribe to position updates
    _positionSubscription = _wsService.positionUpdates.listen(
      (position) {
        _websocketUpdates++;
        _handlePositionUpdate(position);
      },
    );

    // Subscribe to metrics updates
    _metricsSubscription = _wsService.metricsUpdates.listen(
      (metrics) {
        _websocketUpdates++;
        _handleMetricsUpdate(metrics);
      },
    );

    // Ensure WebSocket connection
    _wsService.connect();
    _wsService.subscribe(['positions', 'metrics', 'alerts']);
  }

  /// Handle connection state changes
  void _onConnectionStateChanged(WebSocketConnectionState state) {
    LoggingService.instance.info(
      'WebSocket connection state changed: ${state.displayName}',
      tag: 'OptimizedDataFlow',
    );

    // Adjust refresh strategies based on connection state
    if (state == WebSocketConnectionState.connected) {
      _onWebSocketConnected();
    } else {
      _onWebSocketDisconnected();
    }
  }

  /// Handle WebSocket connected - reduce polling frequency
  void _onWebSocketConnected() {
    LoggingService.instance.info(
      'WebSocket connected - switching to optimized polling intervals',
      tag: 'OptimizedDataFlow',
    );

    // Invalidate position-related cache since WebSocket will provide fresh data
    _invalidateCache(['bot_positions', 'portfolio']);
  }

  /// Handle WebSocket disconnected - increase polling frequency
  void _onWebSocketDisconnected() {
    LoggingService.instance.warning(
      'WebSocket disconnected - switching to fallback polling intervals',
      tag: 'OptimizedDataFlow',
    );

    // Trigger immediate refresh of critical data
    _prefetchQueue.addAll(['bot_status', 'bot_positions', 'portfolio']);
  }

  /// Handle real-time position updates
  void _handlePositionUpdate(Position position) {
    LoggingService.instance.debug(
      'Real-time position update: ${position.symbol}',
      tag: 'OptimizedDataFlow',
    );

    // Update cache with fresh position data
    final cacheKey = 'position_${position.id}';
    _cacheService.set(
      cacheKey,
      position,
      ttl: const Duration(minutes: 5),
    );

    // Mark positions data as fresh
    _lastFetchTimes['bot_positions'] = DateTime.now();
  }

  /// Handle real-time metrics updates
  void _handleMetricsUpdate(Metrics metrics) {
    LoggingService.instance.debug(
      'Real-time metrics update: ${metrics.totalPnl}',
      tag: 'OptimizedDataFlow',
    );

    // Update cache with fresh metrics
    _cacheService.set(
      'bot_metrics',
      metrics,
      ttl: const Duration(minutes: 2),
    );

    // Mark metrics data as fresh
    _lastFetchTimes['bot_metrics'] = DateTime.now();
  }

  /// Get bot status with optimized data flow
  Future<BotStatus> getBotStatus({
    DataFreshness requiredFreshness = DataFreshness.fresh,
  }) async {
    return _getDataWithOptimizedFlow<BotStatus>(
      cacheKey: 'bot_status',
      dataType: 'bot_status',
      requiredFreshness: requiredFreshness,
      fetchFunction: () => _botService.getStatus(),
      cacheTtl: _getOptimalCacheTtl('bot_status'),
    );
  }

  /// Get bot config with optimized data flow
  Future<BotConfig> getBotConfig({
    DataFreshness requiredFreshness = DataFreshness.acceptable,
  }) async {
    return _getDataWithOptimizedFlow<BotConfig>(
      cacheKey: 'bot_config',
      dataType: 'bot_config',
      requiredFreshness: requiredFreshness,
      fetchFunction: () => _botService.getConfig(),
      cacheTtl: _getOptimalCacheTtl('bot_config'),
    );
  }

  /// Get bot positions with optimized data flow
  Future<PositionsResponse> getBotPositions({
    DataFreshness requiredFreshness = DataFreshness.fresh,
  }) async {
    return _getDataWithOptimizedFlow<PositionsResponse>(
      cacheKey: 'bot_positions',
      dataType: 'bot_positions',
      requiredFreshness: requiredFreshness,
      fetchFunction: () => _botService.getPositions(),
      cacheTtl: _getOptimalCacheTtl('bot_positions'),
    );
  }

  /// Get portfolio with optimized data flow
  Future<Portfolio> getPortfolio({
    DataFreshness requiredFreshness = DataFreshness.fresh,
  }) async {
    return _getDataWithOptimizedFlow<Portfolio>(
      cacheKey: 'portfolio',
      dataType: 'portfolio',
      requiredFreshness: requiredFreshness,
      fetchFunction: () => _portfolioService.getPortfolio(),
      cacheTtl: _getOptimalCacheTtl('portfolio'),
    );
  }

  /// Get comprehensive analysis with optimized data flow
  Future<ComprehensiveAnalysis> getComprehensiveAnalysis(
    String symbol, {
    DataFreshness requiredFreshness = DataFreshness.acceptable,
  }) async {
    return _getDataWithOptimizedFlow<ComprehensiveAnalysis>(
      cacheKey: 'analysis_$symbol',
      dataType: 'analysis',
      requiredFreshness: requiredFreshness,
      fetchFunction: () => _analysisService.getAnalysis(symbol: symbol),
      cacheTtl: _getOptimalCacheTtl('analysis'),
    );
  }

  /// Core optimized data flow logic
  Future<T> _getDataWithOptimizedFlow<T>({
    required String cacheKey,
    required String dataType,
    required DataFreshness requiredFreshness,
    required Future<T> Function() fetchFunction,
    required Duration cacheTtl,
  }) async {
    // Step 1: Check cache first
    final cached = _cacheService.get<T>(cacheKey);
    if (cached != null &&
        _isCacheDataFreshEnough(cacheKey, requiredFreshness)) {
      _cacheHits++;
      LoggingService.instance.debug(
        'Cache hit for $dataType',
        tag: 'OptimizedDataFlow',
      );
      return cached;
    }

    _cacheMisses++;

    // Step 2: Check if we should skip API call based on recent WebSocket updates
    if (_isWebSocketDataFresh(dataType) &&
        requiredFreshness != DataFreshness.realtime) {
      // Return cached data even if slightly stale, since WebSocket provides real-time updates
      if (cached != null) {
        LoggingService.instance.debug(
          'Using cached data for $dataType (WebSocket provides real-time updates)',
          tag: 'OptimizedDataFlow',
        );
        return cached;
      }
    }

    // Step 3: Fetch fresh data from API
    _apiCalls++;
    LoggingService.instance.debug(
      'Fetching fresh data for $dataType',
      tag: 'OptimizedDataFlow',
    );

    try {
      final freshData = await fetchFunction();

      // Cache the fresh data
      await _cacheService.set(
        cacheKey,
        freshData,
        ttl: cacheTtl,
        persistToDisk: _shouldPersistToDisk(dataType),
      );

      // Update fetch tracking
      _lastFetchTimes[dataType] = DateTime.now();
      _fetchCounts[dataType] = (_fetchCounts[dataType] ?? 0) + 1;

      return freshData;
    } catch (e) {
      LoggingService.instance.error(
        'Failed to fetch fresh data for $dataType',
        tag: 'OptimizedDataFlow',
      );

      // Return cached data as fallback if available
      if (cached != null) {
        LoggingService.instance.warning(
          'Using stale cached data for $dataType as fallback',
          tag: 'OptimizedDataFlow',
        );
        return cached;
      }

      rethrow;
    }
  }

  /// Check if cached data is fresh enough for requirements
  bool _isCacheDataFreshEnough(
      String cacheKey, DataFreshness requiredFreshness) {
    final lastFetch = _lastFetchTimes[cacheKey.split('_')[0]];
    if (lastFetch == null) return false;

    final age = DateTime.now().difference(lastFetch);

    switch (requiredFreshness) {
      case DataFreshness.realtime:
        return age.inSeconds < 1;
      case DataFreshness.fresh:
        return age.inSeconds < 30;
      case DataFreshness.acceptable:
        return age.inMinutes < 5;
      case DataFreshness.stale:
        return age.inMinutes < 30;
    }
  }

  /// Check if WebSocket data is fresh for given data type
  bool _isWebSocketDataFresh(String dataType) {
    if (_connectionState != WebSocketConnectionState.connected) return false;

    final lastUpdate = _lastFetchTimes[dataType];
    if (lastUpdate == null) return false;

    // Consider WebSocket data fresh if updated within last 30 seconds
    return DateTime.now().difference(lastUpdate).inSeconds < 30;
  }

  /// Get optimal cache TTL based on data type and connection state
  Duration _getOptimalCacheTtl(String dataType) {
    final isConnected = _connectionState == WebSocketConnectionState.connected;

    switch (dataType) {
      case 'bot_status':
        return isConnected
            ? const Duration(minutes: 5)
            : const Duration(minutes: 2);
      case 'bot_config':
        return const Duration(minutes: 15); // Config changes infrequently
      case 'bot_positions':
        return isConnected
            ? const Duration(minutes: 2)
            : const Duration(seconds: 30);
      case 'portfolio':
        return isConnected
            ? const Duration(minutes: 3)
            : const Duration(minutes: 1);
      case 'analysis':
        return const Duration(
            minutes: 10); // Analysis is computationally expensive
      default:
        return const Duration(minutes: 5);
    }
  }

  /// Determine if data should be persisted to disk
  bool _shouldPersistToDisk(String dataType) {
    switch (dataType) {
      case 'bot_config':
      case 'analysis':
        return true; // Persist expensive or infrequently changing data
      default:
        return false; // Don't persist frequently changing data
    }
  }

  /// Start background operations
  void _startBackgroundOperations() {
    // Background prefetching
    _backgroundPrefetchTimer = Timer.periodic(
      OptimizedRefreshIntervals.backgroundPrefetch,
      (_) => _performBackgroundPrefetch(),
    );

    // Cache cleanup
    _cacheCleanupTimer = Timer.periodic(
      const Duration(minutes: 15),
      (_) => _performCacheCleanup(),
    );

    // Connection monitoring
    _connectionMonitorTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _monitorConnectionHealth(),
    );

    LoggingService.instance.info(
      'Background operations started',
      tag: 'OptimizedDataFlow',
    );
  }

  /// Perform background prefetching of commonly accessed data
  Future<void> _performBackgroundPrefetch() async {
    if (_prefetchQueue.isEmpty) {
      // Add commonly accessed data to prefetch queue
      _prefetchQueue.addAll(['bot_status', 'portfolio']);
    }

    final itemsToProcess =
        _prefetchQueue.take(3).toList(); // Process max 3 items per cycle
    _prefetchQueue.removeAll(itemsToProcess);

    for (final item in itemsToProcess) {
      try {
        switch (item) {
          case 'bot_status':
            await getBotStatus(requiredFreshness: DataFreshness.acceptable);
            break;
          case 'bot_positions':
            await getBotPositions(requiredFreshness: DataFreshness.acceptable);
            break;
          case 'portfolio':
            await getPortfolio(requiredFreshness: DataFreshness.acceptable);
            break;
        }

        LoggingService.instance.debug(
          'Background prefetch completed for $item',
          tag: 'OptimizedDataFlow',
        );
      } catch (e) {
        LoggingService.instance.warning(
          'Background prefetch failed for $item',
          tag: 'OptimizedDataFlow',
        );
      }
    }
  }

  /// Perform cache cleanup
  void _performCacheCleanup() {
    // This would be handled by CacheService internally
    LoggingService.instance.debug(
      'Cache cleanup performed',
      tag: 'OptimizedDataFlow',
    );
  }

  /// Monitor connection health and adjust strategies
  void _monitorConnectionHealth() {
    final stats = getPerformanceStats();

    LoggingService.instance.debug(
      'Connection health check',
      tag: 'OptimizedDataFlow',
      context: {
        'connection_state': _connectionState.displayName,
        'cache_hit_rate': stats.cacheHitRate,
        'websocket_updates': stats.websocketUpdates,
        'api_calls': stats.apiCalls,
      },
    );

    // Adjust prefetch strategy based on performance
    if (stats.cacheHitRate < 0.7) {
      // Low cache hit rate - increase prefetching
      _prefetchQueue.addAll(['bot_status', 'bot_positions', 'portfolio']);
    }
  }

  /// Invalidate cache for specific keys
  Future<void> _invalidateCache(List<String> keys) async {
    for (final key in keys) {
      await _cacheService.remove(key);
      _lastFetchTimes.remove(key);
    }

    LoggingService.instance.debug(
      'Cache invalidated for keys: ${keys.join(', ')}',
      tag: 'OptimizedDataFlow',
    );
  }

  /// Get performance statistics
  OptimizedDataFlowStats getPerformanceStats() {
    final totalRequests = _cacheHits + _cacheMisses;
    final cacheHitRate = totalRequests > 0 ? _cacheHits / totalRequests : 0.0;

    return OptimizedDataFlowStats(
      cacheHits: _cacheHits,
      cacheMisses: _cacheMisses,
      cacheHitRate: cacheHitRate,
      websocketUpdates: _websocketUpdates,
      apiCalls: _apiCalls,
      connectionState: _connectionState,
      lastFetchTimes: Map.from(_lastFetchTimes),
    );
  }

  /// Reset performance statistics
  void resetStats() {
    _cacheHits = 0;
    _cacheMisses = 0;
    _websocketUpdates = 0;
    _apiCalls = 0;
    _lastFetchTimes.clear();
    _fetchCounts.clear();

    LoggingService.instance.info(
      'Performance statistics reset',
      tag: 'OptimizedDataFlow',
    );
  }

  /// Dispose of resources
  Future<void> dispose() async {
    _backgroundPrefetchTimer?.cancel();
    _cacheCleanupTimer?.cancel();
    _connectionMonitorTimer?.cancel();

    await _connectionSubscription?.cancel();
    await _positionSubscription?.cancel();
    await _metricsSubscription?.cancel();

    _isInitialized = false;

    LoggingService.instance.info(
      'Optimized Data Flow Service disposed',
      tag: 'OptimizedDataFlow',
    );
  }
}

/// Performance statistics for optimized data flow
class OptimizedDataFlowStats {
  final int cacheHits;
  final int cacheMisses;
  final double cacheHitRate;
  final int websocketUpdates;
  final int apiCalls;
  final WebSocketConnectionState connectionState;
  final Map<String, DateTime> lastFetchTimes;

  OptimizedDataFlowStats({
    required this.cacheHits,
    required this.cacheMisses,
    required this.cacheHitRate,
    required this.websocketUpdates,
    required this.apiCalls,
    required this.connectionState,
    required this.lastFetchTimes,
  });

  /// Get total requests
  int get totalRequests => cacheHits + cacheMisses;

  /// Check if performance is good (>70% cache hit rate)
  bool get isPerformanceGood => cacheHitRate > 0.7;

  /// Check if WebSocket is providing updates
  bool get isWebSocketActive => websocketUpdates > 0;
}
