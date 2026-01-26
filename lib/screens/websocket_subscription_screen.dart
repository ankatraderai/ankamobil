import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/websocket_provider.dart';
import '../providers/websocket_subscription_provider.dart';
import '../providers/services_provider.dart';
import '../models/websocket_event.dart';

/// WebSocket Subscription Management Screen
///
/// Provides comprehensive WebSocket subscription management:
/// - View all active subscriptions
/// - Subscribe/unsubscribe to market data
/// - Monitor WebSocket connection status
/// - View resource usage warnings
/// - Manage subscription lifecycle
///
/// Requirements: 5.1-5.6
class WebSocketSubscriptionScreen extends ConsumerStatefulWidget {
  const WebSocketSubscriptionScreen({super.key});

  @override
  ConsumerState<WebSocketSubscriptionScreen> createState() =>
      _WebSocketSubscriptionScreenState();
}

class _WebSocketSubscriptionScreenState
    extends ConsumerState<WebSocketSubscriptionScreen> {
  bool _isLoading = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    // Requirement 5.5: Monitor WebSocket status
    final connectionState = ref.watch(websocketConnectionStateProvider);
    final connectionStatus = ref.watch(websocketStatusProvider);
    final subscriptions = ref.watch(activeWebSocketSubscriptionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('WebSocket Subscriptions'),
        actions: [
          // Connection status indicator
          _buildConnectionIndicator(connectionState),
          const SizedBox(width: 8),
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _refreshSubscriptions,
            tooltip: 'Refresh subscriptions',
          ),
        ],
      ),
      body: Column(
        children: [
          // Connection status card
          _buildConnectionStatusCard(connectionState, connectionStatus),

          // Error display
          if (_error != null) _buildErrorCard(),

          // Subscriptions list (Requirement 5.1, 5.3)
          Expanded(
            child: subscriptions.when(
              data: (subs) => _buildSubscriptionsList(subs),
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => _buildErrorState(error),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showSubscribeDialog,
        icon: const Icon(Icons.add),
        label: const Text('Subscribe'),
      ),
    );
  }

  Widget _buildConnectionIndicator(WebSocketConnectionState state) {
    Color color;
    IconData icon;

    switch (state) {
      case WebSocketConnectionState.connected:
        color = Colors.green;
        icon = Icons.wifi;
        break;
      case WebSocketConnectionState.connecting:
        color = Colors.orange;
        icon = Icons.wifi_tethering;
        break;
      case WebSocketConnectionState.unavailable:
        color = Colors.grey;
        icon = Icons.cloud_off;
        break;
      case WebSocketConnectionState.disconnected:
        color = Colors.red;
        icon = Icons.wifi_off;
        break;
      case WebSocketConnectionState.error:
        color = Colors.red;
        icon = Icons.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            state.displayName,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionStatusCard(
    WebSocketConnectionState state,
    ConnectionStatus status,
  ) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.router,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'Connection Status',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                // Connection toggle
                if (state == WebSocketConnectionState.connected)
                  OutlinedButton.icon(
                    onPressed: _disconnect,
                    icon: const Icon(Icons.power_off, size: 16),
                    label: const Text('Disconnect'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  )
                else
                  FilledButton.icon(
                    onPressed: _connect,
                    icon: const Icon(Icons.power, size: 16),
                    label: const Text('Connect'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatusItem(
                    'Status',
                    status.message,
                    _getStatusColorFromEnum(status.color),
                  ),
                ),
                Expanded(
                  child: _buildStatusItem(
                    'Connection',
                    state.displayName,
                    _getStatusColor(state),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(WebSocketConnectionState state) {
    switch (state) {
      case WebSocketConnectionState.connected:
        return Colors.green;
      case WebSocketConnectionState.connecting:
        return Colors.orange;
      case WebSocketConnectionState.unavailable:
        return Colors.grey;
      case WebSocketConnectionState.disconnected:
        return Colors.grey;
      case WebSocketConnectionState.error:
        return Colors.red;
    }
  }

  Color _getStatusColorFromEnum(ConnectionStatusColor color) {
    switch (color) {
      case ConnectionStatusColor.success:
        return Colors.green;
      case ConnectionStatusColor.warning:
        return Colors.orange;
      case ConnectionStatusColor.error:
        return Colors.red;
    }
  }

  Widget _buildErrorCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _error = null),
              icon: const Icon(Icons.close, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionsList(List<WebSocketSubscription> subscriptions) {
    if (subscriptions.isEmpty) {
      return _buildEmptyState();
    }

    // Requirement 5.6: Show resource usage warning
    final hasWarning = subscriptions.length > 10;

    return Column(
      children: [
        if (hasWarning) _buildResourceWarning(subscriptions.length),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: subscriptions.length,
            itemBuilder: (context, index) {
              final subscription = subscriptions[index];
              return _buildSubscriptionCard(subscription);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResourceWarning(int count) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'High Resource Usage',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You have $count active subscriptions. Consider unsubscribing from unused channels to optimize performance.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.orange[800],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionCard(WebSocketSubscription subscription) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getSubscriptionColor(subscription.type),
          child: Icon(
            _getSubscriptionIcon(subscription.type),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          subscription.channel,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type: ${subscription.type}'),
            if (subscription.symbol != null)
              Text('Symbol: ${subscription.symbol}'),
            Text(
              'Subscribed: ${_formatTimestamp(subscription.subscribedAt)}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close, color: Colors.red),
          onPressed: () => _unsubscribe(subscription),
          tooltip: 'Unsubscribe',
        ),
      ),
    );
  }

  Color _getSubscriptionColor(String type) {
    switch (type.toLowerCase()) {
      case 'ticker':
        return Colors.blue;
      case 'trades':
        return Colors.green;
      case 'orderbook':
        return Colors.purple;
      case 'kline':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getSubscriptionIcon(String type) {
    switch (type.toLowerCase()) {
      case 'ticker':
        return Icons.show_chart;
      case 'trades':
        return Icons.swap_horiz;
      case 'orderbook':
        return Icons.list;
      case 'kline':
        return Icons.candlestick_chart;
      default:
        return Icons.subscriptions;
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.subscriptions_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Active Subscriptions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Subscribe to market data to receive real-time updates',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _showSubscribeDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Subscription'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error Loading Subscriptions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.red,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _refreshSubscriptions,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSubscribeDialog() {
    showDialog(
      context: context,
      builder: (context) => _SubscribeDialog(
        onSubscribe: _subscribe,
      ),
    );
  }

  Future<void> _subscribe(String exchange, String symbol, String type) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Requirement 5.2: Subscribe to market data via MCP
      final mcpService = ref.read(mcpServiceProvider);

      await mcpService.subscribeMarketData(
        action: 'subscribe',
        channel: type,
        symbol: symbol,
        exchange: exchange,
      );

      // Refresh subscriptions list
      ref.invalidate(activeWebSocketSubscriptionsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Subscribed to $symbol $type'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _error = 'Error subscribing: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _unsubscribe(WebSocketSubscription subscription) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unsubscribe'),
        content: Text(
          'Are you sure you want to unsubscribe from ${subscription.channel}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Unsubscribe'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Requirement 5.4: Unsubscribe via MCP
      final mcpService = ref.read(mcpServiceProvider);

      await mcpService.manageUserSubscriptions(
        action: 'unsubscribe',
        channel: subscription.type,
        symbol: subscription.symbol ?? '',
        exchange: 'kucoin',
      );

      // Refresh subscriptions list
      ref.invalidate(activeWebSocketSubscriptionsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Unsubscribed from ${subscription.channel}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _error = 'Error unsubscribing: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshSubscriptions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Requirement 5.3: Get active subscriptions
      ref.invalidate(activeWebSocketSubscriptionsProvider);
      await ref.read(activeWebSocketSubscriptionsProvider.future);
    } catch (e) {
      setState(() => _error = 'Error refreshing: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _connect() {
    ref.read(websocketConnectionStateProvider.notifier).connect();
  }

  void _disconnect() {
    ref.read(websocketConnectionStateProvider.notifier).disconnect();
  }
}

/// Dialog for subscribing to market data
class _SubscribeDialog extends StatefulWidget {
  final Function(String exchange, String symbol, String type) onSubscribe;

  const _SubscribeDialog({
    required this.onSubscribe,
  });

  @override
  State<_SubscribeDialog> createState() => _SubscribeDialogState();
}

class _SubscribeDialogState extends State<_SubscribeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _symbolController = TextEditingController(text: 'BTC-USDT');

  String _exchange = 'kucoin';
  String _type = 'ticker';

  @override
  void dispose() {
    _symbolController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Subscribe to Market Data'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _exchange,
              decoration: const InputDecoration(
                labelText: 'Exchange',
                prefixIcon: Icon(Icons.business),
              ),
              items: const [
                DropdownMenuItem(value: 'kucoin', child: Text('KuCoin')),
                DropdownMenuItem(value: 'binance', child: Text('Binance')),
                DropdownMenuItem(value: 'bybit', child: Text('Bybit')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _exchange = value);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _symbolController,
              decoration: const InputDecoration(
                labelText: 'Symbol',
                hintText: 'BTC-USDT',
                prefixIcon: Icon(Icons.currency_bitcoin),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a symbol';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Data Type',
                prefixIcon: Icon(Icons.data_usage),
              ),
              items: const [
                DropdownMenuItem(value: 'ticker', child: Text('Ticker')),
                DropdownMenuItem(value: 'trades', child: Text('Trades')),
                DropdownMenuItem(value: 'orderbook', child: Text('Order Book')),
                DropdownMenuItem(value: 'kline', child: Text('Kline/Candles')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _type = value);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _subscribe,
          child: const Text('Subscribe'),
        ),
      ],
    );
  }

  void _subscribe() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    widget.onSubscribe(_exchange, _symbolController.text, _type);
    Navigator.pop(context);
  }
}
