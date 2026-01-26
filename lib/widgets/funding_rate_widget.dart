/// Funding Rate Widget
///
/// Displays real-time funding rates for futures positions
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/funding_rate.dart';
import '../providers/funding_rate_provider.dart';

/// Widget for displaying funding rate information
///
/// Features:
/// - Real-time funding rate display
/// - Direction indicator (long/short pays)
/// - Next funding time countdown
/// - Alert creation button
/// - Historical data access
///
/// Requirements: 2.1, 2.3-2.5, 2.7
class FundingRateWidget extends ConsumerWidget {
  final String exchange;
  final String pair;
  final bool showAlertButton;
  final bool compact;

  const FundingRateWidget({
    super.key,
    required this.exchange,
    required this.pair,
    this.showAlertButton = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fundingRateAsync = ref.watch(
      fundingRateProvider(exchange: exchange, pair: pair),
    );

    return fundingRateAsync.when(
      data: (fundingRate) => compact
          ? _buildCompactView(context, fundingRate)
          : _buildFullView(context, ref, fundingRate),
      loading: () => _buildLoadingState(context),
      error: (error, stack) => _buildErrorState(context, error),
    );
  }

  Widget _buildCompactView(BuildContext context, FundingRate fundingRate) {
    final theme = Theme.of(context);
    final directionColor = Color(fundingRate.direction.colorValue);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: directionColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: directionColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            fundingRate.isPositive ? Icons.arrow_upward : Icons.arrow_downward,
            size: 16,
            color: directionColor,
          ),
          const SizedBox(width: 6),
          Text(
            '${fundingRate.currentRatePercent.toStringAsFixed(4)}%',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: directionColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullView(
    BuildContext context,
    WidgetRef ref,
    FundingRate fundingRate,
  ) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Funding Rate',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (showAlertButton)
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () => _showAlertDialog(context, ref),
                    tooltip: 'Create Alert',
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Main funding rate display
            Builder(
              builder: (context) {
                final directionColor = Color(fundingRate.direction.colorValue);
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: directionColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: directionColor.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            fundingRate.isPositive
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            size: 32,
                            color: directionColor,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${fundingRate.currentRatePercent.toStringAsFixed(4)}%',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: directionColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        fundingRate.directionText,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Additional information
            _buildInfoRow(
              context,
              'Next Funding',
              _formatNextFundingTime(fundingRate.nextFundingTime),
              Icons.schedule,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              context,
              'Interval',
              '${fundingRate.fundingIntervalHours ?? 8}h',
              Icons.timer,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              context,
              'Last Updated',
              _formatTimestamp(fundingRate.timestamp),
              Icons.update,
            ),

            // Severity indicator if high
            if (fundingRate.isHigh) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.orange.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber,
                      color: Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'High funding rate detected',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.orange[800],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return const Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(32.0),
        child: Center(
          child: CircularProgressIndicator.adaptive(),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Card(
      elevation: 2,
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
              'Failed to load funding rate',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatNextFundingTime(DateTime nextFundingTime) {
    final now = DateTime.now();
    final difference = nextFundingTime.difference(now);

    if (difference.isNegative) {
      return 'Overdue';
    }

    final hours = difference.inHours;
    final minutes = difference.inMinutes.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  void _showAlertDialog(
    BuildContext context,
    WidgetRef ref,
  ) {
    showDialog(
      context: context,
      builder: (context) => FundingRateAlertDialog(
        exchange: exchange,
        pair: pair,
      ),
    );
  }
}

/// Dialog for creating funding rate alerts
///
/// Requirements: 2.6
class FundingRateAlertDialog extends ConsumerStatefulWidget {
  final String exchange;
  final String pair;

  const FundingRateAlertDialog({
    super.key,
    required this.exchange,
    required this.pair,
  });

  @override
  ConsumerState<FundingRateAlertDialog> createState() =>
      _FundingRateAlertDialogState();
}

class _FundingRateAlertDialogState
    extends ConsumerState<FundingRateAlertDialog> {
  final _formKey = GlobalKey<FormState>();
  final _thresholdController = TextEditingController(text: '0.01');
  FundingAlertType _direction = FundingAlertType.above;

  @override
  void dispose() {
    _thresholdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Create Funding Rate Alert'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Get notified when funding rate crosses threshold',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _thresholdController,
              decoration: const InputDecoration(
                labelText: 'Threshold (%)',
                hintText: '0.01',
                prefixIcon: Icon(Icons.percent),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a threshold';
                }
                final threshold = double.tryParse(value);
                if (threshold == null) {
                  return 'Please enter a valid number';
                }
                if (threshold <= 0) {
                  return 'Threshold must be positive';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<FundingAlertType>(
              initialValue: _direction,
              decoration: const InputDecoration(
                labelText: 'Direction',
                prefixIcon: Icon(Icons.compare_arrows),
              ),
              items: FundingAlertType.values.map((direction) {
                return DropdownMenuItem(
                  value: direction,
                  child: Text(direction.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _direction = value;
                  });
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _createAlert,
          child: const Text('Create Alert'),
        ),
      ],
    );
  }

  Future<void> _createAlert() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final threshold = double.parse(_thresholdController.text);

    try {
      await ref
          .read(fundingRateControllerProvider(
            exchange: widget.exchange,
            pair: widget.pair,
          ).notifier)
          .createAlert(
            threshold: threshold,
            type: _direction,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Funding rate alert created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create alert: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
