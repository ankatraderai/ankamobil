import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stop_loss_order.dart';
import '../providers/stop_loss_provider.dart';

/// Widget that displays stop-loss analytics and performance metrics
class StopLossAnalyticsWidget extends ConsumerWidget {
  const StopLossAnalyticsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(stopLossAnalyticsProvider(null));

    return analyticsAsync.when(
      data: (analytics) => _buildAnalyticsContent(context, analytics),
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stack) => _buildErrorContent(context, error.toString()),
    );
  }

  Widget _buildAnalyticsContent(
      BuildContext context, StopLossAnalytics analytics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Overview Metrics
        _buildOverviewCard(context, analytics),
        const SizedBox(height: 16),

        // Performance Metrics
        _buildPerformanceCard(context, analytics),
        const SizedBox(height: 16),

        // Order Type Distribution
        _buildOrderTypeCard(context, analytics),
        const SizedBox(height: 16),

        // Symbol Performance
        if (analytics.performanceBySymbol.isNotEmpty)
          _buildSymbolPerformanceCard(context, analytics),
      ],
    );
  }

  Widget _buildOverviewCard(BuildContext context, StopLossAnalytics analytics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.dashboard,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Overview',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    context,
                    'Total Orders',
                    '${analytics.totalOrders}',
                    Icons.list,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    context,
                    'Active Orders',
                    '${analytics.activeOrders}',
                    Icons.shield,
                    valueColor: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    context,
                    'Executed',
                    '${analytics.executedOrders}',
                    Icons.check_circle,
                    valueColor: Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    context,
                    'Cancelled',
                    '${analytics.cancelledOrders}',
                    Icons.cancel,
                    valueColor: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceCard(
      BuildContext context, StopLossAnalytics analytics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Performance Metrics',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    context,
                    'Success Rate',
                    '${analytics.successRate.toStringAsFixed(1)}%',
                    Icons.percent,
                    valueColor: _getSuccessRateColor(analytics.successRate),
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    context,
                    'Avg Slippage',
                    '${analytics.averageSlippage.toStringAsFixed(3)}%',
                    Icons.compare_arrows,
                    valueColor: _getSlippageColor(analytics.averageSlippage),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildMetricItem(
              context,
              'Avg Execution Time',
              _formatDuration(analytics.averageExecutionTime),
              Icons.timer,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderTypeCard(
      BuildContext context, StopLossAnalytics analytics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.pie_chart,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Order Types Distribution',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...analytics.ordersByType.entries.map((entry) =>
                _buildTypeDistributionItem(
                    context, entry.key, entry.value, analytics.totalOrders)),
          ],
        ),
      ),
    );
  }

  Widget _buildSymbolPerformanceCard(
      BuildContext context, StopLossAnalytics analytics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.show_chart,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Performance by Symbol',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...analytics.performanceBySymbol.entries.take(5).map((entry) =>
                _buildSymbolPerformanceItem(context, entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Theme.of(context).colorScheme.outline),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
        ),
      ],
    );
  }

  Widget _buildTypeDistributionItem(
    BuildContext context,
    StopLossType type,
    int count,
    int total,
  ) {
    final percentage = total > 0 ? (count / total * 100) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              type.displayName,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            flex: 3,
            child: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: Text(
              '$count (${percentage.toStringAsFixed(1)}%)',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSymbolPerformanceItem(
    BuildContext context,
    String symbol,
    double performance,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              symbol,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Text(
            '${performance >= 0 ? '+' : ''}${performance.toStringAsFixed(2)}%',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: performance >= 0 ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorContent(BuildContext context, String error) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to Load Analytics',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Analytics data is not available at the moment.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Color _getSuccessRateColor(double rate) {
    if (rate >= 80) return Colors.green;
    if (rate >= 60) return Colors.orange;
    return Colors.red;
  }

  Color _getSlippageColor(double slippage) {
    if (slippage <= 0.1) return Colors.green;
    if (slippage <= 0.5) return Colors.orange;
    return Colors.red;
  }

  String _formatDuration(Duration duration) {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}s';
    } else if (duration.inMinutes < 60) {
      return '${duration.inMinutes}m ${duration.inSeconds % 60}s';
    } else {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    }
  }
}
