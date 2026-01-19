import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/optimized_data_flow_service.dart';
import '../models/bot_status.dart';
import '../models/bot_config.dart';
import '../models/positions_response.dart';
import '../models/portfolio.dart';
import '../models/comprehensive_analysis.dart';
import '../models/websocket_event.dart';
import 'services_provider.dart';
import 'websocket_provider.dart';
import 'portfolio_provider.dart';

/// Provider for OptimizedDataFlowService
final optimizedDataFlowServiceProvider =
    Provider<OptimizedDataFlowService>((ref) {
  final serviceInstance = OptimizedDataFlowService.instance;

  // Initialize with required services
  serviceInstance.initialize(
    wsService: ref.watch(websocketServiceProvider),
    botService: ref.watch(aiBotServiceProvider),
    portfolioService: ref.watch(portfolioServiceProvider),
    analysisService: ref.watch(comprehensiveAnalysisServiceProvider),
  );

  return serviceInstance;
});

/// Provider for optimized bot status
final optimizedBotStatusProvider = FutureProvider<BotStatus>((ref) async {
  final serviceInstance = ref.watch(optimizedDataFlowServiceProvider);
  return serviceInstance.getBotStatus(
    requiredFreshness: DataFreshness.fresh,
  );
});

/// Provider for optimized bot config
final optimizedBotConfigProvider = FutureProvider<BotConfig>((ref) async {
  final serviceInstance = ref.watch(optimizedDataFlowServiceProvider);
  return serviceInstance.getBotConfig(
    requiredFreshness: DataFreshness.acceptable,
  );
});

/// Provider for optimized bot positions
final optimizedBotPositionsProvider =
    FutureProvider<PositionsResponse>((ref) async {
  final serviceInstance = ref.watch(optimizedDataFlowServiceProvider);
  return serviceInstance.getBotPositions(
    requiredFreshness: DataFreshness.fresh,
  );
});

/// Provider for optimized portfolio
final optimizedPortfolioProvider = FutureProvider<Portfolio>((ref) async {
  final serviceInstance = ref.watch(optimizedDataFlowServiceProvider);
  return serviceInstance.getPortfolio(
    requiredFreshness: DataFreshness.fresh,
  );
});

/// Provider for optimized comprehensive analysis
final optimizedComprehensiveAnalysisProvider =
    FutureProvider.family<ComprehensiveAnalysis, String>((ref, symbol) async {
  final serviceInstance = ref.watch(optimizedDataFlowServiceProvider);
  return serviceInstance.getComprehensiveAnalysis(
    symbol,
    requiredFreshness: DataFreshness.acceptable,
  );
});

/// Provider for data flow performance statistics
final optimizedDataFlowStatsProvider = StateNotifierProvider<
    OptimizedDataFlowStatsNotifier, OptimizedDataFlowStats>((ref) {
  final service = ref.watch(optimizedDataFlowServiceProvider);
  return OptimizedDataFlowStatsNotifier(service);
});

class OptimizedDataFlowStatsNotifier
    extends StateNotifier<OptimizedDataFlowStats> {
  final OptimizedDataFlowService _service;

  OptimizedDataFlowStatsNotifier(this._service)
      : super(_service.getPerformanceStats());

  /// Refresh statistics
  void refresh() {
    state = _service.getPerformanceStats();
  }

  /// Reset statistics
  void reset() {
    _service.resetStats();
    state = _service.getPerformanceStats();
  }
}

/// Provider for real-time data freshness monitoring
final dataFreshnessMonitorProvider = StateNotifierProvider<
    DataFreshnessMonitorNotifier, Map<String, DataFreshness>>((ref) {
  return DataFreshnessMonitorNotifier();
});

class DataFreshnessMonitorNotifier
    extends StateNotifier<Map<String, DataFreshness>> {
  DataFreshnessMonitorNotifier() : super({});

  /// Update freshness for a data type
  void updateFreshness(String dataType, DataFreshness freshness) {
    state = {...state, dataType: freshness};
  }

  /// Get freshness for a data type
  DataFreshness getFreshness(String dataType) {
    return state[dataType] ?? DataFreshness.stale;
  }

  /// Check if data is fresh enough
  bool isFreshEnough(String dataType, DataFreshness required) {
    final current = getFreshness(dataType);
    return current.index <= required.index;
  }
}

/// Provider for optimized refresh intervals based on connection state
final optimizedRefreshIntervalsProvider = StateNotifierProvider<
    OptimizedRefreshIntervalsNotifier, Map<String, Duration>>((ref) {
  final connectionState = ref.watch(websocketConnectionStateProvider);
  return OptimizedRefreshIntervalsNotifier(connectionState);
});

class OptimizedRefreshIntervalsNotifier
    extends StateNotifier<Map<String, Duration>> {
  OptimizedRefreshIntervalsNotifier(WebSocketConnectionState connectionState)
      : super(_getIntervalsForState(connectionState));

  static Map<String, Duration> _getIntervalsForState(
      WebSocketConnectionState connectionState) {
    // Return optimized intervals based on WebSocket connection state
    if (connectionState == WebSocketConnectionState.connected) {
      return {
        'bot_status': const Duration(minutes: 2),
        'bot_config': const Duration(minutes: 5),
        'bot_positions':
            const Duration(minutes: 1), // WebSocket provides real-time updates
        'portfolio': const Duration(minutes: 1),
        'analysis': const Duration(minutes: 3),
      };
    } else {
      return {
        'bot_status': const Duration(seconds: 30),
        'bot_config': const Duration(minutes: 2),
        'bot_positions':
            const Duration(seconds: 15), // More frequent when no WebSocket
        'portfolio': const Duration(seconds: 15),
        'analysis': const Duration(minutes: 1),
      };
    }
  }

  /// Get refresh interval for specific data type
  Duration getInterval(String dataType) {
    return state[dataType] ?? const Duration(minutes: 1);
  }

  /// Update intervals based on connection state
  void updateForConnectionState(WebSocketConnectionState connectionState) {
    state = _getIntervalsForState(connectionState);
  }
}

/// Provider for background prefetch queue management
final backgroundPrefetchQueueProvider =
    StateNotifierProvider<BackgroundPrefetchQueueNotifier, Set<String>>((ref) {
  return BackgroundPrefetchQueueNotifier();
});

class BackgroundPrefetchQueueNotifier extends StateNotifier<Set<String>> {
  BackgroundPrefetchQueueNotifier() : super({});

  /// Add item to prefetch queue
  void addToPrefetch(String dataType) {
    state = {...state, dataType};
  }

  /// Remove item from prefetch queue
  void removeFromPrefetch(String dataType) {
    final newState = Set<String>.from(state);
    newState.remove(dataType);
    state = newState;
  }

  /// Clear prefetch queue
  void clear() {
    state = {};
  }

  /// Get next item to prefetch
  String? getNext() {
    if (state.isEmpty) return null;
    return state.first;
  }
}

/// Provider for intelligent cache management
final intelligentCacheManagerProvider = StateNotifierProvider<
    IntelligentCacheManagerNotifier, Map<String, DateTime>>((ref) {
  return IntelligentCacheManagerNotifier();
});

class IntelligentCacheManagerNotifier
    extends StateNotifier<Map<String, DateTime>> {
  IntelligentCacheManagerNotifier() : super({});

  /// Mark data as cached
  void markCached(String key, DateTime timestamp) {
    state = {...state, key: timestamp};
  }

  /// Check if cache is fresh
  bool isCacheFresh(String key, Duration maxAge) {
    final cachedTime = state[key];
    if (cachedTime == null) return false;

    return DateTime.now().difference(cachedTime) < maxAge;
  }

  /// Get cache age
  Duration? getCacheAge(String key) {
    final cachedTime = state[key];
    if (cachedTime == null) return null;

    return DateTime.now().difference(cachedTime);
  }

  /// Invalidate cache entry
  void invalidate(String key) {
    final newState = Map<String, DateTime>.from(state);
    newState.remove(key);
    state = newState;
  }

  /// Invalidate all cache entries
  void invalidateAll() {
    state = {};
  }
}
