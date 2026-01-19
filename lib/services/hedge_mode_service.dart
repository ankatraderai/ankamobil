import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/hedge_position.dart';
import 'api_exception.dart';

/// Service for managing hedge mode trading operations
///
/// Provides functionality for:
/// - Creating and managing hedge positions (simultaneous LONG/SHORT)
/// - Advanced stop-loss and take-profit management
/// - Hedge ratio monitoring and rebalancing
/// - Risk management for hedged positions
class HedgeModeService {
  final Dio _dio;

  HedgeModeService(this._dio);

  // ============================================================================
  // Hedge Position Management
  // ============================================================================

  /// Gets all active hedge positions
  Future<List<HedgePosition>> getHedgePositions({
    String exchange = 'kucoin',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'get_hedge_positions',
            'arguments': {
              'exchange': exchange,
            },
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (response.data['error'] != null) {
        final error = response.data['error'];
        throw ApiException(
          message: error['message'] ?? 'Unknown error',
          details: error['data'],
          statusCode: error['code'],
        );
      }

      final result = response.data['result'] as Map<String, dynamic>;
      final positions = result['positions'] as List;

      return positions
          .map((p) => HedgePosition.fromJson(p as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Creates a new hedge position with both LONG and SHORT sides
  Future<HedgePositionResponse> createHedgePosition({
    required String symbol,
    required double longSize,
    required double shortSize,
    required int leverage,
    required HedgeStrategy strategy,
    double targetHedgeRatio = 1.0,
    String marginMode = 'ISOLATED',
    String exchange = 'kucoin',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'create_hedge_position',
            'arguments': {
              'exchange': exchange,
              'symbol': symbol,
              'long_size': longSize,
              'short_size': shortSize,
              'leverage': leverage,
              'strategy': strategy.value,
              'target_hedge_ratio': targetHedgeRatio,
              'margin_mode': marginMode,
            },
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (response.data['error'] != null) {
        final error = response.data['error'];
        throw ApiException(
          message: error['message'] ?? 'Unknown error',
          details: error['data'],
          statusCode: error['code'],
        );
      }

      final result = response.data['result'] as Map<String, dynamic>;
      return HedgePositionResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Closes a hedge position (both sides)
  Future<HedgePositionResponse> closeHedgePosition({
    required String symbol,
    String exchange = 'kucoin',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'close_hedge_position',
            'arguments': {
              'exchange': exchange,
              'symbol': symbol,
            },
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (response.data['error'] != null) {
        final error = response.data['error'];
        throw ApiException(
          message: error['message'] ?? 'Unknown error',
          details: error['data'],
          statusCode: error['code'],
        );
      }

      final result = response.data['result'] as Map<String, dynamic>;
      return HedgePositionResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Rebalances a hedge position to maintain target hedge ratio
  Future<HedgePositionResponse> rebalanceHedgePosition({
    required String symbol,
    double? newTargetRatio,
    String exchange = 'kucoin',
  }) async {
    try {
      final arguments = <String, dynamic>{
        'exchange': exchange,
        'symbol': symbol,
      };

      if (newTargetRatio != null) {
        arguments['new_target_ratio'] = newTargetRatio;
      }

      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'rebalance_hedge_position',
            'arguments': arguments,
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (response.data['error'] != null) {
        final error = response.data['error'];
        throw ApiException(
          message: error['message'] ?? 'Unknown error',
          details: error['data'],
          statusCode: error['code'],
        );
      }

      final result = response.data['result'] as Map<String, dynamic>;
      return HedgePositionResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============================================================================
  // Advanced Stop-Loss Management
  // ============================================================================

  /// Sets stop-loss for a specific side of a hedge position
  Future<HedgePositionResponse> setStopLoss({
    required String symbol,
    required String side, // 'long' or 'short'
    required double triggerPrice,
    required StopLossType type,
    double? trailingDistance,
    String exchange = 'kucoin',
  }) async {
    try {
      final arguments = <String, dynamic>{
        'exchange': exchange,
        'symbol': symbol,
        'side': side,
        'trigger_price': triggerPrice,
        'type': type.value,
      };

      if (trailingDistance != null) {
        arguments['trailing_distance'] = trailingDistance;
      }

      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'set_hedge_stop_loss',
            'arguments': arguments,
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (response.data['error'] != null) {
        final error = response.data['error'];
        throw ApiException(
          message: error['message'] ?? 'Unknown error',
          details: error['data'],
          statusCode: error['code'],
        );
      }

      final result = response.data['result'] as Map<String, dynamic>;
      return HedgePositionResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Sets take-profit for a specific side of a hedge position
  Future<HedgePositionResponse> setTakeProfit({
    required String symbol,
    required String side, // 'long' or 'short'
    required double targetPrice,
    double? partialClosePercent,
    String exchange = 'kucoin',
  }) async {
    try {
      final arguments = <String, dynamic>{
        'exchange': exchange,
        'symbol': symbol,
        'side': side,
        'target_price': targetPrice,
      };

      if (partialClosePercent != null) {
        arguments['partial_close_percent'] = partialClosePercent;
      }

      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'set_hedge_take_profit',
            'arguments': arguments,
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (response.data['error'] != null) {
        final error = response.data['error'];
        throw ApiException(
          message: error['message'] ?? 'Unknown error',
          details: error['data'],
          statusCode: error['code'],
        );
      }

      final result = response.data['result'] as Map<String, dynamic>;
      return HedgePositionResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Removes stop-loss from a hedge position side
  Future<HedgePositionResponse> removeStopLoss({
    required String symbol,
    required String side,
    String exchange = 'kucoin',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'remove_hedge_stop_loss',
            'arguments': {
              'exchange': exchange,
              'symbol': symbol,
              'side': side,
            },
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (response.data['error'] != null) {
        final error = response.data['error'];
        throw ApiException(
          message: error['message'] ?? 'Unknown error',
          details: error['data'],
          statusCode: error['code'],
        );
      }

      final result = response.data['result'] as Map<String, dynamic>;
      return HedgePositionResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============================================================================
  // Risk Management
  // ============================================================================

  /// Calculates optimal hedge ratio for a symbol
  Future<double> calculateOptimalHedgeRatio({
    required String symbol,
    int lookbackDays = 30,
    String exchange = 'kucoin',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'calculate_optimal_hedge_ratio',
            'arguments': {
              'exchange': exchange,
              'symbol': symbol,
              'lookback_days': lookbackDays,
            },
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (response.data['error'] != null) {
        final error = response.data['error'];
        throw ApiException(
          message: error['message'] ?? 'Unknown error',
          details: error['data'],
          statusCode: error['code'],
        );
      }

      final result = response.data['result'] as Map<String, dynamic>;
      return (result['optimal_ratio'] as num).toDouble();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Gets hedge position analytics and risk metrics
  Future<Map<String, dynamic>> getHedgeAnalytics({
    required String symbol,
    String exchange = 'kucoin',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'get_hedge_analytics',
            'arguments': {
              'exchange': exchange,
              'symbol': symbol,
            },
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (response.data['error'] != null) {
        final error = response.data['error'];
        throw ApiException(
          message: error['message'] ?? 'Unknown error',
          details: error['data'],
          statusCode: error['code'],
        );
      }

      return response.data['result'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============================================================================
  // Bulk Operations
  // ============================================================================

  /// Closes all hedge positions
  Future<List<HedgePositionResponse>> closeAllHedgePositions({
    String exchange = 'kucoin',
  }) async {
    final positions = await getHedgePositions(exchange: exchange);
    final results = <HedgePositionResponse>[];

    for (final position in positions) {
      try {
        final result = await closeHedgePosition(
          symbol: position.symbol,
          exchange: exchange,
        );
        results.add(result);
      } catch (e) {
        // Continue with next position if error occurs
        continue;
      }
    }

    return results;
  }

  /// Rebalances all hedge positions to their target ratios
  Future<List<HedgePositionResponse>> rebalanceAllHedgePositions({
    String exchange = 'kucoin',
  }) async {
    final positions = await getHedgePositions(exchange: exchange);
    final results = <HedgePositionResponse>[];

    for (final position in positions) {
      if (!position.isHedgeRatioOptimal) {
        try {
          final result = await rebalanceHedgePosition(
            symbol: position.symbol,
            exchange: exchange,
          );
          results.add(result);
        } catch (e) {
          continue;
        }
      }
    }

    return results;
  }

  // ============================================================================
  // Helper Methods
  // ============================================================================

  /// Validates hedge position parameters
  bool validateHedgeParameters({
    required double longSize,
    required double shortSize,
    required int leverage,
    required double targetHedgeRatio,
  }) {
    if (longSize <= 0 || shortSize <= 0) return false;
    if (leverage < 1 || leverage > 100) return false;
    if (targetHedgeRatio <= 0 || targetHedgeRatio > 10) return false;
    return true;
  }

  /// Calculates required margin for hedge position
  double calculateHedgeMargin({
    required double longSize,
    required double shortSize,
    required double price,
    required int leverage,
  }) {
    final longMargin = (longSize * price) / leverage;
    final shortMargin = (shortSize * price) / leverage;
    return longMargin + shortMargin;
  }

  ApiException _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      return ApiException(
        message: data['error'] ?? data['message'] ?? 'Unknown error',
        details: data['details'],
        statusCode: e.response!.statusCode,
      );
    }
    return ApiException(
      message: 'Network error: ${e.message}',
      statusCode: null,
    );
  }
}
