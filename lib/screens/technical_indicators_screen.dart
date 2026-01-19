/// Technical Indicators Screen
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../widgets/websocket_status_indicator.dart';
import '../widgets/realtime_price_widget.dart';

class TechnicalIndicatorsScreen extends ConsumerStatefulWidget {
  final String symbol;
  final String exchange;

  const TechnicalIndicatorsScreen({
    super.key,
    required this.symbol,
    this.exchange = 'kucoin',
  });

  @override
  ConsumerState<TechnicalIndicatorsScreen> createState() =>
      _TechnicalIndicatorsScreenState();
}

class _TechnicalIndicatorsScreenState
    extends ConsumerState<TechnicalIndicatorsScreen> {
  Map<String, dynamic> _indicatorData = {};
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadIndicators();
    });
  }

  Future<void> _loadIndicators() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);

      final rsi = await mcpService.calculateRSI(
        symbol: widget.symbol,
        exchange: widget.exchange,
      );

      final macd = await mcpService.calculateMACD(
        symbol: widget.symbol,
        exchange: widget.exchange,
      );

      setState(() {
        _indicatorData = {
          'rsi': rsi,
          'macd': macd,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Technical Analysis - ${widget.symbol}'),
        actions: [
          const WebSocketStatusIndicator(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadIndicators,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: RealtimePriceCard(
              symbol: widget.symbol,
              title: '${widget.symbol} - ${widget.exchange.toUpperCase()}',
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text('Error: $_error'))
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _buildRSICard(),
                          const SizedBox(height: 16),
                          _buildMACDCard(),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildRSICard() {
    final rsiData = _indicatorData['rsi'];
    if (rsiData == null) return const Card(child: Text('Loading RSI...'));

    final rsi = rsiData['rsi']?.toDouble() ?? 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('RSI',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Value: ${rsi.toStringAsFixed(2)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildMACDCard() {
    final macdData = _indicatorData['macd'];
    if (macdData == null) return const Card(child: Text('Loading MACD...'));

    final macd = macdData['macd']?.toDouble() ?? 0.0;
    final signal = macdData['signal']?.toDouble() ?? 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('MACD',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('MACD: ${macd.toStringAsFixed(4)}'),
            Text('Signal: ${signal.toStringAsFixed(4)}'),
          ],
        ),
      ),
    );
  }
}
