import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stop_loss_order.dart';
import '../providers/stop_loss_provider.dart';

/// Form widget for creating new stop-loss orders
class StopLossForm extends ConsumerStatefulWidget {
  const StopLossForm({super.key});

  @override
  ConsumerState<StopLossForm> createState() => _StopLossFormState();
}

class _StopLossFormState extends ConsumerState<StopLossForm> {
  final _formKey = GlobalKey<FormState>();
  final _symbolController = TextEditingController();
  final _triggerPriceController = TextEditingController();
  final _trailingPercentController = TextEditingController();

  String _selectedSide = 'long';
  StopLossType _selectedType = StopLossType.percentage;
  StopLossCondition _selectedCondition = StopLossCondition.markPrice;
  bool _isCreating = false;

  @override
  void dispose() {
    _symbolController.dispose();
    _triggerPriceController.dispose();
    _trailingPercentController.dispose();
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
            'Create Stop-Loss Order',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Set up advanced stop-loss protection for your positions.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          const SizedBox(height: 24),

          // Basic Configuration
          _buildBasicConfigSection(),
          const SizedBox(height: 24),

          // Stop-Loss Type
          _buildTypeSection(),
          const SizedBox(height: 24),

          // Advanced Settings
          _buildAdvancedSection(),
          const SizedBox(height: 32),

          // Create Button
          _buildCreateButton(),
        ],
      ),
    );
  }

  Widget _buildBasicConfigSection() {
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
                  'Basic Configuration',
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
                labelText: 'Symbol',
                hintText: 'e.g., BTCUSDTM',
                prefixIcon: Icon(Icons.currency_bitcoin),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a symbol';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedSide,
                    decoration: const InputDecoration(
                      labelText: 'Position Side',
                      prefixIcon: Icon(Icons.swap_vert),
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'long', child: Text('LONG')),
                      DropdownMenuItem(value: 'short', child: Text('SHORT')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedSide = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _triggerPriceController,
                    decoration: const InputDecoration(
                      labelText: 'Trigger Price',
                      hintText: '0.00',
                      prefixIcon: Icon(Icons.price_change),
                      border: OutlineInputBorder(),
                      prefixText: '\$',
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter price';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Invalid price';
                      }
                      return null;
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

  Widget _buildTypeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.shield,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Stop-Loss Type',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<StopLossType>(
              initialValue: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Type',
                border: OutlineInputBorder(),
              ),
              items: StopLossType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(type.displayName),
                      Text(
                        type.description,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                });
              },
            ),
            if (_selectedType == StopLossType.trailing) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _trailingPercentController,
                decoration: const InputDecoration(
                  labelText: 'Trailing Percentage',
                  hintText: '2.0',
                  prefixIcon: Icon(Icons.trending_up),
                  border: OutlineInputBorder(),
                  suffixText: '%',
                  helperText: 'Distance to trail behind the price',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                validator: (value) {
                  if (_selectedType == StopLossType.trailing) {
                    if (value == null || value.isEmpty) {
                      return 'Enter trailing percentage';
                    }
                    final percent = double.tryParse(value);
                    if (percent == null || percent <= 0 || percent > 50) {
                      return 'Enter 0.1-50%';
                    }
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.tune,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Advanced Settings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<StopLossCondition>(
              initialValue: _selectedCondition,
              decoration: const InputDecoration(
                labelText: 'Trigger Condition',
                border: OutlineInputBorder(),
                helperText: 'Price type to monitor for trigger',
              ),
              items: StopLossCondition.values.map((condition) {
                return DropdownMenuItem(
                  value: condition,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(condition.displayName),
                      Text(
                        condition.description,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCondition = value!;
                });
              },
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
        onPressed: _isCreating ? null : _createStopLossOrder,
        icon: _isCreating
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.shield),
        label:
            Text(_isCreating ? 'Creating Order...' : 'Create Stop-Loss Order'),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Future<void> _createStopLossOrder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final success =
          await ref.read(stopLossProvider.notifier).createStopLossOrder(
                symbol: _symbolController.text.toUpperCase(),
                side: _selectedSide,
                type: _selectedType,
                triggerPrice: double.parse(_triggerPriceController.text),
                trailingPercent: _selectedType == StopLossType.trailing
                    ? double.tryParse(_trailingPercentController.text)
                    : null,
                condition: _selectedCondition,
              );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stop-loss order created successfully!'),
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
    _triggerPriceController.clear();
    _trailingPercentController.clear();
    setState(() {
      _selectedSide = 'long';
      _selectedType = StopLossType.percentage;
      _selectedCondition = StopLossCondition.markPrice;
    });
  }
}
