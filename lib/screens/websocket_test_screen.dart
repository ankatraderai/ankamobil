import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuri_crypto/models/websocket_event.dart';
import '../providers/websocket_provider.dart';
import '../providers/services_provider.dart';

/// Test screen for WebSocket connectivity and real-time updates
class WebSocketTestScreen extends ConsumerStatefulWidget {
  const WebSocketTestScreen({super.key});

  @override
  ConsumerState<WebSocketTestScreen> createState() =>
      _WebSocketTestScreenState();
}

class _WebSocketTestScreenState extends ConsumerState<WebSocketTestScreen> {
  final List<String> _messages = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Connect to WebSocket on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _connectWebSocket();
    });
  }

  void _connectWebSocket() {
    final wsService = ref.read(websocketServiceProvider);
    wsService.connect();

    // Subscribe to all available channels
    wsService.subscribe([
      'position_update',
      'trade_executed',
      'metrics_update',
      'alert',
      'kill_switch'
    ]);

    _addMessage('🔌 Connecting to WebSocket...');
  }

  void _addMessage(String message) {
    setState(() {
      _messages.add('${DateTime.now().toIso8601String()}: $message');
    });

    // Auto-scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(websocketConnectionStateProvider);
    final connectionStatus = ref.watch(websocketStatusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('WebSocket Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              setState(() {
                _messages.clear();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Connection Status Card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        connectionState.isConnected
                            ? Icons.wifi
                            : Icons.wifi_off,
                        color: _getStatusColor(connectionStatus.color),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'WebSocket Status: ${connectionStatus.message}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _getStatusColor(connectionStatus.color),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('State: ${connectionState.displayName}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: connectionState.isConnected
                            ? null
                            : () {
                                _connectWebSocket();
                                _addMessage('🔄 Manual reconnection requested');
                              },
                        child: const Text('Connect'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: !connectionState.isConnected
                            ? null
                            : () {
                                ref
                                    .read(websocketConnectionStateProvider
                                        .notifier)
                                    .disconnect();
                                _addMessage('🔌 Disconnected manually');
                              },
                        child: const Text('Disconnect'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Real-time Updates Section
          Expanded(
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Real-time Updates',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            _messages[index],
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Stream Listeners
          _buildStreamListeners(),
        ],
      ),
    );
  }

  Widget _buildStreamListeners() {
    return Column(
      children: [
        // Position Updates Listener
        Consumer(
          builder: (context, ref, child) {
            ref.listen(positionUpdatesStreamProvider, (previous, next) {
              next.when(
                data: (position) {
                  _addMessage(
                      '📊 Position Update: ${position.symbol} - ${position.side} - P&L: ${position.unrealizedPnl}');
                },
                loading: () {
                  _addMessage('⏳ Position updates loading...');
                },
                error: (error, stack) {
                  _addMessage('❌ Position updates error: $error');
                },
              );
            });
            return const SizedBox.shrink();
          },
        ),

        // Metrics Updates Listener
        Consumer(
          builder: (context, ref, child) {
            ref.listen(metricsUpdatesStreamProvider, (previous, next) {
              next.when(
                data: (metrics) {
                  _addMessage(
                      '📈 Metrics Update: Total P&L: ${metrics.totalPnl}, Win Rate: ${metrics.winRate}%');
                },
                loading: () {
                  _addMessage('⏳ Metrics updates loading...');
                },
                error: (error, stack) {
                  _addMessage('❌ Metrics updates error: $error');
                },
              );
            });
            return const SizedBox.shrink();
          },
        ),

        // Alerts Listener
        Consumer(
          builder: (context, ref, child) {
            ref.listen(alertsStreamProvider, (previous, next) {
              next.when(
                data: (alert) {
                  _addMessage('🚨 Alert: [${alert.severity}] ${alert.message}');
                },
                loading: () {
                  _addMessage('⏳ Alerts loading...');
                },
                error: (error, stack) {
                  _addMessage('❌ Alerts error: $error');
                },
              );
            });
            return const SizedBox.shrink();
          },
        ),

        // Trade Execution Listener
        Consumer(
          builder: (context, ref, child) {
            ref.listen(tradeExecutionStreamProvider, (previous, next) {
              next.when(
                data: (trade) {
                  _addMessage(
                      '💰 Trade Executed: ${trade.symbol} - ${trade.side} - ${trade.price}');
                },
                loading: () {
                  _addMessage('⏳ Trade execution updates loading...');
                },
                error: (error, stack) {
                  _addMessage('❌ Trade execution error: $error');
                },
              );
            });
            return const SizedBox.shrink();
          },
        ),

        // Kill Switch Listener
        Consumer(
          builder: (context, ref, child) {
            ref.listen(killSwitchStreamProvider, (previous, next) {
              next.when(
                data: (killSwitch) {
                  _addMessage(
                      '🛑 Kill Switch: ${killSwitch.active ? "ACTIVATED" : "DEACTIVATED"} - ${killSwitch.reason}');
                },
                loading: () {
                  _addMessage('⏳ Kill switch updates loading...');
                },
                error: (error, stack) {
                  _addMessage('❌ Kill switch error: $error');
                },
              );
            });
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Color _getStatusColor(ConnectionStatusColor color) {
    switch (color) {
      case ConnectionStatusColor.success:
        return Colors.green;
      case ConnectionStatusColor.warning:
        return Colors.orange;
      case ConnectionStatusColor.error:
        return Colors.red;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
