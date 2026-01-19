import 'package:flutter/material.dart';
import '../models/hedge_position.dart';

/// Widget that displays a hedge position in a card format
///
/// Shows both LONG and SHORT sides of the hedge position with:
/// - Position details (size, entry price, current PnL)
/// - Hedge ratio and effectiveness
/// - Risk level indicators
/// - Action buttons for management
class HedgePositionCard extends StatelessWidget {
  final HedgePosition position;
  final VoidCallback? onClose;
  final VoidCallback? onRebalance;
  final Function(String side)? onSetStopLoss;
  final Function(String side)? onSetTakeProfit;

  const HedgePositionCard({
    super.key,
    required this.position,
    this.onClose,
    this.onRebalance,
    this.onSetStopLoss,
    this.onSetTakeProfit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildPositionSides(context),
            const SizedBox(height: 16),
            _buildHedgeMetrics(context),
            const SizedBox(height: 16),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    position.symbol,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(width: 8),
                  _buildRiskBadge(context),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                position.strategy.displayName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${position.totalPnl.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: position.totalPnl >= 0 ? Colors.green : Colors.red,
                  ),
            ),
            Text(
              'Total PnL',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRiskBadge(BuildContext context) {
    final riskLevel = position.riskLevel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Color(riskLevel.colorValue).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Color(riskLevel.colorValue).withValues(alpha: 0.5),
        ),
      ),
      child: Text(
        riskLevel.displayName,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Color(riskLevel.colorValue),
        ),
      ),
    );
  }

  Widget _buildPositionSides(BuildContext context) {
    return Row(
      children: [
        if (position.longPosition != null)
          Expanded(
            child: _buildPositionSide(
                context, position.longPosition!, 'LONG', Colors.green),
          ),
        if (position.longPosition != null && position.shortPosition != null)
          const SizedBox(width: 12),
        if (position.shortPosition != null)
          Expanded(
            child: _buildPositionSide(
                context, position.shortPosition!, 'SHORT', Colors.red),
          ),
      ],
    );
  }

  Widget _buildPositionSide(
      BuildContext context, HedgePositionSide side, String label, Color color) {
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
          Row(
            children: [
              Icon(
                label == 'LONG' ? Icons.trending_up : Icons.trending_down,
                color: color,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              if (side.hasStopLoss) Icon(Icons.shield, color: color, size: 14),
              if (side.hasTakeProfit) Icon(Icons.flag, color: color, size: 14),
            ],
          ),
          const SizedBox(height: 8),
          _buildSideMetric('Size', side.size.toStringAsFixed(4)),
          _buildSideMetric('Entry', '\$${side.entryPrice.toStringAsFixed(2)}'),
          _buildSideMetric(
              'Current', '\$${side.currentPrice.toStringAsFixed(2)}'),
          _buildSideMetric(
            'PnL',
            '\$${side.unrealizedPnl.toStringAsFixed(2)} (${side.pnlPercent.toStringAsFixed(2)}%)',
            valueColor: side.isProfit ? Colors.green : Colors.red,
          ),
          _buildSideMetric('Leverage', '${side.leverage}x'),
          _buildSideMetric('Margin', '\$${side.margin.toStringAsFixed(2)}'),
        ],
      ),
    );
  }

  Widget _buildSideMetric(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHedgeMetrics(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.balance,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 4),
              Text(
                'Hedge Metrics',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  context,
                  'Target Ratio',
                  '${position.targetHedgeRatio.toStringAsFixed(2)}:1',
                ),
              ),
              Expanded(
                child: _buildMetric(
                  context,
                  'Current Ratio',
                  '${position.currentHedgeRatio.toStringAsFixed(2)}:1',
                  valueColor: position.isHedgeRatioOptimal
                      ? Colors.green
                      : Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  context,
                  'Total Margin',
                  '\$${position.totalMargin.toStringAsFixed(2)}',
                ),
              ),
              Expanded(
                child: _buildMetric(
                  context,
                  'Hedge Status',
                  position.isFullyHedged ? 'Fully Hedged' : 'Partial',
                  valueColor:
                      position.isFullyHedged ? Colors.green : Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(BuildContext context, String label, String value,
      {Color? valueColor}) {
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

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        // Rebalance button
        if (!position.isHedgeRatioOptimal)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onRebalance,
              icon: const Icon(Icons.balance, size: 16),
              label: const Text('Rebalance'),
            ),
          ),

        if (!position.isHedgeRatioOptimal) const SizedBox(width: 8),

        // Stop-Loss buttons
        Expanded(
          child: PopupMenuButton<String>(
            onSelected: (value) {
              final parts = value.split('_');
              final action = parts[0];
              final side = parts[1];

              if (action == 'sl') {
                onSetStopLoss?.call(side);
              } else if (action == 'tp') {
                onSetTakeProfit?.call(side);
              }
            },
            itemBuilder: (context) => [
              if (position.longPosition != null) ...[
                const PopupMenuItem(
                  value: 'sl_long',
                  child: ListTile(
                    leading: Icon(Icons.shield, color: Colors.green),
                    title: Text('Set LONG Stop-Loss'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'tp_long',
                  child: ListTile(
                    leading: Icon(Icons.flag, color: Colors.green),
                    title: Text('Set LONG Take-Profit'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
              if (position.shortPosition != null) ...[
                const PopupMenuItem(
                  value: 'sl_short',
                  child: ListTile(
                    leading: Icon(Icons.shield, color: Colors.red),
                    title: Text('Set SHORT Stop-Loss'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'tp_short',
                  child: ListTile(
                    leading: Icon(Icons.flag, color: Colors.red),
                    title: Text('Set SHORT Take-Profit'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ],
            child: OutlinedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.shield, size: 16),
              label: const Text('Risk Mgmt'),
            ),
          ),
        ),

        const SizedBox(width: 8),

        // Close button
        Expanded(
          child: FilledButton.icon(
            onPressed: onClose,
            icon: const Icon(Icons.close, size: 16),
            label: const Text('Close'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
