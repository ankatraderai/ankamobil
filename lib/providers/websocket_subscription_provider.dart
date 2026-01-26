/// WebSocket Subscription Management Provider
///
/// Manages automatic WebSocket subscriptions for real-time data.
/// Handles subscription lifecycle, error recovery, and data routing.
library;

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/websocket_event.dart';
import '../services/logging_service.dart';
import 'services_provider.dart';
import 'websocket_provider.dart';

/// Provider for real-time price updates
final realtimePriceUpdatesProvider =
    StateNotifierProvider<RealtimePriceNotifier, Map<String, PriceUpdate>>(
        (ref) {
  return RealtimePriceNotifier(ref);
});

/// Notifier for real-time price updates
class RealtimePriceNotifier extends StateNotifier<Map<String, PriceUpdate>> {
  final Ref _ref;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _tradeSubscription;

  RealtimePriceNotifier(this._ref) : super({}) {
    _startListening();
  }

  void _startListening() {
    // Listen to position updates for price changes
    _positionSubscription =
        _ref.read(positionUpdatesStreamProvider.future).asStream().listen(
      (position) {
        final priceUpdate = PriceUpdate(
          symbol: position.symbol,
          price: position.currentPrice,
          timestamp: DateTime.now(),
          source: 'position_update',
        );

        state = {
          ...state,
          position.symbol: priceUpdate,
        };
      },
      onError: (error) {
        LoggingService.instance.error('Position updates stream error: $error',
            tag: 'WebSocketSubscription');
      },
    );

    // Listen to trade execution for immediate price updates
    _tradeSubscription =
        _ref.read(tradeExecutionStreamProvider.future).asStream().listen(
      (trade) {
        final priceUpdate = PriceUpdate(
          symbol: trade.symbol,
          price: trade.price,
          timestamp: DateTime.now(),
          source: 'trade_execution',
        );

        state = {
          ...state,
          trade.symbol: priceUpdate,
        };
      },
      onError: (error) {
        LoggingService.instance.error('Trade execution stream error: $error',
            tag: 'WebSocketSubscription');
      },
    );
  }

  /// Get latest price for symbol
  PriceUpdate? getLatestPrice(String symbol) {
    return state[symbol];
  }

  /// Check if price data is fresh (< 30 seconds old)
  bool isPriceFresh(String symbol) {
    final priceUpdate = state[symbol];
    if (priceUpdate == null) return false;

    final age = DateTime.now().difference(priceUpdate.timestamp);
    return age.inSeconds < 30;
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _tradeSubscription?.cancel();
    super.dispose();
  }
}

/// Real-time price update model
class PriceUpdate {
  final String symbol;
  final double price;
  final DateTime timestamp;
  final String source;

  PriceUpdate({
    required this.symbol,
    required this.price,
    required this.timestamp,
    required this.source,
  });

  /// Age of the price update
  Duration get age => DateTime.now().difference(timestamp);

  /// Whether the price update is considered fresh
  bool get isFresh => age.inSeconds < 30;
}

/// Provider for WebSocket subscription management
final websocketSubscriptionManagerProvider =
    Provider<WebSocketSubscriptionManager>((ref) {
  return WebSocketSubscriptionManager(ref);
});

/// WebSocket subscription manager
class WebSocketSubscriptionManager {
  final Ref _ref;
  Timer? _subscriptionTimer;
  final Set<String> _activeSubscriptions = {};

  WebSocketSubscriptionManager(this._ref) {
    _startSubscriptionManagement();
  }

  /// Start automatic subscription management
  void _startSubscriptionManagement() {
    // Listen to connection state changes
    _ref.listen(websocketConnectionStateProvider, (previous, next) {
      if (next == WebSocketConnectionState.connected &&
          previous != WebSocketConnectionState.connected) {
        // Connection established - subscribe to default channels
        _subscribeToDefaultChannels();
      }
    });

    // Start periodic subscription check
    _subscriptionTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _checkAndMaintainSubscriptions(),
    );
  }

  /// Subscribe to default channels for real-time updates
  Future<void> _subscribeToDefaultChannels() async {
    final wsService = _ref.read(websocketServiceProvider);

    try {
      // Subscribe to essential channels
      final defaultChannels = [
        'positions', // Position updates
        'trades', // Trade execution
        'metrics', // Performance metrics
        'alerts', // System alerts
        'kill_switch', // Emergency stop events
      ];

      await wsService.subscribe(defaultChannels);

      _activeSubscriptions.addAll(defaultChannels);

      // Log successful subscription
      LoggingService.instance.info(
          '✅ WebSocket subscribed to ${defaultChannels.length} channels',
          tag: 'WebSocketSubscription');
    } catch (e) {
      LoggingService.instance.error('❌ WebSocket subscription failed: $e',
          tag: 'WebSocketSubscription');
    }
  }

  /// Check and maintain active subscriptions
  Future<void> _checkAndMaintainSubscriptions() async {
    final wsService = _ref.read(websocketServiceProvider);

    if (!wsService.isConnected) {
      return;
    }

    try {
      // Get current subscriptions from service
      final currentSubscriptions = wsService.getSubscribedChannels();

      // Update active subscriptions
      _activeSubscriptions.clear();
      _activeSubscriptions.addAll(currentSubscriptions);
    } catch (e) {
      LoggingService.instance.error('Failed to check subscriptions: $e',
          tag: 'WebSocketSubscription');
    }
  }

  /// Subscribe to additional channel
  Future<void> subscribeToChannel(String channel) async {
    final wsService = _ref.read(websocketServiceProvider);

    try {
      await wsService.subscribe([channel]);
      _activeSubscriptions.add(channel);
    } catch (e) {
      LoggingService.instance.error('Failed to subscribe to $channel: $e',
          tag: 'WebSocketSubscription');
    }
  }

  /// Unsubscribe from channel
  Future<void> unsubscribeFromChannel(String channel) async {
    final wsService = _ref.read(websocketServiceProvider);

    try {
      await wsService.unsubscribe([channel]);
      _activeSubscriptions.remove(channel);
    } catch (e) {
      LoggingService.instance.error('Failed to unsubscribe from $channel: $e',
          tag: 'WebSocketSubscription');
    }
  }

  /// Get active subscriptions
  List<String> get activeSubscriptions => _activeSubscriptions.toList();

  /// Dispose resources
  void dispose() {
    _subscriptionTimer?.cancel();
    _activeSubscriptions.clear();
  }
}

/// Provider for active WebSocket subscriptions
///
/// Fetches and manages the list of active WebSocket subscriptions
/// Requirements: 5.1, 5.3
final activeWebSocketSubscriptionsProvider =
    FutureProvider<List<WebSocketSubscription>>((ref) async {
  try {
    final mcpService = ref.watch(mcpServiceProvider);

    // Get active subscriptions via MCP tool
    final result = await mcpService.getActiveSubscriptions();

    // Parse subscriptions from result
    final subscriptionsList = result['subscriptions'] as List? ?? [];

    return subscriptionsList.map((sub) {
      return WebSocketSubscription(
        id: sub['id'] as String? ?? '',
        channel: sub['channel'] as String? ?? '',
        type: sub['type'] as String? ?? 'unknown',
        symbol: sub['symbol'] as String?,
        subscribedAt:
            DateTime.tryParse(sub['subscribed_at'] as String? ?? '') ??
                DateTime.now(),
      );
    }).toList();
  } catch (e) {
    LoggingService.instance.error(
      'Error fetching active subscriptions: $e',
      tag: 'WebSocketSubscription',
    );
    // Return empty list on error
    return [];
  }
});

/// WebSocket Subscription model
class WebSocketSubscription {
  final String id;
  final String channel;
  final String type;
  final String? symbol;
  final DateTime subscribedAt;

  const WebSocketSubscription({
    required this.id,
    required this.channel,
    required this.type,
    this.symbol,
    required this.subscribedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'channel': channel,
      'type': type,
      'symbol': symbol,
      'subscribed_at': subscribedAt.toIso8601String(),
    };
  }

  factory WebSocketSubscription.fromJson(Map<String, dynamic> json) {
    return WebSocketSubscription(
      id: json['id'] as String,
      channel: json['channel'] as String,
      type: json['type'] as String,
      symbol: json['symbol'] as String?,
      subscribedAt: DateTime.parse(json['subscribed_at'] as String),
    );
  }
}
