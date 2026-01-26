import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/optimized_data_flow_provider.dart';
import '../services/optimized_data_flow_service.dart';
import '../models/websocket_event.dart';
import '../providers/websocket_provider.dart';

/// Widget to display data flow performance metrics and optimization status
class DataFlowPerformanceWidget extends ConsumerWidget {
  final bool showDetails;
  final bool isCompact;

  const DataFlowPerformanceWidget({
    super.key,
    this.showDetails = false,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(optimizedDataFlowStatsProvider);
    final connectionState = ref.watch(websocketConnectionStateProvider);
    final freshnessMonitor = ref.watch(dataFreshnessMonitorProvider);

    if (isCompact) {
      return _buildCompactView(context, stats, connectionState);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.speed,
                  color: _getPerformanceColor(stats),
                ),
                const SizedBox(width: 8),
                Text(
                  'Data Flow Performance',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            Row(
              children: [
                const Spacer(),
                _buildConnectionIndicator(connectionState),
              ],
            ),
            const SizedBox(height: 16),
            _buildPerformanceMetrics(context, stats),
            if (showDetails) ...[
              const SizedBox(height: 16),
              _buildDetailedMetrics(context, stats, freshnessMonitor),
            ],
            const SizedBox(height: 12),
            _buildActionButtons(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactView(
    BuildContext context,
    OptimizedDataFlowStats stats,
    WebSocketConnectionState connectionState,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _getPerformanceColor(stats).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getPerformanceColor(stats).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getConnectionIcon(connectionState),
            size: 16,
            color: _getConnectionColor(connectionState),
          ),
          const SizedBox(width: 6),
          Text(
            '${(stats.cacheHitRate * 100).toStringAsFixed(0)}%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _getPerformanceColor(stats),
                ),
          ),
          const SizedBox(width: 4),
          Icon(
            stats.isWebSocketActive ? Icons.flash_on : Icons.flash_off,
            size: 14,
            color: stats.isWebSocketActive ? Colors.green : Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionIndicator(WebSocketConnectionState connectionState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getConnectionColor(connectionState).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getConnectionColor(connectionState).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getConnectionIcon(connectionState),
            size: 14,
            color: _getConnectionColor(connectionState),
          ),
          const SizedBox(width: 4),
          Text(
            connectionState.displayName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _getConnectionColor(connectionState),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetrics(
      BuildContext context, OptimizedDataFlowStats stats) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            context,
            'Cache Hit Rate',
            '${(stats.cacheHitRate * 100).toStringAsFixed(1)}%',
            Icons.cached,
            _getPerformanceColor(stats),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            context,
            'WebSocket Updates',
            '${stats.websocketUpdates}',
            Icons.flash_on,
            stats.isWebSocketActive ? Colors.green : Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            context,
            'API Calls',
            '${stats.apiCalls}',
            Icons.api,
            Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedMetrics(
    BuildContext context,
    OptimizedDataFlowStats stats,
    Map<String, DataFreshness> freshnessMonitor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Data Freshness',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        ...freshnessMonitor.entries.map((entry) =>
            _buildFreshnessIndicator(context, entry.key, entry.value)),
        const SizedBox(height: 12),
        Text(
          'Performance Details',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        _buildDetailRow(context, 'Total Requests', '${stats.totalRequests}'),
        _buildDetailRow(context, 'Cache Hits', '${stats.cacheHits}'),
        _buildDetailRow(context, 'Cache Misses', '${stats.cacheMisses}'),
        _buildDetailRow(context, 'WebSocket Active',
            stats.isWebSocketActive ? 'Yes' : 'No'),
      ],
    );
  }

  Widget _buildFreshnessIndicator(
      BuildContext context, String dataType, DataFreshness freshness) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: _getFreshnessColor(freshness),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              dataType.replaceAll('_', ' ').toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Text(
            freshness.name.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _getFreshnessColor(freshness),
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        TextButton.icon(
          onPressed: () {
            ref.read(optimizedDataFlowStatsProvider.notifier).refresh();
          },
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('Refresh'),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: () {
            ref.read(optimizedDataFlowStatsProvider.notifier).reset();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Performance statistics reset'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          icon: const Icon(Icons.clear, size: 16),
          label: const Text('Reset'),
        ),
      ],
    );
  }

  Color _getPerformanceColor(OptimizedDataFlowStats stats) {
    if (stats.isPerformanceGood) {
      return Colors.green;
    } else if (stats.cacheHitRate > 0.5) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  Color _getConnectionColor(WebSocketConnectionState state) {
    switch (state) {
      case WebSocketConnectionState.connected:
        return Colors.green;
      case WebSocketConnectionState.connecting:
        return Colors.orange;
      case WebSocketConnectionState.unavailable:
        return Colors.grey;
      case WebSocketConnectionState.error:
      case WebSocketConnectionState.disconnected:
        return Colors.red;
    }
  }

  IconData _getConnectionIcon(WebSocketConnectionState state) {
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

  Color _getFreshnessColor(DataFreshness freshness) {
    switch (freshness) {
      case DataFreshness.realtime:
        return Colors.green;
      case DataFreshness.fresh:
        return Colors.lightGreen;
      case DataFreshness.acceptable:
        return Colors.orange;
      case DataFreshness.stale:
        return Colors.red;
    }
  }
}

/// Compact performance indicator for app bars or status bars
class CompactDataFlowIndicator extends ConsumerWidget {
  const CompactDataFlowIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const DataFlowPerformanceWidget(
      isCompact: true,
    );
  }
}

/// Performance monitoring dialog - TikTok style full-screen modal
class DataFlowPerformanceDialog extends ConsumerWidget {
  const DataFlowPerformanceDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenHeight = MediaQuery.of(context).size.height;
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      height: screenHeight - topPadding,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.analytics),
                const SizedBox(width: 8),
                Text(
                  'Performance Analytics',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(),
          // Content
          const Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: DataFlowPerformanceWidget(showDetails: true),
            ),
          ),
        ],
      ),
    );
  }

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => const DataFlowPerformanceDialog(),
    );
  }
}
