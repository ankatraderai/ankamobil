import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/futures_position.dart';

/// Widget for advanced liquidation monitoring and alerts
class LiquidationMonitorWidget extends ConsumerStatefulWidget {
  final List<FuturesPosition> positions;
  final VoidCallback? onRefresh;

  const LiquidationMonitorWidget({
    super.key,
    required this.positions,
    this.onRefresh,
  });

  @override
  ConsumerState<LiquidationMonitorWidget> createState() =>
      _LiquidationMonitorWidgetState();
}

class _LiquidationMonitorWidgetState
    extends ConsumerState<LiquidationMonitorWidget> {
  bool _showOnlyAtRisk = false;
  double _riskThreshold = 20.0; // 20% distance to liquidation

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final atRiskPositions = _getAtRiskPositions();
    final criticalPositions = _getCriticalPositions();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with controls
            Row(
              children: [
                Icon(
                  Icons.warning_amber,
                  color:
                      criticalPositions.isNotEmpty ? Colors.red : Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Liquidation Monitor',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (widget.onRefresh != null)
                  IconButton(
                    onPressed: widget.onRefresh,
                    icon: const Icon(Icons.refresh, size: 20),
                    tooltip: 'Refresh positions',
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Risk Summary
            _buildRiskSummary(theme, atRiskPositions, criticalPositions),
            const SizedBox(height: 16),

            // Controls
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Checkbox(
                        value: _showOnlyAtRisk,
                        onChanged: (value) {
                          setState(() {
                            _showOnlyAtRisk = value ?? false;
                          });
                        },
                      ),
                      const Text('Show only at-risk positions'),
                    ],
                  ),
                ),
                PopupMenuButton<double>(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${_riskThreshold.toInt()}%'),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                  onSelected: (threshold) {
                    setState(() {
                      _riskThreshold = threshold;
                    });
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                        value: 10.0, child: Text('10% threshold')),
                    const PopupMenuItem(
                        value: 15.0, child: Text('15% threshold')),
                    const PopupMenuItem(
                        value: 20.0, child: Text('20% threshold')),
                    const PopupMenuItem(
                        value: 30.0, child: Text('30% threshold')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Positions List
            if (_getDisplayPositions().isEmpty)
              _buildEmptyState(theme)
            else
              ..._getDisplayPositions()
                  .map((position) => _buildPositionCard(theme, position)),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskSummary(
    ThemeData theme,
    List<FuturesPosition> atRiskPositions,
    List<FuturesPosition> criticalPositions,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: criticalPositions.isNotEmpty
            ? Colors.red.withValues(alpha: 0.1)
            : atRiskPositions.isNotEmpty
                ? Colors.orange.withValues(alpha: 0.1)
                : Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: criticalPositions.isNotEmpty
              ? Colors.red.withValues(alpha: 0.3)
              : atRiskPositions.isNotEmpty
                  ? Colors.orange.withValues(alpha: 0.3)
                  : Colors.green.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                criticalPositions.isNotEmpty
                    ? Icons.dangerous
                    : atRiskPositions.isNotEmpty
                        ? Icons.warning
                        : Icons.check_circle,
                color: criticalPositions.isNotEmpty
                    ? Colors.red
                    : atRiskPositions.isNotEmpty
                        ? Colors.orange
                        : Colors.green,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getRiskSummaryTitle(atRiskPositions, criticalPositions),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: criticalPositions.isNotEmpty
                            ? Colors.red
                            : atRiskPositions.isNotEmpty
                                ? Colors.orange
                                : Colors.green,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getRiskSummaryDescription(
                          atRiskPositions, criticalPositions),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: criticalPositions.isNotEmpty
                            ? Colors.red
                            : atRiskPositions.isNotEmpty
                                ? Colors.orange
                                : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (criticalPositions.isNotEmpty || atRiskPositions.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildRiskMetric(
                  theme,
                  'Critical',
                  criticalPositions.length.toString(),
                  Colors.red,
                ),
                _buildRiskMetric(
                  theme,
                  'At Risk',
                  atRiskPositions.length.toString(),
                  Colors.orange,
                ),
                _buildRiskMetric(
                  theme,
                  'Safe',
                  (widget.positions.length -
                          atRiskPositions.length -
                          criticalPositions.length)
                      .toString(),
                  Colors.green,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRiskMetric(
      ThemeData theme, String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildPositionCard(ThemeData theme, FuturesPosition position) {
    final distancePercent = position.distanceToLiquidationPercent;
    final isCritical = distancePercent <= 10;
    final isAtRisk = distancePercent <= _riskThreshold;

    final riskColor = isCritical
        ? Colors.red
        : isAtRisk
            ? Colors.orange
            : Colors.green;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: riskColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: riskColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Position info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          position.symbol,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: position.isLong ? Colors.green : Colors.red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${position.side.toUpperCase()} ${position.leverage}x',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Size: ${position.size.toStringAsFixed(0)} | P&L: \${position.totalPnl.toStringAsFixed(2)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // Risk indicator
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCritical
                            ? Icons.dangerous
                            : isAtRisk
                                ? Icons.warning
                                : Icons.check_circle,
                        color: riskColor,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${distancePercent.toStringAsFixed(1)}%',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: riskColor,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'to liquidation',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: riskColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Price information
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPriceInfo(
                theme,
                'Current',
                '\${position.currentPrice.toStringAsFixed(4)}',
              ),
              _buildPriceInfo(
                theme,
                'Entry',
                '\${position.entryPrice.toStringAsFixed(4)}',
              ),
              _buildPriceInfo(
                theme,
                'Liquidation',
                '\${position.liquidationPrice.toStringAsFixed(4)}',
                valueColor: riskColor,
              ),
            ],
          ),

          // Risk actions
          if (isCritical || isAtRisk) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showRiskActions(position),
                    icon: const Icon(Icons.security, size: 16),
                    label: const Text('Risk Actions'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: riskColor,
                      side: BorderSide(color: riskColor),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceInfo(ThemeData theme, String label, String value,
      {Color? valueColor}) {
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 48,
            color: Colors.green.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          Text(
            _showOnlyAtRisk
                ? 'No positions at risk'
                : 'No positions to monitor',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _showOnlyAtRisk
                ? 'All positions are safe from liquidation'
                : 'No open positions found',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  List<FuturesPosition> _getAtRiskPositions() {
    return widget.positions
        .where((p) => p.distanceToLiquidationPercent <= _riskThreshold)
        .toList();
  }

  List<FuturesPosition> _getCriticalPositions() {
    return widget.positions
        .where((p) => p.distanceToLiquidationPercent <= 10)
        .toList();
  }

  List<FuturesPosition> _getDisplayPositions() {
    if (_showOnlyAtRisk) {
      return _getAtRiskPositions()
        ..sort((a, b) => a.distanceToLiquidationPercent
            .compareTo(b.distanceToLiquidationPercent));
    }
    return widget.positions
      ..sort((a, b) => a.distanceToLiquidationPercent
          .compareTo(b.distanceToLiquidationPercent));
  }

  String _getRiskSummaryTitle(
    List<FuturesPosition> atRiskPositions,
    List<FuturesPosition> criticalPositions,
  ) {
    if (criticalPositions.isNotEmpty) {
      return 'Critical Risk Detected';
    } else if (atRiskPositions.isNotEmpty) {
      return 'Positions At Risk';
    } else {
      return 'All Positions Safe';
    }
  }

  String _getRiskSummaryDescription(
    List<FuturesPosition> atRiskPositions,
    List<FuturesPosition> criticalPositions,
  ) {
    if (criticalPositions.isNotEmpty) {
      return '${criticalPositions.length} position(s) are critically close to liquidation';
    } else if (atRiskPositions.isNotEmpty) {
      return '${atRiskPositions.length} position(s) are within ${_riskThreshold.toInt()}% of liquidation';
    } else {
      return 'All positions are safely away from liquidation prices';
    }
  }

  void _showRiskActions(FuturesPosition position) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _RiskActionsSheet(position: position),
    );
  }
}

/// Bottom sheet for risk management actions
class _RiskActionsSheet extends StatelessWidget {
  final FuturesPosition position;

  const _RiskActionsSheet({required this.position});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Risk Management Actions',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '${position.symbol} - ${position.distanceToLiquidationPercent.toStringAsFixed(1)}% to liquidation',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Action buttons
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement add margin functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Add margin functionality coming soon')),
              );
            },
            icon: const Icon(Icons.add_circle),
            label: const Text('Add Margin'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement reduce position size functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Reduce position functionality coming soon')),
              );
            },
            icon: const Icon(Icons.remove_circle),
            label: const Text('Reduce Position Size'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement close position functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Close position functionality coming soon')),
              );
            },
            icon: const Icon(Icons.close),
            label: const Text('Close Position'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),

          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),

          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }
}
