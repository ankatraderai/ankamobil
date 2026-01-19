import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';

/// Asset Allocation Chart Widget
///
/// Displays portfolio asset allocation as a pie chart with detailed breakdown
class AssetAllocationChart extends ConsumerWidget {
  final Portfolio portfolio;
  final bool showPercentages;
  final bool showValues;

  const AssetAllocationChart({
    super.key,
    required this.portfolio,
    this.showPercentages = true,
    this.showValues = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    // Calculate allocation percentages
    final allocations = _calculateAllocations();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.pie_chart, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Asset Allocation',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Pie Chart Representation (simplified)
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  // Visual pie chart representation
                  Expanded(
                    flex: 2,
                    child: _buildPieChartVisual(allocations),
                  ),
                  const SizedBox(width: 16),
                  // Legend
                  Expanded(
                    flex: 3,
                    child: _buildLegend(theme, allocations),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Allocation Summary
            _buildAllocationSummary(theme, allocations),
          ],
        ),
      ),
    );
  }

  List<AllocationData> _calculateAllocations() {
    final totalValue = portfolio.totalValue;
    if (totalValue == 0) return [];

    return portfolio.assets.map((asset) {
      final percentage = (asset.value / totalValue) * 100;
      return AllocationData(
        symbol: asset.symbol,
        value: asset.value,
        percentage: percentage,
        color: _getAssetColor(asset.symbol),
      );
    }).toList()
      ..sort((a, b) => b.percentage.compareTo(a.percentage));
  }

  Widget _buildPieChartVisual(List<AllocationData> allocations) {
    if (allocations.isEmpty) {
      return const Center(
        child: Text('No data available'),
      );
    }

    return CustomPaint(
      size: const Size(150, 150),
      painter: PieChartPainter(allocations),
    );
  }

  Widget _buildLegend(ThemeData theme, List<AllocationData> allocations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: allocations.take(8).map((allocation) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: allocation.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  allocation.symbol,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                showValues
                    ? '\$${allocation.value.toStringAsFixed(0)}'
                    : '${allocation.percentage.toStringAsFixed(1)}%',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: allocation.color,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAllocationSummary(
      ThemeData theme, List<AllocationData> allocations) {
    if (allocations.isEmpty) return const SizedBox.shrink();

    final topAsset = allocations.first;
    final diversificationScore = _calculateDiversificationScore(allocations);

    return Column(
      children: [
        const Divider(),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Largest Holding',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${topAsset.symbol} (${topAsset.percentage.toStringAsFixed(1)}%)',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Diversification',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      _getDiversificationIcon(diversificationScore),
                      size: 16,
                      color: _getDiversificationColor(diversificationScore),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _getDiversificationLabel(diversificationScore),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _getDiversificationColor(diversificationScore),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  double _calculateDiversificationScore(List<AllocationData> allocations) {
    if (allocations.isEmpty) return 0;

    // Calculate Herfindahl-Hirschman Index (HHI) for diversification
    double hhi = 0;
    for (final allocation in allocations) {
      final share = allocation.percentage / 100;
      hhi += share * share;
    }

    // Convert to diversification score (0-1, where 1 is most diversified)
    return 1 - hhi;
  }

  String _getDiversificationLabel(double score) {
    if (score >= 0.8) return 'Excellent';
    if (score >= 0.6) return 'Good';
    if (score >= 0.4) return 'Moderate';
    if (score >= 0.2) return 'Poor';
    return 'Very Poor';
  }

  Color _getDiversificationColor(double score) {
    if (score >= 0.8) return Colors.green;
    if (score >= 0.6) return Colors.lightGreen;
    if (score >= 0.4) return Colors.orange;
    if (score >= 0.2) return Colors.deepOrange;
    return Colors.red;
  }

  IconData _getDiversificationIcon(double score) {
    if (score >= 0.6) return Icons.check_circle;
    if (score >= 0.4) return Icons.warning;
    return Icons.error;
  }

  Color _getAssetColor(String symbol) {
    // Generate consistent colors for assets
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
      Colors.amber,
      Colors.cyan,
    ];

    final hash = symbol.hashCode;
    return colors[hash.abs() % colors.length];
  }
}

/// Data class for allocation information
class AllocationData {
  final String symbol;
  final double value;
  final double percentage;
  final Color color;

  AllocationData({
    required this.symbol,
    required this.value,
    required this.percentage,
    required this.color,
  });
}

/// Custom painter for pie chart
class PieChartPainter extends CustomPainter {
  final List<AllocationData> allocations;

  PieChartPainter(this.allocations);

  @override
  void paint(Canvas canvas, Size size) {
    if (allocations.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 * 0.8;

    double startAngle = -90 * (3.14159 / 180); // Start from top

    for (final allocation in allocations) {
      final sweepAngle = (allocation.percentage / 100) * 2 * 3.14159;

      final paint = Paint()
        ..color = allocation.color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      // Draw border
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        borderPaint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
