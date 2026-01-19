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

    final request = {
      'jsonrpc': '2.0',
      'method': 'tools/call',
      'params': {
        'name': toolName,
        'arguments': arguments,
      },
      'id': requestId,
    };

    _logger.i('Calling MCP tool: $toolName with args: $arguments');

    try {
      final response = await _dio.post('/', data: request);

      if (response.statusCode != 200) {
        throw ServerException(
          'HTTP ${response.statusCode}: ${response.statusMessage}',
          statusCode: response.statusCode,
        );
      }

      final responseData = response.data as Map<String, dynamic>;

      // Check for JSON-RPC error
      if (responseData.containsKey('error')) {
        final error = responseData['error'] as Map<String, dynamic>;
        throw MCPException(
          error['message'] as String? ?? 'Unknown MCP error',
          code: error['code'] as int? ?? -1,
          data: error['data'],
        );
      }

      // Return result
      final result = responseData['result'] as Map<String, dynamic>? ?? {};
      _logger.i('MCP tool $toolName completed successfully');
      return result;
    } on DioException catch (e) {
      _logger.e('MCP tool $toolName failed', error: e);
      throw _handleDioException(e);
    } catch (e) {
      _logger.e('Unexpected error calling MCP tool $toolName', error: e);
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
        'symbol': symbol,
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
        'symbol': symbol,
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

  /// Handle Dio exceptions and convert to appropriate trading exceptions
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
