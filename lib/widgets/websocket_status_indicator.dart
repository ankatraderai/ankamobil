/// WebSocket Status Indicator Widget
///
/// Displays the current WebSocket connection status with visual indicators.
/// Shows connection state, latency, and provides manual reconnection option.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/websocket_provider.dart';
import '../models/websocket_event.dart';

/// WebSocket status indicator widget
class WebSocketStatusIndicator extends ConsumerWidget {
  /// Whether to show detailed status (latency, last update)
  final bool showDetails;

  /// Size of the status icon
  final double iconSize;

  /// Whether to show reconnect button on error
  final bool showReconnectButton;

  const WebSocketStatusIndicator({
    super.key,
    this.showDetails = false,
    this.iconSize = 20,
    this.showReconnectButton = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionState = ref.watch(websocketConnectionStateProvider);
    final wsStatus = ref.watch(websocketStatusProvider);

    if (!showDetails) {
      return _buildSimpleIndicator(context, connectionState);
    }

    return _buildDetailedIndicator(context, ref, connectionState, wsStatus);
  }

  /// Build simple icon indicator
  Widget _buildSimpleIndicator(
    BuildContext context,
    WebSocketConnectionState connectionState,
  ) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Icon(
        _getStatusIcon(connectionState),
        color: _getStatusColor(connectionState),
        size: iconSize,
      ),
    );
  }

  /// Build detailed status indicator with tooltip and optional reconnect
  Widget _buildDetailedIndicator(
    BuildContext context,
    WidgetRef ref,
    WebSocketConnectionState connectionState,
    ConnectionStatus wsStatus,
  ) {
    final theme = Theme.of(context);

    return PopupMenuButton<String>(
      icon: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: _getStatusColor(connectionState).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _getStatusColor(connectionState).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getStatusIcon(connectionState),
              color: _getStatusColor(connectionState),
              size: iconSize,
            ),
            const SizedBox(width: 4),
            Text(
              wsStatus.message,
              style: TextStyle(
                color: _getStatusColor(connectionState),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WebSocket Status',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _buildStatusRow('Status', wsStatus.message, wsStatus.color),
              const SizedBox(height: 4),
              _buildStatusRow(
                'State',
                connectionState.displayName,
                _getStatusColorEnum(connectionState),
              ),
            ],
          ),
        ),
        if (connectionState == WebSocketConnectionState.error &&
            showReconnectButton)
          const PopupMenuItem<String>(
            value: 'reconnect',
            child: Row(
              children: [
                Icon(Icons.refresh, size: 16),
                SizedBox(width: 8),
                Text('Reconnect'),
              ],
            ),
          ),
        const PopupMenuItem<String>(
          value: 'details',
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 16),
              SizedBox(width: 8),
              Text('Connection Details'),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'reconnect':
            ref.read(websocketConnectionStateProvider.notifier).connect();
            break;
          case 'details':
            _showConnectionDetails(context, ref);
            break;
        }
      },
    );
  }

  /// Build status row for popup
  Widget _buildStatusRow(
    String label,
    String value,
    ConnectionStatusColor color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$label:',
          style: const TextStyle(fontSize: 12),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: _getColorFromEnum(color).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _getColorFromEnum(color),
            ),
          ),
        ),
      ],
    );
  }

  /// Get status icon based on connection state
  IconData _getStatusIcon(WebSocketConnectionState state) {
    switch (state) {
      case WebSocketConnectionState.connected:
        return Icons.wifi;
      case WebSocketConnectionState.connecting:
        return Icons.wifi_find;
      case WebSocketConnectionState.unavailable:
        return Icons.cloud_off;
      case WebSocketConnectionState.error:
        return Icons.wifi_off;
      case WebSocketConnectionState.disconnected:
        return Icons.wifi_off;
    }
  }

  /// Get status color based on connection state
  Color _getStatusColor(WebSocketConnectionState state) {
    switch (state) {
      case WebSocketConnectionState.connected:
        return Colors.green;
      case WebSocketConnectionState.connecting:
        return Colors.orange;
      case WebSocketConnectionState.unavailable:
        return Colors.grey;
      case WebSocketConnectionState.error:
        return Colors.red;
      case WebSocketConnectionState.disconnected:
        return Colors.red;
    }
  }

  /// Get status color enum based on connection state
  ConnectionStatusColor _getStatusColorEnum(WebSocketConnectionState state) {
    switch (state) {
      case WebSocketConnectionState.connected:
        return ConnectionStatusColor.success;
      case WebSocketConnectionState.connecting:
        return ConnectionStatusColor.warning;
      case WebSocketConnectionState.unavailable:
        return ConnectionStatusColor.warning;
      case WebSocketConnectionState.error:
        return ConnectionStatusColor.error;
      case WebSocketConnectionState.disconnected:
        return ConnectionStatusColor.error;
    }
  }

  /// Get color from enum
  Color _getColorFromEnum(ConnectionStatusColor color) {
    switch (color) {
      case ConnectionStatusColor.success:
        return Colors.green;
      case ConnectionStatusColor.warning:
        return Colors.orange;
      case ConnectionStatusColor.error:
        return Colors.red;
    }
  }

  /// Show detailed connection information dialog
  void _showConnectionDetails(BuildContext context, WidgetRef ref) {
    final connectionState = ref.read(websocketConnectionStateProvider);
    final wsStatus = ref.read(websocketStatusProvider);
    final latencyStats = ref.read(websocketLatencyProvider);
    final lastEventTime = ref.read(lastEventTimestampProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline, size: 20),
            SizedBox(width: 8),
            Text('WebSocket Connection Details'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Status', wsStatus.message),
            _buildDetailRow('State', connectionState.displayName),
            const SizedBox(height: 16),
            const Text(
              'Performance',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              'Current Latency',
              '${latencyStats.current}ms',
            ),
            _buildDetailRow(
              'Average Latency',
              '${latencyStats.average}ms',
            ),
            _buildDetailRow(
              'Latency Range',
              '${latencyStats.min}-${latencyStats.max}ms',
            ),
            const SizedBox(height: 16),
            const Text(
              'Activity',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              'Last Event',
              lastEventTime != null
                  ? _formatTimestamp(lastEventTime)
                  : 'No events received',
            ),
            _buildDetailRow(
              'Connection Quality',
              _getConnectionQuality(latencyStats),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (connectionState == WebSocketConnectionState.error)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ref.read(websocketConnectionStateProvider.notifier).connect();
              },
              child: const Text('Reconnect'),
            ),
        ],
      ),
    );
  }

  /// Build detail row for dialog
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$label:'),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  /// Format timestamp for display
  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inSeconds < 60) {
      return '${diff.inSeconds}s ago';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else {
      return '${diff.inHours}h ago';
    }
  }

  /// Get connection quality description
  String _getConnectionQuality(LatencyStats stats) {
    if (stats.isGood) {
      return 'Excellent';
    } else if (stats.isAcceptable) {
      return 'Good';
    } else if (stats.isPoor) {
      return 'Poor';
    } else {
      return 'Unknown';
    }
  }
}
