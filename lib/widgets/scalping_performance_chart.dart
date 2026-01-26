/// Scalping Performance Chart Widget
///
/// Visualizes bot performance with P&L and win rate charts
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Timeframe options for performance chart
enum PerformanceTimeframe {
  hour1('1H', Duration(hours: 1)),
  hour4('4H', Duration(hours: 4)),
  hour24('24H', Duration(hours: 24)),
  day7('7D', Duration(days: 7)),
  day30('30D', Duration(days: 30));

  const PerformanceTimeframe(this.displayName, this.duration);
  final String displayName;
  final Duration duration;
}

/// Data point for performance chart
class PerformanceDataPoint {
  final DateTime timestamp;
  final double cumulativePnl;
  final double winRate;
  final int tradesCount;

  const PerformanceDataPoint({
    required this.timestamp,
    required this.cumulativePnl,
    required this.winRate,
    required this.tradesCount,
  });

  factory PerformanceDataPoint.fromJson(Map<String, dynamic> json) {
    return PerformanceDataPoint(
      timestamp: DateTime.parse(json['timestamp'] as String),
      cumulativePnl: (json['cumulative_pnl'] as num).toDouble(),
      winRate: (json['win_rate'] as num).toDouble(),
      tradesCount: json['trades_count'] as int,
    );
  }
}

/// Widget for displaying scalping performance charts
class ScalpingPerformanceChart extends ConsumerStatefulWidget {
  final String exchange;
  final String pair;

  const ScalpingPerformanceChart({
    super.key,
    required this.exchange,
    required this.pair,
  });

  @override
  ConsumerState<ScalpingPerformanceChart> createState() =>
      _ScalpingPerformanceChartState();
}

class _ScalpingPerformanceChartState
    extends ConsumerState<ScalpingPerformanceChart> {
  PerformanceTimeframe _selectedTimeframe = PerformanceTimeframe.hour24;
  bool _showPnlChart = true; // true = P&L, false = Win Rate

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // TODO: Replace with actual provider when backend endpoint is available
    final dataPoints = _getSampleData();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.show_chart, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Performance',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh chart',
                  onPressed: () {
                    // TODO: Refresh from provider
                    setState(() {});
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Chart type toggle
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        label: Text('P&L'),
                        icon: Icon(Icons.account_balance_wallet, size: 16),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Text('Win Rate'),
                        icon: Icon(Icons.percent, size: 16),
                      ),
                    ],
                    selected: {_showPnlChart},
                    onSelectionChanged: (Set<bool> newSelection) {
                      setState(() {
                        _showPnlChart = newSelection.first;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Timeframe selector
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: PerformanceTimeframe.values.map((timeframe) {
                  final isSelected = _selectedTimeframe == timeframe;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(timeframe.displayName),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedTimeframe = timeframe;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Chart
            SizedBox(
              height: 250,
              child: _showPnlChart
                  ? _buildPnlChart(theme, dataPoints)
                  : _buildWinRateChart(theme, dataPoints),
            ),
            const SizedBox(height: 16),

            // Summary stats
            _buildSummaryStats(theme, dataPoints),
          ],
        ),
      ),
    );
  }

  Widget _buildPnlChart(
    ThemeData theme,
    List<PerformanceDataPoint> dataPoints,
  ) {
    if (dataPoints.isEmpty) {
      return _buildEmptyChart(theme, 'No P&L data available');
    }

    final spots = dataPoints.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        entry.value.cumulativePnl,
      );
    }).toList();

    final minY =
        dataPoints.map((d) => d.cumulativePnl).reduce((a, b) => a < b ? a : b);
    final maxY =
        dataPoints.map((d) => d.cumulativePnl).reduce((a, b) => a > b ? a : b);
    final isProfit = dataPoints.last.cumulativePnl >= 0;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxY - minY) / 5,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: (dataPoints.length / 4).ceilToDouble(),
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= dataPoints.length) return const Text('');
                final point = dataPoints[value.toInt()];
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    DateFormat('HH:mm').format(point.timestamp),
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 45,
              interval: (maxY - minY) / 4,
              getTitlesWidget: (value, meta) {
                return Text(
                  '\$${value.toStringAsFixed(1)}',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (dataPoints.length - 1).toDouble(),
        minY: minY - (maxY - minY) * 0.1,
        maxY: maxY + (maxY - minY) * 0.1,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: isProfit ? Colors.green : Colors.red,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: dataPoints.length <= 20,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3,
                  color: isProfit ? Colors.green : Colors.red,
                  strokeWidth: 0,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color:
                  (isProfit ? Colors.green : Colors.red).withValues(alpha: 0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final point = dataPoints[spot.x.toInt()];
                return LineTooltipItem(
                  '\$${point.cumulativePnl.toStringAsFixed(2)}\n${DateFormat('HH:mm').format(point.timestamp)}',
                  TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildWinRateChart(
    ThemeData theme,
    List<PerformanceDataPoint> dataPoints,
  ) {
    if (dataPoints.isEmpty) {
      return _buildEmptyChart(theme, 'No win rate data available');
    }

    final spots = dataPoints.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        entry.value.winRate,
      );
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: (dataPoints.length / 4).ceilToDouble(),
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= dataPoints.length) return const Text('');
                final point = dataPoints[value.toInt()];
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    DateFormat('HH:mm').format(point.timestamp),
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 20,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}%',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (dataPoints.length - 1).toDouble(),
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.blue,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: dataPoints.length <= 20,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3,
                  color: Colors.blue,
                  strokeWidth: 0,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blue.withValues(alpha: 0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final point = dataPoints[spot.x.toInt()];
                return LineTooltipItem(
                  '${point.winRate.toStringAsFixed(1)}%\n${DateFormat('HH:mm').format(point.timestamp)}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyChart(ThemeData theme, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 48,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStats(
    ThemeData theme,
    List<PerformanceDataPoint> dataPoints,
  ) {
    if (dataPoints.isEmpty) return const SizedBox.shrink();

    final firstPoint = dataPoints.first;
    final lastPoint = dataPoints.last;
    final pnlChange = lastPoint.cumulativePnl - firstPoint.cumulativePnl;
    final totalTrades = lastPoint.tradesCount;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            theme,
            'P&L Change',
            '${pnlChange >= 0 ? '+' : ''}\$${pnlChange.toStringAsFixed(2)}',
            pnlChange >= 0 ? Colors.green : Colors.red,
          ),
          _buildStatItem(
            theme,
            'Win Rate',
            '${lastPoint.winRate.toStringAsFixed(1)}%',
            lastPoint.winRate >= 50 ? Colors.green : Colors.red,
          ),
          _buildStatItem(
            theme,
            'Trades',
            totalTrades.toString(),
            theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    ThemeData theme,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // TODO: Remove this when backend endpoint is available
  List<PerformanceDataPoint> _getSampleData() {
    final now = DateTime.now();
    final points = <PerformanceDataPoint>[];

    // Generate sample data based on selected timeframe
    final duration = _selectedTimeframe.duration;
    final intervals = 20; // Number of data points
    final intervalDuration = Duration(
      milliseconds: duration.inMilliseconds ~/ intervals,
    );

    double cumulativePnl = 0;
    int tradesCount = 0;
    int winningTrades = 0;

    for (int i = 0; i < intervals; i++) {
      final timestamp = now.subtract(duration).add(intervalDuration * i);

      // Simulate random P&L changes
      final pnlChange = (i % 3 == 0) ? -0.5 : 1.0;
      cumulativePnl += pnlChange;

      // Simulate trades
      if (i % 2 == 0) {
        tradesCount++;
        if (pnlChange > 0) winningTrades++;
      }

      final winRate =
          tradesCount > 0 ? (winningTrades / tradesCount * 100) : 0.0;

      points.add(PerformanceDataPoint(
        timestamp: timestamp,
        cumulativePnl: cumulativePnl,
        winRate: winRate,
        tradesCount: tradesCount,
      ));
    }

    return points;
  }
}
