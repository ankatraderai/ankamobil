/// MCP Backtesting Service
///
/// Service for backtesting and optimization using MCP tools
/// This service provides direct access to MCP backtesting tools
/// alongside the existing REST API services
library;

import 'dart:developer' as developer;
import '../models/backtest.dart';
import '../models/optimization.dart';
import 'mcp_tools_service.dart';

/// MCP Backtesting Service
///
/// Provides backtesting and optimization functionality using MCP tools
class MCPBacktestingService {
  final MCPToolsService _mcpTools;

  MCPBacktestingService(this._mcpTools);

  /// Run backtest using MCP tools
  ///
  /// Uses the MCP `run_backtest` tool directly
  Future<Map<String, dynamic>> runBacktest({
    required String symbol,
    required String strategy,
    required DateTime startDate,
    required DateTime endDate,
    double initialCapital = 10000.0,
    Map<String, dynamic>? strategyParams,
    String exchange = 'kucoin',
  }) async {
    try {
      developer.log(
        'Running MCP backtest for $strategy on $symbol',
        name: 'MCPBacktestingService',
      );

      final request = {
        'symbol': symbol,
        'strategy': strategy,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'initial_capital': initialCapital,
        'exchange': exchange,
        if (strategyParams != null) 'strategy_params': strategyParams,
      };

      final result = await _mcpTools.runBacktest(request);

      developer.log(
        'MCP backtest completed successfully',
        name: 'MCPBacktestingService',
      );

      return result;
    } catch (e) {
      developer.log(
        'MCP backtest failed: $e',
        name: 'MCPBacktestingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Optimize strategy parameters using MCP tools
  ///
  /// Uses the MCP `optimize_parameters` tool directly
  Future<Map<String, dynamic>> optimizeParameters({
    required String symbol,
    required String strategy,
    required DateTime startDate,
    required DateTime endDate,
    required List<Map<String, dynamic>> parameterRanges,
    String optimizationMethod = 'grid_search',
    String objective = 'sharpe_ratio',
    int? maxIterations,
    double initialCapital = 10000.0,
    String exchange = 'kucoin',
  }) async {
    try {
      developer.log(
        'Running MCP optimization for $strategy on $symbol',
        name: 'MCPBacktestingService',
      );

      final request = {
        'symbol': symbol,
        'strategy': strategy,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'parameter_ranges': parameterRanges,
        'optimization_method': optimizationMethod,
        'objective': objective,
        'initial_capital': initialCapital,
        'exchange': exchange,
        if (maxIterations != null) 'max_iterations': maxIterations,
      };

      final result = await _mcpTools.optimizeParameters(request);

      developer.log(
        'MCP optimization completed successfully',
        name: 'MCPBacktestingService',
      );

      return result;
    } catch (e) {
      developer.log(
        'MCP optimization failed: $e',
        name: 'MCPBacktestingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Compare multiple strategies using MCP tools
  ///
  /// Uses the MCP `compare_strategies` tool directly
  Future<Map<String, dynamic>> compareStrategies({
    required String symbol,
    required List<String> strategies,
    required DateTime startDate,
    required DateTime endDate,
    double initialCapital = 10000.0,
    Map<String, Map<String, dynamic>>? strategyParams,
    String exchange = 'kucoin',
  }) async {
    try {
      developer.log(
        'Running MCP strategy comparison for ${strategies.join(", ")} on $symbol',
        name: 'MCPBacktestingService',
      );

      final strategiesConfig = strategies
          .map((strategy) => {
                'name': strategy,
                'symbol': symbol,
                'start_date': startDate.toIso8601String(),
                'end_date': endDate.toIso8601String(),
                'initial_capital': initialCapital,
                'exchange': exchange,
                if (strategyParams != null &&
                    strategyParams.containsKey(strategy))
                  'strategy_params': strategyParams[strategy],
              })
          .toList();

      final result = await _mcpTools.compareStrategies(strategiesConfig);

      developer.log(
        'MCP strategy comparison completed successfully',
        name: 'MCPBacktestingService',
      );

      return result;
    } catch (e) {
      developer.log(
        'MCP strategy comparison failed: $e',
        name: 'MCPBacktestingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Convert MCP backtest result to BacktestResult model
  BacktestResult convertMCPBacktestResult(
    Map<String, dynamic> mcpResult,
    BacktestConfig config,
  ) {
    try {
      // Extract metrics from MCP result
      final metrics = mcpResult['metrics'] as Map<String, dynamic>? ?? {};
      final trades = mcpResult['trades'] as List<dynamic>? ?? [];
      final equityCurve = mcpResult['equity_curve'] as List<dynamic>? ?? [];

      // Convert trades
      final backtestTrades = trades.map((trade) {
        final tradeData = trade as Map<String, dynamic>;
        return BacktestTrade(
          entryTime: DateTime.parse(tradeData['entry_time']),
          exitTime: DateTime.parse(tradeData['exit_time']),
          entryPrice: tradeData['entry_price']?.toDouble() ?? 0.0,
          exitPrice: tradeData['exit_price']?.toDouble() ?? 0.0,
          side: tradeData['side'] ?? 'long',
          quantity: tradeData['quantity']?.toDouble() ?? 0.0,
          pnl: tradeData['pnl']?.toDouble() ?? 0.0,
          pnlPercent: tradeData['pnl_percent']?.toDouble() ?? 0.0,
          exitReason: tradeData['exit_reason'],
        );
      }).toList();

      // Convert equity curve
      final equityPoints = equityCurve.map((point) {
        final pointData = point as Map<String, dynamic>;
        return EquityPoint(
          timestamp: DateTime.parse(pointData['timestamp']),
          equity: pointData['equity']?.toDouble() ?? 0.0,
        );
      }).toList();

      // Create metrics
      final backtestMetrics = BacktestMetrics(
        totalTrades: metrics['total_trades'] ?? 0,
        winningTrades: metrics['winning_trades'] ?? 0,
        losingTrades: metrics['losing_trades'] ?? 0,
        winRate: metrics['win_rate']?.toDouble() ?? 0.0,
        totalPnl: metrics['total_pnl']?.toDouble() ?? 0.0,
        totalPnlPercent: metrics['total_pnl_percent']?.toDouble() ?? 0.0,
        avgWin: metrics['avg_win']?.toDouble() ?? 0.0,
        avgLoss: metrics['avg_loss']?.toDouble() ?? 0.0,
        largestWin: metrics['largest_win']?.toDouble() ?? 0.0,
        largestLoss: metrics['largest_loss']?.toDouble() ?? 0.0,
        profitFactor: metrics['profit_factor']?.toDouble() ?? 0.0,
        sharpeRatio: metrics['sharpe_ratio']?.toDouble() ?? 0.0,
        maxDrawdown: metrics['max_drawdown']?.toDouble() ?? 0.0,
        maxDrawdownPercent: metrics['max_drawdown_percent']?.toDouble() ?? 0.0,
        recoveryFactor: metrics['recovery_factor']?.toDouble() ?? 0.0,
        maxConsecutiveWins: metrics['max_consecutive_wins'] ?? 0,
        maxConsecutiveLosses: metrics['max_consecutive_losses'] ?? 0,
      );

      return BacktestResult(
        id: mcpResult['id'] ?? 'mcp_${DateTime.now().millisecondsSinceEpoch}',
        config: config,
        metrics: backtestMetrics,
        trades: backtestTrades,
        equityCurve: equityPoints,
        completedAt: DateTime.now(),
        status: 'completed',
      );
    } catch (e) {
      developer.log(
        'Error converting MCP backtest result: $e',
        name: 'MCPBacktestingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Convert MCP optimization result to OptimizationResult model
  OptimizationResult convertMCPOptimizationResult(
    Map<String, dynamic> mcpResult,
    OptimizationConfig config,
  ) {
    try {
      final results = mcpResult['results'] as List<dynamic>? ?? [];
      final bestParams = mcpResult['best_parameters'] as Map<String, dynamic>?;

      // Convert parameter sets
      final parameterSets = results.map((result) {
        final resultData = result as Map<String, dynamic>;
        final parameters =
            resultData['parameters'] as Map<String, dynamic>? ?? {};

        return ParameterSet(
          parameters:
              parameters.map((k, v) => MapEntry(k, (v as num).toDouble())),
          score: resultData['score']?.toDouble() ?? 0.0,
          winRate: resultData['win_rate']?.toDouble() ?? 0.0,
          totalPnl: resultData['total_pnl']?.toDouble() ?? 0.0,
          sharpeRatio: resultData['sharpe_ratio']?.toDouble() ?? 0.0,
          maxDrawdown: resultData['max_drawdown']?.toDouble() ?? 0.0,
          totalTrades: resultData['total_trades'] ?? 0,
        );
      }).toList();

      // Convert best parameters
      ParameterSet? bestParameterSet;
      if (bestParams != null) {
        final bestParamsData =
            bestParams['parameters'] as Map<String, dynamic>? ?? {};
        bestParameterSet = ParameterSet(
          parameters:
              bestParamsData.map((k, v) => MapEntry(k, (v as num).toDouble())),
          score: bestParams['score']?.toDouble() ?? 0.0,
          winRate: bestParams['win_rate']?.toDouble() ?? 0.0,
          totalPnl: bestParams['total_pnl']?.toDouble() ?? 0.0,
          sharpeRatio: bestParams['sharpe_ratio']?.toDouble() ?? 0.0,
          maxDrawdown: bestParams['max_drawdown']?.toDouble() ?? 0.0,
          totalTrades: bestParams['total_trades'] ?? 0,
        );
      }

      return OptimizationResult(
        id: mcpResult['id'] ?? 'mcp_${DateTime.now().millisecondsSinceEpoch}',
        config: config,
        results: parameterSets,
        bestParameters: bestParameterSet,
        startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
        completedAt: DateTime.now(),
        status: 'completed',
        totalCombinations: mcpResult['total_combinations'] ?? results.length,
        completedCombinations: results.length,
      );
    } catch (e) {
      developer.log(
        'Error converting MCP optimization result: $e',
        name: 'MCPBacktestingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get available strategies from MCP tools
  Future<List<String>> getAvailableStrategies() async {
    try {
      // This would typically come from a specific MCP tool
      // For now, return common strategies
      return [
        'rsi_scalping',
        'macd_crossover',
        'bollinger_bands',
        'moving_average_crossover',
        'mean_reversion',
        'momentum_strategy',
        'grid_trading',
        'dca_strategy',
      ];
    } catch (e) {
      developer.log(
        'Error getting available strategies: $e',
        name: 'MCPBacktestingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get default parameter ranges for a strategy
  Future<List<ParameterRange>> getDefaultParameterRanges(
      String strategy) async {
    try {
      // Return default parameter ranges based on strategy
      switch (strategy) {
        case 'rsi_scalping':
          return [
            ParameterRange(name: 'rsi_period', min: 10, max: 20, step: 2),
            ParameterRange(name: 'rsi_oversold', min: 20, max: 35, step: 5),
            ParameterRange(name: 'rsi_overbought', min: 65, max: 80, step: 5),
          ];
        case 'macd_crossover':
          return [
            ParameterRange(name: 'fast_period', min: 8, max: 16, step: 2),
            ParameterRange(name: 'slow_period', min: 20, max: 30, step: 2),
            ParameterRange(name: 'signal_period', min: 7, max: 12, step: 1),
          ];
        case 'bollinger_bands':
          return [
            ParameterRange(name: 'period', min: 15, max: 25, step: 2),
            ParameterRange(name: 'std_dev', min: 1.5, max: 2.5, step: 0.25),
          ];
        case 'moving_average_crossover':
          return [
            ParameterRange(name: 'fast_ma', min: 5, max: 15, step: 2),
            ParameterRange(name: 'slow_ma', min: 20, max: 50, step: 5),
          ];
        default:
          return [
            ParameterRange(name: 'period', min: 10, max: 30, step: 5),
            ParameterRange(name: 'threshold', min: 0.1, max: 1.0, step: 0.1),
          ];
      }
    } catch (e) {
      developer.log(
        'Error getting default parameter ranges: $e',
        name: 'MCPBacktestingService',
        error: e,
      );
      rethrow;
    }
  }
}
