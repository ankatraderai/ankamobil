import 'package:flutter/material.dart';
import '../models/stop_loss_order.dart';

/// Widget that displays a stop-loss order in a card format
class StopLossOrderCard extends StatelessWidget {
  final AdvancedStopLossOrder order;
  final VoidCallback? onUpdate;
  final VoidCallback? onCancel;

  const StopLossOrderCard({
    super.key,
    required this.order,
    this.onUpdate,
    this.onCancel,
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
            const SizedBox(height: 12),
            _buildDetails(context),
            const SizedBox(height: 12),
            _buildActions(context),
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
                    order.symbol,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusBadge(context),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${order.side.toUpperCase()} • ${order.type.displayName}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
              '\$${order.triggerPrice.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              'Trigger Price',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Color(order.status.colorValue).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Color(order.status.colorValue).withValues(alpha: 0.5),
        ),
      ),
      child: Text(
        order.status.displayName,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Color(order.status.colorValue),
        ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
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
              Expanded(
                child: _buildDetailItem('Type', order.type.displayName),
              ),
              Expanded(
                child:
                    _buildDetailItem('Condition', order.condition.displayName),
              ),
            ],
          ),
          if (order.isTrailing) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (order.trailingPercent != null)
                  Expanded(
                    child: _buildDetailItem(
                      'Trailing %',
                      '${order.trailingPercent!.toStringAsFixed(2)}%',
                    ),
                  ),
                if (order.trailingDistance != null)
                  Expanded(
                    child: _buildDetailItem(
                      'Trailing Distance',
                      '\$${order.trailingDistance!.toStringAsFixed(2)}',
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child:
                    _buildDetailItem('Created', _formatDate(order.createdAt)),
              ),
              Expanded(
                child: _buildDetailItem('Age', _formatAge(order.age)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    if (order.status != StopLossStatus.pending) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onUpdate,
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Update'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            onPressed: onCancel,
            icon: const Icon(Icons.cancel, size: 16),
            label: const Text('Cancel'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatAge(Duration age) {
    if (age.inDays > 0) {
      return '${age.inDays}d';
    } else if (age.inHours > 0) {
      return '${age.inHours}h';
    } else {
      return '${age.inMinutes}m';
    }
  }
}
