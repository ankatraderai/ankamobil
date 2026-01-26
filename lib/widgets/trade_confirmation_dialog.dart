/// Trade Confirmation Dialog
///
/// Dialog for confirming trade execution with detailed information
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pattern_detection.dart';
import '../providers/scalping_provider.dart';

/// Dialog for confirming trade execution
class TradeConfirmationDialog extends ConsumerStatefulWidget {
  final TradingSignal signal;
  final String exchange;
  final VoidCallback? onSuccess;

  const TradeConfirmationDialog({
    super.key,
    required this.signal,
    required this.exchange,
    this.onSuccess,
  });

  @override
  ConsumerState<TradeConfirmationDialog> createState() =>
      _TradeConfirmationDialogState();
}

class _TradeConfirmationDialogState
    extends ConsumerState<TradeConfirmationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _positionSizeController = TextEditingController(text: '100');
  bool _isExecuting = false;
  String? _error;

  @override
  void dispose() {
    _positionSizeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final signal = widget.signal;

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            signal.isBuy ? Icons.arrow_upward : Icons.arrow_downward,
            color: signal.isBuy ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          Text('Confirm ${signal.direction.name.toUpperCase()} Trade'),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Signal Summary
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Symbol', signal.symbol),
                    const Divider(height: 16),
                    _buildInfoRow(
                        'Direction', signal.direction.name.toUpperCase(),
                        valueColor: signal.isBuy ? Colors.green : Colors.red),
                    const Divider(height: 16),
                    _buildInfoRow('Entry Price',
                        '\$${signal.entryPrice.toStringAsFixed(2)}'),
                    if (signal.hasStopLoss) ...[
                      const Divider(height: 16),
                      _buildInfoRow('Stop Loss',
                          '\$${signal.stopLoss!.toStringAsFixed(2)}',
                          valueColor: Colors.red),
                    ],
                    if (signal.hasTakeProfitTargets) ...[
                      const Divider(height: 16),
                      _buildInfoRow('Target',
                          '\$${signal.takeProfitTargets!.first.toStringAsFixed(2)}',
                          valueColor: Colors.green),
                    ],
                    const Divider(height: 16),
                    _buildInfoRow('Strength',
                        '${(signal.strength * 100).toStringAsFixed(0)}%',
                        valueColor: Color(signal.quality.colorValue)),
                    if (signal.riskRewardRatio != null) ...[
                      const Divider(height: 16),
                      _buildInfoRow('Risk/Reward',
                          '1:${signal.riskRewardRatio!.toStringAsFixed(2)}',
                          valueColor: signal.hasFavorableRiskReward
                              ? Colors.green
                              : Colors.orange),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Position Size Input
              TextFormField(
                controller: _positionSizeController,
                decoration: InputDecoration(
                  labelText: 'Position Size',
                  prefixIcon: const Icon(Icons.attach_money),
                  suffixText: 'USDT',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  helperText: 'Amount to invest in this trade',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter position size';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'Please enter a valid number';
                  }
                  if (amount <= 0) {
                    return 'Amount must be greater than 0';
                  }
                  if (amount < 10) {
                    return 'Minimum position size is \$10';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Calculated Values
              if (_positionSizeController.text.isNotEmpty &&
                  double.tryParse(_positionSizeController.text) != null)
                _buildCalculatedValues(
                  theme,
                  double.parse(_positionSizeController.text),
                ),

              // Reason
              if (signal.reason != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.blue.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.info_outline,
                              size: 16, color: Colors.blue),
                          const SizedBox(width: 6),
                          Text(
                            'Signal Reason',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        signal.reason!,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],

              // Error message
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: theme.colorScheme.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Warning for weak signals
              if (signal.isWeak) ...[
                const SizedBox(height: 16),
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
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'This is a weak signal. Consider waiting for stronger confirmation.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.orange[900],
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
      ),
      actions: [
        TextButton(
          onPressed: _isExecuting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isExecuting ? null : _executeTrade,
          style: FilledButton.styleFrom(
            backgroundColor: signal.isBuy ? Colors.green : Colors.red,
          ),
          child: _isExecuting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text('Execute ${signal.direction.name.toUpperCase()}'),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildCalculatedValues(ThemeData theme, double positionSize) {
    final signal = widget.signal;

    final potentialProfit = signal.calculatePotentialProfitPercent();
    final potentialLoss = signal.calculatePotentialLossPercent();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estimated Outcome',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (potentialProfit != null)
            _buildInfoRow(
              'Potential Profit',
              '\$${(positionSize * potentialProfit / 100).toStringAsFixed(2)} (+${potentialProfit.toStringAsFixed(2)}%)',
              valueColor: Colors.green,
            ),
          if (potentialLoss != null) ...[
            const SizedBox(height: 6),
            _buildInfoRow(
              'Potential Loss',
              '\$${(positionSize * potentialLoss / 100).toStringAsFixed(2)} (-${potentialLoss.toStringAsFixed(2)}%)',
              valueColor: Colors.red,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _executeTrade() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isExecuting = true;
      _error = null;
    });

    try {
      final positionSize = double.parse(_positionSizeController.text);
      final signal = widget.signal;

      // Execute trade via provider
      await ref
          .read(scalpingTradeExecutionProviderProvider.notifier)
          .executeTrade(
            exchange: widget.exchange,
            pair: signal.symbol,
            direction: signal.direction.name,
            entryPrice: signal.entryPrice,
            targetPrice:
                signal.takeProfitTargets?.first ?? signal.entryPrice * 1.01,
            stopLoss: signal.stopLoss ?? signal.entryPrice * 0.99,
            positionSize: positionSize,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Trade executed: ${signal.direction.name.toUpperCase()} ${signal.symbol}'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'View',
              textColor: Colors.white,
              onPressed: () {
                // TODO: Navigate to positions screen
              },
            ),
          ),
        );

        // Call success callback
        widget.onSuccess?.call();
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isExecuting = false;
      });
    }
  }
}
