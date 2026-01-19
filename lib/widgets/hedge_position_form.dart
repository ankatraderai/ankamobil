import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hedge_position.dart';
import '../providers/hedge_mode_provider.dart';

/// Form widget for creating new hedge positions
///
/// Allows users to configure:
/// - Symbol and market selection
/// - Position sizes for LONG and SHORT sides
/// - Leverage and margin mode
/// - Hedge strategy and target ratio
/// - Risk management parameters
class HedgePositionForm extends ConsumerStatefulWidget {
  const HedgePositionForm({super.key});

  @override
  ConsumerState<HedgePositionForm> createState() => _HedgePositionFormState();
}

class _HedgePositionFormState extends ConsumerState<HedgePositionForm> {
  final _formKey = GlobalKey<FormState>();
  final _symbolController = TextEditingController();
  final _longSizeController = TextEditingController();
  final _shortSizeController = TextEditingController();
  final _leverageController = TextEditingController(text: '10');
  final _targetRatioController = TextEditingController(text: '1.0');

  HedgeStrategy _selectedStrategy = HedgeStrategy.deltaNeutral;
  String _selectedMarginMode = 'ISOLATED';
  bool _isCreating = false;

  @override
  void dispose() {
    _symbolController.dispose();
    _longSizeController.dispose();
    _shortSizeController.dispose();
    _leverageController.dispose();
    _targetRatioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Hedge Position',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a hedge position with simultaneous LONG and SHORT positions for the same symbol.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          const SizedBox(height: 24),

          // Symbol Selection
          _buildSymbolSection(),
          const SizedBox(height: 24),

          // Position Sizes
          _buildPositionSizesSection(),
          const SizedBox(height: 24),

          // Trading Parameters
          _buildTradingParametersSection(),
          const SizedBox(height: 24),

          // Hedge Strategy
          _buildHedgeStrategySection(),
          const SizedBox(height: 24),

          // Risk Management
          _buildRiskManagementSection(),
          const SizedBox(height: 32),

          // Create Button
          _buildCreateButton(),
        ],
      ),
    );
  }

  Widget _buildSymbolSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.currency_bitcoin,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Symbol Selection',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _symbolController,
              decoration: const InputDecoration(
                labelText: 'Trading Symbol',
                hintText: 'e.g., BTCUSDTM, ETHUSDTM',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a trading symbol';
                }
                if (!value.toUpperCase().endsWith('M')) {
                  return 'Please use futures symbol format (ending with M)';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the futures symbol you want to hedge (e.g., BTCUSDTM for Bitcoin futures)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPositionSizesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.balance,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Position Sizes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _longSizeController,
                    decoration: const InputDecoration(
                      labelText: 'LONG Size',
                      hintText: '0.001',
                      prefixIcon: Icon(Icons.trending_up, color: Colors.green),
                      border: OutlineInputBorder(),
                      suffixText: 'BTC',
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter LONG size';
                      }
                      final size = double.tryParse(value);
                      if (size == null || size <= 0) {
                        return 'Invalid size';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _shortSizeController,
                    decoration: const InputDecoration(
                      labelText: 'SHORT Size',
                      hintText: '0.001',
                      prefixIcon: Icon(Icons.trending_down, color: Colors.red),
                      border: OutlineInputBorder(),
                      suffixText: 'BTC',
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter SHORT size';
                      }
                      final size = double.tryParse(value);
                      if (size == null || size <= 0) {
                        return 'Invalid size';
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
                TextButton.icon(
                  onPressed: _syncSizes,
                  icon: const Icon(Icons.sync, size: 16),
                  label: const Text('Sync Sizes'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _calculateOptimalSizes,
                  icon: const Icon(Icons.auto_fix_high, size: 16),
                  label: const Text('Auto Calculate'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTradingParametersSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.settings,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Trading Parameters',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _leverageController,
                    decoration: const InputDecoration(
                      labelText: 'Leverage',
                      hintText: '10',
                      prefixIcon: Icon(Icons.speed),
                      border: OutlineInputBorder(),
                      suffixText: 'x',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter leverage';
                      }
                      final leverage = int.tryParse(value);
                      if (leverage == null || leverage < 1 || leverage > 100) {
                        return '1-100x only';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedMarginMode,
                    decoration: const InputDecoration(
                      labelText: 'Margin Mode',
                      prefixIcon: Icon(Icons.account_balance),
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'ISOLATED',
                        child: Text('Isolated'),
                      ),
                      DropdownMenuItem(
                        value: 'CROSS',
                        child: Text('Cross'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedMarginMode = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHedgeStrategySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.psychology,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hedge Strategy',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<HedgeStrategy>(
              initialValue: _selectedStrategy,
              decoration: const InputDecoration(
                labelText: 'Strategy Type',
                prefixIcon: Icon(Icons.psychology),
                border: OutlineInputBorder(),
              ),
              items: HedgeStrategy.values.map((strategy) {
                return DropdownMenuItem(
                  value: strategy,
                  child: Text(strategy.displayName),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStrategy = value!;
                });
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _targetRatioController,
              decoration: const InputDecoration(
                labelText: 'Target Hedge Ratio',
                hintText: '1.0',
                prefixIcon: Icon(Icons.gps_fixed),
                border: OutlineInputBorder(),
                helperText: '1.0 = equal size, 0.5 = half size short',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter target ratio';
                }
                final ratio = double.tryParse(value);
                if (ratio == null || ratio <= 0 || ratio > 10) {
                  return 'Ratio must be 0.1-10.0';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskManagementSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.security,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Risk Management',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info, color: Colors.blue, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Estimated Margin Required',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _calculateEstimatedMargin(),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.orange, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Risk Warning',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Hedge positions involve complex risk management. Ensure you understand the strategy before proceeding.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _isCreating ? null : _createHedgePosition,
        icon: _isCreating
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add_circle),
        label: Text(
            _isCreating ? 'Creating Position...' : 'Create Hedge Position'),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  void _syncSizes() {
    if (_longSizeController.text.isNotEmpty) {
      _shortSizeController.text = _longSizeController.text;
    } else if (_shortSizeController.text.isNotEmpty) {
      _longSizeController.text = _shortSizeController.text;
    }
  }

  void _calculateOptimalSizes() {
    // This would integrate with the MCP service to calculate optimal sizes
    // For now, we'll use a simple default
    _longSizeController.text = '0.001';
    _shortSizeController.text = '0.001';
  }

  String _calculateEstimatedMargin() {
    final longSize = double.tryParse(_longSizeController.text) ?? 0;
    final shortSize = double.tryParse(_shortSizeController.text) ?? 0;
    final leverage = int.tryParse(_leverageController.text) ?? 10;

    if (longSize == 0 && shortSize == 0) {
      return 'Enter position sizes to calculate margin';
    }

    // Estimate using BTC price of $50,000 (this would come from real price data)
    const estimatedPrice = 50000.0;
    final longMargin = (longSize * estimatedPrice) / leverage;
    final shortMargin = (shortSize * estimatedPrice) / leverage;
    final totalMargin = longMargin + shortMargin;

    return '\$${totalMargin.toStringAsFixed(2)} (estimated at \$${estimatedPrice.toStringAsFixed(0)} BTC price)';
  }

  Future<void> _createHedgePosition() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final success =
          await ref.read(hedgeModeProvider.notifier).createHedgePosition(
                symbol: _symbolController.text.toUpperCase(),
                longSize: double.parse(_longSizeController.text),
                shortSize: double.parse(_shortSizeController.text),
                leverage: int.parse(_leverageController.text),
                strategy: _selectedStrategy,
                targetHedgeRatio: double.parse(_targetRatioController.text),
                marginMode: _selectedMarginMode,
              );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hedge position created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        _clearForm();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  void _clearForm() {
    _symbolController.clear();
    _longSizeController.clear();
    _shortSizeController.clear();
    _leverageController.text = '10';
    _targetRatioController.text = '1.0';
    setState(() {
      _selectedStrategy = HedgeStrategy.deltaNeutral;
      _selectedMarginMode = 'ISOLATED';
    });
  }
}
