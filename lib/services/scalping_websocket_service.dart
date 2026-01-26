/// Scalping WebSocket Service
///
/// Provides real-time updates for scalping metrics via WebSocket
/// to replace polling and reduce latency.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:web_socket_channel/web_socket_channel.dart';

/// WebSocket service for real-time scalping updates
class ScalpingWebSocketService {
  static final ScalpingWebSocketService _instance =
      ScalpingWebSocketService._internal();
  factory ScalpingWebSocketService() => _instance;
  ScalpingWebSocketService._internal();

  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  bool _isConnected = false;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  static const Duration _reconnectDelay = Duration(seconds: 5);
  static const Duration _pingInterval = Duration(seconds: 30);

  // Stream controllers for different data types
  final _metricsController = StreamController<Map<String, dynamic>>.broadcast();
  final _opportunityController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _signalsController =
      StreamController<List<Map<String, dynamic>>>.broadcast();
  final _botStatusController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  // Public streams
  Stream<Map<String, dynamic>> get metricsStream => _metricsController.stream;
  Stream<Map<String, dynamic>> get opportunityStream =>
      _opportunityController.stream;
  Stream<List<Map<String, dynamic>>> get signalsStream =>
      _signalsController.stream;
  Stream<Map<String, dynamic>> get botStatusStream =>
      _botStatusController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  bool get isConnected => _isConnected;

  /// Connect to WebSocket server
  Future<void> connect(String url) async {
    if (_isConnected) {
      developer.log(
        'Already connected to WebSocket',
        name: 'ScalpingWebSocketService',
      );
      return;
    }

    try {
      developer.log(
        'Connecting to WebSocket: $url',
        name: 'ScalpingWebSocketService',
      );

      _channel = WebSocketChannel.connect(Uri.parse(url));

      _subscription = _channel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDisconnect,
        cancelOnError: false,
      );

      _isConnected = true;
      _reconnectAttempts = 0;
      _connectionController.add(true);

      // Start ping timer to keep connection alive
      _startPingTimer();

      developer.log(
        'WebSocket connected successfully',
        name: 'ScalpingWebSocketService',
      );
    } catch (e) {
      developer.log(
        'Error connecting to WebSocket: $e',
        name: 'ScalpingWebSocketService',
        error: e,
      );
      _handleError(e);
    }
  }

  /// Handle incoming WebSocket messages
  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message as String) as Map<String, dynamic>;
      final type = data['type'] as String?;

      developer.log(
        'Received WebSocket message: $type',
        name: 'ScalpingWebSocketService',
      );

      switch (type) {
        case 'metrics':
          _metricsController.add(data['data'] as Map<String, dynamic>);
          break;
        case 'opportunity':
          _opportunityController.add(data['data'] as Map<String, dynamic>);
          break;
        case 'signals':
          final signalsData = data['data'] as List;
          _signalsController.add(
            signalsData.cast<Map<String, dynamic>>(),
          );
          break;
        case 'bot_status':
          _botStatusController.add(data['data'] as Map<String, dynamic>);
          break;
        case 'pong':
          // Pong received, connection is alive
          developer.log(
            'Pong received',
            name: 'ScalpingWebSocketService',
          );
          break;
        default:
          developer.log(
            'Unknown message type: $type',
            name: 'ScalpingWebSocketService',
          );
      }
    } catch (e) {
      developer.log(
        'Error handling WebSocket message: $e',
        name: 'ScalpingWebSocketService',
        error: e,
      );
    }
  }

  /// Handle WebSocket errors
  void _handleError(dynamic error) {
    developer.log(
      'WebSocket error: $error',
      name: 'ScalpingWebSocketService',
      error: error,
    );

    _isConnected = false;
    _connectionController.add(false);

    // Attempt to reconnect
    _attemptReconnect();
  }

  /// Handle WebSocket disconnection
  void _handleDisconnect() {
    developer.log(
      'WebSocket disconnected',
      name: 'ScalpingWebSocketService',
    );

    _isConnected = false;
    _connectionController.add(false);
    _pingTimer?.cancel();

    // Attempt to reconnect
    _attemptReconnect();
  }

  /// Attempt to reconnect to WebSocket
  void _attemptReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      developer.log(
        'Max reconnect attempts reached',
        name: 'ScalpingWebSocketService',
      );
      return;
    }

    _reconnectAttempts++;
    final delay = _reconnectDelay * _reconnectAttempts;

    developer.log(
      'Attempting to reconnect in ${delay.inSeconds}s (attempt $_reconnectAttempts/$_maxReconnectAttempts)',
      name: 'ScalpingWebSocketService',
    );

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      // Note: URL should be stored to reconnect
      // For now, this is a placeholder
      developer.log(
        'Reconnect timer triggered',
        name: 'ScalpingWebSocketService',
      );
    });
  }

  /// Start ping timer to keep connection alive
  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(_pingInterval, (_) {
      if (_isConnected) {
        send({'type': 'ping'});
      }
    });
  }

  /// Send message to WebSocket server
  void send(Map<String, dynamic> message) {
    if (!_isConnected || _channel == null) {
      developer.log(
        'Cannot send message: not connected',
        name: 'ScalpingWebSocketService',
      );
      return;
    }

    try {
      final jsonMessage = jsonEncode(message);
      _channel!.sink.add(jsonMessage);

      developer.log(
        'Sent WebSocket message: ${message['type']}',
        name: 'ScalpingWebSocketService',
      );
    } catch (e) {
      developer.log(
        'Error sending WebSocket message: $e',
        name: 'ScalpingWebSocketService',
        error: e,
      );
    }
  }

  /// Subscribe to specific pair updates
  void subscribeToPair(String exchange, String pair) {
    send({
      'type': 'subscribe',
      'exchange': exchange,
      'pair': pair,
    });
  }

  /// Unsubscribe from specific pair updates
  void unsubscribeFromPair(String exchange, String pair) {
    send({
      'type': 'unsubscribe',
      'exchange': exchange,
      'pair': pair,
    });
  }

  /// Subscribe to bot metrics
  void subscribeToBotMetrics(String exchange, String pair) {
    send({
      'type': 'subscribe_metrics',
      'exchange': exchange,
      'pair': pair,
    });
  }

  /// Unsubscribe from bot metrics
  void unsubscribeFromBotMetrics(String exchange, String pair) {
    send({
      'type': 'unsubscribe_metrics',
      'exchange': exchange,
      'pair': pair,
    });
  }

  /// Disconnect from WebSocket
  Future<void> disconnect() async {
    developer.log(
      'Disconnecting from WebSocket',
      name: 'ScalpingWebSocketService',
    );

    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    await _subscription?.cancel();
    await _channel?.sink.close();

    _isConnected = false;
    _reconnectAttempts = 0;
    _connectionController.add(false);

    developer.log(
      'WebSocket disconnected',
      name: 'ScalpingWebSocketService',
    );
  }

  /// Dispose all resources
  Future<void> dispose() async {
    await disconnect();
    await _metricsController.close();
    await _opportunityController.close();
    await _signalsController.close();
    await _botStatusController.close();
    await _connectionController.close();
  }

  /// Get connection status
  Map<String, dynamic> getStatus() {
    return {
      'connected': _isConnected,
      'reconnect_attempts': _reconnectAttempts,
      'max_reconnect_attempts': _maxReconnectAttempts,
    };
  }
}
