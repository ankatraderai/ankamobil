# WebSocket Quick Start - Flutter

**Guía rápida para implementar WebSocket en 15 minutos**

## 🚀 Setup Rápido

### 1. Agregar Dependencias (2 min)

```yaml
# pubspec.yaml
dependencies:
  flutter:
    sdk: flutter
  web_socket_channel: ^2.4.0
  provider: ^6.1.1

dev_dependencies:
  build_runner: ^2.4.6
  json_serializable: ^6.7.1
```

Ejecutar:
```bash
flutter pub get
```

### 2. Configuración del Servidor (1 min)

```dart
// lib/config/app_config.dart
class AppConfig {
  // Desarrollo
  static const String DEV_WS_URL = 'ws://localhost:9090/ws';
  
  // Producción (cambiar por tu servidor)
  static const String PROD_WS_URL = 'wss://api.tudominio.com/ws';
  
  // Usar según ambiente
  static String get wsUrl => 
      const bool.fromEnvironment('dart.vm.product') 
          ? PROD_WS_URL 
          : DEV_WS_URL;
}
```

### 3. Servicio WebSocket Completo (5 min)

Copiar y pegar este archivo completo:

```dart
// lib/services/websocket_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  final _statusController = StreamController<bool>.broadcast();
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  
  final String serverUrl;
  bool _isConnected = false;
  bool _shouldReconnect = true;
  Set<String> _subscribedChannels = {};
  
  WebSocketService(this.serverUrl);
  
  Stream<Map<String, dynamic>> get messages => _messageController.stream;
  Stream<bool> get status => _statusController.stream;
  bool get isConnected => _isConnected;
  
  Future<void> connect() async {
    if (_isConnected) return;
    
    try {
      debugPrint('🔌 Connecting to $serverUrl');
      _channel = WebSocketChannel.connect(Uri.parse(serverUrl));
      
      _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDisconnect,
      );
      
      _isConnected = true;
      _statusController.add(true);
      _startPingTimer();
      
      debugPrint('✅ Connected');
    } catch (e) {
      debugPrint('❌ Connection failed: $e');
      _scheduleReconnect();
    }
  }
  
  void disconnect() {
    _shouldReconnect = false;
    _cleanup();
  }
  
  Future<void> subscribe(List<String> channels) async {
    if (!_isConnected) {
      debugPrint('⚠️ Not connected, queuing subscription');
      _subscribedChannels.addAll(channels);
      return;
    }
    
    _send({'type': 'subscribe', 'channels': channels});
    _subscribedChannels.addAll(channels);
    debugPrint('📡 Subscribed to: $channels');
  }
  
  Future<void> unsubscribe(String channel) async {
    if (!_isConnected) return;
    _send({'type': 'unsubscribe', 'channel': channel});
    _subscribedChannels.remove(channel);
  }
  
  void _send(Map<String, dynamic> message) {
    try {
      _channel?.sink.add(jsonEncode(message));
    } catch (e) {
      debugPrint('❌ Send failed: $e');
    }
  }
  
  void _onMessage(dynamic data) {
    try {
      final message = jsonDecode(data) as Map<String, dynamic>;
      final type = message['type'];
      
      switch (type) {
        case 'system.connected':
          debugPrint('✅ System connected');
          if (_subscribedChannels.isNotEmpty) {
            subscribe(_subscribedChannels.toList());
          }
          break;
        case 'pong':
        case 'heartbeat':
          break;
        default:
          _messageController.add(message);
      }
    } catch (e) {
      debugPrint('❌ Parse error: $e');
    }
  }
  
  void _onError(error) {
    debugPrint('❌ WebSocket error: $error');
    _isConnected = false;
    _statusController.add(false);
    _scheduleReconnect();
  }
  
  void _onDisconnect() {
    debugPrint('🔌 Disconnected');
    _isConnected = false;
    _statusController.add(false);
    _pingTimer?.cancel();
    if (_shouldReconnect) _scheduleReconnect();
  }
  
  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: 5), () {
      debugPrint('🔄 Reconnecting...');
      connect();
    });
  }
  
  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(Duration(seconds: 25), (_) {
      _send({'type': 'ping'});
    });
  }
  
  void _cleanup() {
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _channel?.sink.close();
    _isConnected = false;
    _statusController.add(false);
  }
  
  void dispose() {
    _cleanup();
    _messageController.close();
    _statusController.close();
  }
}
```

### 4. Provider Simple (3 min)

```dart
// lib/providers/trading_provider.dart
import 'package:flutter/foundation.dart';
import '../services/websocket_service.dart';
import '../config/app_config.dart';

class TradingProvider extends ChangeNotifier {
  late WebSocketService _ws;
  bool _isConnected = false;
  List<Map<String, dynamic>> _trades = [];
  Map<String, dynamic>? _pnl;
  
  bool get isConnected => _isConnected;
  List<Map<String, dynamic>> get trades => _trades;
  Map<String, dynamic>? get pnl => _pnl;
  
  TradingProvider() {
    _ws = WebSocketService(AppConfig.wsUrl);
    _initialize();
  }
  
  void _initialize() {
    _ws.status.listen((connected) {
      _isConnected = connected;
      notifyListeners();
    });
    
    _ws.messages.listen((message) {
      final type = message['type'];
      
      if (type == 'trade.executed') {
        _trades.insert(0, message['data']);
        if (_trades.length > 50) _trades.removeLast();
        notifyListeners();
      } else if (type == 'pnl.update') {
        _pnl = message['data'];
        notifyListeners();
      }
    });
    
    _ws.connect();
    _ws.subscribe(['trades', 'pnl']);
  }
  
  @override
  void dispose() {
    _ws.dispose();
    super.dispose();
  }
}
```

### 5. UI Básica (4 min)

```dart
// lib/screens/trading_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/trading_provider.dart';

class TradingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Live Trading'),
        actions: [
          Consumer<TradingProvider>(
            builder: (_, provider, __) => Container(
              margin: EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: provider.isConnected ? Colors.green : Colors.red,
                  ),
                  SizedBox(width: 8),
                  Text(
                    provider.isConnected ? 'Live' : 'Offline',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildPnLCard(),
          Expanded(child: _buildTradesList()),
        ],
      ),
    );
  }
  
  Widget _buildPnLCard() {
    return Consumer<TradingProvider>(
      builder: (context, provider, _) {
        final pnl = provider.pnl;
        if (pnl == null) {
          return Card(
            margin: EdgeInsets.all(16),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Waiting for P&L data...'),
            ),
          );
        }
        
        final total = pnl['total_pnl'] ?? 0.0;
        final daily = pnl['daily_pnl'] ?? 0.0;
        
        return Card(
          margin: EdgeInsets.all(16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text('Total P&L', style: TextStyle(fontSize: 12)),
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: total >= 0 ? Colors.green : Colors.red,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Daily: \$${daily.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: daily >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildTradesList() {
    return Consumer<TradingProvider>(
      builder: (context, provider, _) {
        if (provider.trades.isEmpty) {
          return Center(child: Text('No trades yet'));
        }
        
        return ListView.builder(
          itemCount: provider.trades.length,
          itemBuilder: (context, index) {
            final trade = provider.trades[index];
            final side = trade['side'] ?? 'unknown';
            final pair = trade['pair'] ?? '';
            final price = trade['price'] ?? 0.0;
            final amount = trade['amount'] ?? 0.0;
            
            return ListTile(
              leading: Icon(
                side == 'buy' ? Icons.arrow_upward : Icons.arrow_downward,
                color: side == 'buy' ? Colors.green : Colors.red,
              ),
              title: Text('$pair - ${side.toUpperCase()}'),
              subtitle: Text('$amount @ \$${price.toStringAsFixed(2)}'),
              trailing: Text(
                '\$${(price * amount).toStringAsFixed(2)}',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            );
          },
        );
      },
    );
  }
}
```

### 6. Main App (1 min)

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/trading_provider.dart';
import 'screens/trading_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TradingProvider(),
      child: MaterialApp(
        title: 'Trading App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          brightness: Brightness.dark,
        ),
        home: TradingScreen(),
      ),
    );
  }
}
```

---

## ✅ Testing

### 1. Verificar Conexión

```bash
# Terminal 1: Verificar que el servidor esté corriendo
curl http://localhost:9090/health

# Terminal 2: Verificar estadísticas WebSocket
curl http://localhost:9090/api/v1/ws/stats
```

### 2. Ejecutar App

```bash
flutter run
```

### 3. Verificar en la App

- ✅ Indicador "Live" en verde
- ✅ P&L card muestra datos
- ✅ Lista de trades se actualiza en tiempo real

---

## 🐛 Troubleshooting

### "Connection refused"
```dart
// Verificar URL en app_config.dart
// Para Android emulator usar: ws://10.0.2.2:9090/ws
// Para iOS simulator usar: ws://localhost:9090/ws
// Para dispositivo físico usar: ws://TU_IP_LOCAL:9090/ws
```

### "No data received"
```dart
// Verificar suscripción
_ws.subscribe(['trades', 'pnl', 'system']);

// Ver logs
debugPrint('Subscribed channels: $_subscribedChannels');
```

### "Frequent disconnections"
```dart
// Aumentar intervalo de ping
_pingTimer = Timer.periodic(Duration(seconds: 30), (_) {
  _send({'type': 'ping'});
});
```

---

## 📱 Configuración por Plataforma

### Android
```dart
// Para emulador
static const String DEV_WS_URL = 'ws://10.0.2.2:9090/ws';

// Para dispositivo físico
static const String DEV_WS_URL = 'ws://192.168.1.X:9090/ws';
```

### iOS
```dart
// Para simulator
static const String DEV_WS_URL = 'ws://localhost:9090/ws';

// Para dispositivo físico
static const String DEV_WS_URL = 'ws://192.168.1.X:9090/ws';
```

### Web
```dart
// Funciona igual
static const String DEV_WS_URL = 'ws://localhost:9090/ws';
```

---

## 🎯 Próximos Pasos

1. ✅ Implementar código básico (15 min)
2. 🔄 Probar conexión y datos en tiempo real
3. 🎨 Personalizar UI según diseño
4. 🔒 Agregar autenticación JWT (cuando esté disponible)
5. 📊 Agregar más canales según necesidad
6. 🧪 Escribir tests
7. 🚀 Deploy a producción

---

## 📚 Recursos

- Guía completa: `docs/flutter/WEBSOCKET_INTEGRATION_GUIDE.md`
- API Reference: `docs/api/websocket.md`
- Ejemplos avanzados: Ver guía completa

---

**¿Problemas?** Contactar al equipo de backend o crear issue en GitHub.

**Tiempo estimado total**: 15-20 minutos ⏱️
