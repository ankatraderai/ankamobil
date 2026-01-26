# 🚀 Market Prices WebSocket - Flutter Team Handoff

**Date**: January 24, 2026  
**Status**: ✅ **READY FOR TESTING**  
**Priority**: Medium  
**Estimated Integration Time**: 15 minutes

---

## 📋 TL;DR

El canal `market_prices` está **100% implementado y listo para usar**. Flutter puede empezar a probarlo inmediatamente.

**Lo que funciona ahora**:
- ✅ Suscripción al canal `market_prices`
- ✅ Suscripción a símbolos específicos (BTC-USDT, ETH-USDT, etc.)
- ✅ Snapshot inicial de precios (si están en caché)
- ✅ Mensajes de actualización de precios
- ✅ Manejo de errores

**Lo que falta**:
- ⏳ Integración con exchange API (KuCoin/Binance) - Backend lo hará en 1-2 días
- ⏳ Precios reales en tiempo real - Depende de la integración del exchange

**Resultado**: Flutter puede implementar y probar la UI ahora. Cuando backend conecte el exchange, los precios empezarán a fluir automáticamente.

---

## 🎯 Quick Start (15 minutos)

### 1. Verificar que el canal existe

```bash
curl http://localhost:10600/api/v1/ws/channels | jq '.channels[] | select(.name=="market_prices")'
```

Deberías ver:
```json
{
  "name": "market_prices",
  "description": "",
  "subscribers": 0
}
```

### 2. Suscribirse al canal (Flutter)

```dart
// Tu código existente de WebSocket ya funciona!
await wsService.subscribe(['market_prices'], symbols: ['BTC-USDT', 'ETH-USDT', 'SHIB-USDT']);
```

### 3. Escuchar actualizaciones

```dart
wsService.messages.listen((message) {
  if (message['type'] == 'market_price.update') {
    final data = message['payload'];
    print('${data['symbol']}: ${data['price']} (${data['source']})');
  }
});
```

**¡Eso es todo!** Tu código Flutter ya está listo.

---

## 📡 Formato de Mensajes

### Suscripción

**Enviar**:
```json
{
  "type": "subscribe",
  "channels": ["market_prices"],
  "symbols": ["BTC-USDT", "ETH-USDT", "SHIB-USDT"]
}
```

**Recibir (confirmación)**:
```json
{
  "type": "subscribed",
  "channels": ["market_prices"],
  "symbols": ["BTC-USDT", "ETH-USDT", "SHIB-USDT"],
  "timestamp": "2026-01-24T19:00:00Z"
}
```

### Snapshot Inicial (si hay precios en caché)

```json
{
  "type": "market_price.snapshot",
  "timestamp": "2026-01-24T19:00:00Z",
  "payload": {
    "symbols": [
      {
        "symbol": "BTC-USDT",
        "price": 45123.50,
        "last_update": "2026-01-24T19:00:00Z",
        "source": "kucoin"
      }
    ]
  }
}
```

### Actualización de Precio

**Campos mínimos (siempre presentes)**:
```json
{
  "type": "market_price.update",
  "timestamp": "2026-01-24T19:00:05Z",
  "payload": {
    "symbol": "BTC-USDT",
    "price": 45200.00,
    "last_update": "2026-01-24T19:00:05Z",
    "source": "kucoin"
  }
}
```

**Campos completos (opcionales)**:
```json
{
  "type": "market_price.update",
  "timestamp": "2026-01-24T19:00:05Z",
  "payload": {
    "symbol": "BTC-USDT",
    "price": 45200.00,
    "bid": 45195.00,
    "ask": 45205.00,
    "volume_24h": 1234567.89,
    "change_24h": 76.50,
    "change_24h_percent": 0.17,
    "high_24h": 45500.00,
    "low_24h": 44000.00,
    "last_update": "2026-01-24T19:00:05.123Z",
    "source": "kucoin"
  }
}
```

---

## 💻 Código Flutter (Copy-Paste Ready)

### Modelo de Datos

```dart
class MarketPrice {
  final String symbol;
  final double price;
  final double? bid;
  final double? ask;
  final double? volume24h;
  final double? change24h;
  final double? change24hPercent;
  final double? high24h;
  final double? low24h;
  final DateTime lastUpdate;
  final String source;

  MarketPrice({
    required this.symbol,
    required this.price,
    this.bid,
    this.ask,
    this.volume24h,
    this.change24h,
    this.change24hPercent,
    this.high24h,
    this.low24h,
    required this.lastUpdate,
    required this.source,
  });

  factory MarketPrice.fromJson(Map<String, dynamic> json) {
    return MarketPrice(
      symbol: json['symbol'],
      price: (json['price'] as num).toDouble(),
      bid: json['bid'] != null ? (json['bid'] as num).toDouble() : null,
      ask: json['ask'] != null ? (json['ask'] as num).toDouble() : null,
      volume24h: json['volume_24h'] != null ? (json['volume_24h'] as num).toDouble() : null,
      change24h: json['change_24h'] != null ? (json['change_24h'] as num).toDouble() : null,
      change24hPercent: json['change_24h_percent'] != null ? (json['change_24h_percent'] as num).toDouble() : null,
      high24h: json['high_24h'] != null ? (json['high_24h'] as num).toDouble() : null,
      low24h: json['low_24h'] != null ? (json['low_24h'] as num).toDouble() : null,
      lastUpdate: DateTime.parse(json['last_update']),
      source: json['source'],
    );
  }
}
```

### Provider

```dart
class MarketPriceProvider extends StateNotifier<Map<String, MarketPrice>> {
  final WebSocketService wsService;

  MarketPriceProvider(this.wsService) : super({}) {
    _listenToUpdates();
  }

  void _listenToUpdates() {
    wsService.messages.listen((message) {
      if (message['type'] == 'market_price.update') {
        final price = MarketPrice.fromJson(message['payload']);
        state = {...state, price.symbol: price};
      } else if (message['type'] == 'market_price.snapshot') {
        final symbols = message['payload']['symbols'] as List;
        final newState = {...state};
        for (var symbolData in symbols) {
          final price = MarketPrice.fromJson(symbolData);
          newState[price.symbol] = price;
        }
        state = newState;
      }
    });
  }

  Future<void> subscribeToSymbols(List<String> symbols) async {
    await wsService.subscribe(['market_prices'], symbols: symbols);
  }
}

// Provider definition
final marketPriceProvider = StateNotifierProvider<MarketPriceProvider, Map<String, MarketPrice>>((ref) {
  final wsService = ref.watch(webSocketServiceProvider);
  return MarketPriceProvider(wsService);
});
```

### Widget de Precio

```dart
class PriceWidget extends ConsumerWidget {
  final String symbol;

  const PriceWidget({required this.symbol, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prices = ref.watch(marketPriceProvider);
    final price = prices[symbol];

    if (price == null) {
      return Text('Loading...');
    }

    final isPositive = (price.change24hPercent ?? 0) >= 0;
    final color = isPositive ? Colors.green : Colors.red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '\$${price.price.toStringAsFixed(2)}',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        if (price.change24hPercent != null)
          Text(
            '${isPositive ? '+' : ''}${price.change24hPercent!.toStringAsFixed(2)}%',
            style: TextStyle(color: color, fontSize: 14),
          ),
        Text(
          'Updated: ${_formatTime(price.lastUpdate)}',
          style: TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${diff.inHours}h ago';
  }
}
```

### Uso en Pantalla

```dart
class PortfolioScreen extends ConsumerStatefulWidget {
  @override
  _PortfolioScreenState createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  @override
  void initState() {
    super.initState();
    // Subscribe to prices for portfolio assets
    Future.microtask(() {
      ref.read(marketPriceProvider.notifier).subscribeToSymbols([
        'BTC-USDT',
        'ETH-USDT',
        'SHIB-USDT',
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          title: Text('Bitcoin'),
          subtitle: PriceWidget(symbol: 'BTC-USDT'),
        ),
        ListTile(
          title: Text('Ethereum'),
          subtitle: PriceWidget(symbol: 'ETH-USDT'),
        ),
        ListTile(
          title: Text('Shiba Inu'),
          subtitle: PriceWidget(symbol: 'SHIB-USDT'),
        ),
      ],
    );
  }
}
```

---

## 🧪 Testing

### 1. Test Manual (Backend)

```bash
# Verificar que el canal existe
curl http://localhost:10600/api/v1/ws/channels | grep market_prices

# Ver estadísticas
curl http://localhost:10600/api/v1/ws/stats | jq '.channels.market_prices'
```

### 2. Test con Flutter

1. Conectar al WebSocket (ya lo tienes)
2. Suscribirse a `market_prices` con símbolos
3. Verificar que recibes `subscribed` confirmation
4. Verificar que recibes `market_price.snapshot` (si hay precios en caché)
5. Esperar `market_price.update` (cuando backend conecte exchange)

### 3. Test de UI

- [ ] Precios se muestran en la UI
- [ ] Cambios de precio actualizan la UI
- [ ] Indicadores de cambio (verde/rojo) funcionan
- [ ] Timestamp se actualiza
- [ ] No hay "Loading..." después de recibir precios

---

## ⚠️ Notas Importantes

### Lo que funciona AHORA

1. ✅ **Suscripción**: Puedes suscribirte al canal y recibir confirmación
2. ✅ **Snapshot**: Si hay precios en caché, los recibirás inmediatamente
3. ✅ **Estructura**: Todos los mensajes tienen el formato correcto
4. ✅ **Manejo de errores**: Errores se manejan correctamente

### Lo que NO funciona todavía

1. ⏳ **Precios reales**: No hay integración con exchange API aún
2. ⏳ **Actualizaciones automáticas**: No hay updates periódicos aún
3. ⏳ **Datos 24h**: Campos opcionales (volume, high, low) no están disponibles

### Workaround Temporal

Mientras backend integra el exchange, puedes:

1. **Usar HTTP API** para obtener precios iniciales (tu workaround actual)
2. **Simular updates** en Flutter para probar la UI
3. **Mostrar "Connecting..."** si no hay precios en WebSocket

Cuando backend conecte el exchange (1-2 días), los precios empezarán a fluir automáticamente sin cambios en Flutter.

---

## 📊 Timeline

### ✅ Completado (Hoy)

- [x] Canal `market_prices` implementado
- [x] Suscripción con símbolos
- [x] Formato de mensajes
- [x] Manejo de errores
- [x] Documentación

### ⏳ Pendiente (Backend - 1-2 días)

- [ ] Integración con KuCoin API
- [ ] Fetch de precios reales
- [ ] Updates periódicos (cada 5 segundos)
- [ ] Datos 24h (volume, high, low)

### 🎯 Pendiente (Flutter - Cuando quieras)

- [ ] Implementar UI de precios
- [ ] Probar suscripción
- [ ] Probar updates
- [ ] Feedback a backend

---

## 🤝 Próximos Pasos

### Para Flutter Team

1. **Implementar UI** usando el código de ejemplo
2. **Probar suscripción** al canal
3. **Verificar formato** de mensajes
4. **Dar feedback** si algo no funciona como esperado

### Para Backend Team

1. **Integrar KuCoin API** (4-6 horas)
2. **Fetch precios reales** cada 5 segundos
3. **Broadcast a subscribers**
4. **Coordinar testing** con Flutter

---

## 📞 Contacto

### ¿Preguntas?

- **Slack**: #flutter-dev o #backend-dev
- **Issues**: GitHub con label `websocket` y `market-prices`
- **Urgente**: Tag @backend-team en Slack

### ¿Problemas?

Si algo no funciona:

1. Verificar que el servidor está corriendo: `curl http://localhost:10600/health`
2. Verificar que el canal existe: `curl http://localhost:10600/api/v1/ws/channels`
3. Revisar logs del servidor: `sudo journalctl -u trading-mcp-server -f`
4. Reportar en Slack con detalles del error

---

## 🎉 Resumen

**Estado**: ✅ **LISTO PARA FLUTTER**

**Lo que puedes hacer ahora**:
- Implementar UI de precios
- Probar suscripción
- Verificar formato de mensajes
- Dar feedback

**Lo que backend hará**:
- Conectar exchange API (1-2 días)
- Enviar precios reales
- Updates cada 5 segundos

**Resultado final**:
- Precios en tiempo real en Flutter
- Sin polling HTTP
- Mejor UX para usuarios
- Foundation para features futuros

---

**¡Gracias por la paciencia! El canal está listo para que empiecen a trabajar. 🚀**

---

**Documento**: Flutter Handoff  
**Versión**: 1.0  
**Fecha**: January 24, 2026  
**Autor**: Backend Team  
**Para**: Flutter Team
