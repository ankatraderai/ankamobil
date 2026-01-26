/// WebSocket Service for Trading MCP Client
///
/// Provides robust WebSocket connection management with automatic reconnection,
/// heartbeat monitoring, event broadcasting, and subscription management.
///
/// Features:
/// - Automatic reconnection with exponential backoff
/// - Heartbeat/ping every 30 seconds
/// - Event-based message routing to typed streams
/// - Subscription management
/// - Connection state tracking
/// - Comprehensive error handling and logging
library;

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import '../models/websocket_event.dart';
import '../config/environment.dart';

/// WebSocket Service for real-time backend communication
class WebSocketService {
  /// WebSocket server URL
  final String url;

  /// Logger instance for detailed logging
  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  /// WebSocket channel
  WebSocketChannel? _channel;

  /// Current connection state
  WebSocketConnectionState _connectionState =
      WebSocketConnectionState.disconnected;

  /// Subscription to WebSocket stream
  StreamSubscription? _messageSubscription;

  /// Heartbeat timer for periodic ping messages
  Timer? _heartbeatTimer;

  /// Reconnection timer for automatic reconnection
  Timer? _reconnectTimer;

  /// Current backoff delay in seconds
  int _currentBackoffDelay = 1;

  /// Maximum backoff delay in seconds
  static const int _maxBackoffDelay = 30;

  /// Heartbeat interval in seconds (25s - server sends heartbeat every 30s)
  static const int _heartbeatInterval = 25;

  /// Current reconnection attempt count
  int _reconnectAttempts = 0;

  /// Maximum reconnection attempts before giving up
  static const int _maxReconnectAttempts = 5;

  /// Whether WebSocket is permanently disabled (e.g., due to 404)
  bool _permanentlyDisabled = false;

  /// Whether WebSocket endpoint is available on backend
  bool _websocketAvailable = true;

  /// Reason why WebSocket was disabled
  String? _disabledReason;

  /// List of subscribed channels
  final Set<String> _subscribedChannels = {};

  // Stream Controllers for event broadcasting
  final _positionUpdateController = StreamController<Position>.broadcast();
  final _tradeExecutedController = StreamController<Trade>.broadcast();
  final _metricsUpdateController = StreamController<Metrics>.broadcast();
  final _alertController = StreamController<AlertEvent>.broadcast();
  final _killSwitchController = StreamController<KillSwitchEvent>.broadcast();
  final _connectionStateController =
      StreamController<WebSocketConnectionState>.broadcast();
  final _marketPriceController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// Stream of position updates
  Stream<Position> get positionUpdates => _positionUpdateController.stream;

  /// Stream of executed trades
  Stream<Trade> get tradeExecuted => _tradeExecutedController.stream;

  /// Stream of metrics updates
  Stream<Metrics> get metricsUpdates => _metricsUpdateController.stream;

  /// Stream of alerts
  Stream<AlertEvent> get alerts => _alertController.stream;

  /// Stream of kill switch events
  Stream<KillSwitchEvent> get killSwitchEvents => _killSwitchController.stream;

  /// Stream of connection state changes
  Stream<WebSocketConnectionState> get connectionStateStream =>
      _connectionStateController.stream;

  /// Stream of market price updates
  Stream<Map<String, dynamic>> get marketPriceUpdates =>
      _marketPriceController.stream;

  /// Current connection state
  WebSocketConnectionState get connectionState => _connectionState;

  /// Check if currently connected
  bool get isConnected =>
      _connectionState == WebSocketConnectionState.connected;

  /// Check if WebSocket is available on backend
  bool get isWebSocketAvailable => _websocketAvailable;

  /// Get reason why WebSocket was disabled
  String? get disabledReason => _disabledReason;

  /// Constructor
  WebSocketService({
    String? url,
  }) : url = url ?? Environment.wsBaseUrl {
    _logger.i('WebSocketService initialized with URL: ${this.url}');
  }

  /// Connect to WebSocket server
  ///
  /// Establishes WebSocket connection and sets up message handling.
  /// Automatically subscribes to previously subscribed channels.
  Future<void> connect() async {
    if (isConnected) {
      _logger.w('Already connected to WebSocket');
      return;
    }

    // Check if WebSocket is permanently disabled
    if (_permanentlyDisabled) {
      _logger.w('WebSocket permanently disabled: $_disabledReason');
      return;
    }

    try {
      _updateConnectionState(WebSocketConnectionState.connecting);
      _logger.i('Connecting to WebSocket: $url');

      // Create WebSocket channel
      _channel = WebSocketChannel.connect(Uri.parse(url));

      // Wait for connection to be established
      await _channel?.ready;

      _logger.i('WebSocket connection established');
      _updateConnectionState(WebSocketConnectionState.connected);

      // Reset backoff delay and reconnect attempts on successful connection
      _currentBackoffDelay = 1;
      _reconnectAttempts = 0;

      // Setup message handler
      _setupMessageHandler();

      // Start heartbeat
      _startHeartbeat();

      // Resubscribe to channels
      if (_subscribedChannels.isNotEmpty) {
        _logger.i('Resubscribing to ${_subscribedChannels.length} channels');
        await _sendSubscriptionMessage(_subscribedChannels.toList());
      }
    } catch (e, stackTrace) {
      // Check if this is a WebSocket 404 error
      final errorMessage = e.toString().toLowerCase();
      if (errorMessage.contains('404') ||
          errorMessage.contains('not upgraded to websocket')) {
        _logger.w('''
╔════════════════════════════════════════════════════════════════╗
║ WebSocket Endpoint Not Available (HTTP 404)                   ║
╠════════════════════════════════════════════════════════════════╣
║ The backend server does not provide a WebSocket endpoint.     ║
║ This is expected behavior for backends without real-time      ║
║ WebSocket support.                                            ║
║                                                                ║
║ Endpoint attempted: $url
║                                                                ║
║ ✓ The app will automatically use HTTP polling for updates     ║
║ ✓ All features will continue to work normally                 ║
║ ✓ No reconnection attempts will be made                       ║
║                                                                ║
║ WebSocket has been permanently disabled for this session.     ║
╚════════════════════════════════════════════════════════════════╝
        ''');

        _permanentlyDisabled = true;
        _websocketAvailable = false;
        _disabledReason =
            'Backend does not provide WebSocket endpoint (HTTP 404)';
        _updateConnectionState(WebSocketConnectionState.unavailable);

        // Don't schedule reconnect for 404 - it won't help
        return;
      }

      // Other errors - continue with existing retry logic
      _logger.e('WebSocket connection failed',
          error: e, stackTrace: stackTrace);
      _updateConnectionState(WebSocketConnectionState.error);
      _scheduleReconnect();
    }
  }

  /// Disconnect from WebSocket server
  ///
  /// Closes the connection and cleans up resources.
  /// Does not clear subscribed channels (they will be restored on reconnect).
  Future<void> disconnect() async {
    _logger.i('Disconnecting from WebSocket');

    // Stop timers
    _stopHeartbeat();
    _cancelReconnect();

    // Close message subscription
    await _messageSubscription?.cancel();
    _messageSubscription = null;

    // Close WebSocket channel
    await _channel?.sink.close(status.normalClosure);
    _channel = null;

    _updateConnectionState(WebSocketConnectionState.disconnected);
    _logger.i('WebSocket disconnected');
  }

  /// Reconnect to WebSocket server
  ///
  /// Disconnects and then reconnects immediately.
  Future<void> reconnect() async {
    _logger.i('Manual reconnection requested');
    await disconnect();
    await connect();
  }

  /// Subscribe to one or more channels
  ///
  /// Sends subscription message to server and adds channels to local set.
  /// Channels will be automatically resubscribed on reconnection.
  ///
  /// Example channels: 'positions', 'trades', 'metrics', 'alerts', 'kill_switch', 'market_prices'
  ///
  /// For market_prices channel, provide symbols parameter with list of trading pairs
  Future<void> subscribe(List<String> channels, {List<String>? symbols}) async {
    if (channels.isEmpty) {
      _logger.w('No channels provided for subscription');
      return;
    }

    _logger.i('Subscribing to channels: ${channels.join(', ')}');
    _subscribedChannels.addAll(channels);

    if (isConnected) {
      await _sendSubscriptionMessage(channels, symbols: symbols);
    } else {
      _logger.w('Not connected - channels will be subscribed on connection');
    }
  }

  /// Unsubscribe from one or more channels
  ///
  /// Sends unsubscription message to server and removes channels from local set.
  Future<void> unsubscribe(List<String> channels) async {
    if (channels.isEmpty) {
      _logger.w('No channels provided for unsubscription');
      return;
    }

    _logger.i('Unsubscribing from channels: ${channels.join(', ')}');
    _subscribedChannels.removeAll(channels);

    if (isConnected) {
      await _sendUnsubscriptionMessage(channels);
    }
  }

  /// Get list of currently subscribed channels
  List<String> getSubscribedChannels() {
    return _subscribedChannels.toList();
  }

  /// Dispose of all resources
  ///
  /// Closes all streams and disconnects from server.
  /// Should be called when service is no longer needed.
  Future<void> dispose() async {
    _logger.i('Disposing WebSocketService');

    await disconnect();

    // Close all stream controllers
    await _positionUpdateController.close();
    await _tradeExecutedController.close();
    await _metricsUpdateController.close();
    await _alertController.close();
    await _killSwitchController.close();
    await _connectionStateController.close();
    await _marketPriceController.close();

    _subscribedChannels.clear();

    _logger.i('WebSocketService disposed');
  }

  // Private Methods

  /// Setup message handler for incoming WebSocket messages
  void _setupMessageHandler() {
    _messageSubscription = _channel?.stream.listen(
      _handleMessage,
      onError: _handleError,
      onDone: _handleDone,
      cancelOnError: false,
    );
  }

  /// Handle incoming WebSocket message
  void _handleMessage(dynamic message) {
    try {
      if (message is String) {
        _logger.d(
            'Received message: ${message.length > 200 ? '${message.substring(0, 200)}...' : message}');

        // Backend may send multiple JSON messages concatenated
        // Split by newlines and process each message separately
        final messages = message.trim().split('\n');

        for (final msg in messages) {
          if (msg.trim().isEmpty) continue;

          try {
            _processJsonMessage(msg.trim());
          } catch (e, stackTrace) {
            _logger.e('Error processing individual message',
                error: e, stackTrace: stackTrace);
          }
        }
      }
    } catch (e, stackTrace) {
      _logger.e('Error handling message', error: e, stackTrace: stackTrace);
    }
  }

  /// Process a single JSON message
  void _processJsonMessage(String message) {
    final Map<String, dynamic> json = jsonDecode(message);
    final String type = json['type'] as String;

    // Route message to appropriate stream based on type
    switch (type) {
      case 'system.connected':
        _handleSystemConnected(json);
        break;
      case 'subscribed':
        _handleSubscribed(json);
        break;
      case 'unsubscribed':
        _handleUnsubscribed(json);
        break;
      case 'heartbeat':
      case 'system.heartbeat':
        _logger.d('Received heartbeat from server');
        break;
      case 'pong':
        _logger.d('Received pong from server');
        break;
      case 'market_price.update':
        _handleMarketPriceUpdate(json);
        break;
      case 'market_price.snapshot':
        _handleMarketPriceSnapshot(json);
        break;
      case 'market_price.error':
        _handleMarketPriceError(json);
        break;
      case 'trade.executed':
      case 'trade.updated':
      case 'trade.cancelled':
        _handleTradeExecuted(json);
        break;
      case 'pnl.update':
      case 'pnl.daily':
        _handleMetricsUpdate(json);
        break;
      case 'system.notification':
        _handleAlert(json);
        break;
      case 'position_update':
        _handlePositionUpdate(json);
        break;
      case 'alert':
        _handleAlert(json);
        break;
      case 'kill_switch':
        _handleKillSwitch(json);
        break;
      case 'error':
        _handleErrorMessage(json);
        break;
      default:
        _logger.w('Unknown message type: $type');
    }
  }

  /// Handle system.connected message
  void _handleSystemConnected(Map<String, dynamic> json) {
    try {
      final data = json['data'] as Map<String, dynamic>?;
      if (data != null) {
        final clientId = data['client_id'] as String?;
        final serverVersion = data['server_version'] as String?;
        _logger.i(
            'System connected - Client ID: $clientId, Server Version: $serverVersion');

        // Re-subscribe to channels after connection
        if (_subscribedChannels.isNotEmpty) {
          _logger.i(
              'Re-subscribing to ${_subscribedChannels.length} channels after connection');
          _sendSubscriptionMessage(_subscribedChannels.toList());
        }
      }
    } catch (e, stackTrace) {
      _logger.e('Error parsing system.connected',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Handle subscribed confirmation message
  void _handleSubscribed(Map<String, dynamic> json) {
    try {
      final channels = json['channels'] as List?;
      if (channels != null) {
        _logger
            .i('Subscription confirmed for channels: ${channels.join(', ')}');
      }
    } catch (e, stackTrace) {
      _logger.e('Error parsing subscribed', error: e, stackTrace: stackTrace);
    }
  }

  /// Handle unsubscribed confirmation message
  void _handleUnsubscribed(Map<String, dynamic> json) {
    try {
      final channel = json['channel'] as String?;
      if (channel != null) {
        _logger.i('Unsubscription confirmed for channel: $channel');
      }
    } catch (e, stackTrace) {
      _logger.e('Error parsing unsubscribed', error: e, stackTrace: stackTrace);
    }
  }

  /// Handle error message from server
  void _handleErrorMessage(Map<String, dynamic> json) {
    try {
      final error = json['error'] as String?;
      final code = json['code'] as String?;
      _logger.e('Server error: $error (code: $code)');
    } catch (e, stackTrace) {
      _logger.e('Error parsing error message',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Handle market price update message
  void _handleMarketPriceUpdate(Map<String, dynamic> json) {
    try {
      final payload = json['payload'] as Map<String, dynamic>?;
      if (payload != null) {
        final symbol = payload['symbol'];
        final price = payload['price'];
        _logger.i('💰 Market price update: $symbol = \$$price');
        _marketPriceController.add({
          'type': 'update',
          'data': payload,
        });
        _logger.d('Market price update sent to stream');
      } else {
        _logger.w('Market price update has no payload');
      }
    } catch (e, stackTrace) {
      _logger.e('Error parsing market price update',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Handle market price snapshot message
  void _handleMarketPriceSnapshot(Map<String, dynamic> json) {
    try {
      final payload = json['payload'] as Map<String, dynamic>?;
      if (payload != null) {
        final symbols = payload['symbols'] as List?;
        if (symbols != null) {
          _logger
              .i('Market price snapshot received: ${symbols.length} symbols');
          _marketPriceController.add({
            'type': 'snapshot',
            'data': symbols,
          });
        }
      }
    } catch (e, stackTrace) {
      _logger.e('Error parsing market price snapshot',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Handle market price error message
  void _handleMarketPriceError(Map<String, dynamic> json) {
    try {
      final payload = json['payload'] as Map<String, dynamic>?;
      if (payload != null) {
        final symbol = payload['symbol'] as String?;
        final error = payload['error'] as String?;
        _logger.w('Market price error for $symbol: $error');
        _marketPriceController.add({
          'type': 'error',
          'data': payload,
        });
      }
    } catch (e, stackTrace) {
      _logger.e('Error parsing market price error',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Handle position update message
  void _handlePositionUpdate(Map<String, dynamic> json) {
    try {
      final position = Position.fromJson(json['data'] as Map<String, dynamic>);
      _logger.d('Position update: ${position.id} - ${position.symbol}');
      _positionUpdateController.add(position);
    } catch (e, stackTrace) {
      _logger.e('Error parsing position update',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Handle trade executed message
  void _handleTradeExecuted(Map<String, dynamic> json) {
    try {
      final trade = Trade.fromJson(json['data'] as Map<String, dynamic>);
      _logger.d('Trade executed: ${trade.id} - ${trade.symbol}');
      _tradeExecutedController.add(trade);
    } catch (e, stackTrace) {
      _logger.e('Error parsing trade executed',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Handle metrics update message
  void _handleMetricsUpdate(Map<String, dynamic> json) {
    try {
      final metrics = Metrics.fromJson(json['data'] as Map<String, dynamic>);
      _logger.d(
          'Metrics update: totalPnl=${metrics.totalPnl}, winRate=${metrics.winRate}%');
      _metricsUpdateController.add(metrics);
    } catch (e, stackTrace) {
      _logger.e('Error parsing metrics update',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Handle alert message
  void _handleAlert(Map<String, dynamic> json) {
    try {
      final alert = AlertEvent.fromJson(json['data'] as Map<String, dynamic>);
      _logger.w('Alert received: [${alert.severity}] ${alert.message}');
      _alertController.add(alert);
    } catch (e, stackTrace) {
      _logger.e('Error parsing alert', error: e, stackTrace: stackTrace);
    }
  }

  /// Handle kill switch message
  void _handleKillSwitch(Map<String, dynamic> json) {
    try {
      final killSwitch =
          KillSwitchEvent.fromJson(json['data'] as Map<String, dynamic>);
      _logger.w(
          'Kill switch event: active=${killSwitch.active}, reason=${killSwitch.reason}');
      _killSwitchController.add(killSwitch);
    } catch (e, stackTrace) {
      _logger.e('Error parsing kill switch event',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Handle WebSocket error
  void _handleError(Object error, StackTrace stackTrace) {
    _logger.e('WebSocket error', error: error, stackTrace: stackTrace);
    _updateConnectionState(WebSocketConnectionState.error);
    _scheduleReconnect();
  }

  /// Handle WebSocket done (connection closed)
  void _handleDone() {
    _logger.w('WebSocket connection closed');
    _stopHeartbeat();

    if (_connectionState != WebSocketConnectionState.disconnected) {
      _updateConnectionState(WebSocketConnectionState.error);
      _scheduleReconnect();
    }
  }

  /// Update connection state and notify listeners
  void _updateConnectionState(WebSocketConnectionState newState) {
    if (_connectionState != newState) {
      _connectionState = newState;
      _connectionStateController.add(newState);
      _logger.i('Connection state changed: ${newState.displayName}');
    }
  }

  /// Start heartbeat timer
  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: _heartbeatInterval),
      (_) => _sendHeartbeat(),
    );
    _logger.d('Heartbeat started (interval: ${_heartbeatInterval}s)');
  }

  /// Stop heartbeat timer
  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Send heartbeat ping message
  void _sendHeartbeat() {
    if (isConnected) {
      try {
        _sendMessage({'type': 'ping'});
        _logger.d('Heartbeat ping sent');
      } catch (e) {
        _logger.e('Failed to send heartbeat', error: e);
      }
    }
  }

  /// Send subscription message to server
  Future<void> _sendSubscriptionMessage(List<String> channels,
      {List<String>? symbols}) async {
    try {
      final message = {
        'type': 'subscribe',
        'channels': channels,
        if (symbols != null && symbols.isNotEmpty) 'symbols': symbols,
      };
      _sendMessage(message);
      _logger.i(
          'Subscription message sent for channels: ${channels.join(', ')}${symbols != null ? ' with symbols: ${symbols.join(', ')}' : ''}');
    } catch (e, stackTrace) {
      _logger.e('Failed to send subscription message',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Send unsubscription message to server
  Future<void> _sendUnsubscriptionMessage(List<String> channels) async {
    try {
      // Backend expects single channel for unsubscribe
      for (final channel in channels) {
        final message = {
          'type': 'unsubscribe',
          'channel': channel,
        };
        _sendMessage(message);
        _logger.i('Unsubscription message sent for channel: $channel');
      }
    } catch (e, stackTrace) {
      _logger.e('Failed to send unsubscription message',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Send a message through WebSocket
  void _sendMessage(Map<String, dynamic> message) {
    if (_channel == null) {
      throw Exception('WebSocket not connected');
    }

    final jsonMessage = jsonEncode(message);
    _channel!.sink.add(jsonMessage);
  }

  /// Schedule automatic reconnection with exponential backoff
  void _scheduleReconnect() {
    _cancelReconnect();

    // Check if max reconnect attempts reached
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      _logger.w(
          'Max reconnection attempts ($_maxReconnectAttempts) reached. WebSocket disabled. Call connect() manually to retry.');
      return;
    }

    _reconnectAttempts++;
    _logger.i(
        'Scheduling reconnection in ${_currentBackoffDelay}s (attempt $_reconnectAttempts/$_maxReconnectAttempts)');

    _reconnectTimer = Timer(
      Duration(seconds: _currentBackoffDelay),
      () async {
        _logger.i('Attempting automatic reconnection...');
        await connect();
      },
    );

    // Increase backoff delay for next attempt (exponential backoff)
    _currentBackoffDelay =
        (_currentBackoffDelay * 2).clamp(1, _maxBackoffDelay);
  }

  /// Cancel scheduled reconnection
  void _cancelReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }
}

/// WebSocket Service Provider (Singleton)
///
/// Provides a singleton instance of WebSocketService for app-wide use.
class WebSocketServiceProvider {
  static WebSocketService? _instance;

  /// Get singleton instance
  static WebSocketService get instance {
    _instance ??= WebSocketService();
    return _instance!;
  }

  /// Initialize with custom URL
  static void initialize({String? url}) {
    _instance = WebSocketService(
      url: url ?? Environment.wsBaseUrl,
    );
  }

  /// Reset singleton instance
  @visibleForTesting
  static void reset() {
    _instance?.dispose();
    _instance = null;
  }
}
