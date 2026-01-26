import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../services/logging_service.dart';

/// Portfolio Performance Chart Widget
///
/// Displays historical portfolio performance with interactive time periods
class PortfolioPerformanceChart extends ConsumerStatefulWidget {
  const PortfolioPerformanceChart({super.key});

  @override
  ConsumerState<PortfolioPerformanceChart> createState() =>
      _PortfolioPerformanceChartState();
}

class _PortfolioPerformanceChartState
    extends ConsumerState<PortfolioPerformanceChart> {
  String _selectedPeriod = '7d';
  List<PerformanceDataPoint> _performanceData = [];
  bool _isLoading = false;
  String? _error;

  final Map<String, String> _periods = {
    '1d': '24 Hours',
    '7d': '7 Days',
    '30d': '30 Days',
    '90d': '3 Months',
    '1y': '1 Year',
  };

  @override
  void initState() {
    super.initState();
    _loadPerformanceData();
  }

  Future<void> _loadPerformanceData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);

      // Get portfolio performance history using MCP tools
      final result = await mcpService.callTool(
        toolName: 'get_portfolio_history',
        arguments: {
          'period': _selectedPeriod,
          'include_metrics': true,
        },
      );

      final historyData = result['history'] as List? ?? [];

      setState(() {
        _performanceData = historyData.map((point) {
          return PerformanceDataPoint(
            timestamp: DateTime.parse(point['timestamp']),
            value: (point['total_value'] as num).toDouble(),
            pnl: (point['pnl'] as num?)?.toDouble() ?? 0.0,
            pnlPercent: (point['pnl_percent'] as num?)?.toDouble() ?? 0.0,
          );
        }).toList();
        _isLoading = false;
      });

      LoggingService.instance.info(
        'Loaded ${_performanceData.length} performance data points for $_selectedPeriod',
        tag: 'PortfolioPerformanceChart',
      );
    } catch (e) {
      LoggingService.instance.error(
        'Failed to load performance data: $e',
        tag: 'PortfolioPerformanceChart',
      );

      setState(() {
        _error = e.toString();
        _isLoading = false;

        // Generate mock data for demonstration
        _performanceData = _generateMockData();
      });
    }
  }

  List<PerformanceDataPoint> _generateMockData() {
    final now = DateTime.now();
    final points = <PerformanceDataPoint>[];

    int days;
    switch (_selectedPeriod) {
      case '1d':
        days = 1;
        break;
      case '7d':
        days = 7;
        break;
      case '30d':
        days = 30;
        break;
      case '90d':
        days = 90;
        break;
      case '1y':
        days = 365;
        break;
      default:
        days = 7;
    }

    double baseValue = 10000.0;
    double currentValue = baseValue;

    for (int i = days; i >= 0; i--) {
      final timestamp = now.subtract(Duration(days: i));

      // Simulate some volatility
      final change = (i == days) ? 0 : (0.5 - (i % 10) / 20) * 100;
      currentValue += change;

      final pnl = currentValue - baseValue;
      final pnlPercent = (pnl / baseValue) * 100;

      points.add(PerformanceDataPoint(
        timestamp: timestamp,
        value: currentValue,
        pnl: pnl,
        pnlPercent: pnlPercent,
      ));
    }

    return points;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with period selector
            Row(
              children: [
                const Icon(Icons.show_chart, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Portfolio Performance',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
              ],
            ),
            Row(
              children: [
                _buildPeriodSelector(theme),
              ],
            ),
            const SizedBox(height: 16),

            // Performance metrics
            if (_performanceData.isNotEmpty) ...[
              _buildPerformanceMetrics(theme),
              const SizedBox(height: 16),
            ],

            // Chart area
            SizedBox(
              height: 200,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? _buildErrorState(theme)
                      : _buildChart(theme),
            ),

            // Chart legend and controls
            if (_performanceData.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildChartLegend(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _periods.entries.map((entry) {
          final isSelected = entry.key == _selectedPeriod;
          return InkWell(
            onTap: () {
              setState(() {
                _selectedPeriod = entry.key;
              });
              _loadPerformanceData();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? theme.colorScheme.primary : null,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                entry.value,
                maxLines: 2,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPerformanceMetrics(ThemeData theme) {
    if (_performanceData.isEmpty) return const SizedBox.shrink();

    final latest = _performanceData.last;
    final first = _performanceData.first;

    final totalReturn = latest.value - first.value;
    final totalReturnPercent =
        ((latest.value - first.value) / first.value) * 100;

    // Calculate max drawdown
    double maxValue = first.value;
    double maxDrawdown = 0;

    for (final point in _performanceData) {
      if (point.value > maxValue) {
        maxValue = point.value;
      } else {
        final drawdown = ((maxValue - point.value) / maxValue) * 100;
        if (drawdown > maxDrawdown) {
          maxDrawdown = drawdown;
        }
      }
    }

    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            'Total Return',
            '${totalReturn >= 0 ? '+' : ''} ${totalReturn.toStringAsFixed(2)}',
            '${totalReturnPercent >= 0 ? '+' : ''}${totalReturnPercent.toStringAsFixed(2)}%',
            totalReturn >= 0 ? Colors.green : Colors.red,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            'Max Drawdown',
            '${maxDrawdown.toStringAsFixed(2)}%',
            _selectedPeriod.toUpperCase(),
            maxDrawdown < 5
                ? Colors.green
                : maxDrawdown < 15
                    ? Colors.orange
                    : Colors.red,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            'Current Value',
            latest.value.toStringAsFixed(2),
            'Portfolio',
            Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
      String title, String value, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(ThemeData theme) {
    if (_performanceData.isEmpty) {
      return const Center(
        child: Text('No performance data available'),
      );
    }

    return CustomPaint(
      size: const Size(double.infinity, 200),
      painter: PerformanceChartPainter(
        data: _performanceData,
        theme: theme,
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.orange, size: 32),
          const SizedBox(height: 8),
          Text(
            'Using demo data',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.orange,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Backend connection unavailable',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegend(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem('Portfolio Value', Colors.blue),
        const SizedBox(width: 24),
        _buildLegendItem('Profit/Loss', Colors.green),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 2,
          color: color,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}

/// Data point for performance chart
class PerformanceDataPoint {
  final DateTime timestamp;
  final double value;
  final double pnl;
  final double pnlPercent;

  PerformanceDataPoint({
    required this.timestamp,
    required this.value,
    required this.pnl,
    required this.pnlPercent,
  });
}

/// Custom painter for performance chart
class PerformanceChartPainter extends CustomPainter {
  final List<PerformanceDataPoint> data;
  final ThemeData theme;

  PerformanceChartPainter({
    required this.data,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final pnlPaint = Paint()
      ..color = Colors.green.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    // Calculate bounds
    final minValue = data.map((d) => d.value).reduce((a, b) => a < b ? a : b);
    final maxValue = data.map((d) => d.value).reduce((a, b) => a > b ? a : b);
    final valueRange = maxValue - minValue;

    if (valueRange == 0) return;

    final path = Path();
    final pnlPath = Path();

    // Draw baseline for PnL
    final baselineY = size.height * 0.8;
    pnlPath.moveTo(0, baselineY);

    for (int i = 0; i < data.length; i++) {
      final point = data[i];
      final x = (i / (data.length - 1)) * size.width;
      final y =
          size.height - ((point.value - minValue) / valueRange) * size.height;

      // PnL area
      final pnlY =
          baselineY - (point.pnl / (maxValue - minValue)) * size.height * 0.3;

      if (i == 0) {
        path.moveTo(x, y);
        pnlPath.lineTo(x, pnlY);
      } else {
        path.lineTo(x, y);
        pnlPath.lineTo(x, pnlY);
      }
    }

    // Close PnL area
    pnlPath.lineTo(size.width, baselineY);
    pnlPath.close();

    // Draw PnL area
    canvas.drawPath(pnlPath, pnlPaint);

    // Draw main line
    canvas.drawPath(path, paint);

    // Draw grid lines
    final gridPaint = Paint()
      ..color = theme.dividerColor
      ..strokeWidth = 0.5;

    for (int i = 1; i < 5; i++) {
      final y = (size.height / 5) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
