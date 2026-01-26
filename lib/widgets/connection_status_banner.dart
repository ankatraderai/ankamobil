/// Connection Status Banner Widget
///
/// Displays a banner showing the current connection mode and status.
/// Only visible when not using WebSocket or when WebSocket is unavailable.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/connection_status_manager.dart';
import '../providers/connection_status_provider.dart';

/// Connection Status Banner
///
/// Shows connection mode (WebSocket/HTTP Polling) and status.
/// Hidden when WebSocket is connected and working normally.
/// Tappable to show detailed connection information.
class ConnectionStatusBanner extends ConsumerWidget {
  const ConnectionStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusInfo = ref.watch(connectionStatusProvider);

    // Don't show banner if WebSocket is working
    if (statusInfo.mode == ConnectionMode.websocket && statusInfo.isConnected) {
      return const SizedBox.shrink();
    }

    return Material(
      color: _getBackgroundColor(statusInfo),
      child: InkWell(
        onTap: () => _showConnectionDetails(context, statusInfo),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(_getIcon(statusInfo), size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusInfo.message,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const Icon(Icons.info_outline, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Get background color based on connection status
  Color _getBackgroundColor(ConnectionStatusInfo info) {
    if (info.mode == ConnectionMode.httpPolling) {
      return Colors.orange.withOpacity(0.2);
    }
    return Colors.grey.withOpacity(0.2);
  }

  /// Get icon based on connection mode
  IconData _getIcon(ConnectionStatusInfo info) {
    switch (info.mode) {
      case ConnectionMode.websocket:
        return Icons.wifi;
      case ConnectionMode.httpPolling:
        return Icons.sync;
    }
  }

  /// Show connection details dialog
  void _showConnectionDetails(BuildContext context, ConnectionStatusInfo info) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Connection Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mode: ${info.mode.name}'),
            const SizedBox(height: 8),
            Text('Status: ${info.isConnected ? "Connected" : "Disconnected"}'),
            if (info.pollingInterval != null) ...[
              const SizedBox(height: 8),
              Text('Update interval: ${info.pollingInterval!.inSeconds}s'),
            ],
            if (info.websocketDisabledReason != null) ...[
              const SizedBox(height: 8),
              Text('WebSocket: ${info.websocketDisabledReason}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
