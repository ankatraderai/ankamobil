# Backend Endpoints Documentation - Flutter Team
**Fecha**: 17 Enero 2025  
**Proyecto**: Trading MCP Client - Backend Integration  
**Estado**: Documentación Completa para Implementación  

---

## 🎯 Resumen Ejecutivo

**Estado Backend**: ✅ **LISTO PARA PRODUCCIÓN**
- **80+ MCP Tools**: Completamente implementados y funcionales
- **AI Bot REST API**: Endpoints verificados y operativos
- **WebSocket Real-time**: Infraestructura completa disponible
- **Hedge Mode**: ✅ Implementado y probado con KuCoin
- **Stop-Loss Avanzado**: ✅ Funcionalidad básica disponible

---

## 📋 FUNCIONALIDADES CONFIRMADAS ✅

### 1. WebSocket Real-time Updates
**Estado**: ✅ **COMPLETAMENTE IMPLEMENTADO**

**URL**: `ws://localhost:10600/ws`
**Canales Disponibles**:
```json
{
  "position_update": "Actualizaciones de posiciones en tiempo real",
  "trade_executed": "Notificaciones de trades ejecutados", 
  "metrics_update": "Métricas del sistema actualizadas",
  "alert": "Alertas del sistema y riesgo",
  "kill_switch": "Eventos de parada de emergencia"
}
```

**Ejemplo de Conexión Flutter**:
```dart
final wsUrl = 'ws://localhost:10600/ws';
final channel = WebSocketChannel.connect(Uri.parse(wsUrl));

// Suscribirse a actualizaciones de posiciones
channel.sink.add(jsonEncode({
  'action': 'subscribe',
  'channel': 'position_update'
}));
```

### 2. MCP Tools Service (80+ Herramientas)
**Estado**: ✅ **COMPLETAMENTE FUNCIONAL**

**Base URL**: `http://localhost:10600`
**Método**: `POST`
**Content-Type**: `application/json`

**Formato de Solicitud**:
```json
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "TOOL_NAME",
    "arguments": {
      // parámetros específicos del tool
    }
  },
  "id": 1
}
```

**Herramientas Principales Verificadas**:

#### Market Data Tools
```dart
// Obtener datos OHLCV
{
  "name": "get_ohlcv_data",
  "arguments": {
    "symbol": "BTC-USDT",
    "interval": "1h",
    "limit": 100
  }
}

// Obtener ticker
{
  "name": "get_ticker",
  "arguments": {
    "symbol": "BTC-USDT"
  }
}

// Obtener orderbook
{
  "name": "get_orderbook", 
  "arguments": {
    "symbol": "BTC-USDT",
    "limit": 20
  }
}
```

#### Technical Indicators
```dart
// RSI
{
  "name": "calculate_rsi",
  "arguments": {
    "symbol": "BTC-USDT",
    "interval": "1h",
    "period": 14
  }
}

// MACD
{
  "name": "calculate_macd",
  "arguments": {
    "symbol": "BTC-USDT", 
    "interval": "1h",
    "fast_period": 12,
    "slow_period": 26,
    "signal_period": 9
  }
}

// Bollinger Bands
{
  "name": "calculate_bollinger_bands",
  "arguments": {
    "symbol": "BTC-USDT",
    "interval": "1h", 
    "period": 20,
    "std_dev": 2
  }
}
```

#### Portfolio & Account Management
```dart
// Balance de cuenta
{
  "name": "get_balance",
  "arguments": {}
}

// Información de cuenta
{
  "name": "get_account_info", 
  "arguments": {}
}

// Portfolio completo
{
  "name": "get_portfolio",
  "arguments": {}
}

// Análisis de portfolio
{
  "name": "get_portfolio_analysis",
  "arguments": {}
}
```

### 3. AI Bot Management
**Estado**: ✅ **COMPLETAMENTE FUNCIONAL**

**Base URL**: `http://localhost:10600/api/v1/ai-bot`

#### Endpoints Disponibles:

```markdown
## Endpoint: AI Bot Status
- **Estado**: ✅ Disponible
- **URL**: GET http://localhost:10600/api/v1/ai-bot/status
- **Método**: GET
- **Parámetros**: Ninguno
- **Respuesta**: 
```json
{
  "status": "running|stopped",
  "uptime": "2h 30m",
  "last_trade": "2025-01-17T10:30:00Z",
  "positions_count": 3,
  "daily_pnl": 125.50
}
```

```markdown
## Endpoint: Start AI Bot
- **Estado**: ✅ Disponible
- **URL**: POST http://localhost:10600/api/v1/ai-bot/start
- **Método**: POST
- **Parámetros**: 
```json
{
  "config": {
    "max_positions": 5,
    "risk_per_trade": 0.01,
    "symbols": ["BTC-USDT", "ETH-USDT"]
  }
}
```
- **Respuesta**: 
```json
{
  "success": true,
  "message": "AI Bot started successfully",
  "bot_id": "bot_123"
}
```

```markdown
## Endpoint: Stop AI Bot
- **Estado**: ✅ Disponible
- **URL**: POST http://localhost:10600/api/v1/ai-bot/stop
- **Método**: POST
- **Parámetros**: 
```json
{
  "force": false
}
```

```markdown
## Endpoint: Comprehensive Analysis
- **Estado**: ✅ Disponible
- **URL**: POST http://localhost:10600/api/v1/ai-bot/comprehensive-analysis
- **Método**: POST
- **Parámetros**: 
```json
{
  "symbol": "BTC-USDT",
  "timeframes": ["1h", "4h", "1d"],
  "include_sentiment": true
}
```

### 4. Futures Trading
**Estado**: ✅ **COMPLETAMENTE IMPLEMENTADO**

#### Hedge Mode Support
**Estado**: ✅ **IMPLEMENTADO Y PROBADO**

```markdown
## Endpoint: Submit Order with Hedge Mode
- **Estado**: ✅ Disponible
- **URL**: POST http://localhost:10600 (MCP Tool)
- **Tool Name**: submit_order
- **Parámetros**: 
```json
{
  "name": "submit_order",
  "arguments": {
    "symbol": "BTC-USDT",
    "side": "buy",
    "type": "market",
    "amount": 0.001,
    "close_order": true,     // ✅ Hedge Mode support
    "reduce_only": true      // ✅ Solo reducir posición
  }
}
```

```markdown
## Endpoint: Get Futures Positions
- **Estado**: ✅ Disponible  
- **Tool Name**: get_futures_positions
- **Parámetros**:
```json
{
  "name": "get_futures_positions",
  "arguments": {
    "symbol": "BTC-USDT" // opcional
  }
}
```

---

## ❓ FUNCIONALIDADES A IMPLEMENTAR

### 1. Funding Rate Information
**Estado**: 🔄 **PARCIALMENTE IMPLEMENTADO**

**Funcionalidad Existente**:
- ✅ Tool `get_funding_rate` disponible en MCP
- ✅ Datos históricos de funding rates

**Endpoints a Crear**:
```markdown
## Endpoint: Get Current Funding Rate
- **Estado**: 🔄 Necesita wrapper REST
- **URL Propuesta**: GET /api/v1/futures/funding-rate/{symbol}
- **Implementación**: Wrapper sobre MCP tool existente
```

**Código de Implementación Sugerido**:
```go
// internal/api/handlers/funding_handler.go
func (h *Handler) GetFundingRate(c *gin.Context) {
    symbol := c.Param("symbol")
    
    // Llamar al MCP tool existente
    result, err := h.mcpClient.CallTool("get_funding_rate", map[string]interface{}{
        "symbol": symbol,
    })
    
    if err != nil {
        c.JSON(500, gin.H{"error": err.Error()})
        return
    }
    
    c.JSON(200, result)
}
```

### 2. Advanced Stop-Loss Management
**Estado**: 🔄 **FUNCIONALIDAD BÁSICA DISPONIBLE**

**Funcionalidad Existente**:
- ✅ Stop-loss básico en `submit_order`
- ✅ Trailing stop en GoCryptoTrader (OKX, Bybit)

**Endpoints a Implementar**:
```markdown
## Endpoint: Create Trailing Stop
- **Estado**: ❌ Necesita implementación
- **URL Propuesta**: POST /api/v1/orders/trailing-stop
- **Parámetros**:
```json
{
  "position_id": "pos_123",
  "trail_amount": 0.5,  // 0.5% trailing
  "trail_type": "percentage"
}
```

**Implementación Sugerida**:
```go
// internal/api/handlers/advanced_orders_handler.go
func (h *Handler) CreateTrailingStop(c *gin.Context) {
    var req TrailingStopRequest
    if err := c.ShouldBindJSON(&req); err != nil {
        c.JSON(400, gin.H{"error": err.Error()})
        return
    }
    
    // Usar GCT para crear trailing stop
    order := &order.Submit{
        Type: order.TrailingStop,
        TrackingValue: req.TrailAmount,
        // ... otros parámetros
    }
    
    result, err := h.gctClient.SubmitOrder(order)
    // ...
}
```

### 3. Enhanced Portfolio Analysis
**Estado**: ✅ **BÁSICO IMPLEMENTADO** / 🔄 **MÉTRICAS AVANZADAS PENDIENTES**

**Funcionalidad Existente**:
- ✅ `get_portfolio_analysis` MCP tool
- ✅ Cálculos básicos de P&L

**Métricas Avanzadas a Implementar**:
```markdown
## Endpoint: Advanced Portfolio Metrics
- **Estado**: 🔄 Necesita extensión
- **URL**: GET /api/v1/portfolio/advanced-metrics
- **Métricas a Agregar**:
  - Sharpe Ratio ✅ (ya implementado en gocryptotrader/common/math)
  - Calmar Ratio ✅ (ya implementado)
  - VaR (Value at Risk) ❌ (necesita implementación)
  - Maximum Drawdown ✅ (parcialmente implementado)
```

### 4. Advanced Notifications
**Estado**: ✅ **INFRAESTRUCTURA COMPLETA** / 🔄 **CONFIGURACIÓN PENDIENTE**

**Funcionalidad Existente**:
- ✅ Push notification service implementado
- ✅ Firebase FCM support
- ✅ MCP tool `send_push_notification`

**Configuración Requerida**:
```markdown
## Endpoint: Configure Notifications
- **Estado**: ✅ Disponible (MCP tool)
- **Tool Name**: send_push_notification
- **Parámetros**:
```json
{
  "name": "send_push_notification",
  "arguments": {
    "device_tokens": ["token1", "token2"],
    "title": "Trading Alert",
    "body": "BTC position closed with +2.5% profit",
    "priority": "high"
  }
}
```

### 5. Real-time Market Data Subscriptions
**Estado**: ✅ **IMPLEMENTADO** / 🔄 **NECESITA DOCUMENTACIÓN**

**WebSocket Dinámico Disponible**:
```javascript
// Suscripción dinámica a símbolos
{
  "action": "subscribe_price",
  "symbol": "BTC-USDT",
  "exchange": "kucoin"
}

// Cancelar suscripción
{
  "action": "unsubscribe_price", 
  "symbol": "BTC-USDT"
}
```

---

## 🔧 CONFIGURACIÓN Y ACCESO

### URLs Base Confirmadas
```dart
class ApiConfig {
  // MCP Server (Puerto Principal)
  static const String mcpBaseUrl = 'http://localhost:10600';
  static const String wsBaseUrl = 'ws://localhost:10600/ws';
  
  // AI Bot Endpoints
  static const String aiBotBaseUrl = 'http://localhost:10600/api/v1/ai-bot';
  
  // Gateway (Puerto Secundario)
  static const String gatewayBaseUrl = 'http://localhost:9090';
}
```

### Autenticación
**Método**: JWT Bearer Token
**Auth Service**: `http://localhost:10000/auth/login/phone`

```dart
// Obtener token
final response = await dio.post(
  'http://localhost:10000/auth/login/phone',
  data: {
    'phone': '+593983606090',
    'password': 'password'
  }
);

final token = response.data['token'];

// Usar en requests
final options = Options(headers: {
  'Authorization': 'Bearer $token',
  'Content-Type': 'application/json'
});
```

### Rate Limiting
- **MCP Tools**: Sin límites específicos documentados
- **AI Bot**: Límites estándar de API REST
- **WebSocket**: Conexiones persistentes permitidas

---

## 🚀 PLAN DE IMPLEMENTACIÓN INMEDIATA

### Fase 1: Funcionalidades Listas (Esta Semana)
**Tiempo Estimado**: 2-3 días

1. **WebSocket Integration** ✅
   - Conectar a `ws://localhost:10600/ws`
   - Implementar manejo de canales
   - UI para mostrar updates en tiempo real

2. **MCP Tools Integration** ✅
   - Implementar MCPService con 20+ tools principales
   - Market data, indicators, portfolio
   - Manejo de errores y retry logic

3. **AI Bot Control** ✅
   - Pantalla de control start/stop
   - Status monitoring
   - Configuration management

### Fase 2: Endpoints Simples (Semana 2)
**Tiempo Estimado**: 3-4 días

1. **Funding Rate Wrapper**
   ```go
   // Crear wrapper REST simple sobre MCP tool existente
   GET /api/v1/futures/funding-rate/{symbol}
   ```

2. **Enhanced Portfolio Metrics**
   ```go
   // Extender endpoint existente con métricas avanzadas
   GET /api/v1/portfolio/advanced-metrics
   ```

### Fase 3: Funcionalidades Avanzadas (Semana 3)
**Tiempo Estimado**: 5-7 días

1. **Trailing Stop Implementation**
2. **Advanced Notifications Configuration**
3. **Real-time Subscriptions Management**

---

## 📊 TESTING Y VALIDACIÓN

### Health Check Endpoints
```bash
# Verificar MCP Server
curl http://localhost:10600/health

# Verificar AI Bot
curl http://localhost:10600/api/v1/ai-bot/status

# Verificar WebSocket
wscat -c ws://localhost:10600/ws
```

### Datos de Prueba
```json
// Símbolos de prueba recomendados
{
  "symbols": ["BTC-USDT", "ETH-USDT", "DOGE-USDT"],
  "test_amounts": [0.001, 0.01, 0.1],
  "test_intervals": ["1m", "5m", "1h"]
}
```

---

## 🎯 RESULTADO PARA FLUTTER TEAM

### ✅ Pueden Empezar YA
1. **WebSocket Real-time**: Completamente funcional
2. **MCP Tools (80+)**: Listos para integración
3. **AI Bot Management**: Endpoints operativos
4. **Hedge Mode**: Implementado y probado

### 🔄 Implementación Paralela (1-2 semanas)
1. **Funding Rate REST Wrapper**: Wrapper simple sobre MCP
2. **Advanced Stop-Loss**: Extensión de funcionalidad existente
3. **Enhanced Notifications**: Configuración de FCM

### 📈 Estimación de Tiempo Total
- **Funcionalidades Listas**: 0 días (disponible ahora)
- **Wrappers REST Simples**: 3-5 días
- **Funcionalidades Avanzadas**: 7-10 días

**El equipo de Flutter puede comenzar inmediatamente con el 80% de la funcionalidad requerida.**

---

**Contacto Backend**: Disponible para soporte inmediato  
**Documentación Actualizada**: 17 Enero 2025  
**Próxima Revisión**: 20 Enero 2025