import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../services/logging_service.dart';

/// Advanced position sizing calculator specifically for futures trading
class FuturesPositionCalculator extends ConsumerStatefulWidget {
  final String? symbol;
  final double? currentPrice;

  const FuturesPositionCalculator({
    super.key,
    this.symbol,
    this.currentPrice,
  });

  @override
  ConsumerState<FuturesPositionCalculator> createState() =>
      _FuturesPositionCalculatorState();
}

class _FuturesPositionCalculatorState
    extends ConsumerState<FuturesPositionCalculator> {
  final _formKey = GlobalKey<FormState>();

  // Input controllers
  final _accountBalanceController = TextEditingController();
  final _riskPercentController = TextEditingController(text: '2.0');
  final _entryPriceController = TextEditingController();
  final _stopLossController = TextEditingController();
  final _leverageController = TextEditingController(text: '10');

  // Calculation results
  double? _positionSize;
  double? _contractQuantity;
  double? _marginRequired;
  double? _liquidationPrice;
  double? _maxLoss;
  double? _riskRewardRatio;

  bool _isCalculating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.currentPrice != null) {
      _entryPriceController.text = widget.currentPrice!.toStringAsFixed(4);
    }
    _loadAccountBalance();
  }

  @override
  void dispose() {
    _accountBalanceController.dispose();
    _riskPercentController.dispose();
    _entryPriceController.dispose();
    _stopLossController.dispose();
    _leverageController.dispose();
    super.dispose();
  }

  Future<void> _loadAccountBalance() async {
    try {
      final mcpService = ref.read(mcpServiceProvider);
      final result = await mcpService.callTool(
        toolName: 'get_balance',
        arguments: {'exchange': 'kucoin'},
      );

      if (result['USDT'] != null) {
        final balance =
            (result['USDT']['available'] as num?)?.toDouble() ?? 0.0;
        _accountBalanceController.text = balance.toStringAsFixed(2);
      }
    } catch (e) {
      LoggingService.instance.error(
        'Failed to load account balance: $e',
        tag: 'FuturesPositionCalculator',
      );
    }
  }

  void _calculatePosition() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isCalculating = true;
      _error = null;
    });

    try {
      final accountBalance = double.parse(_accountBalanceController.text);
      final riskPercent = double.parse(_riskPercentController.text);
      final entryPrice = double.parse(_entryPriceController.text);
      final stopLoss = double.parse(_stopLossController.text);
      final leverage = double.parse(_leverageController.text);

      // Validate inputs
      if (entryPrice <= 0 || stopLoss <= 0 || leverage <= 0) {
        throw Exception('All prices and leverage must be positive');
      }

      if (riskPercent <= 0 || riskPercent > 100) {
        throw Exception('Risk percentage must be between 0 and 100');
      }

      // Calculate risk amount
      final riskAmount = accountBalance * (riskPercent / 100);

      // Calculate price difference (risk per contract)
      final priceRisk = (entryPrice - stopLoss).abs();
      if (priceRisk == 0) {
        throw Exception('Entry price and stop loss cannot be the same');
      }

      // Calculate position size based on risk
      final basePositionSize = riskAmount / priceRisk;

      // Apply leverage to get actual position size
      _positionSize = basePositionSize * leverage;

      // Calculate contract quantity (for futures, this is usually the same as position size)
      _contractQuantity = _positionSize;

      // Calculate margin required
      _marginRequired = (_positionSize! * entryPrice) / leverage;

      // Calculate maximum loss
      _maxLoss = riskAmount;

      // Calculate liquidation price (simplified calculation)
      // For long positions: liquidation = entry - (margin / position_size)
      // For short positions: liquidation = entry + (margin / position_size)
      final isLong = entryPrice > stopLoss;
      if (isLong) {
        _liquidationPrice = entryPrice - (_marginRequired! / _positionSize!);
      } else {
        _liquidationPrice = entryPrice + (_marginRequired! / _positionSize!);
      }

      // Calculate risk-reward ratio (if take profit is implied)
      _riskRewardRatio =
          1.0; // Default 1:1, could be enhanced with take profit input

      LoggingService.instance.info(
        'Position calculated successfully',
        tag: 'FuturesPositionCalculator',
        context: {
          'position_size': _positionSize,
          'margin_required': _marginRequired,
          'max_loss': _maxLoss,
        },
      );
    } catch (e) {
      setState(() {
        _error = e.toString();
      });

      LoggingService.instance.error(
        'Position calculation failed: $e',
        tag: 'FuturesPositionCalculator',
      );
    } finally {
      setState(() {
        _isCalculating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.calculate,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Futures Position Calculator',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (widget.symbol != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.symbol!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Input fields
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _accountBalanceController,
                      decoration: const InputDecoration(
                        labelText: 'Account Balance (USDT)',
                        border: OutlineInputBorder(),
                        prefixText: '\$ ',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*')),
                      ],
                      validator: (value) {
                        if (value?.isEmpty == true) return 'Required';
                        final balance = double.tryParse(value!);
                        if (balance == null || balance <= 0) {
                          return 'Invalid balance';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _riskPercentController,
                      decoration: const InputDecoration(
                        labelText: 'Risk %',
                        border: OutlineInputBorder(),
                        suffixText: '%',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*')),
                      ],
                      validator: (value) {
                        if (value?.isEmpty == true) return 'Required';
                        final risk = double.tryParse(value!);
                        if (risk == null || risk <= 0 || risk > 100) {
                          return 'Invalid risk %';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _entryPriceController,
                      decoration: const InputDecoration(
                        labelText: 'Entry Price',
                        border: OutlineInputBorder(),
                        prefixText: '\$ ',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*')),
                      ],
                      validator: (value) {
                        if (value?.isEmpty == true) return 'Required';
                        final price = double.tryParse(value!);
                        if (price == null || price <= 0) return 'Invalid price';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stopLossController,
                      decoration: const InputDecoration(
                        labelText: 'Stop Loss',
                        border: OutlineInputBorder(),
                        prefixText: '\$ ',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*')),
                      ],
                      validator: (value) {
                        if (value?.isEmpty == true) return 'Required';
                        final price = double.tryParse(value!);
                        if (price == null || price <= 0) return 'Invalid price';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _leverageController,
                decoration: const InputDecoration(
                  labelText: 'Leverage',
                  border: OutlineInputBorder(),
                  suffixText: 'x',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                validator: (value) {
                  if (value?.isEmpty == true) return 'Required';
                  final leverage = double.tryParse(value!);
                  if (leverage == null || leverage <= 0 || leverage > 100) {
                    return 'Invalid leverage (1-100x)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Calculate button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isCalculating ? null : _calculatePosition,
                  icon: _isCalculating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.calculate),
                  label: Text(
                      _isCalculating ? 'Calculating...' : 'Calculate Position'),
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
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Results
              if (_positionSize != null) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),

                Text(
                  'Calculation Results',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                _buildResultRow(
                  theme,
                  'Position Size',
                  '\${_positionSize!.toStringAsFixed(2)}',
                  Colors.blue,
                ),
                _buildResultRow(
                  theme,
                  'Contract Quantity',
                  _contractQuantity!.toStringAsFixed(4),
                  Colors.blue,
                ),
                _buildResultRow(
                  theme,
                  'Margin Required',
                  '\${_marginRequired!.toStringAsFixed(2)}',
                  Colors.orange,
                ),
                _buildResultRow(
                  theme,
                  'Max Loss',
                  '\${_maxLoss!.toStringAsFixed(2)}',
                  Colors.red,
                ),
                _buildResultRow(
                  theme,
                  'Liquidation Price',
                  '\${_liquidationPrice!.toStringAsFixed(4)}',
                  Colors.red,
                ),
                _buildResultRow(
                  theme,
                  'Risk/Reward Ratio',
                  '1:${_riskRewardRatio!.toStringAsFixed(1)}',
                  Colors.green,
                ),

                const SizedBox(height: 16),

                // Risk warning
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber,
                          color: Colors.orange, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'This is a calculation tool. Always verify calculations and consider market conditions before trading.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.orange,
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
    );
  }

  Widget _buildResultRow(
      ThemeData theme, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
