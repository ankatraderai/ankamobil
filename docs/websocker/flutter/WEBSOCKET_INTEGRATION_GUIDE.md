# WebSocket Integration Guide for Flutter Team

**Version**: 1.0  
**Date**: January 24, 2026  
**Status**: ✅ Production Ready (Core Features)  
**Backend Version**: trading-mcp-server v2.0

## 📋 Table of Contents

1. [Overview](#overview)
2. [Connection Details](#connection-details)
3. [Authentication](#authentication)
4. [Message Protocol](#message-protocol)
5. [Available Channels](#available-channels)
6. [Flutter Implementation](#flutter-implementation)
7. [Error Handling](#error-handling)
8. [Testing](#testing)
9. [Examples](#examples)

---

## Overview

The Trading MCP Server now provides real-time WebSocket communication for live trading updates, notifications, and system events. This guide covers everything needed to integrate WebSocket functionality into the Flutter application.

### Key Features
- ✅ Real-time bidirectional communication
- ✅ Channel-based subscriptions (trades, pnl, system, chat, etc.)
- ✅ Automatic heartbeat (30-second intervals)
- ✅ Graceful reconnection handling
- ✅ Room-based isolation for multi-user scenarios
- ⚠️ JWT authentication (coming in next release)

### Architecture
```
Flutter App → API Gateway (9090) → MCP Server (10600) → WebSocket Hub
```

---

## Connection Details

### Production Endpoint
```
ws://your-server-ip:9090/ws
```

### Development Endpoints
```
Gateway:    ws://localhost:9090/ws
Direct:     ws://localhost:10600/ws  (for testing only)
```

### Connection Parameters
- **Protocol**: WebSocket (ws://) or Secure WebSocket (wss://)
- **Upgrade**: Required (HTTP → WebSocket)
- **Heartbeat**: Server sends ping every 30 seconds
- **Timeout**: 60 seconds read timeout

---

## Authentication

### Current Status (v1.0)

🟡 **Authentication is optional** - Connections are accepted without JWT tokens  
🟢 **Anonymous connections allowed** - Full functionality available

### Future (v1.1 - Coming Soon)
🔒 **JWT Required** - Pass token via query parameter or Authorization header

```dart
// Future implementation
final uri = Uri.parse('ws://server:9090/ws?token=$jwtToken');
// OR
final headers = {'Authorization': 'Bearer $jwtToken'};
```

---

## Message Protocol

All messages are JSON-formatted with the following structure:

### Message Format
```json
{
  "type": "message_type",
  "channel": "channel_name",
  "data": { /* payload */ },
  "timestamp": "2026-01-24T13:00:00Z",
  "error": "error_message"  // Only present on errors
}
```

### Message Types

#### Client → Server

| Type | Description | Payload |
|------|-------------|---------|
| `ping` | Heartbeat check | `{}` |
| `subscribe` | Subscribe to channels | `{"channels": ["trades", "pnl"]}` |
| `unsubscribe` | Unsubscribe from channel | `{"channel": "trades"}` |
| `auth` | Authenticate (future) | `{"token": "jwt_token"}` |

#### Server → Client

| Type | Description | Payload |
|------|-------------|---------|
| `system.connected` | Connection established | `{"client_id": "uuid", "timestamp": "..."}` |
| `pong` | Heartbeat response | `{}` |
| `subscribed` | Subscription confirmed | `{"channels": ["trades", "pnl"]}` |
| `unsubscribed` | Unsubscription confirmed | `{"channel": "trades"}` |
| `heartbeat` | Server heartbeat | `{}` |
| `trade.executed` | Trade execution event | See [Trade Events](#trade-events) |
| `pnl.update` | P&L update | See [P&L Events](#pnl-events) |
| `system.notification` | System notification | `{"message": "...", "level": "info"}` |

---

## Available Channels

### Core Channels

| Channel | Description | Events |
|---------|-------------|--------|
| `system` | System notifications and status | `system.notification`, `system.status` |
| `trades` | Trade executions and updates | `trade.executed`, `trade.updated`, `trade.cancelled` |
| `pnl` | Profit & Loss updates | `pnl.update`, `pnl.daily`, `pnl.total` |
| `chat` | Chat messages (future) | `chat.message`, `chat.user_joined` |
| `leaderboard` | Leaderboard updates (future) | `leaderboard.update` |
| `narrator` | AI narrator events (future) | `narrator.message` |
| `rounds` | Trading round events (future) | `round.started`, `round.ended` |
| `votes` | Voting events (future) | `vote.cast`, `vote.result` |

### Channel Groups

Subscribe to multiple related channels at once:

| Group | Includes Channels |
|-------|-------------------|
| `trading` | `trades`, `pnl` |
| `social` | `chat`, `leaderboard` |
| `all` | All available channels |

---

## Flutter Implementation

### 1. Add Dependencies

```yaml
# pubspec.yaml
dependencies:
  web_socket_channel: ^2.4.0
  json_annotation: ^4.8.1

dev_dependencies:
  json_serializable: ^6.7.1
```

### 2. Create WebSocket Service


```dart
// lib/services/websocket_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _messageController;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  
  final String serverUrl;
  final Duration reconnectDelay;
  final Duration pingInterval;
  
  bool _isConnected = false;
  String? _clientId;
  Set<String> _subscribedChannels = {};
  
  WebSocketService({
    required this.serverUrl,
    this.reconnectDelay = const Duration(seconds: 5),
    this.pingInterval = const Duration(seconds: 25),
  });
  
  // Connection status stream
  Stream<bool> get connectionStatus => _connectionStatusController.stream;
  final _connectionStatusController = StreamController<bool>.broadcast();
  
  // Message stream
  Stream<Map<String, dynamic>> get messages => _messageController!.stream;
  
  // Connect to WebSocket server
  Future<void> connect() async {
    try {
      _messageController = StreamController<Map<String, dynamic>>.broadcast();
      
      final uri = Uri.parse(serverUrl);
      _channel = WebSocketChannel.connect(uri);
      
      _channel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDisconnect,
      );
      
      _isConnected = true;
      _connectionStatusController.add(true);
      
      // Start ping timer
      _startPingTimer();
      
      print('✅ WebSocket connected to $serverUrl');
    } catch (e) {
      print('❌ WebSocket connection failed: $e');
      _scheduleReconnect();
    }
  }
  
  // Disconnect from WebSocket server
  void disconnect() {
    _isConnected = false;
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _channel?.sink.close();
    _messageController?.close();
    _connectionStatusController.add(false);
    print('🔌 WebSocket disconnected');
  }
  
  // Subscribe to channels
  Future<void> subscribe(List<String> channels) async {
    if (!_isConnected) {
      print('⚠️ Cannot subscribe: not connected');
      return;
    }
    
    final message = {
      'type': 'subscribe',
      'channels': channels,
    };
    
    _send(message);
    _subscribedChannels.addAll(channels);
    print('📡 Subscribed to channels: $channels');
  }
  
  // Unsubscribe from channel
  Future<void> unsubscribe(String channel) async {
    if (!_isConnected) return;
    
    final message = {
      'type': 'unsubscribe',
      'channel': channel,
    };
    
    _send(message);
    _subscribedChannels.remove(channel);
    print('📡 Unsubscribed from channel: $channel');
  }
  
  // Send ping
  void sendPing() {
    if (!_isConnected) return;
    _send({'type': 'ping'});
  }
  
  // Private methods
  
  void _send(Map<String, dynamic> message) {
    try {
      _channel?.sink.add(jsonEncode(message));
    } catch (e) {
      print('❌ Failed to send message: $e');
    }
  }
  
  void _handleMessage(dynamic data) {
    try {
      final message = jsonDecode(data as String) as Map<String, dynamic>;
      final type = message['type'] as String?;
      
      switch (type) {
        case 'system.connected':
          _clientId = message['data']?['client_id'];
          print('✅ Connected with client ID: $_clientId');
          // Re-subscribe to channels after reconnection
          if (_subscribedChannels.isNotEmpty) {
            subscribe(_subscribedChannels.toList());
          }
          break;
          
        case 'pong':
          // Heartbeat response received
          break;
          
        case 'heartbeat':
          // Server heartbeat received
          break;
          
        case 'subscribed':
          print('✅ Subscription confirmed: ${message['channels']}');
          break;
          
        case 'unsubscribed':
          print('✅ Unsubscription confirmed: ${message['channel']}');
          break;
          
        default:
          // Forward all other messages to listeners
          _messageController?.add(message);
      }
    } catch (e) {
      print('❌ Failed to parse message: $e');
    }
  }
  
  void _handleError(error) {
    print('❌ WebSocket error: $error');
    _isConnected = false;
    _connectionStatusController.add(false);
    _scheduleReconnect();
  }
  
  void _handleDisconnect() {
    print('🔌 WebSocket disconnected');
    _isConnected = false;
    _connectionStatusController.add(false);
    _pingTimer?.cancel();
    _scheduleReconnect();
  }
  
  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(reconnectDelay, () {
      print('🔄 Attempting to reconnect...');
      connect();
    });
  }
  
  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(pingInterval, (_) {
      sendPing();
    });
  }
  
  void dispose() {
    disconnect();
    _connectionStatusController.close();
  }
}
```

### 3. Create Message Models

```dart
// lib/models/websocket_message.dart
import 'package:json_annotation/json_annotation.dart';

part 'websocket_message.g.dart';

@JsonSerializable()
class WebSocketMessage {
  final String type;
  final String? channel;
  final Map<String, dynamic>? data;
  final String? timestamp;
  final String? error;
  
  WebSocketMessage({
    required this.type,
    this.channel,
    this.data,
    this.timestamp,
    this.error,
  });
  
  factory WebSocketMessage.fromJson(Map<String, dynamic> json) =>
      _$WebSocketMessageFromJson(json);
  
  Map<String, dynamic> toJson() => _$WebSocketMessageToJson(this);
}

// Trade Event Model
@JsonSerializable()
class TradeEvent {
  final String tradeId;
  final String pair;
  final String side;  // 'buy' or 'sell'
  final double price;
  final double amount;
  final double total;
  final String status;  // 'executed', 'pending', 'cancelled'
  final String timestamp;
  
  TradeEvent({
    required this.tradeId,
    required this.pair,
    required this.side,
    required this.price,
    required this.amount,
    required this.total,
    required this.status,
    required this.timestamp,
  });
  
  factory TradeEvent.fromJson(Map<String, dynamic> json) =>
      _$TradeEventFromJson(json);
  
  Map<String, dynamic> toJson() => _$TradeEventToJson(this);
}

// P&L Event Model
@JsonSerializable()
class PnLEvent {
  final double realizedPnL;
  final double unrealizedPnL;
  final double totalPnL;
  final double dailyPnL;
  final double totalBalance;
  final String timestamp;
  
  PnLEvent({
    required this.realizedPnL,
    required this.unrealizedPnL,
    required this.totalPnL,
    required this.dailyPnL,
    required this.totalBalance,
    required this.timestamp,
  });
  
  factory PnLEvent.fromJson(Map<String, dynamic> json) =>
      _$PnLEventFromJson(json);
  
  Map<String, dynamic> toJson() => _$PnLEventToJson(this);
}
```

### 4. Create Provider/BLoC for State Management

```dart
// lib/providers/websocket_provider.dart
import 'package:flutter/foundation.dart';
import '../services/websocket_service.dart';
import '../models/websocket_message.dart';

class WebSocketProvider extends ChangeNotifier {
  final WebSocketService _wsService;
  
  bool _isConnected = false;
  List<TradeEvent> _recentTrades = [];
  PnLEvent? _latestPnL;
  
  bool get isConnected => _isConnected;
  List<TradeEvent> get recentTrades => _recentTrades;
  PnLEvent? get latestPnL => _latestPnL;
  
  WebSocketProvider(String serverUrl)
      : _wsService = WebSocketService(serverUrl: serverUrl) {
    _initialize();
  }
  
  void _initialize() {
    // Listen to connection status
    _wsService.connectionStatus.listen((connected) {
      _isConnected = connected;
      notifyListeners();
    });
    
    // Listen to messages
    _wsService.messages.listen(_handleMessage);
    
    // Connect
    _wsService.connect();
  }
  
  void _handleMessage(Map<String, dynamic> message) {
    final type = message['type'] as String?;
    
    switch (type) {
      case 'trade.executed':
        final trade = TradeEvent.fromJson(message['data']);
        _recentTrades.insert(0, trade);
        if (_recentTrades.length > 50) {
          _recentTrades.removeLast();
        }
        notifyListeners();
        break;
        
      case 'pnl.update':
        _latestPnL = PnLEvent.fromJson(message['data']);
        notifyListeners();
        break;
        
      case 'system.notification':
        // Handle system notifications
        _handleSystemNotification(message['data']);
        break;
    }
  }
  
  void _handleSystemNotification(Map<String, dynamic>? data) {
    if (data == null) return;
    // Show notification to user
    print('📢 System: ${data['message']}');
  }
  
  Future<void> subscribeToTrading() async {
    await _wsService.subscribe(['trades', 'pnl']);
  }
  
  Future<void> subscribeToChannel(String channel) async {
    await _wsService.subscribe([channel]);
  }
  
  Future<void> unsubscribeFromChannel(String channel) async {
    await _wsService.unsubscribe(channel);
  }
  
  @override
  void dispose() {
    _wsService.dispose();
    super.dispose();
  }
}
```



### 5. UI Integration Example

```dart
// lib/screens/trading_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/websocket_provider.dart';

class TradingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Live Trading'),
        actions: [
          Consumer<WebSocketProvider>(
            builder: (context, wsProvider, child) {
              return Icon(
                Icons.circle,
                color: wsProvider.isConnected ? Colors.green : Colors.red,
                size: 12,
              );
            },
          ),
          SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // P&L Display
          Consumer<WebSocketProvider>(
            builder: (context, wsProvider, child) {
              final pnl = wsProvider.latestPnL;
              if (pnl == null) {
                return Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Waiting for P&L data...'),
                  ),
                );
              }
              
              return Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Total P&L', style: TextStyle(fontSize: 12)),
                      Text(
                        '\$${pnl.totalPnL.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: pnl.totalPnL >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildPnLItem('Daily', pnl.dailyPnL),
                          _buildPnLItem('Realized', pnl.realizedPnL),
                          _buildPnLItem('Unrealized', pnl.unrealizedPnL),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          
          // Recent Trades List
          Expanded(
            child: Consumer<WebSocketProvider>(
              builder: (context, wsProvider, child) {
                final trades = wsProvider.recentTrades;
                
                if (trades.isEmpty) {
                  return Center(child: Text('No trades yet'));
                }
                
                return ListView.builder(
                  itemCount: trades.length,
                  itemBuilder: (context, index) {
                    final trade = trades[index];
                    return ListTile(
                      leading: Icon(
                        trade.side == 'buy' ? Icons.arrow_upward : Icons.arrow_downward,
                        color: trade.side == 'buy' ? Colors.green : Colors.red,
                      ),
                      title: Text('${trade.pair} - ${trade.side.toUpperCase()}'),
                      subtitle: Text(
                        '${trade.amount} @ \$${trade.price.toStringAsFixed(2)}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${trade.total.toStringAsFixed(2)}',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            trade.status,
                            style: TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPnLItem(String label, double value) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 10)),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 14,
            color: value >= 0 ? Colors.green : Colors.red,
          ),
        ),
      ],
    );
  }
}
```

### 6. App Initialization

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/websocket_provider.dart';
import 'screens/trading_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WebSocketProvider('ws://your-server:9090/ws'),
        ),
      ],
      child: MaterialApp(
        title: 'Trading App',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: TradingScreen(),
      ),
    );
  }
}
```

---

## Error Handling

### Connection Errors

```dart
// Handle connection failures
_wsService.connectionStatus.listen((connected) {
  if (!connected) {
    // Show reconnecting indicator
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reconnecting to server...'),
        duration: Duration(seconds: 2),
      ),
    );
  } else {
    // Connection restored
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Connected!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
      ),
    );
  }
});
```

### Message Errors

```dart
// Handle error messages from server
void _handleMessage(Map<String, dynamic> message) {
  if (message.containsKey('error')) {
    print('❌ Server error: ${message['error']}');
    // Show error to user
    _showErrorDialog(message['error']);
    return;
  }
  
  // Process normal message
  // ...
}
```

### Timeout Handling

```dart
// Add timeout to connection
Future<void> connectWithTimeout() async {
  try {
    await _wsService.connect().timeout(
      Duration(seconds: 10),
      onTimeout: () {
        throw TimeoutException('Connection timeout');
      },
    );
  } catch (e) {
    print('❌ Connection failed: $e');
    // Retry or show error
  }
}
```

---

## Testing

### 1. Unit Tests

```dart
// test/services/websocket_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:your_app/services/websocket_service.dart';

void main() {
  group('WebSocketService', () {
    late WebSocketService wsService;
    
    setUp(() {
      wsService = WebSocketService(
        serverUrl: 'ws://localhost:9090/ws',
      );
    });
    
    tearDown(() {
      wsService.dispose();
    });
    
    test('should connect successfully', () async {
      await wsService.connect();
      
      await expectLater(
        wsService.connectionStatus,
        emits(true),
      );
    });
    
    test('should subscribe to channels', () async {
      await wsService.connect();
      await wsService.subscribe(['trades', 'pnl']);
      
      // Verify subscription message sent
      // (requires mock WebSocket)
    });
  });
}
```

### 2. Integration Tests

```dart
// integration_test/websocket_integration_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:your_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  testWidgets('WebSocket connection and data flow', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    
    // Wait for connection
    await tester.pump(Duration(seconds: 2));
    
    // Verify connection indicator is green
    expect(find.byIcon(Icons.circle), findsOneWidget);
    
    // Wait for data
    await tester.pump(Duration(seconds: 5));
    
    // Verify trades are displayed
    expect(find.text('No trades yet'), findsNothing);
  });
}
```

### 3. Manual Testing Checklist

- [ ] Connection establishes successfully
- [ ] Connection indicator shows green when connected
- [ ] Reconnection works after network interruption
- [ ] Trades appear in real-time
- [ ] P&L updates in real-time
- [ ] Subscription to channels works
- [ ] Unsubscription from channels works
- [ ] Error messages are displayed
- [ ] App handles server restart gracefully
- [ ] Memory doesn't leak on long sessions

---

## Examples

### Example 1: Simple Connection

```dart
final wsService = WebSocketService(
  serverUrl: 'ws://192.168.1.6:9090/ws',
);

await wsService.connect();
await wsService.subscribe(['trades', 'pnl']);

wsService.messages.listen((message) {
  print('Received: ${message['type']}');
});
```

### Example 2: Trade Notifications

```dart
wsService.messages.listen((message) {
  if (message['type'] == 'trade.executed') {
    final trade = TradeEvent.fromJson(message['data']);
    
    // Show notification
    showNotification(
      title: 'Trade Executed',
      body: '${trade.side.toUpperCase()} ${trade.amount} ${trade.pair} @ \$${trade.price}',
    );
  }
});
```



### Example 3: P&L Dashboard

```dart
class PnLDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: wsService.messages,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return CircularProgressIndicator();
        }
        
        final message = snapshot.data!;
        if (message['type'] == 'pnl.update') {
          final pnl = PnLEvent.fromJson(message['data']);
          
          return Column(
            children: [
              Text('Total P&L: \$${pnl.totalPnL.toStringAsFixed(2)}'),
              Text('Daily P&L: \$${pnl.dailyPnL.toStringAsFixed(2)}'),
              Text('Balance: \$${pnl.totalBalance.toStringAsFixed(2)}'),
            ],
          );
        }
        
        return Text('Waiting for P&L data...');
      },
    );
  }
}
```

### Example 4: Channel Subscription Management

```dart
class ChannelManager extends StatefulWidget {
  @override
  _ChannelManagerState createState() => _ChannelManagerState();
}

class _ChannelManagerState extends State<ChannelManager> {
  final Set<String> _subscribedChannels = {};
  
  final List<String> _availableChannels = [
    'trades',
    'pnl',
    'system',
    'chat',
    'leaderboard',
  ];
  
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _availableChannels.length,
      itemBuilder: (context, index) {
        final channel = _availableChannels[index];
        final isSubscribed = _subscribedChannels.contains(channel);
        
        return SwitchListTile(
          title: Text(channel),
          value: isSubscribed,
          onChanged: (value) async {
            if (value) {
              await wsService.subscribe([channel]);
              setState(() => _subscribedChannels.add(channel));
            } else {
              await wsService.unsubscribe(channel);
              setState(() => _subscribedChannels.remove(channel));
            }
          },
        );
      },
    );
  }
}
```

---

## Event Payloads

### Trade Events

#### trade.executed
```json
{
  "type": "trade.executed",
  "channel": "trades",
  "data": {
    "trade_id": "uuid-here",
    "pair": "BTC-USDT",
    "side": "buy",
    "price": 45000.50,
    "amount": 0.1,
    "total": 4500.05,
    "status": "executed",
    "timestamp": "2026-01-24T13:00:00Z"
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

#### trade.updated
```json
{
  "type": "trade.updated",
  "channel": "trades",
  "data": {
    "trade_id": "uuid-here",
    "status": "filled",
    "filled_amount": 0.1,
    "remaining_amount": 0.0,
    "timestamp": "2026-01-24T13:00:05Z"
  },
  "timestamp": "2026-01-24T13:00:05Z"
}
```

### P&L Events

#### pnl.update
```json
{
  "type": "pnl.update",
  "channel": "pnl",
  "data": {
    "realized_pnl": 150.25,
    "unrealized_pnl": 45.80,
    "total_pnl": 196.05,
    "daily_pnl": 75.50,
    "total_balance": 10196.05,
    "timestamp": "2026-01-24T13:00:00Z"
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

### System Events

#### system.notification
```json
{
  "type": "system.notification",
  "channel": "system",
  "data": {
    "message": "Trading engine started",
    "level": "info",
    "timestamp": "2026-01-24T13:00:00Z"
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

## Diagnostic Endpoints

### Get Statistics
```dart
// GET http://server:9090/api/v1/ws/stats
final response = await http.get(
  Uri.parse('http://server:9090/api/v1/ws/stats'),
);

final stats = jsonDecode(response.body);
print('Active connections: ${stats['hub']['active_connections']}');
print('Total connections: ${stats['hub']['total_connections']}');
```

**Response:**
```json
{
  "hub": {
    "active_connections": 5,
    "total_connections": 127,
    "messages_sent": 1543,
    "messages_received": 892,
    "uptime_seconds": 3600
  },
  "channels": {
    "trades": 3,
    "pnl": 5,
    "system": 5,
    "chat": 2
  },
  "rooms": {
    "active_rooms": 2,
    "total_clients": 5
  }
}
```

### Get Available Channels
```dart
// GET http://server:9090/api/v1/ws/channels
final response = await http.get(
  Uri.parse('http://server:9090/api/v1/ws/channels'),
);

final data = jsonDecode(response.body);
final channels = data['channels'] as List;
print('Available channels: ${channels.map((c) => c['name']).join(', ')}');
```

**Response:**
```json
{
  "channels": [
    {
      "name": "trades",
      "description": "Trade execution events",
      "subscribers": 3
    },
    {
      "name": "pnl",
      "description": "Profit & Loss updates",
      "subscribers": 5
    },
    {
      "name": "system",
      "description": "System notifications",
      "subscribers": 5
    }
  ]
}
```

---

## Best Practices

### 1. Connection Management
- ✅ Always implement automatic reconnection
- ✅ Show connection status to users
- ✅ Re-subscribe to channels after reconnection
- ✅ Handle network changes gracefully
- ❌ Don't create multiple WebSocket connections

### 2. Message Handling
- ✅ Parse messages safely with try-catch
- ✅ Validate message structure before processing
- ✅ Handle unknown message types gracefully
- ✅ Log errors for debugging
- ❌ Don't block UI thread with heavy processing

### 3. Performance
- ✅ Use StreamBuilder for reactive UI
- ✅ Limit list sizes (e.g., last 50 trades)
- ✅ Debounce rapid updates if needed
- ✅ Dispose streams and controllers properly
- ❌ Don't keep all messages in memory

### 4. Security
- ✅ Use WSS (wss://) in production
- ✅ Validate server certificates
- ✅ Implement JWT authentication when available
- ✅ Don't log sensitive data
- ❌ Don't hardcode credentials

### 5. User Experience
- ✅ Show loading states
- ✅ Display connection status
- ✅ Provide manual reconnect option
- ✅ Show error messages clearly
- ✅ Add pull-to-refresh for manual updates

---

## Troubleshooting

### Connection Fails

**Problem**: WebSocket connection fails immediately

**Solutions**:
1. Verify server URL is correct
2. Check if server is running: `curl http://server:9090/health`
3. Verify network connectivity
4. Check firewall rules
5. Try direct connection to MCP Server (port 10600) for testing

### No Messages Received

**Problem**: Connected but no messages arrive

**Solutions**:
1. Verify subscription: Check if `subscribe` was called
2. Check server logs for errors
3. Verify channel names are correct
4. Test with diagnostic endpoint: `GET /api/v1/ws/stats`
5. Check if trading engine is running

### Frequent Disconnections

**Problem**: Connection drops frequently

**Solutions**:
1. Check network stability
2. Increase ping interval if needed
3. Verify server isn't restarting
4. Check server resource usage
5. Review server logs for errors

### Memory Leaks

**Problem**: App memory usage grows over time

**Solutions**:
1. Dispose streams properly in `dispose()`
2. Limit list sizes (use circular buffer)
3. Cancel timers when not needed
4. Use `StreamController.broadcast()` for multiple listeners
5. Profile app with Flutter DevTools

---

## Migration from HTTP Polling

If you're currently using HTTP polling, here's how to migrate:

### Before (HTTP Polling)
```dart
Timer.periodic(Duration(seconds: 5), (timer) async {
  final response = await http.get(Uri.parse('$baseUrl/api/v1/trades'));
  final trades = jsonDecode(response.body);
  setState(() => _trades = trades);
});
```

### After (WebSocket)
```dart
wsService.messages.listen((message) {
  if (message['type'] == 'trade.executed') {
    final trade = TradeEvent.fromJson(message['data']);
    setState(() => _trades.insert(0, trade));
  }
});
```

### Benefits
- ⚡ Real-time updates (no 5-second delay)
- 📉 Reduced server load (no polling)
- 🔋 Better battery life (fewer HTTP requests)
- 📊 More accurate data (instant updates)

---

## Support & Contact

### Documentation
- API Reference: `/docs/api/websocket.md`
- Backend Repo: `github.com/rantipay/trading-mcp`

### Issues
- Report bugs: Create issue in GitHub
- Feature requests: Discuss with backend team

### Testing
- Development Server: `ws://localhost:9090/ws`
- Staging Server: `ws://staging.example.com:9090/ws`
- Production Server: `wss://api.example.com/ws`

---

## Changelog

### v1.0 (January 24, 2026)
- ✅ Initial WebSocket implementation
- ✅ Core channels: trades, pnl, system
- ✅ Gateway proxy support
- ✅ Diagnostic endpoints
- ✅ Automatic reconnection
- ⚠️ JWT authentication (coming soon)

### Upcoming (v1.1)
- 🔒 JWT authentication required
- 📢 Admin broadcast endpoint
- 🚦 Rate limiting
- 📊 Enhanced metrics
- 🎮 Gaming features (leaderboard, rounds, votes)

---

## Quick Start Checklist

- [ ] Add `web_socket_channel` dependency
- [ ] Create `WebSocketService` class
- [ ] Create message models
- [ ] Set up Provider/BLoC
- [ ] Update UI with StreamBuilder
- [ ] Test connection to development server
- [ ] Implement error handling
- [ ] Add reconnection logic
- [ ] Test with real trading data
- [ ] Deploy to production

---

**Document Version**: 1.0  
**Last Updated**: January 24, 2026  
**Maintained By**: Backend Team  
**Status**: ✅ Ready for Implementation
