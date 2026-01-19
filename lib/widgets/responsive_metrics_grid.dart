import 'package:flutter/material.dart';
import '../models/metrics.dart';
import 'adaptive_card.dart';
import '../l10n/l10n_export.dart';

/// Responsive metrics grid that adapts to different screen sizes
class ResponsiveMetricsGrid extends StatelessWidget {
  final Metrics metrics;

  const ResponsiveMetricsGrid({
    super.key,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive grid configuration
        final width = constraints.maxWidth;
        final isSmallScreen = width < 350;
        final isMediumScreen = width < 500;

        // Calculate responsive values optimized for adaptive cards
        final crossAxisCount = isSmallScreen ? 1 : 2;
        final aspectRatio = isSmallScreen
            ? 2.5 // Compact single column
            : isMediumScreen
                ? 1.3 // Balanced for medium screens
                : 1.4; // Optimal for larger screens

        final spacing = (width * 0.02).clamp(8.0, 16.0);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemCount: 4,
          itemBuilder: (context, index) {
            final metricItems = [
              AdaptiveMetricCard(
                icon: Icons.attach_money,
                title: l10n.totalPnl,
                value:
                    '${metrics.totalPnl >= 0 ? '+' : ''}\${metrics.totalPnl.toStringAsFixed(2)}',
                change:
                    '${metrics.dailyPnl >= 0 ? '+' : ''}${metrics.dailyPnl.toStringAsFixed(1)}% ${l10n.today}',
                changeColor: metrics.dailyPnl >= 0
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFF44336),
                isLoading: false,
              ),
              AdaptiveMetricCard(
                icon: Icons.percent,
                title: l10n.winRate,
                value: '${metrics.winRate.toStringAsFixed(1)}%',
                change:
                    metrics.winRate >= 50 ? l10n.aboveTarget : l10n.belowTarget,
                changeColor: metrics.winRate >= 50
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFF44336),
                isLoading: false,
              ),
              AdaptiveMetricCard(
                icon: Icons.account_balance_wallet,
                title: l10n.activePositions,
                value: metrics.activePositions.toString(),
                change: l10n.openTrades,
                isLoading: false,
              ),
              AdaptiveMetricCard(
                icon: Icons.speed,
                title: l10n.avgLatency,
                value: '${metrics.avgLatencyMs.toStringAsFixed(0)}${l10n.ms}',
                change: metrics.avgLatencyMs < 100 ? l10n.excellent : l10n.good,
                changeColor: metrics.avgLatencyMs < 100
                    ? const Color(0xFF4CAF50)
                    : Colors.orange,
                isLoading: false,
              ),
            ];

            return metricItems[index];
          },
        );
      },
    );
  }
}
