/// Pattern Recognition Widgets
///
/// Widgets for displaying patterns, support/resistance levels, and trading signals
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pattern_detection.dart';
import '../providers/pattern_recognition_provider.dart';

/// Overlay widget for displaying detected patterns on charts
///
/// Requirements: 7.2
class PatternOverlay extends ConsumerWidget {
  final String exchange;
  final String pair;
  final String timeframe;
  final double chartHeight;
  final double chartWidth;

  const PatternOverlay({
    super.key,
    required this.exchange,
    required this.pair,
    required this.timeframe,
    required this.chartHeight,
    required this.chartWidth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = PatternDetectionParams(
      exchange: exchange,
      pair: pair,
      timeframe: timeframe,
    );

    final patternsAsync = ref.watch(patternDetectionProviderProvider(params));

    return patternsAsync.when(
      data: (patterns) {
        if (patterns.isEmpty) return const SizedBox.shrink();

        return Stack(
          children: patterns
              .where((p) => p.hasHighConfidence)
              .map((pattern) => _buildPatternMarker(context, pattern))
              .toList(),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildPatternMarker(BuildContext context, PatternDetection pattern) {
    final theme = Theme.of(context);

    return Positioned(
      top: chartHeight * 0.1,
      left: chartWidth * 0.5,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: pattern.isBullish ? Colors.green : Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              pattern.isBullish ? Icons.arrow_upward : Icons.arrow_downward,
              size: 14,
              color: Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              pattern.patternType,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget for displaying support and resistance lines
///
/// Requirements: 7.4
class SupportResistanceLines extends ConsumerWidget {
  final String exchange;
  final String pair;
  final String timeframe;
  final double currentPrice;
  final double chartHeight;

  const SupportResistanceLines({
    super.key,
    required this.exchange,
    required this.pair,
    required this.timeframe,
    required this.currentPrice,
    required this.chartHeight,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = SupportResistanceParams(
      exchange: exchange,
      pair: pair,
      timeframe: timeframe,
    );

    final levelsAsync = ref.watch(supportResistanceProviderProvider(params));

    return levelsAsync.when(
      data: (levels) {
        if (levels.isEmpty) return const SizedBox.shrink();

        return Column(
          children: levels
              .where((l) => l.isStrong)
              .map((level) => _buildLevelLine(context, level))
              .toList(),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildLevelLine(BuildContext context, SupportResistanceLevel level) {
    final theme = Theme.of(context);
    final color = level.type == LevelType.support ? Colors.green : Colors.red;

    return Container(
      height: 2,
      decoration: BoxDecoration(
        color: color.withOpacity(0.5),
        border: Border(
          top: BorderSide(
            color: color,
            width: 1,
            style: BorderStyle.solid,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            color: color,
            child: Text(
              '\$${level.price.toStringAsFixed(2)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget for displaying trading signals list
///
/// Requirements: 7.6
class TradingSignalsList extends ConsumerWidget {
  final String exchange;
  final String pair;
  final String timeframe;
  final VoidCallback? onSignalTap;

  const TradingSignalsList({
    super.key,
    required this.exchange,
    required this.pair,
    required this.timeframe,
    this.onSignalTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = TradingSignalsParams(
      exchange: exchange,
      pair: pair,
      timeframe: timeframe,
      minConfidence: 0.6,
    );

    final signalsAsync = ref.watch(tradingSignalsProviderProvider(params));

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trading Signals',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () =>
                      ref.invalidate(tradingSignalsProviderProvider(params)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          signalsAsync.when(
            data: (signals) {
              if (signals.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: Text('No signals available'),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: signals.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final signal = signals[index];
                  return _TradingSignalTile(
                    signal: signal,
                    onTap: onSignalTap,
                  );
                },
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: CircularProgressIndicator.adaptive()),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Error: $error'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual trading signal tile
class _TradingSignalTile extends StatelessWidget {
  final TradingSignal signal;
  final VoidCallback? onTap;

  const _TradingSignalTile({
    required this.signal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = signal.isBuy ? Colors.green : Colors.red;

    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          signal.isBuy ? Icons.arrow_upward : Icons.arrow_downward,
          color: color,
        ),
      ),
      title: Row(
        children: [
          Text(
            signal.direction.displayName.toUpperCase(),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              signal.timeframe,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text('Entry: \$${signal.entryPrice.toStringAsFixed(2)}'),
          if (signal.stopLoss != null)
            Text('Stop Loss: \$${signal.stopLoss!.toStringAsFixed(2)}'),
          if (signal.reason != null)
            Text(
              signal.reason!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${(signal.strength * 100).toStringAsFixed(0)}%',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (signal.riskRewardRatio != null)
            Text(
              'R:R ${signal.riskRewardRatio!.toStringAsFixed(1)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// Pattern details card widget
class PatternDetailsCard extends StatelessWidget {
  final PatternDetection pattern;

  const PatternDetailsCard({
    super.key,
    required this.pattern,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = pattern.isBullish ? Colors.green : Colors.red;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    pattern.isBullish ? Icons.trending_up : Icons.trending_down,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pattern.patternType,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        pattern.category.displayName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(pattern.confidence * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (pattern.description != null) ...[
              const SizedBox(height: 12),
              Text(
                pattern.description!,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            if (pattern.targetPrice != null)
              _buildInfoRow(
                context,
                'Target Price',
                '\$${pattern.targetPrice!.toStringAsFixed(2)}',
              ),
            if (pattern.invalidationPrice != null)
              _buildInfoRow(
                context,
                'Invalidation',
                '\$${pattern.invalidationPrice!.toStringAsFixed(2)}',
              ),
            if (pattern.completionPercent != null)
              _buildInfoRow(
                context,
                'Completion',
                '${(pattern.completionPercent! * 100).toStringAsFixed(0)}%',
              ),
            _buildInfoRow(
              context,
              'Detected',
              _formatTimestamp(pattern.detectedAt),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
