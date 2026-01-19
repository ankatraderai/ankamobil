import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/price_alert.dart';
import '../providers/alert_provider.dart';

/// Diálogo para crear una nueva alerta de precio
class CreateAlertDialog extends ConsumerStatefulWidget {
  const CreateAlertDialog({super.key});

  @override
  ConsumerState<CreateAlertDialog> createState() => _CreateAlertDialogState();
}

class _CreateAlertDialogState extends ConsumerState<CreateAlertDialog> {
  final _formKey = GlobalKey<FormState>();
  final _symbolController = TextEditingController();
  final _priceController = TextEditingController();
  final _messageController = TextEditingController();

  String _selectedExchange = 'kucoin';
  AlertType _selectedType = AlertType.price;
  AlertCondition _selectedCondition = AlertCondition.above;
  bool _isLoading = false;

  final List<String> _exchanges = ['kucoin', 'binance', 'coinbase'];
  final List<String> _popularSymbols = [
    'BTC-USDT',
    'ETH-USDT',
    'BNB-USDT',
    'ADA-USDT',
    'SOL-USDT',
    'DOT-USDT',
    'MATIC-USDT',
    'AVAX-USDT',
  ];

  @override
  void dispose() {
    _symbolController.dispose();
    _priceController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Crear Alerta de Precio'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Símbolo
                const Text(
                  'Símbolo',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _symbolController,
                  decoration: const InputDecoration(
                    hintText: 'Ej: BTC-USDT',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.currency_bitcoin),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa un símbolo';
                    }
                    if (!value.contains('-')) {
                      return 'Formato: BASE-QUOTE (ej: BTC-USDT)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),

                // Símbolos populares
                Wrap(
                  spacing: 8,
                  children: _popularSymbols
                      .map((symbol) => ActionChip(
                            label: Text(symbol),
                            onPressed: () {
                              _symbolController.text = symbol;
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),

                // Exchange
                const Text(
                  'Exchange',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedExchange,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.swap_horiz),
                  ),
                  items: _exchanges
                      .map((exchange) => DropdownMenuItem(
                            value: exchange,
                            child: Text(exchange.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedExchange = value);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Tipo de alerta
                const Text(
                  'Tipo de Alerta',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<AlertType>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: AlertType.values
                      .map((type) => DropdownMenuItem(
                            value: type,
                            child: Row(
                              children: [
                                Text(type.icon),
                                const SizedBox(width: 8),
                                Text(type.displayName),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedType = value);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Condición y precio
                Row(
                  children: [
                    // Condición
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Condición',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<AlertCondition>(
                            initialValue: _selectedCondition,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            items: AlertCondition.values
                                .map((condition) => DropdownMenuItem(
                                      value: condition,
                                      child: Row(
                                        children: [
                                          Text(condition.symbol),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              condition.displayName,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedCondition = value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Precio objetivo
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Precio Objetivo',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _priceController,
                            decoration: const InputDecoration(
                              hintText: '0.00',
                              border: OutlineInputBorder(),
                              prefixText: '\$ ',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d*')),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ingresa precio';
                              }
                              final price = double.tryParse(value);
                              if (price == null || price <= 0) {
                                return 'Precio inválido';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Mensaje personalizado (opcional)
                const Text(
                  'Mensaje Personalizado (Opcional)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText:
                        'Mensaje que aparecerá cuando se dispare la alerta',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.message),
                  ),
                  maxLines: 2,
                  maxLength: 200,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _createAlert,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Crear Alerta'),
        ),
      ],
    );
  }

  Future<void> _createAlert() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final price = double.parse(_priceController.text);
      final message = _messageController.text.trim();

      await ref.read(priceAlertsProvider.notifier).createAlert(
            symbol: _symbolController.text.trim().toUpperCase(),
            exchange: _selectedExchange,
            type: _selectedType,
            targetPrice: price,
            condition: _selectedCondition,
            message: message.isEmpty ? null : message,
          );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alerta creada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear alerta: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
