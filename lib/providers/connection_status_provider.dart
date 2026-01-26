/// Connection Status Provider
///
/// Provides Riverpod providers for ConnectionStatusManager and related state.
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/connection_status_manager.dart';
import 'services_provider.dart';

part 'connection_status_provider.g.dart';

/// Connection Status Manager Provider (Singleton)
///
/// Provides a singleton instance of ConnectionStatusManager.
/// Automatically initializes on first access.
@Riverpod(keepAlive: true)
ConnectionStatusManager connectionStatusManager(
    ConnectionStatusManagerRef ref) {
  final wsService = ref.watch(websocketServiceProvider);
  final manager = ConnectionStatusManager(wsService);

  // Initialize the manager
  manager.initialize();

  // Dispose when provider is disposed
  ref.onDispose(() {
    manager.dispose();
  });

  return manager;
}

/// Connection Status Info Provider
///
/// Watches the current connection status information.
/// Updates automatically when connection status changes.
@riverpod
ConnectionStatusInfo connectionStatus(ConnectionStatusRef ref) {
  final manager = ref.watch(connectionStatusManagerProvider);
  return manager.getStatusInfo();
}

/// Connection Mode Provider
///
/// Watches the current connection mode (WebSocket or HTTP Polling).
/// Updates automatically when mode changes.
@riverpod
ConnectionMode connectionMode(ConnectionModeRef ref) {
  final manager = ref.watch(connectionStatusManagerProvider);
  return manager.currentMode;
}

/// Connection Mode Stream Provider
///
/// Provides a stream of connection mode changes.
@riverpod
Stream<ConnectionMode> connectionModeStream(ConnectionModeStreamRef ref) {
  final manager = ref.watch(connectionStatusManagerProvider);
  return manager.modeStream;
}

/// Connection Status Info Stream Provider
///
/// Provides a stream of connection status info changes.
@riverpod
Stream<ConnectionStatusInfo> connectionStatusStream(
    ConnectionStatusStreamRef ref) {
  final manager = ref.watch(connectionStatusManagerProvider);
  return manager.statusInfoStream;
}
