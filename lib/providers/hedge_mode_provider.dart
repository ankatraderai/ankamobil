import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hedge_position.dart';
import '../services/hedge_mode_service.dart';
import '../providers/services_provider.dart';

/// State for hedge mode management
class HedgeModeState {
  final List<HedgePosition> positions;
  final bool isLoading;
  final String? error;
  final DateTime? lastUpdated;

  const HedgeModeState({
    this.positions = const [],
    this.isLoading = false,
    this.error,
    this.lastUpdated,
  });

  HedgeModeState copyWith({
    List<HedgePosition>? positions,
    bool? isLoading,
    String? error,
    DateTime? lastUpdated,
  }) {
    return HedgeModeState(
      positions: positions ?? this.positions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Total unrealized PnL across all hedge positions
  double get totalUnrealizedPnl {
    return positions.fold(
        0.0, (sum, position) => sum + position.totalUnrealizedPnl);
  }

  /// Total realized PnL across all hedge positions
  double get totalRealizedPnl {
    return positions.fold(
        0.0, (sum, position) => sum + position.totalRealizedPnl);
  }

  /// Total PnL across all hedge positions
  double get totalPnl => totalUnrealizedPnl + totalRealizedPnl;

  /// Total margin used across all hedge positions
  double get totalMargin {
    return positions.fold(0.0, (sum, position) => sum + position.totalMargin);
  }

  /// Number of active hedge positions
  int get activePositionsCount {
    return positions.where((p) => p.isActive).length;
  }

  /// Number of fully hedged positions
  int get fullyHedgedCount {
    return positions.where((p) => p.isFullyHedged).length;
  }

  /// Positions that need rebalancing
  List<HedgePosition> get positionsNeedingRebalance {
    return positions
        .where((p) => !p.isHedgeRatioOptimal && p.isActive)
        .toList();
  }

  /// High risk positions
  List<HedgePosition> get highRiskPositions {
    return positions.where((p) => p.riskLevel == HedgeRiskLevel.high).toList();
  }
}

/// Notifier for hedge mode state management
class HedgeModeNotifier extends StateNotifier<HedgeModeState> {
  final HedgeModeService _hedgeModeService;

  HedgeModeNotifier(this._hedgeModeService) : super(const HedgeModeState());

  /// Loads all hedge positions
  Future<void> loadHedgePositions({String exchange = 'kucoin'}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final positions =
          await _hedgeModeService.getHedgePositions(exchange: exchange);
      state = state.copyWith(
        positions: positions,
        isLoading: false,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Creates a new hedge position
  Future<bool> createHedgePosition({
    required String symbol,
    required double longSize,
    required double shortSize,
    required int leverage,
    required HedgeStrategy strategy,
    double targetHedgeRatio = 1.0,
    String marginMode = 'ISOLATED',
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _hedgeModeService.createHedgePosition(
        symbol: symbol,
        longSize: longSize,
        shortSize: shortSize,
        leverage: leverage,
        strategy: strategy,
        targetHedgeRatio: targetHedgeRatio,
        marginMode: marginMode,
        exchange: exchange,
      );

      if (response.success) {
        // Reload positions to get updated data
        await loadHedgePositions(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Closes a hedge position
  Future<bool> closeHedgePosition({
    required String symbol,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _hedgeModeService.closeHedgePosition(
        symbol: symbol,
        exchange: exchange,
      );

      if (response.success) {
        // Remove the position from state or reload
        await loadHedgePositions(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Rebalances a hedge position
  Future<bool> rebalanceHedgePosition({
    required String symbol,
    double? newTargetRatio,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _hedgeModeService.rebalanceHedgePosition(
        symbol: symbol,
        newTargetRatio: newTargetRatio,
        exchange: exchange,
      );

      if (response.success) {
        await loadHedgePositions(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Sets stop-loss for a hedge position side
  Future<bool> setStopLoss({
    required String symbol,
    required String side,
    required double triggerPrice,
    required StopLossType type,
    double? trailingDistance,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _hedgeModeService.setStopLoss(
        symbol: symbol,
        side: side,
        triggerPrice: triggerPrice,
        type: type,
        trailingDistance: trailingDistance,
        exchange: exchange,
      );

      if (response.success) {
        await loadHedgePositions(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Sets take-profit for a hedge position side
  Future<bool> setTakeProfit({
    required String symbol,
    required String side,
    required double targetPrice,
    double? partialClosePercent,
    String exchange = 'kucoin',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _hedgeModeService.setTakeProfit(
        symbol: symbol,
        side: side,
        targetPrice: targetPrice,
        partialClosePercent: partialClosePercent,
        exchange: exchange,
      );

      if (response.success) {
        await loadHedgePositions(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Closes all hedge positions
  Future<bool> closeAllHedgePositions({String exchange = 'kucoin'}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final results =
          await _hedgeModeService.closeAllHedgePositions(exchange: exchange);

      // Check if any operations succeeded
      final hasSuccesses = results.any((r) => r.success);

      if (hasSuccesses) {
        await loadHedgePositions(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to close all positions',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Rebalances all hedge positions
  Future<bool> rebalanceAllHedgePositions({String exchange = 'kucoin'}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final results = await _hedgeModeService.rebalanceAllHedgePositions(
          exchange: exchange);

      if (results.isNotEmpty) {
        await loadHedgePositions(exchange: exchange);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'No positions needed rebalancing',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Refreshes hedge positions data
  Future<void> refresh({String exchange = 'kucoin'}) async {
    await loadHedgePositions(exchange: exchange);
  }

  /// Clears any error state
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for hedge mode service
final hedgeModeServiceProvider = Provider<HedgeModeService>((ref) {
  final dio = ref.watch(dioProvider);
  return HedgeModeService(dio);
});

/// Provider for hedge mode state
final hedgeModeProvider =
    StateNotifierProvider<HedgeModeNotifier, HedgeModeState>((ref) {
  final service = ref.watch(hedgeModeServiceProvider);
  return HedgeModeNotifier(service);
});

/// Provider for hedge position analytics
final hedgeAnalyticsProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, symbol) async {
  final service = ref.watch(hedgeModeServiceProvider);
  return service.getHedgeAnalytics(symbol: symbol);
});

/// Provider for optimal hedge ratio calculation
final optimalHedgeRatioProvider =
    FutureProvider.family<double, String>((ref, symbol) async {
  final service = ref.watch(hedgeModeServiceProvider);
  return service.calculateOptimalHedgeRatio(symbol: symbol);
});
