/// Market Price Provider
///
/// Manages real-time market price updates from WebSocket
library;

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/market_price.dart';
import '../services/logging_service.dart';
import 'services_provider.dart';

/// Provider for market price updates
final marketPriceProvider =
    StateNotifierProvider<MarketPriceNotifier, Map<String, MarketPrice>>((ref) {
  return MarketPriceNotifier(ref);
});

/// Notifier for market price updates
class MarketPriceNotifier extends StateNotifier<Map<String, MarketPrice>> {
  final Ref _ref;
  StreamSubscription? _marketPriceSubscription;

  MarketPriceNotifier(this._ref) : super({}) {
    _startListening();
  }

  void _startListening() {
    final wsService = _ref.read(websocketServiceProvider);

    LoggingService.instance.info(
      'MarketPriceNotifier: Starting to listen to market price updates',
      tag: 'MarketPrice',
    );

    // Listen to market price updates
    _marketPriceSubscription = wsService.marketPriceUpdates.listen(
      (message) {
        LoggingService.instance.debug(
          'MarketPriceNotifier: Received message: $message',
          tag: 'MarketPrice',
        );

        final type = message['type'] as String;

        if (type == 'update') {
          // Single price update
          final data = message['data'] as Map<String, dynamic>;
          final price = MarketPrice.fromJson(data);

          state = {
            ...state,
            price.symbol: price,
          };

          LoggingService.instance.info(
            '💰 Market price updated in state: ${price.symbol} = \$${price.price}',
            tag: 'MarketPrice',
          );
        } else if (type == 'snapshot') {
          // Snapshot of multiple prices
          final symbols = message['data'] as List;
          final newState = {...state};

          for (var symbolData in symbols) {
            final price =
                MarketPrice.fromJson(symbolData as Map<String, dynamic>);
            newState[price.symbol] = price;
          }

          state = newState;

          LoggingService.instance.info(
            'Market price snapshot received: ${symbols.length} symbols',
            tag: 'MarketPrice',
          );
        } else if (type == 'error') {
          // Error for specific symbol
          final data = message['data'] as Map<String, dynamic>;
          final symbol = data['symbol'] as String?;
          final error = data['error'] as String?;

          LoggingService.instance.warning(
            'Market price error for $symbol: $error',
            tag: 'MarketPrice',
          );
        }
      },
      onError: (error) {
        LoggingService.instance.error(
          'Market price stream error: $error',
          tag: 'MarketPrice',
        );
      },
    );
  }

  /// Subscribe to market prices for specific symbols
  Future<void> subscribeToSymbols(List<String> symbols) async {
    if (symbols.isEmpty) {
      LoggingService.instance.warning(
        'No symbols provided for market price subscription',
        tag: 'MarketPrice',
      );
      return;
    }

    final wsService = _ref.read(websocketServiceProvider);

    try {
      await wsService.subscribe(['market_prices'], symbols: symbols);

      LoggingService.instance.info(
        'Subscribed to market prices for: ${symbols.join(', ')}',
        tag: 'MarketPrice',
      );
    } catch (e) {
      LoggingService.instance.error(
        'Failed to subscribe to market prices: $e',
        tag: 'MarketPrice',
      );
    }
  }

  /// Get latest price for symbol
  MarketPrice? getLatestPrice(String symbol) {
    return state[symbol];
  }

  /// Check if price data is fresh (< 30 seconds old)
  bool isPriceFresh(String symbol) {
    final price = state[symbol];
    if (price == null) return false;
    return price.isFresh;
  }

  /// Get all symbols with prices
  List<String> get symbols => state.keys.toList();

  @override
  void dispose() {
    _marketPriceSubscription?.cancel();
    super.dispose();
  }
}
