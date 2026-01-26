/// Connection Status Manager Service
///
/// Manages connection mode (WebSocket vs HTTP Polling) and provides
/// unified connection status information to the UI.
///
/// Features:
/// - Automatic mode detection based on WebSocket availability
/// - Polling interval management
/// - Connection status information for UI
/// - Mode change notifications via streams
library;

import 'dart:async';
import 'package:logger/logger.dart';
import 'websocket_service.dart';

/// Connection mode enum
enum ConnectionMode {
  /// Real-time WebSocket updates
  websocket,

  /// Periodic HTTP polling
  httpPolling,
}

/// Connection status information for UI display
class ConnectionStatusInfo {
  /// Current connection mode
  final ConnectionMode mode;

  /// Whether currently connected
  final bool isConnected;

  /// User-friendly status message
  final String message;

  /// Polling interval (null if using WebSocket)
  final Duration? pollingInterval;

  /// Reason why WebSocket was disabled (null if available)
  final String? websocketDisabledReason;

  const ConnectionStatusInfo({
    required this.mode,
    required this.isConnected,
    required this.message,
    this.pollingInterval,
    this.websocketDisabledReason,
  });

  /// Check if using real-time WebSocket connection
  bool get isRealtime => mode == ConnectionMode.websocket && isConnected;

  /// Check if using HTTP polling mode
  bool get isPolling => mode == ConnectionMode.httpPolling;

  @override
  String toString() {
    return 'ConnectionStatusInfo(mode: $mode, isConnected: $isConnected, message: $message)';
  }
}

/// Connection Status Manager
///
/// Centralizes connection mode management and provides unified status to UI.
class ConnectionStatusManager {
  /// WebSocket service dependency
  final WebSocketService _wsService;

  /// Logger instance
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

  /// Current connection mode
  ConnectionMode _currentMode = ConnectionMode.websocket;

  /// Polling interval for HTTP polling mode
  final Duration _pollingInterval = const Duration(seconds: 30);

  /// Stream controller for mode changes
  final _modeController = StreamController<ConnectionMode>.broadcast();

  /// Stream controller for status info changes
  final _statusInfoController =
      StreamController<ConnectionStatusInfo>.broadcast();

  /// Stream of connection mode changes
  Stream<ConnectionMode> get modeStream => _modeController.stream;

  /// Stream of connection status info changes
  Stream<ConnectionStatusInfo> get statusInfoStream =>
      _statusInfoController.stream;

  /// Current connection mode
  ConnectionMode get currentMode => _currentMode;

  /// Current polling interval
  Duration get pollingInterval => _pollingInterval;

  /// Check if currently in WebSocket mode
  bool get isWebSocketMode => _currentMode == ConnectionMode.websocket;

  /// Check if currently in polling mode
  bool get isPollingMode => _currentMode == ConnectionMode.httpPolling;

  /// Constructor
  ConnectionStatusManager(this._wsService);

  /// Initialize connection status manager
  ///
  /// Attempts WebSocket connection and determines connection mode.
  /// Waits briefly to see if WebSocket connects successfully.
  /// Switches to polling mode if WebSocket is unavailable.
  Future<void> initialize() async {
    _logger.i('Initializing ConnectionStatusManager');

    // Attempt WebSocket connection
    await _wsService.connect();

    // Wait briefly to see if WebSocket connects
    await Future.delayed(const Duration(seconds: 2));

    // Check if WebSocket is connected or available
    if (!_wsService.isConnected && !_wsService.isWebSocketAvailable) {
      _logger.i('WebSocket unavailable, switching to HTTP polling mode');
      _switchToPollingMode();
    } else if (_wsService.isConnected) {
      _logger.i('WebSocket connected successfully');
      _currentMode = ConnectionMode.websocket;
      _notifyModeChange();
      _notifyStatusChange();
    } else {
      _logger.w('WebSocket not connected yet, will retry');
    }
  }

  /// Switch to HTTP polling mode
  void _switchToPollingMode() {
    _currentMode = ConnectionMode.httpPolling;
    _logger.i(
        'Switched to HTTP polling mode (interval: ${_pollingInterval.inSeconds}s)');
    _notifyModeChange();
    _notifyStatusChange();
  }

  /// Notify listeners of mode change
  void _notifyModeChange() {
    _modeController.add(_currentMode);
  }

  /// Notify listeners of status info change
  void _notifyStatusChange() {
    _statusInfoController.add(getStatusInfo());
  }

  /// Get current connection status information
  ///
  /// Returns a ConnectionStatusInfo object with current mode, connection state,
  /// user-friendly message, and additional details.
  ConnectionStatusInfo getStatusInfo() {
    return ConnectionStatusInfo(
      mode: _currentMode,
      isConnected:
          _wsService.isConnected || _currentMode == ConnectionMode.httpPolling,
      message: _getStatusMessage(),
      pollingInterval:
          _currentMode == ConnectionMode.httpPolling ? _pollingInterval : null,
      websocketDisabledReason: _wsService.disabledReason,
    );
  }

  /// Get user-friendly status message based on current mode
  String _getStatusMessage() {
    switch (_currentMode) {
      case ConnectionMode.websocket:
        if (_wsService.isConnected) {
          return 'Real-time updates active';
        } else {
          return 'Connecting...';
        }
      case ConnectionMode.httpPolling:
        return 'Updates every ${_pollingInterval.inSeconds}s';
    }
  }

  /// Dispose of resources
  Future<void> dispose() async {
    _logger.i('Disposing ConnectionStatusManager');
    await _modeController.close();
    await _statusInfoController.close();
  }
}
