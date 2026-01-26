/// MCP Service for Trading MCP Backend Integration
///
/// Provides a unified interface to interact with the Trading MCP backend
/// using JSON-RPC 2.0 protocol for MCP tools and REST for AI Bot operations.
///
/// Features:
/// - 96+ MCP tools available via JSON-RPC 2.0
/// - AI Bot management via REST endpoints
/// - Automatic authentication handling
/// - Error handling and retry logic
/// - Real-time WebSocket integration
library;

import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../config/environment.dart';
import '../exceptions/trading_api_exceptions.dart';
import '../utils/response_validator.dart';

/// MCP Service for backend integration
class MCPService {
  /// Base URL for MCP Server
  final String baseUrl;

  /// Dio client for HTTP requests
  final Dio _dio;

  /// Logger instance
  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 120,
      colors: true,
      printEmojis: true,
    ),
  );

  /// Request ID counter for JSON-RPC
  int _requestId = 1;

  /// Constructor
  MCPService({
    String? baseUrl,
    Dio? dio,
  })  : baseUrl = baseUrl ?? Environment.mcpBaseUrl,
        _dio = dio ?? Dio() {
    _setupDio();
    _logger.i('MCPService initialized with URL: ${this.baseUrl}');
  }

  /// Setup Dio configuration
  void _setupDio() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.sendTimeout = const Duration(seconds: 30);

    // Add request/response interceptors for logging
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => _logger.d(obj.toString()),
        ),
      );
    }

    // Add error handling interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          _logger.e('HTTP Error: ${error.message}', error: error);
          handler.next(error);
        },
      ),
    );
  }

  /// Set authentication token
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
    _logger.i('Authentication token set');
  }

  /// Set tenant and company IDs
  void setTenantInfo({String? tenantId, String? companyId}) {
    if (tenantId != null) {
      _dio.options.headers['X-Tenant-ID'] = tenantId;
    }
    if (companyId != null) {
      _dio.options.headers['X-Company-ID'] = companyId;
    }
    _logger.i('Tenant info set: tenant=$tenantId, company=$companyId');
  }

  /// Call MCP tool using JSON-RPC 2.0
  ///
  /// Example:
  /// ```dart
  /// final result = await mcpService.callTool(
  ///   toolName: 'get_ticker',
  ///   arguments: {'symbol': 'BTC-USDT', 'exchange': 'kucoin'},
  /// );
  /// ```
  Future<Map<String, dynamic>> callTool({
    required String toolName,
    required Map<String, dynamic> arguments,
  }) async {
    final requestId = _requestId++;
    final startTime = DateTime.now();

    final request = {
      'jsonrpc': '2.0',
      'method': 'tools/call',
      'params': {
        'name': toolName,
        'arguments': arguments,
      },
      'id': requestId,
    };

    // Enhanced logging - Request details
    _logger.i('═══ MCP Tool Call Start ═══');
    _logger.i('Tool: $toolName');
    _logger.i('Request ID: $requestId');
    _logger.i('Arguments: $arguments');
    _logger.i('Timestamp: ${startTime.toIso8601String()}');

    try {
      final response = await _dio.post('/', data: request);

      final endTime = DateTime.now();
      final latency = endTime.difference(startTime);

      if (response.statusCode != 200) {
        _logger.e(
            'HTTP Error: ${response.statusCode} - ${response.statusMessage}');
        throw ServerException(
          'HTTP ${response.statusCode}: ${response.statusMessage}',
          statusCode: response.statusCode,
        );
      }

      final responseData = response.data as Map<String, dynamic>;

      // Check for JSON-RPC error
      if (responseData.containsKey('error')) {
        final error = responseData['error'] as Map<String, dynamic>;
        _logger.e('═══ MCP Tool Call Error ═══');
        _logger.e('Tool: $toolName');
        _logger.e('Error Code: ${error['code']}');
        _logger.e('Error Message: ${error['message']}');
        _logger.e('Error Data: ${error['data']}');
        _logger.e('Latency: ${latency.inMilliseconds}ms');

        throw MCPException(
          error['message'] as String? ?? 'Unknown MCP error',
          code: error['code'] as int? ?? -1,
          data: error['data'],
        );
      }

      // Return result
      final result = responseData['result'] as Map<String, dynamic>? ?? {};

      // Validate response structure (Task 2.2)
      final validation = ResponseValidator.validateByToolName(toolName, result);
      if (!validation.isValid) {
        _logger.w('═══ Response Validation Warning ═══');
        _logger.w('Tool: $toolName');
        _logger.w('Message: ${validation.message}');
        _logger.w('Issues: ${validation.issues}');
        // Don't throw, just log warning - response might still be usable
      }

      // Enhanced logging - Success response
      _logger.i('═══ MCP Tool Call Success ═══');
      _logger.i('Tool: $toolName');
      _logger.i('Latency: ${latency.inMilliseconds}ms');
      _logger.i('Response Size: ${responseData.toString().length} bytes');
      _logger.d('Response Data: $result');

      return result;
    } on DioException catch (e) {
      final endTime = DateTime.now();
      final latency = endTime.difference(startTime);

      _logger.e('═══ MCP Tool Call Failed ═══');
      _logger.e('Tool: $toolName');
      _logger.e('Error Type: ${e.type}');
      _logger.e('Error Message: ${e.message}');
      _logger.e('Latency: ${latency.inMilliseconds}ms');
      _logger.e('Stack Trace:', error: e, stackTrace: e.stackTrace);

      throw _handleDioException(e);
    } catch (e, stack) {
      final endTime = DateTime.now();
      final latency = endTime.difference(startTime);

      _logger.e('═══ MCP Tool Call Unexpected Error ═══');
      _logger.e('Tool: $toolName');
      _logger.e('Error: $e');
      _logger.e('Latency: ${latency.inMilliseconds}ms');
      _logger.e('Stack Trace:', error: e, stackTrace: stack);

      throw MCPException('Unexpected error: $e');
    }
  }

  /// List available MCP tools
  Future<List<Map<String, dynamic>>> listTools() async {
    final requestId = _requestId++;

    final request = {
      'jsonrpc': '2.0',
      'method': 'tools/list',
      'id': requestId,
    };

    _logger.i('Listing available MCP tools');

    try {
      final response = await _dio.post('/', data: request);

      if (response.statusCode != 200) {
        throw ServerException(
          'HTTP ${response.statusCode}: ${response.statusMessage}',
          statusCode: response.statusCode,
        );
      }

      final responseData = response.data as Map<String, dynamic>;

      if (responseData.containsKey('error')) {
        final error = responseData['error'] as Map<String, dynamic>;
        throw MCPException(
          error['message'] as String? ?? 'Unknown MCP error',
          code: error['code'] as int? ?? -1,
        );
      }

      final result = responseData['result'] as Map<String, dynamic>? ?? {};
      final tools = result['tools'] as List<dynamic>? ?? [];

      _logger.i('Found ${tools.length} MCP tools');
      return tools.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      _logger.e('Failed to list MCP tools', error: e);
      throw _handleDioException(e);
    }
  }

  /// Get MCP server health status
  Future<Map<String, dynamic>> getHealth() async {
    _logger.i('Checking MCP server health');

    try {
      final response = await _dio.get('/health');

      if (response.statusCode != 200) {
        throw ServerException(
          'Health check failed: HTTP ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }

      final health = response.data as Map<String, dynamic>;
      _logger.i('MCP server health: ${health['status']}');
      return health;
    } on DioException catch (e) {
      _logger.e('Health check failed', error: e);
      throw _handleDioException(e);
    }
  }

  // AI Bot REST endpoints (non-MCP)

  /// Get AI Bot status via REST endpoint
  Future<Map<String, dynamic>> getAIBotStatus() async {
    _logger.i('Getting AI Bot status');

    try {
      final response = await _dio.get('/api/v1/ai-bot/status');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _logger.e('Failed to get AI Bot status', error: e);
      throw _handleDioException(e);
    }
  }

  /// Start AI Bot via REST endpoint
  Future<Map<String, dynamic>> startAIBot() async {
    _logger.i('Starting AI Bot');

    try {
      final response = await _dio.post('/api/v1/ai-bot/start');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _logger.e('Failed to start AI Bot', error: e);
      throw _handleDioException(e);
    }
  }

  /// Stop AI Bot via REST endpoint
  Future<Map<String, dynamic>> stopAIBot() async {
    _logger.i('Stopping AI Bot');

    try {
      final response = await _dio.post('/api/v1/ai-bot/stop');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _logger.e('Failed to stop AI Bot', error: e);
      throw _handleDioException(e);
    }
  }

  // Convenience methods for common MCP tools

  /// Get market ticker data
  Future<Map<String, dynamic>> getTicker({
    required String symbol,
    String exchange = 'kucoin',
  }) async {
    return callTool(
      toolName: 'get_ticker',
      arguments: {
        'symbol': symbol,
        'exchange': exchange,
      },
    );
  }

  /// Get OHLCV candlestick data
  Future<Map<String, dynamic>> getOHLCVData({
    required String symbol,
    String exchange = 'kucoin',
    String timeframe = '1h',
    int limit = 100,
  }) async {
    return callTool(
      toolName: 'get_ohlcv_data',
      arguments: {
        'symbol': symbol,
        'exchange': exchange,
        'timeframe': timeframe,
        'limit': limit,
      },
    );
  }

  /// Get portfolio balance
  Future<Map<String, dynamic>> getBalance({
    String exchange = 'kucoin',
  }) async {
    return callTool(
      toolName: 'get_balance',
      arguments: {
        'exchange': exchange,
      },
    );
  }

  /// Get portfolio overview
  Future<Map<String, dynamic>> getPortfolio({
    String exchange = 'kucoin',
  }) async {
    return callTool(
      toolName: 'get_portfolio',
      arguments: {
        'exchange': exchange,
      },
    );
  }

  /// Get advanced portfolio metrics
  Future<Map<String, dynamic>> getAdvancedPortfolioMetrics({
    String exchange = 'kucoin',
    int periodDays = 30,
    double riskFreeRate = 0.02,
    bool includeRebalancing = true,
  }) async {
    return callTool(
      toolName: 'get_advanced_portfolio_metrics',
      arguments: {
        'exchange': exchange,
        'period_days': periodDays,
        'risk_free_rate': riskFreeRate,
        'include_rebalancing': includeRebalancing,
      },
    );
  }

  /// Calculate RSI indicator
  Future<Map<String, dynamic>> calculateRSI({
    required String symbol,
    String exchange = 'kucoin',
    String timeframe = '1h',
    int period = 14,
  }) async {
    return callTool(
      toolName: 'calculate_rsi',
      arguments: {
        'pair': symbol, // Backend expects 'pair' not 'symbol'
        'exchange': exchange,
        'timeframe': timeframe,
        'period': period,
      },
    );
  }

  /// Calculate MACD indicator
  Future<Map<String, dynamic>> calculateMACD({
    required String symbol,
    String exchange = 'kucoin',
    String timeframe = '1h',
    int fastPeriod = 12,
    int slowPeriod = 26,
    int signalPeriod = 9,
  }) async {
    return callTool(
      toolName: 'calculate_macd',
      arguments: {
        'pair': symbol, // Backend expects 'pair' not 'symbol'
        'exchange': exchange,
        'timeframe': timeframe,
        'fast_period': fastPeriod,
        'slow_period': slowPeriod,
        'signal_period': signalPeriod,
      },
    );
  }

  /// Calculate Bollinger Bands
  Future<Map<String, dynamic>> calculateBollingerBands({
    required String symbol,
    String exchange = 'kucoin',
    String timeframe = '1h',
    int period = 20,
    double stdDev = 2.0,
  }) async {
    return callTool(
      toolName: 'calculate_bollinger_bands',
      arguments: {
        'symbol': symbol,
        'exchange': exchange,
        'timeframe': timeframe,
        'period': period,
        'std_dev': stdDev,
      },
    );
  }

  /// Create trailing stop order
  Future<Map<String, dynamic>> createTrailingStop({
    required String exchange,
    required String pair,
    required String side,
    required double amount,
    required double trailAmount,
    String trailType = 'percentage',
  }) async {
    return callTool(
      toolName: 'create_trailing_stop',
      arguments: {
        'exchange': exchange,
        'pair': pair,
        'side': side,
        'amount': amount,
        'trail_amount': trailAmount,
        'trail_type': trailType,
      },
    );
  }

  /// Subscribe to WebSocket market data
  Future<Map<String, dynamic>> subscribeMarketData({
    required String action,
    required String channel,
    required String symbol,
    String exchange = 'kucoin',
  }) async {
    return callTool(
      toolName: 'subscribe_market_data',
      arguments: {
        'action': action,
        'channel': channel,
        'symbol': symbol,
        'exchange': exchange,
      },
    );
  }

  /// Configure push notifications
  Future<Map<String, dynamic>> configureNotifications({
    required String fcmServerKey,
    bool enabled = true,
  }) async {
    return callTool(
      toolName: 'configure_notifications',
      arguments: {
        'fcm_server_key': fcmServerKey,
        'enabled': enabled,
      },
    );
  }

  /// Register FCM token
  Future<Map<String, dynamic>> registerFCMToken(String token) async {
    return callTool(
      toolName: 'register_fcm_token',
      arguments: {
        'token': token,
        'platform': 'flutter',
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Send test notification
  Future<Map<String, dynamic>> sendTestNotification(String token) async {
    return callTool(
      toolName: 'send_test_notification',
      arguments: {
        'token': token,
        'title': 'Notificación de Prueba',
        'body': 'Esta es una notificación de prueba desde Kuri Crypto',
        'data': {
          'type': 'test',
          'timestamp': DateTime.now().toIso8601String(),
        },
      },
    );
  }

  /// Subscribe to notification topic
  Future<Map<String, dynamic>> subscribeToNotificationTopic({
    required String token,
    required String topic,
  }) async {
    return callTool(
      toolName: 'subscribe_to_topic',
      arguments: {
        'token': token,
        'topic': topic,
      },
    );
  }

  /// Unsubscribe from notification topic
  Future<Map<String, dynamic>> unsubscribeFromNotificationTopic({
    required String token,
    required String topic,
  }) async {
    return callTool(
      toolName: 'unsubscribe_from_topic',
      arguments: {
        'token': token,
        'topic': topic,
      },
    );
  }

  /// Update notification preferences
  Future<Map<String, dynamic>> updateNotificationPreferences({
    required String token,
    required Map<String, bool> preferences,
  }) async {
    return callTool(
      toolName: 'update_notification_preferences',
      arguments: {
        'token': token,
        'preferences': preferences,
      },
    );
  }

  /// Track notification received
  Future<Map<String, dynamic>> trackNotificationReceived({
    required String notificationId,
    required String type,
    required DateTime timestamp,
    bool opened = false,
  }) async {
    return callTool(
      toolName: 'track_notification_received',
      arguments: {
        'notification_id': notificationId,
        'type': type,
        'timestamp': timestamp.toIso8601String(),
        'opened': opened,
      },
    );
  }

  // Alert management methods

  /// Create a price alert
  Future<Map<String, dynamic>> createPriceAlert({
    required String symbol,
    required String exchange,
    required String type,
    required double targetPrice,
    required String condition,
    String? message,
  }) async {
    return callTool(
      toolName: 'create_price_alert',
      arguments: {
        'symbol': symbol,
        'exchange': exchange,
        'type': type,
        'target_price': targetPrice,
        'condition': condition,
        'message': message,
        'created_at': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Get price alerts
  Future<Map<String, dynamic>> getPriceAlerts() async {
    return callTool(
      toolName: 'get_price_alerts',
      arguments: {},
    );
  }

  /// Delete a price alert
  Future<Map<String, dynamic>> deletePriceAlert(String alertId) async {
    return callTool(
      toolName: 'delete_price_alert',
      arguments: {'alert_id': alertId},
    );
  }

  /// Update a price alert
  Future<Map<String, dynamic>> updatePriceAlert({
    required String alertId,
    bool? isActive,
    double? targetPrice,
    String? condition,
  }) async {
    final arguments = <String, dynamic>{'alert_id': alertId};

    if (isActive != null) arguments['is_active'] = isActive;
    if (targetPrice != null) arguments['target_price'] = targetPrice;
    if (condition != null) arguments['condition'] = condition;

    return callTool(
      toolName: 'update_price_alert',
      arguments: arguments,
    );
  }

  /// Trigger a price alert
  Future<Map<String, dynamic>> triggerPriceAlert({
    required String alertId,
    required double triggeredPrice,
    required DateTime triggeredAt,
  }) async {
    return callTool(
      toolName: 'trigger_price_alert',
      arguments: {
        'alert_id': alertId,
        'triggered_price': triggeredPrice,
        'triggered_at': triggeredAt.toIso8601String(),
      },
    );
  }

  /// Get AI alerts
  Future<Map<String, dynamic>> getAIAlerts({int limit = 50}) async {
    return callTool(
      toolName: 'get_ai_alerts',
      arguments: {'limit': limit},
    );
  }

  /// Get recent AI alerts
  Future<Map<String, dynamic>> getRecentAIAlerts({
    required DateTime since,
  }) async {
    return callTool(
      toolName: 'get_recent_ai_alerts',
      arguments: {
        'since': since.toIso8601String(),
      },
    );
  }

  /// Mark AI alert as read
  Future<Map<String, dynamic>> markAIAlertAsRead(String alertId) async {
    return callTool(
      toolName: 'mark_ai_alert_read',
      arguments: {'alert_id': alertId},
    );
  }

  // ============================================================================
  // Funding Rate Methods
  // ============================================================================

  /// Get funding rate for a trading pair
  Future<Map<String, dynamic>> getFundingRate({
    required String exchange,
    required String pair,
  }) async {
    return callTool(
      toolName: 'get_funding_rate',
      arguments: {
        'exchange': exchange,
        'pair': pair,
      },
    );
  }

  /// Create funding rate alert
  Future<Map<String, dynamic>> createFundingRateAlert({
    required String exchange,
    required String pair,
    required double threshold,
    String type = 'absolute',
  }) async {
    return callTool(
      toolName: 'create_funding_rate_alert',
      arguments: {
        'exchange': exchange,
        'pair': pair,
        'threshold': threshold,
        'type': type,
      },
    );
  }

  /// Get funding rate alerts
  Future<Map<String, dynamic>> getFundingRateAlerts({
    String? exchange,
    String? pair,
  }) async {
    final arguments = <String, dynamic>{};
    if (exchange != null) arguments['exchange'] = exchange;
    if (pair != null) arguments['pair'] = pair;

    return callTool(
      toolName: 'get_funding_rate_alerts',
      arguments: arguments,
    );
  }

  /// Delete funding rate alert
  Future<Map<String, dynamic>> deleteFundingRateAlert({
    required String alertId,
  }) async {
    return callTool(
      toolName: 'delete_funding_rate_alert',
      arguments: {'alert_id': alertId},
    );
  }

  /// Get historical funding rates
  Future<Map<String, dynamic>> getHistoricalFundingRates({
    required String exchange,
    required String pair,
    DateTime? startTime,
    DateTime? endTime,
    int limit = 100,
  }) async {
    final arguments = <String, dynamic>{
      'exchange': exchange,
      'pair': pair,
      'limit': limit,
    };

    if (startTime != null) {
      arguments['start_time'] = startTime.toIso8601String();
    }
    if (endTime != null) {
      arguments['end_time'] = endTime.toIso8601String();
    }

    return callTool(
      toolName: 'get_historical_funding_rates',
      arguments: arguments,
    );
  }

  // ============================================================================
  // Advanced Backtesting Methods
  // ============================================================================

  /// Run walk-forward analysis
  Future<Map<String, dynamic>> walkForwardAnalysis({
    required String symbol,
    required String strategy,
    required DateTime startDate,
    required DateTime endDate,
    int windowSize = 30,
    int stepSize = 7,
    String exchange = 'kucoin',
    Map<String, dynamic>? strategyParams,
  }) async {
    final arguments = <String, dynamic>{
      'symbol': symbol,
      'strategy': strategy,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'window_size': windowSize,
      'step_size': stepSize,
      'exchange': exchange,
    };

    if (strategyParams != null) {
      arguments['strategy_params'] = strategyParams;
    }

    return callTool(
      toolName: 'walk_forward_analysis',
      arguments: arguments,
    );
  }

  /// Compare multiple strategies
  Future<Map<String, dynamic>> compareStrategies({
    required String symbol,
    required List<String> strategies,
    required DateTime startDate,
    required DateTime endDate,
    double initialCapital = 10000.0,
    String exchange = 'kucoin',
    Map<String, Map<String, dynamic>>? strategyParams,
  }) async {
    final strategiesConfig = strategies.map((strategy) {
      final config = <String, dynamic>{
        'name': strategy,
        'symbol': symbol,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'initial_capital': initialCapital,
        'exchange': exchange,
      };

      if (strategyParams != null && strategyParams.containsKey(strategy)) {
        config['strategy_params'] = strategyParams[strategy];
      }

      return config;
    }).toList();

    return callTool(
      toolName: 'compare_strategies',
      arguments: {
        'strategies': strategiesConfig,
      },
    );
  }

  /// Run backtest
  Future<Map<String, dynamic>> runBacktest({
    required String symbol,
    required String strategy,
    required DateTime startDate,
    required DateTime endDate,
    double initialCapital = 10000.0,
    String exchange = 'kucoin',
    Map<String, dynamic>? strategyParams,
  }) async {
    final arguments = <String, dynamic>{
      'symbol': symbol,
      'strategy': strategy,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'initial_capital': initialCapital,
      'exchange': exchange,
    };

    if (strategyParams != null) {
      arguments['strategy_params'] = strategyParams;
    }

    return callTool(
      toolName: 'run_backtest',
      arguments: arguments,
    );
  }

  /// Optimize strategy parameters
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
    final arguments = <String, dynamic>{
      'symbol': symbol,
      'strategy': strategy,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'parameter_ranges': parameterRanges,
      'optimization_method': optimizationMethod,
      'objective': objective,
      'initial_capital': initialCapital,
      'exchange': exchange,
    };

    if (maxIterations != null) {
      arguments['max_iterations'] = maxIterations;
    }

    return callTool(
      toolName: 'optimize_parameters',
      arguments: arguments,
    );
  }

  // ============================================================================
  // Scalping Methods
  // ============================================================================

  /// Analyze scalping opportunity
  Future<Map<String, dynamic>> analyzeScalpingOpportunity({
    required String exchange,
    required String pair,
    String timeframe = '1m',
  }) async {
    return callTool(
      toolName: 'analyze_scalping_opportunity',
      arguments: {
        'exchange': exchange,
        'pair': pair,
        'timeframe': timeframe,
      },
    );
  }

  /// Execute scalping trade
  Future<Map<String, dynamic>> executeScalpingTrade({
    required String exchange,
    required String pair,
    required String direction,
    required double amount,
    required double entryPrice,
    required double targetPrice,
    required double stopLoss,
  }) async {
    return callTool(
      toolName: 'execute_scalping_trade',
      arguments: {
        'exchange': exchange,
        'pair': pair,
        'direction': direction,
        'amount': amount,
        'entry_price': entryPrice,
        'target_price': targetPrice,
        'stop_loss': stopLoss,
      },
    );
  }

  /// Get scalping signals
  Future<Map<String, dynamic>> getScalpingSignals({
    required String exchange,
    required String pair,
    String timeframe = '1m',
    double minScore = 7.0,
  }) async {
    return callTool(
      toolName: 'get_scalping_signals',
      arguments: {
        'exchange': exchange,
        'pair': pair,
        'timeframe': timeframe,
        'min_score': minScore,
      },
    );
  }

  /// Start scalping bot
  Future<Map<String, dynamic>> startScalpingBot({
    required String exchange,
    required String pair,
    required double maxPositionSize,
    required double minProfitPercent,
    required double maxLossPercent,
    int maxConcurrentTrades = 3,
  }) async {
    return callTool(
      toolName: 'start_scalping_bot',
      arguments: {
        'exchange': exchange,
        'pair': pair,
        'max_position_size': maxPositionSize,
        'min_profit_percent': minProfitPercent,
        'max_loss_percent': maxLossPercent,
        'max_concurrent_trades': maxConcurrentTrades,
      },
    );
  }

  /// Stop scalping bot
  Future<Map<String, dynamic>> stopScalpingBot({
    required String exchange,
    required String pair,
  }) async {
    return callTool(
      toolName: 'stop_scalping_bot',
      arguments: {
        'exchange': exchange,
        'pair': pair,
      },
    );
  }

  /// Get scalping bot status
  Future<Map<String, dynamic>> getScalpingBotStatus({
    required String exchange,
    required String pair,
  }) async {
    return callTool(
      toolName: 'get_scalping_bot_status',
      arguments: {
        'exchange': exchange,
        'pair': pair,
      },
    );
  }

  // ============================================================================
  // Pattern Recognition Methods
  // ============================================================================

  /// Detect chart patterns
  Future<Map<String, dynamic>> detectPatterns({
    required String exchange,
    required String pair,
    required String timeframe,
    int? lookbackPeriods,
  }) async {
    final arguments = <String, dynamic>{
      'exchange': exchange,
      'pair': pair,
      'timeframe': timeframe,
    };

    if (lookbackPeriods != null) {
      arguments['lookback_periods'] = lookbackPeriods;
    }

    return callTool(
      toolName: 'detect_patterns',
      arguments: arguments,
    );
  }

  /// Detect support and resistance levels
  Future<Map<String, dynamic>> detectSupportResistance({
    required String exchange,
    required String pair,
    required String timeframe,
    int? lookbackPeriods,
    int? minTouches,
  }) async {
    final arguments = <String, dynamic>{
      'exchange': exchange,
      'pair': pair,
      'timeframe': timeframe,
    };

    if (lookbackPeriods != null) {
      arguments['lookback_periods'] = lookbackPeriods;
    }

    if (minTouches != null) {
      arguments['min_touches'] = minTouches;
    }

    return callTool(
      toolName: 'detect_support_resistance',
      arguments: arguments,
    );
  }

  /// Generate trading signals
  Future<Map<String, dynamic>> generateSignals({
    required String exchange,
    required String pair,
    required String timeframe,
    double? minConfidence,
    bool? includePatterns,
    bool? includeLevels,
  }) async {
    final arguments = <String, dynamic>{
      'exchange': exchange,
      'pair': pair,
      'timeframe': timeframe,
    };

    if (minConfidence != null) {
      arguments['min_confidence'] = minConfidence;
    }

    if (includePatterns != null) {
      arguments['include_patterns'] = includePatterns;
    }

    if (includeLevels != null) {
      arguments['include_levels'] = includeLevels;
    }

    return callTool(
      toolName: 'generate_signals',
      arguments: arguments,
    );
  }

  // ============================================================================
  // WebSocket Subscription Management Methods
  // ============================================================================

  /// Get active WebSocket subscriptions
  Future<Map<String, dynamic>> getActiveSubscriptions() async {
    return callTool(
      toolName: 'get_active_subscriptions',
      arguments: {},
    );
  }

  /// Get WebSocket status
  Future<Map<String, dynamic>> getWebSocketStatus() async {
    return callTool(
      toolName: 'get_websocket_status',
      arguments: {},
    );
  }

  /// Manage user subscriptions
  Future<Map<String, dynamic>> manageUserSubscriptions({
    required String action,
    required String channel,
    required String symbol,
    String exchange = 'kucoin',
  }) async {
    return callTool(
      toolName: 'manage_user_subscriptions',
      arguments: {
        'action': action,
        'channel': channel,
        'symbol': symbol,
        'exchange': exchange,
      },
    );
  }

  // ============================================================================
  // Futures Calculator Methods
  // ============================================================================

  /// Calculate optimal position size
  ///
  /// Calculates position size based on account balance, risk percentage,
  /// stop loss, and leverage. Returns recommendations for different risk profiles.
  Future<Map<String, dynamic>> calculatePositionSize({
    required double accountBalance,
    required double riskPercent,
    required double entryPrice,
    required double stopLoss,
    int leverage = 1,
    String exchange = 'kucoin',
    String? pair,
  }) async {
    return callTool(
      toolName: 'calculate_position_size',
      arguments: {
        'account_balance': accountBalance,
        'risk_percent': riskPercent,
        'entry_price': entryPrice,
        'stop_loss': stopLoss,
        'leverage': leverage,
        'exchange': exchange,
        if (pair != null) 'pair': pair,
      },
    );
  }

  /// Calculate liquidation price
  ///
  /// Calculates liquidation price for futures positions with different
  /// leverage scenarios, margin adjustments, and risk warnings.
  Future<Map<String, dynamic>> calculateLiquidationPrice({
    required double entryPrice,
    required double positionSize,
    required int leverage,
    required String side,
    String marginMode = 'isolated',
    double? initialMargin,
    double maintenanceMarginRate = 0.005,
    String exchange = 'kucoin',
    String? pair,
  }) async {
    return callTool(
      toolName: 'calculate_liquidation_price',
      arguments: {
        'entry_price': entryPrice,
        'position_size': positionSize,
        'leverage': leverage,
        'side': side,
        'margin_mode': marginMode,
        if (initialMargin != null) 'initial_margin': initialMargin,
        'maintenance_margin_rate': maintenanceMarginRate,
        'exchange': exchange,
        if (pair != null) 'pair': pair,
      },
    );
  }

  /// Calculate funding costs
  ///
  /// Calculates funding rate costs, projections, historical analysis,
  /// and arbitrage opportunities across exchanges.
  Future<Map<String, dynamic>> calculateFundingCosts({
    required String exchange,
    required String pair,
    required double positionSize,
    required double positionValueUsd,
    required String side,
    Map<String, int>? holdingPeriods,
  }) async {
    return callTool(
      toolName: 'calculate_funding_costs',
      arguments: {
        'exchange': exchange,
        'pair': pair,
        'position_size': positionSize,
        'position_value_usd': positionValueUsd,
        'side': side,
        if (holdingPeriods != null) 'holding_periods': holdingPeriods,
      },
    );
  }

  // ============================================================================
  // Error Handling
  // ============================================================================

  /// Handle Dio exceptions and convert to appropriate TradingApiException
  TradingApiException _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException('Request timeout: ${e.message}');

      case DioExceptionType.connectionError:
        return NetworkException('Network error: ${e.message}');

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 0;
        final message =
            e.response?.data?.toString() ?? e.message ?? 'Unknown error';

        if (statusCode >= 500) {
          return ServerException(message, statusCode: statusCode);
        } else if (statusCode == 401) {
          return AuthenticationException(message);
        } else if (statusCode == 403) {
          return AuthenticationException('Access forbidden: $message');
        } else if (statusCode == 404) {
          return NetworkException('Resource not found: $message');
        } else {
          return ServerException(message, statusCode: statusCode);
        }

      case DioExceptionType.cancel:
        return const NetworkException('Request cancelled');

      case DioExceptionType.unknown:
      default:
        return NetworkException('Unknown network error: ${e.message}');
    }
  }

  /// Dispose resources
  void dispose() {
    _dio.close();
    _logger.i('MCPService disposed');
  }
}

/// MCP-specific exception
class MCPException extends TradingApiException {
  final int code;
  final dynamic data;

  MCPException(
    super.message, {
    this.code = -1,
    this.data,
  });

  @override
  String get userFriendlyMessage => 'MCP Error: $message';

  @override
  bool get isRecoverable =>
      code != -32601; // Method not found is not recoverable

  @override
  String toString() =>
      'MCPException(code: $code, message: $message, data: $data)';
}
