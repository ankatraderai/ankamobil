# 🎯 Backend - Próximos Pasos para Market Prices

**Para**: Equipo de Backend  
**De**: Equipo de Flutter  
**Fecha**: 24 de Enero, 2026  
**Prioridad**: Media

---

## ✅ Lo que Flutter Ya Tiene Listo

Flutter está **100% listo** para recibir precios de mercado vía WebSocket. Ya implementamos:

- ✅ Modelo de datos `MarketPrice`
- ✅ Provider de estado `MarketPriceProvider`
- ✅ Widget de UI `RealtimePriceWidget`
- ✅ Suscripción automática al canal `market_prices`
- ✅ Manejo de 3 tipos de mensajes: update, snapshot, error
- ✅ Animaciones y estados de conexión

**Resultado**: Cuando ustedes envíen precios, aparecerán automáticamente en la UI sin cambios adicionales.

---

## 🎯 Lo que Necesitamos de Backend

### 1. Integración con Exchange API

**Objetivo**: Conectar con KuCoin o Binance para obtener precios reales

**Símbolos que Flutter solicita**:
```
BTC-USDT
ETH-USDT
SHIB-USDT
(y cualquier otro asset en el portfolio del usuario)
```

**Frecuencia recomendada**: Cada 5 segundos

### 2. Envío de Precios vía WebSocket

**Formato de mensaje que Flutter espera**:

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

**Campos obligatorios**:
- `symbol` (string)
- `price` (number)
- `last_update` (ISO 8601 string)
- `source` (string: "kucoin", "binance", etc.)

**Campos opcionales** (pero recomendados):
- `bid`, `ask` (number)
- `volume_24h` (number)
- `change_24h` (number)
- `change_24h_percent` (number)
- `high_24h`, `low_24h` (number)

---

## 🧪 Cómo Probar

### 1. Verificar que Flutter se Suscribe

Cuando un usuario abre Portfolio screen, Flutter envía:

```json
{
  "type": "subscribe",
  "channels": ["market_prices"],
  "symbols": ["BTC-USDT", "ETH-USDT", "SHIB-USDT"]
}
```

**Verificar en logs del backend**:
```
[WebSocket] Client subscribed to market_prices with symbols: BTC-USDT, ETH-USDT, SHIB-USDT
```

### 2. Enviar Snapshot Inicial (Opcional pero Recomendado)

Inmediatamente después de la suscripción, enviar precios actuales:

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
      },
      {
        "symbol": "ETH-USDT",
        "price": 2345.67,
        "last_update": "2026-01-24T19:00:00Z",
        "source": "kucoin"
      }
    ]
  }
}
```

**Beneficio**: Usuario ve precios inmediatamente sin esperar el próximo update.

### 3. Enviar Updates Periódicos

Cada 5 segundos (o cuando el precio cambie), enviar:

```json
{
  "type": "market_price.update",
  "timestamp": "2026-01-24T19:00:05Z",
  "payload": {
    "symbol": "BTC-USDT",
    "price": 45200.00,
    "change_24h_percent": 0.17,
    "last_update": "2026-01-24T19:00:05Z",
    "source": "kucoin"
  }
}
```

### 4. Verificar en Flutter

**Lo que deberían ver**:
1. Precios aparecen en cada asset card
2. Precios se actualizan cada 5 segundos
3. Flash verde cuando precio sube
4. Flash rojo cuando precio baja
5. Indicador verde de "Fresh" (< 30 segundos)

---

## 🔧 Implementación Sugerida (Backend)

### Opción 1: Polling del Exchange

```python
import asyncio
from kucoin.client import Market

async def fetch_and_broadcast_prices():
    client = Market()
    
    while True:
        # Obtener símbolos suscritos
        symbols = get_subscribed_symbols()  # ['BTC-USDT', 'ETH-USDT']
        
        for symbol in symbols:
            # Fetch precio del exchange
            ticker = client.get_ticker(symbol)
            
            # Crear mensaje
            message = {
                "type": "market_price.update",
                "timestamp": datetime.utcnow().isoformat() + "Z",
                "payload": {
                    "symbol": symbol,
                    "price": float(ticker['price']),
                    "bid": float(ticker['bestBid']),
                    "ask": float(ticker['bestAsk']),
                    "volume_24h": float(ticker['vol']),
                    "change_24h_percent": float(ticker['changeRate']) * 100,
                    "last_update": datetime.utcnow().isoformat() + "Z",
                    "source": "kucoin"
                }
            }
            
            # Broadcast a todos los clientes suscritos
            await broadcast_to_subscribers("market_prices", message)
        
        # Esperar 5 segundos
        await asyncio.sleep(5)
```

### Opción 2: WebSocket del Exchange (Más Eficiente)

```python
from kucoin.client import WsToken
from kucoin.ws_client import KucoinWsClient

async def subscribe_to_exchange_prices():
    client = WsToken()
    ws_client = KucoinWsClient(client)
    
    # Suscribirse a ticker de símbolos
    symbols = get_subscribed_symbols()
    
    async def handle_ticker(msg):
        # Transformar mensaje del exchange al formato Flutter
        message = {
            "type": "market_price.update",
            "timestamp": datetime.utcnow().isoformat() + "Z",
            "payload": {
                "symbol": msg['symbol'],
                "price": float(msg['price']),
                "bid": float(msg['bestBid']),
                "ask": float(msg['bestAsk']),
                "volume_24h": float(msg['vol']),
                "change_24h_percent": float(msg['changeRate']) * 100,
                "last_update": msg['time'],
                "source": "kucoin"
            }
        }
        
        # Broadcast a Flutter clients
        await broadcast_to_subscribers("market_prices", message)
    
    # Suscribirse al ticker
    await ws_client.subscribe(f'/market/ticker:{",".join(symbols)}', handle_ticker)
```

---

## 📊 Gestión de Suscripciones

### Tracking de Símbolos Suscritos

```python
# Mantener un set de símbolos por cliente
client_subscriptions = {
    "client_id_1": {"BTC-USDT", "ETH-USDT"},
    "client_id_2": {"BTC-USDT", "SHIB-USDT"},
}

# Cuando un cliente se suscribe
def handle_subscribe(client_id, symbols):
    if client_id not in client_subscriptions:
        client_subscriptions[client_id] = set()
    
    client_subscriptions[client_id].update(symbols)
    
    # Enviar snapshot inicial
    send_snapshot(client_id, symbols)

# Cuando un cliente se desconecta
def handle_disconnect(client_id):
    if client_id in client_subscriptions:
        del client_subscriptions[client_id]
```

### Optimización: Fetch Solo Símbolos Necesarios

```python
def get_all_subscribed_symbols():
    """Retorna todos los símbolos que al menos un cliente necesita"""
    all_symbols = set()
    for symbols in client_subscriptions.values():
        all_symbols.update(symbols)
    return list(all_symbols)

# Usar esto para fetch del exchange
symbols_to_fetch = get_all_subscribed_symbols()
```

---

## ⚠️ Manejo de Errores

### Símbolo No Encontrado

Si un símbolo no existe en el exchange:

```json
{
  "type": "market_price.error",
  "timestamp": "2026-01-24T19:00:00Z",
  "payload": {
    "symbol": "INVALID-USDT",
    "error": "Symbol not found on exchange"
  }
}
```

Flutter lo manejará mostrando "Loading..." o el último precio conocido.

### Exchange API Down

Si el exchange API falla:
1. Loggear el error
2. Continuar intentando cada 30 segundos
3. No enviar mensajes de error a Flutter (para evitar spam)
4. Flutter mostrará el último precio conocido

---

## 📈 Métricas Recomendadas

### Monitorear

1. **Latencia de Updates**
   - Tiempo desde fetch del exchange hasta broadcast a Flutter
   - Objetivo: < 100ms

2. **Frecuencia de Updates**
   - Updates por segundo por símbolo
   - Objetivo: 1 update cada 5 segundos

3. **Clientes Activos**
   - Número de clientes suscritos a market_prices
   - Símbolos únicos solicitados

4. **Errores**
   - Rate limit del exchange
   - Símbolos no encontrados
   - Desconexiones del exchange WebSocket

---

## 🎯 Checklist de Implementación

### Fase 1: Setup Básico
- [ ] Configurar cliente de KuCoin/Binance API
- [ ] Implementar fetch de ticker para un símbolo
- [ ] Probar que se obtienen datos correctos

### Fase 2: Integración WebSocket
- [ ] Implementar handler de suscripción
- [ ] Almacenar símbolos suscritos por cliente
- [ ] Implementar broadcast de precios

### Fase 3: Snapshot Inicial
- [ ] Implementar envío de snapshot al suscribirse
- [ ] Verificar que Flutter recibe snapshot

### Fase 4: Updates Periódicos
- [ ] Implementar polling cada 5 segundos
- [ ] O suscribirse al WebSocket del exchange
- [ ] Broadcast updates a clientes

### Fase 5: Testing
- [ ] Probar con 1 cliente, 1 símbolo
- [ ] Probar con múltiples clientes
- [ ] Probar con múltiples símbolos
- [ ] Probar desconexión/reconexión
- [ ] Verificar en Flutter que todo funciona

---

## 📞 Coordinación

### Cuando Estén Listos para Probar

1. **Avisar en Slack**: #flutter-dev
2. **Compartir**:
   - URL del servidor WebSocket
   - Símbolos disponibles
   - Formato exacto de mensajes

3. **Testing Conjunto**:
   - Flutter team abrirá Portfolio screen
   - Backend team verificará suscripción en logs
   - Backend enviará precios de prueba
   - Flutter team verificará que aparecen en UI

### Si Hay Problemas

1. **Verificar formato de mensaje**:
   - ¿Tiene campo `type`?
   - ¿Tiene campo `payload`?
   - ¿Campos están en snake_case?

2. **Verificar símbolos**:
   - ¿Flutter envía "BTC-USDT"?
   - ¿Backend espera "BTCUSDT"?
   - Necesitamos mismo formato

3. **Verificar timestamps**:
   - Deben ser ISO 8601: "2026-01-24T19:00:05Z"
   - Incluir 'Z' al final

---

## 🎉 Resultado Final

Cuando todo esté listo:

- ✅ Usuario abre Portfolio
- ✅ Ve precios reales en tiempo real
- ✅ Precios se actualizan cada 5 segundos
- ✅ Animaciones verdes/rojas en cambios
- ✅ Indicador de frescura de datos
- ✅ Mejor UX que polling HTTP

---

**¡Gracias por su colaboración!**

Si tienen preguntas, ping en Slack: #flutter-dev o #backend-dev

---

**Documento**: Backend Next Steps  
**Versión**: 1.0  
**Fecha**: 24 de Enero, 2026  
**Autor**: Flutter Team
