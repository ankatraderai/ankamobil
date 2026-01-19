import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hedge_position.dart';
import '../providers/hedge_mode_provider.dart';

/// Widget that displays detailed analytics for a hedge position
///
/// Shows:
/// - Hedge effectiveness metrics
/// - Risk analysis and correlation data
/// - Performance tracking
/// - Optimal hedge ratio suggestions
class HedgeAnalyticsWidget extends ConsumerWidget {
  final HedgePosition position;

  const HedgeAnalyticsWidget({
    super.key,
    required this.position,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(hedgeAnalyticsProvider(position.symbol));
    final optimalRatioAsync =
        ref.watch(optimalHedgeRatioProvider(position.symbol));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildBasicMetrics(context),
            const SizedBox(height: 16),
            _buildOptimalRatioSection(context, optimalRatioAsync),
            const SizedBox(height: 16),
            _buildAdvancedAnalytics(context, analyticsAsync),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.analytics,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          '${position.symbol} Analytics',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const Spacer(),
        _buildRiskIndicator(context),
      ],
    );
  }

  Widget _buildRiskIndicator(BuildContext context) {
    final riskLevel = position.riskLevel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Color(riskLevel.colorValue).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Color(riskLevel.colorValue).withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.security,
            size: 12,
            color: Color(riskLevel.colorValue),
          ),
          const SizedBox(width: 4),
          Text(
            riskLevel.displayName,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(riskLevel.colorValue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicMetrics(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Position Metrics',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  context,
                  'Hedge Effectiveness',
                  '${_calculateHedgeEffectiveness().toStringAsFixed(1)}%',
                  _getEffectivenessColor(),
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  context,
                  'Position Balance',
                  _getPositionBalance(),
                  _getBalanceColor(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  context,
                  'Total Exposure',
                  '\$${_calculateTotalExposure().toStringAsFixed(2)}',
                  null,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  context,
                  'Net Delta',
                  _calculateNetDelta().toStringAsFixed(4),
                  _getDeltaColor(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptimalRatioSection(
      BuildContext context, AsyncValue<double> optimalRatioAsync) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_fix_high, color: Colors.blue, size: 16),
              const SizedBox(width: 8),
              Text(
                'Optimal Hedge Ratio',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          optimalRatioAsync.when(
            data: (optimalRatio) =>
                _buildOptimalRatioData(context, optimalRatio),
            loading: () => const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8),
                Text('Calculating optimal ratio...'),
              ],
            ),
            error: (error, stack) => Text(
              'Unable to calculate optimal ratio',
              style: TextStyle(color: Colors.red[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptimalRatioData(BuildContext context, double optimalRatio) {
    final currentRatio = position.currentHedgeRatio;
    final difference = (optimalRatio - currentRatio).abs();
    final isOptimal = difference <= 0.1;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricItem(
                context,
                'Current Ratio',
                '${currentRatio.toStringAsFixed(2)}:1',
                null,
              ),
            ),
            Expanded(
              child: _buildMetricItem(
                context,
                'Optimal Ratio',
                '${optimalRatio.toStringAsFixed(2)}:1',
                Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              isOptimal ? Icons.check_circle : Icons.warning,
              color: isOptimal ? Colors.green : Colors.orange,
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isOptimal
                    ? 'Hedge ratio is optimal'
                    : 'Consider rebalancing (${difference.toStringAsFixed(2)} difference)',
                style: TextStyle(
                  color: isOptimal ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdvancedAnalytics(
      BuildContext context, AsyncValue<Map<String, dynamic>> analyticsAsync) {
    return analyticsAsync.when(
      data: (analytics) => _buildAnalyticsData(context, analytics),
      loading: () => Container(
        padding: const EdgeInsets.all(12),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 8),
            Text('Loading advanced analytics...'),
          ],
        ),
      ),
      error: (error, stack) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
        ),
        child: const Row(
          children: [
            Icon(Icons.error, color: Colors.red, size: 16),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Unable to load advanced analytics',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsData(
      BuildContext context, Map<String, dynamic> analytics) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Advanced Analytics',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  context,
                  'Correlation',
                  '${(analytics['correlation'] ?? 0.0).toStringAsFixed(3)}',
                  _getCorrelationColor(analytics['correlation'] ?? 0.0),
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  context,
                  'Beta',
                  '${(analytics['beta'] ?? 1.0).toStringAsFixed(3)}',
                  null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  context,
                  'Volatility',
                  '${((analytics['volatility'] ?? 0.0) * 100).toStringAsFixed(2)}%',
                  null,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  context,
                  'Sharpe Ratio',
                  '${(analytics['sharpe_ratio'] ?? 0.0).toStringAsFixed(3)}',
                  _getSharpeColor(analytics['sharpe_ratio'] ?? 0.0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(
      BuildContext context, String label, String value, Color? valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
        ),
      ],
    );
  }

  // Helper methods for calculations and colors
  double _calculateHedgeEffectiveness() {
    if (!position.isFullyHedged) return 0.0;

    final ratioDifference =
        (position.currentHedgeRatio - position.targetHedgeRatio).abs();
    final effectiveness =
        (1.0 - (ratioDifference / position.targetHedgeRatio)) * 100;
    return effectiveness.clamp(0.0, 100.0);
  }

  Color _getEffectivenessColor() {
    final effectiveness = _calculateHedgeEffectiveness();
    if (effectiveness >= 90) return Colors.green;
    if (effectiveness >= 70) return Colors.orange;
    return Colors.red;
  }

  String _getPositionBalance() {
    if (!position.isFullyHedged) return 'Unbalanced';

    final longSize = position.longPosition?.size ?? 0;
    final shortSize = position.shortPosition?.size ?? 0;

    if (longSize == shortSize) return 'Balanced';
    if (longSize > shortSize) return 'Long Heavy';
    return 'Short Heavy';
  }

  Color _getBalanceColor() {
    final balance = _getPositionBalance();
    if (balance == 'Balanced') return Colors.green;
    if (balance == 'Unbalanced') return Colors.red;
    return Colors.orange;
  }

  double _calculateTotalExposure() {
    final longExposure = (position.longPosition?.size ?? 0) *
        (position.longPosition?.currentPrice ?? 0);
    final shortExposure = (position.shortPosition?.size ?? 0) *
        (position.shortPosition?.currentPrice ?? 0);
    return longExposure + shortExposure;
  }

  double _calculateNetDelta() {
    final longDelta = position.longPosition?.size ?? 0;
    final shortDelta = -(position.shortPosition?.size ?? 0);
    return longDelta + shortDelta;
  }

  Color _getDeltaColor() {
    final delta = _calculateNetDelta().abs();
    if (delta < 0.001) return Colors.green;
    if (delta < 0.01) return Colors.orange;
    return Colors.red;
  }

  Color _getCorrelationColor(double correlation) {
    final absCorrelation = correlation.abs();
    if (absCorrelation < 0.3) return Colors.red;
    if (absCorrelation < 0.7) return Colors.orange;
    return Colors.green;
  }

  Color _getSharpeColor(double sharpe) {
    if (sharpe > 1.0) return Colors.green;
    if (sharpe > 0.5) return Colors.orange;
    return Colors.red;
  }
}
