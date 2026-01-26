/// Advanced Metrics Card Widget
///
/// Displays comprehensive portfolio metrics with period selection
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/advanced_metrics.dart';
import '../providers/advanced_metrics_provider.dart';

/// Card widget for displaying advanced portfolio metrics
///
/// Features:
/// - Period selector (7d, 30d, 90d)
/// - Comprehensive metrics display
/// - Loading and error states
/// - Retry functionality
///
/// Requirements: 1.1, 1.3, 1.4
class AdvancedMetricsCard extends ConsumerStatefulWidget {
  final String exchange;
  final String? pair;

  const AdvancedMetricsCard({
    super.key,
    required this.exchange,
    this.pair,
  });

  @override
  ConsumerState<AdvancedMetricsCard> createState() =>
      _AdvancedMetricsCardState();
}

class _AdvancedMetricsCardState extends ConsumerState<AdvancedMetricsCard> {
  int _selectedPeriodDays = 30;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final metricsAsync = ref.watch(
      advancedMetricsProvider(
        exchange: widget.exchange,
        periodDays: _selectedPeriodDays,
      ),
    );

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title and period selector
            Text(
              'Advanced Metrics',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: _buildPeriodSelector()),
              ],
            ),
            const SizedBox(height: 16),

            // Metrics content
            metricsAsync.when(
              data: (metrics) => _buildMetricsContent(metrics, theme),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator.adaptive(),
                ),
              ),
              error: (error, stack) => _buildErrorState(error),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return SegmentedButton<int>(
      segments: const [
        ButtonSegment(
          value: 7,
          label: Text('7d'),
        ),
        ButtonSegment(
          value: 30,
          label: Text('30d'),
        ),
        ButtonSegment(
          value: 90,
          label: Text('90d'),
        ),
      ],
      selected: {_selectedPeriodDays},
      onSelectionChanged: (Set<int> newSelection) {
        setState(() {
          _selectedPeriodDays = newSelection.first;
        });
      },
    );
  }

  Widget _buildMetricsContent(AdvancedMetrics metrics, ThemeData theme) {
    return Column(
      children: [
        // Primary metrics row
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.show_chart,
                label: 'Sharpe Ratio',
                value: metrics.sharpeRatio.toStringAsFixed(2),
                valueColor: metrics.sharpeRatio > 1.0
                    ? Colors.green
                    : metrics.sharpeRatio > 0
                        ? Colors.orange
                        : Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricTile(
                icon: Icons.check_circle,
                label: 'Win Rate',
                value: '${metrics.winRate.toStringAsFixed(1)}%',
                valueColor: metrics.winRate >= 50 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Secondary metrics row
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.warning_amber,
                label: 'Max Drawdown',
                value: '${metrics.maxDrawdownPercent.toStringAsFixed(2)}%',
                valueColor: Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricTile(
                icon: Icons.analytics,
                label: 'Profit Factor',
                value: metrics.profitFactor.toStringAsFixed(2),
                valueColor:
                    metrics.profitFactor > 1.0 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Tertiary metrics row
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.trending_up,
                label: 'Calmar Ratio',
                value: metrics.calmarRatio.toStringAsFixed(2),
                valueColor:
                    metrics.calmarRatio > 1.0 ? Colors.green : Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricTile(
                icon: Icons.swap_horiz,
                label: 'Total Trades',
                value: metrics.totalTrades.toString(),
                valueColor: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // VaR metrics row
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.security,
                label: 'VaR 95%',
                value: '${metrics.var95.toStringAsFixed(2)}%',
                valueColor: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricTile(
                icon: Icons.speed,
                label: 'Sortino Ratio',
                value: metrics.sortinoRatio.toStringAsFixed(2),
                valueColor:
                    metrics.sortinoRatio > 1.0 ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load metrics',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                ref.invalidate(
                  advancedMetricsProvider(
                    exchange: widget.exchange,
                    periodDays: _selectedPeriodDays,
                  ),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual metric tile widget
class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
