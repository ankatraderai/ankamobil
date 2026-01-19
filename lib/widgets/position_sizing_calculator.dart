/// Position Sizing Calculator Widget
///
/// Provides an interface for calculating optimal position sizes
/// based on risk parameters using MCP tools.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';

/// Position sizing calculator widget
class PositionSizingCalculator extends ConsumerStatefulWidget {
  const PositionSizingCalculator({super.key});

  @override
  ConsumerState<PositionSizingCalculator> createState() =>
      _PositionSizingCalculatorState();
}

class _PositionSizingCalculatorState
    extends ConsumerState<PositionSizingCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _accountBalanceController = TextEditingController();
  final _riskPercentageController = TextEditingController(text: '2.0');
  final _entryPriceController = TextEditingController();
  final _stopLossController = TextEditingController();
  final _symbolController = TextEditingController(text: 'BTC-USDT');

  Map<String, dynamic>? _calculationResult;
  bool _isCalculating = false;
  String? _error;

  @override
  void dispose() {
    _accountBalanceController.dispose();
    _riskPercentageController.dispose();
    _entryPriceController.dispose();
    _stopLossController.dispose();
    _symbolController.dispose();
    super.dispose();
  }

  Future<void> _calculatePositionSize() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isCalculating = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);

      final request = {
        'account_balance': double.parse(_accountBalanceController.text),
        'risk_percentage': double.parse(_riskPercentageController.text),
        'entry_price': double.parse(_entryPriceController.text),
        'stop_loss_price': double.parse(_stopLossController.text),
        'symbol': _symbolController.text,
      };

      final result = await mcpService.callTool(
        toolName: 'calculate_position_size',
        arguments: request,
      );

      setState(() {
        _calculationResult = result;
        _isCalculating = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isCalculating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.calculate, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Position Size Calculator',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Input fields
              TextFormField(
                controller: _symbolController,
                decoration: const InputDecoration(
                  labelText: 'Trading Pair',
                  hintText: 'BTC-USDT',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a trading pair';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _accountBalanceController,
                decoration: const InputDecoration(
                  labelText: 'Account Balance (USDT)',
                  hintText: '10000',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter account balance';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _riskPercentageController,
                decoration: const InputDecoration(
                  labelText: 'Risk Percentage (%)',
                  hintText: '2.0',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter risk percentage';
                  }
                  final risk = double.tryParse(value);
                  if (risk == null || risk <= 0 || risk > 100) {
                    return 'Please enter a valid percentage (0-100)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _entryPriceController,
                      decoration: const InputDecoration(
                        labelText: 'Entry Price',
                        hintText: '95000',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter entry price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stopLossController,
                      decoration: const InputDecoration(
                        labelText: 'Stop Loss Price',
                        hintText: '93000',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter stop loss price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Calculate button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isCalculating ? null : _calculatePositionSize,
                  child: _isCalculating
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Calculating...'),
                          ],
                        )
                      : const Text('Calculate Position Size'),
                ),
              ),

              // Error display
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Results display
              if (_calculationResult != null) ...[
                const SizedBox(height: 16),
                _buildResultsDisplay(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsDisplay() {
    final result = _calculationResult!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Text(
                'Position Size Calculation',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildResultRow('Recommended Position Size',
              '${result['position_size']?.toStringAsFixed(6) ?? 'N/A'} ${_symbolController.text.split('-')[0]}'),
          _buildResultRow('Position Value (USDT)',
              '\$${result['position_value']?.toStringAsFixed(2) ?? 'N/A'}'),
          _buildResultRow('Risk Amount (USDT)',
              '\$${result['risk_amount']?.toStringAsFixed(2) ?? 'N/A'}'),
          _buildResultRow('Risk/Reward Ratio',
              '1:${result['risk_reward_ratio']?.toStringAsFixed(2) ?? 'N/A'}'),
          if (result['warnings'] != null && result['warnings'].isNotEmpty) ...[
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.warning, color: Colors.orange, size: 16),
                const SizedBox(width: 4),
                Text(
                  'Warnings:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ...result['warnings'].map<Widget>((warning) => Padding(
                  padding: const EdgeInsets.only(left: 20, top: 2),
                  child: Text(
                    '• $warning',
                    style: TextStyle(
                      color: Colors.orange[700],
                      fontSize: 12,
                    ),
                  ),
                )),
          ],
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
