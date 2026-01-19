import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/stop_loss_order.dart';
import 'api_exception.dart';

/// Advanced Stop-Loss Management Service
///
/// Provides comprehensive stop-loss functionality including:
/// - Advanced stop-loss order types (fixed, trailing, ATR-based, etc.)
/// - Template-based stop-loss creation
/// - Real-time monitoring and alerts
/// - Performance analytics and optimization
/// - Bulk operations and risk management
class StopLossService {
  final Dio _dio;

  StopLossService(this._dio);

  // ============================================================================
  // Stop-Loss Order Management
  // ============================================================================

  /// Gets all active stop-loss orders
  Future<List<AdvancedStopLossOrder>> getStopLossOrders({
    String? symbol,
    String? side,
    StopLossStatus? status,
    String exchange = 'kucoin',
  }) async {
    try {
      final arguments = <String, dynamic>{
        'exchange': exchange,
      };

      if (symbol != null) arguments['symbol'] = symbol;
      if (side != null) arguments['side'] = side;
      if (status != null) arguments['status'] = status.value;

      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'get_stop_loss_orders',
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
      final orders = result['orders'] as List;

      return orders
          .map((o) => AdvancedStopLossOrder.fromJson(o as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Creates a new advanced stop-loss order
  Future<StopLossResponse> createStopLossOrder({
    required String symbol,
    required String side,
    required StopLossType type,
    required double triggerPrice,
    double? trailingDistance,
    double? trailingPercent,
    StopLossCondition condition = StopLossCondition.markPrice,
    Map<String, dynamic>? metadata,
    String exchange = 'kucoin',
  }) async {
    try {
      final arguments = <String, dynamic>{
        'exchange': exchange,
        'symbol': symbol,
        'side': side,
        'type': type.value,
        'trigger_price': triggerPrice,
        'condition': condition.value,
      };

      if (trailingDistance != null) {
        arguments['trailing_distance'] = trailingDistance;
      }
      if (trailingPercent != null) {
        arguments['trailing_percent'] = trailingPercent;
      }
      if (metadata != null) {
        arguments['metadata'] = metadata;
      }

      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'create_stop_loss_order',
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
      return StopLossResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Creates stop-loss order from template
  Future<StopLossResponse> createFromTemplate({
    required String templateId,
    required String symbol,
    required String side,
    required double entryPrice,
    Map<String, dynamic>? overrides,
    String exchange = 'kucoin',
  }) async {
    try {
      final arguments = <String, dynamic>{
        'exchange': exchange,
        'template_id': templateId,
        'symbol': symbol,
        'side': side,
        'entry_price': entryPrice,
      };

      if (overrides != null) {
        arguments['overrides'] = overrides;
      }

      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'create_stop_loss_from_template',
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
      return StopLossResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Updates an existing stop-loss order
  Future<StopLossResponse> updateStopLossOrder({
    required String orderId,
    double? newTriggerPrice,
    double? newTrailingDistance,
    double? newTrailingPercent,
    bool? isActive,
    String exchange = 'kucoin',
  }) async {
    try {
      final arguments = <String, dynamic>{
        'exchange': exchange,
        'order_id': orderId,
      };

      if (newTriggerPrice != null) {
        arguments['new_trigger_price'] = newTriggerPrice;
      }
      if (newTrailingDistance != null) {
        arguments['new_trailing_distance'] = newTrailingDistance;
      }
      if (newTrailingPercent != null) {
        arguments['new_trailing_percent'] = newTrailingPercent;
      }
      if (isActive != null) {
        arguments['is_active'] = isActive;
      }

      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'update_stop_loss_order',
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
      return StopLossResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Cancels a stop-loss order
  Future<StopLossResponse> cancelStopLossOrder({
    required String orderId,
    String exchange = 'kucoin',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'cancel_stop_loss_order',
            'arguments': {
              'exchange': exchange,
              'order_id': orderId,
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
      return StopLossResponse.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============================================================================
  // Template Management
  // ============================================================================

  /// Gets available stop-loss templates
  Future<List<StopLossTemplate>> getStopLossTemplates({
    bool includeBuiltIn = true,
    bool includeCustom = true,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'get_stop_loss_templates',
            'arguments': {
              'include_built_in': includeBuiltIn,
              'include_custom': includeCustom,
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
      final templates = result['templates'] as List;

      return templates
          .map((t) => StopLossTemplate.fromJson(t as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      // If backend doesn't support templates, return built-in ones
      if (e.response?.statusCode == 404) {
        return StopLossTemplate.builtInTemplates;
      }
      throw _handleError(e);
    }
  }

  /// Creates a custom stop-loss template
  Future<StopLossTemplate> createStopLossTemplate({
    required String name,
    required String description,
    required StopLossType type,
    double? defaultTrailingPercent,
    double? defaultTrailingDistance,
    StopLossCondition defaultCondition = StopLossCondition.markPrice,
    Map<String, dynamic>? parameters,
  }) async {
    try {
      final arguments = <String, dynamic>{
        'name': name,
        'description': description,
        'type': type.value,
        'default_condition': defaultCondition.value,
        'parameters': parameters ?? {},
      };

      if (defaultTrailingPercent != null) {
        arguments['default_trailing_percent'] = defaultTrailingPercent;
      }
      if (defaultTrailingDistance != null) {
        arguments['default_trailing_distance'] = defaultTrailingDistance;
      }

      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'create_stop_loss_template',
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
      return StopLossTemplate.fromJson(
          result['template'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============================================================================
  // Analytics and Monitoring
  // ============================================================================

  /// Gets stop-loss analytics and performance metrics
  Future<StopLossAnalytics> getStopLossAnalytics({
    String? symbol,
    DateTime? startDate,
    DateTime? endDate,
    String exchange = 'kucoin',
  }) async {
    try {
      final arguments = <String, dynamic>{
        'exchange': exchange,
      };

      if (symbol != null) arguments['symbol'] = symbol;
      if (startDate != null) {
        arguments['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) arguments['end_date'] = endDate.toIso8601String();

      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'get_stop_loss_analytics',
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
      return StopLossAnalytics.fromJson(result);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Calculates optimal stop-loss price based on various factors
  Future<double> calculateOptimalStopLoss({
    required String symbol,
    required String side,
    required double entryPrice,
    required double riskPercent,
    StopLossType type = StopLossType.percentage,
    String exchange = 'kucoin',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.mcpToolsUrl,
        data: {
          'jsonrpc': '2.0',
          'method': 'tools/call',
          'params': {
            'name': 'calculate_optimal_stop_loss',
            'arguments': {
              'exchange': exchange,
              'symbol': symbol,
              'side': side,
              'entry_price': entryPrice,
              'risk_percent': riskPercent,
              'type': type.value,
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
      return (result['optimal_price'] as num).toDouble();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============================================================================
  // Bulk Operations
  // ============================================================================

  /// Cancels all stop-loss orders for a symbol
  Future<List<StopLossResponse>> cancelAllStopLossOrders({
    String? symbol,
    String exchange = 'kucoin',
  }) async {
    final orders = await getStopLossOrders(
      symbol: symbol,
      status: StopLossStatus.pending,
      exchange: exchange,
    );

    final results = <StopLossResponse>[];
    for (final order in orders) {
      try {
        final result = await cancelStopLossOrder(
          orderId: order.id,
          exchange: exchange,
        );
        results.add(result);
      } catch (e) {
        // Continue with next order if error occurs
        continue;
      }
    }

    return results;
  }

  /// Updates trailing distance for all trailing stop-loss orders
  Future<List<StopLossResponse>> updateAllTrailingStops({
    required double newTrailingPercent,
    String? symbol,
    String exchange = 'kucoin',
  }) async {
    final orders = await getStopLossOrders(
      symbol: symbol,
      status: StopLossStatus.pending,
      exchange: exchange,
    );

    final trailingOrders = orders.where((o) => o.isTrailing).toList();
    final results = <StopLossResponse>[];

    for (final order in trailingOrders) {
      try {
        final result = await updateStopLossOrder(
          orderId: order.id,
          newTrailingPercent: newTrailingPercent,
          exchange: exchange,
        );
        results.add(result);
      } catch (e) {
        continue;
      }
    }

    return results;
  }

  // ============================================================================
  // Helper Methods
  // ============================================================================

  /// Validates stop-loss parameters
  bool validateStopLossParameters({
    required double triggerPrice,
    required double entryPrice,
    required String side,
    double? trailingDistance,
    double? trailingPercent,
  }) {
    if (triggerPrice <= 0 || entryPrice <= 0) return false;

    // For long positions, stop-loss should be below entry price
    if (side.toLowerCase() == 'long' && triggerPrice >= entryPrice) {
      return false;
    }

    // For short positions, stop-loss should be above entry price
    if (side.toLowerCase() == 'short' && triggerPrice <= entryPrice) {
      return false;
    }

    // Validate trailing parameters
    if (trailingDistance != null && trailingDistance <= 0) return false;
    if (trailingPercent != null &&
        (trailingPercent <= 0 || trailingPercent > 50)) {
      return false;
    }

    return true;
  }

  /// Calculates stop-loss price from percentage
  double calculateStopLossPriceFromPercent({
    required double entryPrice,
    required double lossPercent,
    required String side,
  }) {
    if (side.toLowerCase() == 'long') {
      return entryPrice * (1 - lossPercent / 100);
    } else {
      return entryPrice * (1 + lossPercent / 100);
    }
  }

  /// Calculates loss percentage from stop-loss price
  double calculateLossPercentFromPrice({
    required double entryPrice,
    required double stopLossPrice,
    required String side,
  }) {
    if (side.toLowerCase() == 'long') {
      return ((entryPrice - stopLossPrice) / entryPrice) * 100;
    } else {
      return ((stopLossPrice - entryPrice) / entryPrice) * 100;
    }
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
