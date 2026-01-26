# 🏗️ Trading MCP - Arquitectura Completa del Sistema

**Versión**: 5.0.0  
**Fecha**: 19 Enero 2026  
**Estado**: ✅ **DOCUMENTACIÓN COMPLETA Y VERIFICADA**

---

## 📋 Tabla de Contenidos

1. [Visión General del Sistema](#1-visión-general-del-sistema)
2. [Arquitectura de Alto Nivel](#2-arquitectura-de-alto-nivel)
3. [Componentes Principales](#3-componentes-principales)
4. [Módulos Funcionales](#4-módulos-funcionales)
5. [Flujos de Datos](#5-flujos-de-datos)
6. [Casos de Uso](#6-casos-de-uso)
7. [Integraciones](#7-integraciones)
8. [Seguridad y Autenticación](#8-seguridad-y-autenticación)

---

## 1. Visión General del Sistema

### 1.1 Propósito

Trading MCP es una plataforma completa de trading de criptomonedas que proporciona:

- **96 herramientas MCP** para operaciones de trading automatizadas
- **Integración multi-exchange** (KuCoin, Binance, Bybit, OKX, Huobi)
- **Análisis técnico avanzado** con 17+ indicadores
- **Gestión de riesgo** automatizada
- **Trading algorítmico** con bots de IA
- **API REST y WebSocket** para aplicaciones cliente
- **Notificaciones en tiempo real** (FCM/APNS)

### 1.2 Características Principales

```
┌─────────────────────────────────────────────────────────────────┐
│                    TRADING MCP PLATFORM                         │
├─────────────────────────────────────────────────────────────────┤
│  ✅ 96 MCP Tools (JSON-RPC 2.0)                                 │
│  ✅ Multi-Exchange Support (5 exchanges)                        │
│  ✅ Real-time Market Data (WebSocket)                           │
│  ✅ Advanced Technical Analysis (17+ indicators)                │
│  ✅ AI-Powered Trading Bots                                     │
│  ✅ Risk Management & Portfolio Analytics                       │
│  ✅ Push Notifications (FCM/APNS)                               │
│  ✅ Backtesting & Strategy Optimization                         │
│  ✅ Scalping & HFT Capabilities                                 │
│  ✅ Secure Credential Management                                │
└─────────────────────────────────────────────────────────────────┘
```

### 1.3 Stack Tecnológico

| Capa | Tecnología | Propósito |
|------|-----------|-----------|
| **Backend Core** | Go 1.21+ | Alto rendimiento, concurrencia |
| **Trading Engine** | GoCryptoTrader | Integración con exchanges |
| **Protocol** | JSON-RPC 2.0 | Comunicación MCP |
| **API REST** | Gin Framework | Endpoints HTTP |
| **WebSocket** | Gorilla WebSocket | Datos en tiempo real |
| **Database** | PostgreSQL | Persistencia de datos |
| **Cache** | Redis | Cache de alta velocidad |
| **Auth** | JWT | Autenticación segura |
| **Notifications** | FCM/APNS | Push notifications |
| **Monitoring** | Prometheus + Grafana | Métricas y alertas |

---

## 2. Arquitectura de Alto Nivel

### 2.1 Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          CLIENT APPLICATIONS                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌─────────────┐│
│  │ Flutter App  │  │  Web Client  │  │  CLI Tools   │  │  AI Agents  ││
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  └──────┬──────┘│
└─────────┼──────────────────┼──────────────────┼──────────────────┼──────┘
          │                  │                  │                  │
          └──────────────────┴──────────────────┴──────────────────┘
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                          API GATEWAY LAYER                              │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │  Kong API Gateway (Port 10000)                                   │  │
│  │  - Rate Limiting                                                 │  │
│  │  - Authentication                                                │  │
│  │  - Load Balancing                                                │  │
│  └──────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                       TRADING MCP SERVER (Port 10600)                   │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │  MCP Protocol Handler (JSON-RPC 2.0)                             │  │
│  │  ├─ 96 MCP Tools                                                 │  │
│  │  ├─ Request Validation                                           │  │
│  │  └─ Response Formatting                                          │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │  REST API Handler (Gin Framework)                                │  │
│  │  ├─ Portfolio Endpoints                                          │  │
│  │  ├─ Order Management                                             │  │
│  │  ├─ Market Data                                                  │  │
│  │  └─ Bot Management                                               │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │  WebSocket Handler                                               │  │
│  │  ├─ Real-time Market Data                                        │  │
│  │  ├─ Order Updates                                                │  │
│  │  └─ Portfolio Changes                                            │  │
│  └──────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         BUSINESS LOGIC LAYER                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌──────────────┐  │
│  │  Portfolio  │  │    Order    │  │   Market    │  │     Risk     │  │
│  │  Manager    │  │   Manager   │  │   Data      │  │  Management  │  │
│  └─────────────┘  └─────────────┘  └─────────────┘  └──────────────┘  │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌──────────────┐  │
│  │  Technical  │  │     AI      │  │ Backtesting │  │ Notification │  │
│  │  Analysis   │  │   Trading   │  │   Engine    │  │   Service    │  │
│  └─────────────┘  └─────────────┘  └─────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                      GOCRYPTOTRADER ENGINE (Port 9052)                  │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │  Exchange Integrations                                           │  │
│  │  ├─ KuCoin (Primary)                                             │  │
│  │  ├─ Binance                                                      │  │
│  │  ├─ Bybit                                                        │  │
│  │  ├─ OKX                                                          │  │
│  │  └─ Huobi                                                        │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │  Core Trading Functions                                          │  │
│  │  ├─ Order Execution                                              │  │
│  │  ├─ Balance Management                                           │  │
│  │  ├─ Position Tracking                                            │  │
│  │  └─ Market Data Streaming                                        │  │
│  └──────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         DATA & STORAGE LAYER                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌──────────────┐  │
│  │ PostgreSQL  │  │    Redis    │  │  File Store │  │    Logs      │  │
│  │  Database   │  │    Cache    │  │  (Configs)  │  │  (Journal)   │  │
│  └─────────────┘  └─────────────┘  └─────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                        EXTERNAL SERVICES                                │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌──────────────┐  │
│  │  Exchange   │  │     AI      │  │     FCM     │  │    APNS      │  │
│  │    APIs     │  │  Providers  │  │ (Android)   │  │    (iOS)     │  │
│  └─────────────┘  └─────────────┘  └─────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
```

### 2.2 Flujo de Comunicación

```
Cliente → Kong Gateway → Trading MCP Server → GoCryptoTrader → Exchange
   ↑                                                                  ↓
   └──────────────────── Response ←──────────────────────────────────┘
```


---

## 3. Componentes Principales

### 3.1 Trading MCP Server

**Responsabilidad**: Servidor principal que expone 96 herramientas MCP y API REST.

**Características**:
- JSON-RPC 2.0 protocol handler
- REST API con Gin framework
- WebSocket server para datos en tiempo real
- Gestión de autenticación JWT
- Rate limiting y validación de requests
- Logging y monitoreo

**Tecnologías**:
- Go 1.21+
- Gin Web Framework
- Gorilla WebSocket
- JWT-Go

**Puerto**: 10600

**Endpoints Principales**:
```
POST /mcp                    # MCP JSON-RPC 2.0
GET  /api/v1/portfolio       # Portfolio REST API
POST /api/v1/orders          # Order Management
GET  /api/v1/market/*        # Market Data
WS   /ws                     # WebSocket Real-time
GET  /health                 # Health Check
```

### 3.2 GoCryptoTrader Engine

**Responsabilidad**: Motor de trading que se conecta directamente con exchanges.

**Características**:
- Integración nativa con 5+ exchanges
- Gestión de credenciales seguras
- Ejecución de órdenes
- Streaming de market data
- Balance y position tracking
- Order book management

**Tecnologías**:
- Go
- Exchange-specific SDKs
- WebSocket clients

**Puerto**: 9052

**API Interna**:
```
GET  /api/v1/config/exchanges    # Exchange configuration
POST /api/v1/orders              # Order submission
GET  /api/v1/portfolio           # Portfolio data
GET  /api/v1/ticker              # Market ticker
```

### 3.3 Kong API Gateway

**Responsabilidad**: Gateway de entrada para todas las peticiones externas.

**Características**:
- Rate limiting global
- Authentication y authorization
- Load balancing
- Request/response transformation
- Logging y analytics
- SSL/TLS termination

**Puerto**: 10000

### 3.4 PostgreSQL Database

**Responsabilidad**: Almacenamiento persistente de datos.

**Esquemas Principales**:
- `users`: Usuarios y autenticación
- `credentials`: Credenciales de exchanges
- `orders`: Historial de órdenes
- `trades`: Historial de trades
- `bots`: Configuración de bots
- `notifications`: Configuración de notificaciones
- `audit_logs`: Logs de auditoría

### 3.5 Redis Cache

**Responsabilidad**: Cache de alta velocidad para datos frecuentes.

**Uso**:
- Market data caching (ticker, orderbook)
- Session management
- Rate limiting counters
- WebSocket connection tracking
- Temporary data storage

---

## 4. Módulos Funcionales

### 4.1 Market Data Module (15 herramientas)

**Propósito**: Obtener datos de mercado en tiempo real y históricos.

**Herramientas**:
1. `get_ticker` - Precio actual y estadísticas 24h
2. `get_orderbook` - Libro de órdenes (bids/asks)
3. `get_candles` - Datos OHLCV históricos
4. `get_trades` - Trades recientes
5. `get_markets` - Mercados disponibles
6. `get_market_types` - Tipos de mercado (spot/futures)
7. `get_exchange_info` - Información del exchange
8. `get_24h_stats` - Estadísticas 24 horas
9. `get_funding_rate` - Tasa de funding (futures)
10. `get_mark_price` - Precio mark (futures)
11. `get_index_price` - Precio índice (futures)
12. `get_open_interest` - Interés abierto (futures)
13. `get_liquidations` - Liquidaciones recientes
14. `get_correlation` - Correlación entre pares
15. `get_exposure` - Exposición actual del mercado

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│   GCT    │─────▶│ Exchange │
└──────────┘      └─────────────┘      └──────────┘      └──────────┘
     │                   │                   │                  │
     │                   │                   │◀─────────────────┘
     │                   │                   │  Market Data
     │                   │◀──────────────────┘
     │                   │  Formatted Data
     │◀──────────────────┘
     │  JSON Response
```

**Caso de Uso - Get Ticker**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "get_ticker",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT"
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "pair": "BTC-USDT",
    "last": 95000.00,
    "bid": 94995.00,
    "ask": 95005.00,
    "high_24h": 96000.00,
    "low_24h": 94000.00,
    "volume_24h": 2500.50,
    "change_24h_percent": 2.5
  },
  "id": 1
}
```

### 4.2 Technical Analysis Module (17 herramientas)

**Propósito**: Calcular indicadores técnicos para análisis de mercado.

**Herramientas**:
1. `calculate_rsi` - Relative Strength Index
2. `calculate_macd` - Moving Average Convergence Divergence
3. `calculate_bollinger` - Bollinger Bands
4. `calculate_sma` - Simple Moving Average
5. `calculate_ema` - Exponential Moving Average
6. `calculate_stochastic` - Stochastic Oscillator
7. `calculate_atr` - Average True Range
8. `calculate_adx` - Average Directional Index
9. `calculate_cci` - Commodity Channel Index
10. `calculate_mfi` - Money Flow Index
11. `calculate_obv` - On-Balance Volume
12. `calculate_williams_r` - Williams %R
13. `calculate_vwap` - Volume Weighted Average Price
14. `calculate_fibonacci` - Fibonacci retracement levels
15. `calculate_ichimoku` - Ichimoku Cloud indicators
16. `calculate_rsi_futures` - RSI for futures markets
17. `calculate_macd_futures` - MACD for futures markets

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│   GCT    │─────▶│ Exchange │
└──────────┘      └─────────────┘      └──────────┘      └──────────┘
                         │                   │                  │
                         │                   │◀─────────────────┘
                         │                   │  Historical Data
                         │                   │
                         │              ┌────▼────┐
                         │              │TA Engine│
                         │              │Calculate│
                         │              └────┬────┘
                         │◀──────────────────┘
                         │  Indicator Values
```

**Caso de Uso - Calculate RSI**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "calculate_rsi",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT",
      "interval": "1h",
      "period": 14
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "rsi": 65.5,
    "signal": "neutral",
    "overbought": false,
    "oversold": false,
    "timestamp": "2026-01-19T10:30:00Z"
  },
  "id": 1
}
```

### 4.3 Portfolio Management Module (7 herramientas)

**Propósito**: Gestionar y analizar el portfolio del usuario.

**Herramientas**:
1. `get_balance` - Balance de una moneda específica
2. `get_portfolio` - Vista completa del portfolio
3. `get_positions` - Posiciones abiertas
4. `get_pnl` - Profit and Loss summary
5. `get_account_info` - Información detallada de cuenta
6. `get_trade_history` - Historial de trades
7. `get_trade_history_v2` - Historial mejorado con filtros

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│   GCT    │─────▶│ Exchange │
└──────────┘      └─────────────┘      └──────────┘      └──────────┘
                         │                   │                  │
                         │                   │◀─────────────────┘
                         │                   │  Account Data
                         │                   │
                         │              ┌────▼────┐
                         │              │Portfolio│
                         │              │ Manager │
                         │              └────┬────┘
                         │◀──────────────────┘
                         │  Aggregated Data
```

**Caso de Uso - Get Portfolio**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "get_portfolio",
    "arguments": {
      "exchange": "kucoin"
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "total_value_usd": 15432.50,
    "total_value_btc": 0.162,
    "total_pnl_usd": 1234.50,
    "total_pnl_percent": 8.73,
    "currencies": [
      {
        "symbol": "USDT",
        "balance": 5000.00,
        "value_usd": 5000.00
      },
      {
        "symbol": "BTC",
        "balance": 0.10,
        "value_usd": 9500.00
      }
    ]
  },
  "id": 1
}
```

### 4.4 Order Management Module (12 herramientas)

**Propósito**: Crear, modificar y gestionar órdenes de trading.

**Herramientas**:
1. `submit_order` - Crear orden (market/limit/stop)
2. `submit_market_order` - Orden de mercado rápida
3. `submit_limit_order` - Orden límite
4. `submit_stop_order` - Orden stop-loss/stop-limit
5. `simulate_order` - Simular orden sin ejecutar
6. `cancel_order` - Cancelar orden específica
7. `cancel_all_orders` - Cancelar todas las órdenes
8. `modify_order` - Modificar orden existente
9. `get_order_status` - Estado de orden específica
10. `get_order_history` - Historial de órdenes
11. `get_open_orders` - Órdenes abiertas
12. `close_futures_position` - Cerrar posición de futures

**Diagrama de Flujo - Submit Order**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│   Risk   │      │ Exchange │
└──────────┘      └─────────────┘      │  Check   │      └──────────┘
                         │              └────┬─────┘            │
                         │                   │                  │
                         │                   ▼                  │
                         │              ┌────────┐              │
                         │              │  GCT   │─────────────▶│
                         │              │ Order  │              │
                         │              │Manager │◀─────────────┘
                         │              └────┬───┘
                         │◀──────────────────┘
                         │  Order Confirmation
```

**Caso de Uso - Submit Limit Order**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "submit_limit_order",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT",
      "side": "buy",
      "amount": 0.001,
      "price": 94000.00
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "order_id": "order_123456",
    "status": "open",
    "pair": "BTC-USDT",
    "side": "buy",
    "type": "limit",
    "amount": 0.001,
    "price": 94000.00,
    "filled": 0,
    "remaining": 0.001,
    "created_at": "2026-01-19T10:30:00Z"
  },
  "id": 1
}
```

### 4.5 Risk Management Module (6 herramientas)

**Propósito**: Validar y gestionar riesgos de trading.

**Herramientas**:
1. `validate_trade` - Validar parámetros de trade
2. `check_risk_limits` - Verificar límites de riesgo
3. `calculate_position_size` - Calcular tamaño óptimo
4. `calculate_stop_loss` - Calcular precio de stop-loss
5. `calculate_take_profit` - Calcular precio de take-profit
6. `get_risk_state` - Estado actual de riesgo

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│   Risk   │
└──────────┘      └─────────────┘      │  Engine  │
                         │              └────┬─────┘
                         │                   │
                         │              ┌────▼────┐
                         │              │ Rules   │
                         │              │ Check   │
                         │              └────┬────┘
                         │◀──────────────────┘
                         │  Risk Assessment
```

**Caso de Uso - Calculate Position Size**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "calculate_position_size",
    "arguments": {
      "account_balance": 10000.00,
      "risk_percentage": 2.0,
      "entry_price": 95000.00,
      "stop_loss_price": 94000.00
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "position_size": 0.002,
    "position_value_usd": 190.00,
    "risk_amount_usd": 200.00,
    "risk_percentage": 2.0,
    "leverage_required": 1.0
  },
  "id": 1
}
```


### 4.6 Advanced Portfolio Analysis Module (2 herramientas - NUEVO 2025)

**Propósito**: Análisis avanzado de portfolio con métricas profesionales.

**Herramientas**:
1. `get_advanced_portfolio_metrics` - Sharpe ratio, Calmar ratio, VaR, drawdown
2. `get_portfolio_risk_metrics` - Análisis de riesgo con stress testing

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│   GCT    │─────▶│ Exchange │
└──────────┘      └─────────────┘      └──────────┘      └──────────┘
                         │                   │                  │
                         │                   │◀─────────────────┘
                         │                   │  Trade History
                         │                   │
                         │              ┌────▼────┐
                         │              │Advanced │
                         │              │Analytics│
                         │              └────┬────┘
                         │◀──────────────────┘
                         │  Metrics (Sharpe, VaR, etc.)
```

**Caso de Uso - Get Advanced Portfolio Metrics**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "get_advanced_portfolio_metrics",
    "arguments": {
      "exchange": "kucoin",
      "period_days": 30,
      "risk_free_rate": 0.02,
      "include_rebalancing": true
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "sharpe_ratio": 1.85,
    "calmar_ratio": 2.1,
    "sortino_ratio": 2.3,
    "max_drawdown_percent": 8.5,
    "var_95": 1250.0,
    "var_99": 1850.0,
    "win_rate": 0.68,
    "profit_factor": 1.45,
    "total_trades": 45,
    "analysis_period_days": 30
  },
  "id": 1
}
```

### 4.7 Advanced Stop-Loss & Trailing Stops Module (5 herramientas - NUEVO 2025)

**Propósito**: Gestión avanzada de stop-loss y trailing stops.

**Herramientas**:
1. `create_trailing_stop` - Crear trailing stop inteligente
2. `modify_trailing_stop` - Modificar parámetros de trailing stop
3. `get_trailing_stop_status` - Estado y performance de trailing stop
4. `create_stop_loss_template` - Crear plantilla reutilizable
5. `get_stop_loss_templates` - Obtener plantillas guardadas

**Diagrama de Flujo - Trailing Stop**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│ Trailing │─────▶│ Exchange │
└──────────┘      └─────────────┘      │  Stop    │      └──────────┘
                         │              │ Manager  │            │
                         │              └────┬─────┘            │
                         │                   │                  │
                         │                   ▼                  │
                         │              ┌────────┐              │
                         │              │ Price  │◀─────────────┘
                         │              │Monitor │  Real-time
                         │              └────┬───┘
                         │                   │
                         │                   ▼
                         │              ┌────────┐
                         │              │ Auto   │
                         │              │Adjust  │
                         │              └────┬───┘
                         │◀──────────────────┘
                         │  Status Updates
```

**Caso de Uso - Create Trailing Stop**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "create_trailing_stop",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT",
      "side": "sell",
      "amount": 0.001,
      "trail_amount": 2.0,
      "trail_type": "percentage"
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "order_id": "trail_12345",
    "trail_config": {
      "trail_amount": 2.0,
      "trail_type": "percentage",
      "current_price": 95000.0,
      "trigger_price": 93100.0
    },
    "status": "active"
  },
  "id": 1
}
```

### 4.8 Advanced Notifications Module (5 herramientas - NUEVO 2025)

**Propósito**: Sistema de notificaciones push avanzado.

**Herramientas**:
1. `configure_notifications` - Configurar FCM/APNS
2. `set_notification_preferences` - Preferencias de usuario
3. `get_notification_preferences` - Obtener configuración actual
4. `test_notification` - Enviar notificación de prueba
5. `create_funding_rate_alert` - Alertas de funding rate

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│Notification│────▶│   FCM    │
└──────────┘      └─────────────┘      │  Service   │     └──────────┘
                         │              └────┬───────┘
                         │                   │
                         │                   ▼
                         │              ┌────────┐
                         │              │  APNS  │
                         │              └────┬───┘
                         │◀──────────────────┘
                         │  Delivery Status
```

**Caso de Uso - Configure Notifications**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "configure_notifications",
    "arguments": {
      "platform": "android",
      "device_token": "fcm_token_123...",
      "enabled": true,
      "notification_types": ["order_filled", "price_alert", "funding_rate"]
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "success": true,
    "device_id": "device_123",
    "platform": "android",
    "enabled_types": ["order_filled", "price_alert", "funding_rate"]
  },
  "id": 1
}
```

### 4.9 WebSocket Subscription Management Module (4 herramientas - NUEVO 2025)

**Propósito**: Gestión dinámica de suscripciones WebSocket.

**Herramientas**:
1. `subscribe_market_data` - Suscribirse a datos de mercado
2. `get_active_subscriptions` - Ver suscripciones activas
3. `manage_user_subscriptions` - Gestionar suscripciones de usuario
4. `get_websocket_status` - Estado de conexión WebSocket

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│WebSocket │─────▶│ Exchange │
└──────────┘      └─────────────┘      │ Manager  │      └──────────┘
     │                   │              └────┬─────┘            │
     │                   │                   │                  │
     │                   │                   ▼                  │
     │                   │              ┌────────┐              │
     │                   │              │ Sub    │◀─────────────┘
     │                   │              │Registry│  Real-time Data
     │                   │              └────┬───┘
     │◀──────────────────┴───────────────────┘
     │  Real-time Updates via WebSocket
```

**Caso de Uso - Subscribe Market Data**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "subscribe_market_data",
    "arguments": {
      "exchange": "kucoin",
      "pairs": ["BTC-USDT", "ETH-USDT"],
      "channels": ["ticker", "orderbook"],
      "user_id": "user_123"
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "subscription_id": "sub_456",
    "subscribed_pairs": ["BTC-USDT", "ETH-USDT"],
    "subscribed_channels": ["ticker", "orderbook"],
    "websocket_url": "ws://localhost:10600/ws"
  },
  "id": 1
}
```

### 4.10 AI Trading & LLM Analysis Module (2 herramientas)

**Propósito**: Análisis de mercado potenciado por IA.

**Herramientas**:
1. `llm_analyze_market` - Análisis completo con IA
2. `llm_get_provider_status` - Estado de proveedores de IA

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│   AI     │─────▶│ OpenAI/  │
└──────────┘      └─────────────┘      │ Service  │      │ Gemini   │
                         │              └────┬─────┘      └──────────┘
                         │                   │
                         │              ┌────▼────┐
                         │              │ Market  │
                         │              │ Context │
                         │              └────┬────┘
                         │◀──────────────────┘
                         │  AI Analysis + Recommendations
```

**Caso de Uso - LLM Analyze Market**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "llm_analyze_market",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT",
      "timeframe": "1h",
      "analysis_type": "comprehensive"
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "bias": "BULLISH",
    "confidence": "HIGH",
    "timeframe": "1h",
    "entry_levels": [94500, 94800],
    "stop_loss": 93500,
    "take_profit": [96000, 97500],
    "risks": ["High volatility", "Funding rate elevated"],
    "confluence_factors": [
      "RSI showing bullish divergence",
      "MACD crossover",
      "Volume increasing",
      "Order flow bullish"
    ],
    "recommendation": "Consider long position with tight stop-loss"
  },
  "id": 1
}
```

### 4.11 Backtesting Module (4 herramientas)

**Propósito**: Probar estrategias con datos históricos.

**Herramientas**:
1. `backtest_strategy` - Backtest con datos históricos
2. `optimize_parameters` - Optimizar parámetros de estrategia
3. `walk_forward_analysis` - Análisis walk-forward
4. `compare_strategies` - Comparar múltiples estrategias

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│Backtesting│────▶│Historical│
└──────────┘      └─────────────┘      │  Engine   │     │   Data   │
                         │              └────┬──────┘     └──────────┘
                         │                   │
                         │              ┌────▼────┐
                         │              │Strategy │
                         │              │Executor │
                         │              └────┬────┘
                         │                   │
                         │              ┌────▼────┐
                         │              │Metrics  │
                         │              │Calculator│
                         │              └────┬────┘
                         │◀──────────────────┘
                         │  Performance Report
```

**Caso de Uso - Backtest Strategy**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "backtest_strategy",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT",
      "strategy": "scalping",
      "start_date": "2025-01-01",
      "end_date": "2025-01-19",
      "initial_capital": 10000.00,
      "parameters": {
        "rsi_period": 14,
        "take_profit": 0.5,
        "stop_loss": 1.0
      }
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "total_trades": 150,
    "winning_trades": 102,
    "losing_trades": 48,
    "win_rate": 0.68,
    "total_pnl": 1234.50,
    "total_pnl_percent": 12.35,
    "sharpe_ratio": 1.85,
    "max_drawdown": 8.5,
    "profit_factor": 1.45,
    "average_win": 18.50,
    "average_loss": -12.30
  },
  "id": 1
}
```

### 4.12 Scalping & HFT Module (5 herramientas)

**Propósito**: Trading de alta frecuencia y scalping.

**Herramientas**:
1. `analyze_scalping_opportunity` - Analizar oportunidades de scalping
2. `execute_scalping_trade` - Ejecutar trade de scalping
3. `get_scalping_signals` - Señales de scalping en tiempo real
4. `start_scalping_bot` - Iniciar bot de scalping
5. `stop_scalping_bot` - Detener bot de scalping

**Diagrama de Flujo**:
```
┌──────────┐      ┌─────────────┐      ┌──────────┐      ┌──────────┐
│  Client  │─────▶│  MCP Tool   │─────▶│ Scalping │─────▶│ Exchange │
└──────────┘      └─────────────┘      │  Engine  │      └──────────┘
                         │              └────┬─────┘            │
                         │                   │                  │
                         │              ┌────▼────┐             │
                         │              │ Micro   │◀────────────┘
                         │              │Analysis │  Real-time
                         │              └────┬────┘
                         │                   │
                         │              ┌────▼────┐
                         │              │ Fast    │
                         │              │Execution│
                         │              └────┬────┘
                         │◀──────────────────┘
                         │  Trade Confirmation
```

**Caso de Uso - Analyze Scalping Opportunity**:
```json
// Request
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "analyze_scalping_opportunity",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT",
      "timeframe": "1m"
    }
  },
  "id": 1
}

// Response
{
  "jsonrpc": "2.0",
  "result": {
    "opportunity_score": 8.5,
    "direction": "long",
    "entry_price": 95000.00,
    "target_price": 95050.00,
    "stop_loss": 94980.00,
    "expected_profit_percent": 0.05,
    "risk_reward_ratio": 2.5,
    "confidence": "high",
    "factors": [
      "Tight spread",
      "High volume",
      "Bullish order flow",
      "Low volatility"
    ]
  },
  "id": 1
}
```


---

## 5. Flujos de Datos

### 5.1 Flujo de Trading Completo

```
┌─────────────────────────────────────────────────────────────────────┐
│                    FLUJO COMPLETO DE TRADING                        │
└─────────────────────────────────────────────────────────────────────┘

1. ANÁLISIS DE MERCADO
   ┌──────────┐
   │  Client  │ Request: get_ticker, get_orderbook, calculate_rsi
   └────┬─────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Fetch market data + Calculate indicators
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │     GCT     │ Get data from exchange
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Exchange   │ Return market data
   └─────────────┘

2. VALIDACIÓN DE RIESGO
   ┌──────────┐
   │  Client  │ Request: validate_trade, check_risk_limits
   └────┬─────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Check risk parameters
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │ Risk Engine │ Validate against rules
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Response   │ ✅ Approved / ❌ Rejected
   └─────────────┘

3. EJECUCIÓN DE ORDEN
   ┌──────────┐
   │  Client  │ Request: submit_limit_order
   └────┬─────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Validate + Format order
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │     GCT     │ Submit to exchange
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Exchange   │ Execute order
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Response   │ Order ID + Status
   └─────────────┘

4. MONITOREO EN TIEMPO REAL
   ┌──────────┐
   │  Client  │ WebSocket connection
   └────┬─────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Stream updates
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │     GCT     │ Monitor order status
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Exchange   │ Order filled notification
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │Notification │ Push to client (FCM/APNS)
   └─────────────┘

5. ACTUALIZACIÓN DE PORTFOLIO
   ┌──────────┐
   │  Client  │ Request: get_portfolio
   └────┬─────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Fetch updated balances
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │     GCT     │ Get account data
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Exchange   │ Return balances + positions
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Response   │ Updated portfolio
   └─────────────┘
```

### 5.2 Flujo de Autenticación

```
┌─────────────────────────────────────────────────────────────────────┐
│                    FLUJO DE AUTENTICACIÓN                           │
└─────────────────────────────────────────────────────────────────────┘

1. LOGIN
   ┌──────────┐
   │  Client  │ POST /auth/login/phone
   └────┬─────┘ { phone: "+593...", password: "..." }
        │
        ▼
   ┌─────────────┐
   │Kong Gateway │ Forward to Auth Service
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │Auth Service │ Validate credentials
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Database   │ Check user + password
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │Auth Service │ Generate JWT token
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Response   │ { token: "eyJ...", user: {...} }
   └─────────────┘

2. AUTHENTICATED REQUEST
   ┌──────────┐
   │  Client  │ POST /mcp
   └────┬─────┘ Headers: Authorization: Bearer <token>
        │
        ▼
   ┌─────────────┐
   │Kong Gateway │ Validate JWT token
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Extract user context
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Process    │ Execute with user permissions
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Response   │ Return data
   └─────────────┘
```

### 5.3 Flujo de WebSocket Real-time

```
┌─────────────────────────────────────────────────────────────────────┐
│                    FLUJO WEBSOCKET REAL-TIME                        │
└─────────────────────────────────────────────────────────────────────┘

1. CONEXIÓN
   ┌──────────┐
   │  Client  │ WS connect: ws://localhost:10600/ws
   └────┬─────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Accept connection
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │WS Connection│ Store in connection pool
   └─────────────┘

2. SUSCRIPCIÓN
   ┌──────────┐
   │  Client  │ Send: { action: "subscribe", pairs: ["BTC-USDT"] }
   └────┬─────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Register subscription
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │     GCT     │ Subscribe to exchange WebSocket
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  Exchange   │ Start streaming data
   └─────────────┘

3. STREAMING DE DATOS
   ┌─────────────┐
   │  Exchange   │ Send: ticker update
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │     GCT     │ Receive + Parse
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Format + Broadcast
   └────┬────────┘
        │
        ▼
   ┌──────────┐
   │  Client  │ Receive real-time update
   └──────────┘

4. DESCONEXIÓN
   ┌──────────┐
   │  Client  │ Close connection
   └────┬─────┘
        │
        ▼
   ┌─────────────┐
   │  MCP Server │ Remove from pool
   └────┬────────┘
        │
        ▼
   ┌─────────────┐
   │     GCT     │ Unsubscribe from exchange
   └─────────────┘
```

---

## 6. Casos de Uso

### 6.1 Caso de Uso: Trader Manual

**Actor**: Usuario trader que opera manualmente

**Objetivo**: Analizar mercado y ejecutar trades manualmente

**Flujo**:

1. **Login**
   - Usuario abre app Flutter
   - Ingresa credenciales (phone + password)
   - Sistema valida y retorna JWT token

2. **Ver Portfolio**
   - App llama `get_portfolio`
   - Sistema retorna balance total, posiciones abiertas, P&L

3. **Analizar Mercado**
   - App llama `get_ticker` para BTC-USDT
   - App llama `calculate_rsi` y `calculate_macd`
   - App llama `get_orderbook` para ver liquidez
   - Usuario analiza datos y decide entrar

4. **Validar Trade**
   - App llama `validate_trade` con parámetros
   - Sistema verifica balance, riesgo, límites
   - Sistema retorna ✅ aprobado

5. **Ejecutar Orden**
   - Usuario confirma orden
   - App llama `submit_limit_order`
   - Sistema ejecuta en exchange
   - Sistema retorna order_id

6. **Monitorear Orden**
   - App se suscribe a WebSocket
   - Sistema envía updates en tiempo real
   - Usuario recibe notificación cuando orden se llena

7. **Cerrar Posición**
   - Usuario decide cerrar
   - App llama `submit_market_order` (lado opuesto)
   - Sistema ejecuta y actualiza portfolio

**Herramientas MCP Usadas**:
- `get_portfolio`
- `get_ticker`
- `calculate_rsi`
- `calculate_macd`
- `get_orderbook`
- `validate_trade`
- `submit_limit_order`
- `submit_market_order`
- `subscribe_market_data` (WebSocket)

### 6.2 Caso de Uso: Trading Bot Automatizado

**Actor**: Bot de IA configurado por usuario

**Objetivo**: Ejecutar estrategia de scalping automáticamente

**Flujo**:

1. **Configuración Inicial**
   - Usuario crea bot via app
   - Define parámetros: pair, strategy, risk limits
   - Sistema guarda configuración

2. **Inicio de Bot**
   - Usuario activa bot
   - Sistema llama `start_scalping_bot`
   - Bot comienza a monitorear mercado

3. **Análisis Continuo**
   - Bot llama `analyze_scalping_opportunity` cada 5 segundos
   - Bot llama `get_ticker` y `get_orderbook`
   - Bot calcula indicadores técnicos

4. **Detección de Oportunidad**
   - Bot detecta setup válido (score > 8.0)
   - Bot llama `validate_trade` para verificar riesgo
   - Sistema aprueba trade

5. **Ejecución Automática**
   - Bot llama `execute_scalping_trade`
   - Sistema ejecuta orden de entrada
   - Sistema configura trailing stop automático

6. **Gestión de Posición**
   - Bot monitorea posición en tiempo real
   - Trailing stop se ajusta automáticamente
   - Bot detecta target alcanzado

7. **Cierre Automático**
   - Sistema ejecuta orden de salida
   - Bot registra trade en historial
   - Bot continúa buscando nuevas oportunidades

8. **Reporte de Performance**
   - Usuario consulta performance
   - App llama `get_advanced_portfolio_metrics`
   - Sistema retorna Sharpe ratio, win rate, P&L

**Herramientas MCP Usadas**:
- `start_scalping_bot`
- `analyze_scalping_opportunity`
- `get_ticker`
- `get_orderbook`
- `validate_trade`
- `execute_scalping_trade`
- `create_trailing_stop`
- `get_advanced_portfolio_metrics`

### 6.3 Caso de Uso: Análisis con IA

**Actor**: Trader que usa análisis de IA

**Objetivo**: Obtener recomendaciones de trading basadas en IA

**Flujo**:

1. **Solicitar Análisis**
   - Usuario selecciona par BTC-USDT
   - App llama `llm_analyze_market`
   - Sistema recopila datos de mercado

2. **Procesamiento de IA**
   - Sistema obtiene datos históricos
   - Sistema calcula indicadores técnicos
   - Sistema analiza order flow
   - IA procesa toda la información

3. **Generación de Recomendación**
   - IA determina bias (BULLISH/BEARISH)
   - IA calcula niveles de entrada/salida
   - IA identifica riesgos
   - IA lista factores de confluencia

4. **Presentación de Resultados**
   - App muestra análisis completo
   - Usuario revisa recomendación
   - Usuario decide si seguir o no

5. **Ejecución (Opcional)**
   - Si usuario acepta, app pre-llena orden
   - Usuario confirma
   - Sistema ejecuta trade

**Herramientas MCP Usadas**:
- `llm_analyze_market`
- `get_ticker`
- `get_orderbook`
- `calculate_rsi`
- `calculate_macd`
- `submit_limit_order`

### 6.4 Caso de Uso: Backtesting de Estrategia

**Actor**: Desarrollador de estrategias

**Objetivo**: Probar estrategia con datos históricos

**Flujo**:

1. **Definir Estrategia**
   - Usuario define parámetros de estrategia
   - Usuario selecciona período de prueba
   - Usuario configura capital inicial

2. **Ejecutar Backtest**
   - App llama `backtest_strategy`
   - Sistema obtiene datos históricos
   - Sistema simula trades

3. **Análisis de Resultados**
   - Sistema calcula métricas de performance
   - Sistema genera reporte detallado
   - App muestra resultados

4. **Optimización**
   - Usuario decide optimizar parámetros
   - App llama `optimize_parameters`
   - Sistema prueba múltiples combinaciones
   - Sistema retorna parámetros óptimos

5. **Validación Walk-Forward**
   - Usuario ejecuta walk-forward analysis
   - App llama `walk_forward_analysis`
   - Sistema valida robustez de estrategia

6. **Comparación**
   - Usuario compara con otras estrategias
   - App llama `compare_strategies`
   - Sistema muestra comparativa

7. **Deployment**
   - Usuario aprueba estrategia
   - Usuario crea bot con parámetros optimizados
   - Bot comienza a operar en vivo

**Herramientas MCP Usadas**:
- `backtest_strategy`
- `optimize_parameters`
- `walk_forward_analysis`
- `compare_strategies`
- `start_scalping_bot`

### 6.5 Caso de Uso: Gestión de Riesgo

**Actor**: Risk Manager

**Objetivo**: Monitorear y controlar riesgo del portfolio

**Flujo**:

1. **Dashboard de Riesgo**
   - Usuario abre dashboard de riesgo
   - App llama `get_risk_state`
   - Sistema muestra estado actual de riesgo

2. **Análisis de Portfolio**
   - App llama `get_portfolio_risk_metrics`
   - Sistema calcula VaR, drawdown, exposición
   - App muestra métricas avanzadas

3. **Stress Testing**
   - Usuario ejecuta stress test
   - Sistema simula escenarios extremos
   - Sistema muestra impacto potencial

4. **Detección de Problemas**
   - Sistema detecta exposición excesiva
   - Sistema envía alerta
   - Usuario recibe notificación push

5. **Acción Correctiva**
   - Usuario decide reducir posiciones
   - App llama `close_futures_position`
   - Sistema cierra posiciones de mayor riesgo

6. **Configuración de Límites**
   - Usuario ajusta límites de riesgo
   - Sistema actualiza configuración
   - Bots automáticos respetan nuevos límites

**Herramientas MCP Usadas**:
- `get_risk_state`
- `get_portfolio_risk_metrics`
- `get_advanced_portfolio_metrics`
- `close_futures_position`
- `check_risk_limits`


---

## 7. Integraciones

### 7.1 Integración con Exchanges

**Exchanges Soportados**:

| Exchange | Spot | Futures | Margin | WebSocket | Status |
|----------|------|---------|--------|-----------|--------|
| **KuCoin** | ✅ | ✅ | ✅ | ✅ | Primary |
| **Binance** | ✅ | ✅ | ✅ | ✅ | Active |
| **Bybit** | ✅ | ✅ | ❌ | ✅ | Active |
| **OKX** | ✅ | ✅ | ✅ | ✅ | Active |
| **Huobi** | ✅ | ✅ | ❌ | ✅ | Active |

**Diagrama de Integración**:
```
┌─────────────────────────────────────────────────────────────────────┐
│                    GOCRYPTOTRADER ENGINE                            │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐             │
│  │   KuCoin     │  │   Binance    │  │    Bybit     │             │
│  │   Adapter    │  │   Adapter    │  │   Adapter    │             │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘             │
│         │                 │                  │                     │
│         ▼                 ▼                  ▼                     │
│  ┌──────────────────────────────────────────────────┐             │
│  │         Exchange Interface Layer                 │             │
│  │  - Order Management                              │             │
│  │  - Balance Queries                               │             │
│  │  - Market Data                                   │             │
│  │  - WebSocket Streaming                           │             │
│  └──────────────────────────────────────────────────┘             │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      EXTERNAL EXCHANGES                             │
├─────────────────────────────────────────────────────────────────────┤
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐           │
│  │ KuCoin   │  │ Binance  │  │  Bybit   │  │   OKX    │           │
│  │   API    │  │   API    │  │   API    │  │   API    │           │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘           │
└─────────────────────────────────────────────────────────────────────┘
```

**Credenciales por Exchange**:

```go
// KuCoin
type KuCoinCredentials struct {
    APIKey     string  // Required
    APISecret  string  // Required
    Passphrase string  // Required
    Sandbox    bool    // false for production
}

// Binance
type BinanceCredentials struct {
    APIKey     string  // Required
    APISecret  string  // Required
    Sandbox    bool    // false for production
}

// Bybit
type BybitCredentials struct {
    APIKey     string  // Required
    APISecret  string  // Required
    Testnet    bool    // false for production
}
```

### 7.2 Integración con AI Providers

**Proveedores Soportados**:

| Provider | Models | Status | Use Case |
|----------|--------|--------|----------|
| **OpenAI** | GPT-4, GPT-3.5 | ✅ Active | Market analysis |
| **Google Gemini** | Gemini Pro | ✅ Active | Advanced analysis |
| **Anthropic Claude** | Claude 3 | 🔄 Planned | Risk analysis |
| **OpenRouter** | Multiple | ✅ Active | Fallback provider |

**Diagrama de Integración**:
```
┌─────────────────────────────────────────────────────────────────────┐
│                    AI ANALYSIS SERVICE                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌──────────────────────────────────────────────────┐             │
│  │         Provider Selection Logic                 │             │
│  │  - Check availability                            │             │
│  │  - Load balancing                                │             │
│  │  - Fallback handling                             │             │
│  └──────────────┬───────────────────────────────────┘             │
│                 │                                                  │
│                 ▼                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐            │
│  │   OpenAI     │  │    Gemini    │  │ OpenRouter   │            │
│  │   Client     │  │    Client    │  │   Client     │            │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘            │
│         │                 │                  │                    │
└─────────┼─────────────────┼──────────────────┼────────────────────┘
          │                 │                  │
          ▼                 ▼                  ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      EXTERNAL AI SERVICES                           │
├─────────────────────────────────────────────────────────────────────┤
│  ┌──────────┐  ┌──────────┐  ┌──────────┐                          │
│  │ OpenAI   │  │  Google  │  │OpenRouter│                          │
│  │   API    │  │   API    │  │   API    │                          │
│  └──────────┘  └──────────┘  └──────────┘                          │
└─────────────────────────────────────────────────────────────────────┘
```

**Configuración de AI Providers**:

```bash
# .env configuration
OPENAI_API_KEY=sk-...
GEMINI_API_KEY=...
OPENROUTER_API_KEY=...

# Provider priority
AI_PROVIDER_PRIORITY=gemini,openai,openrouter
AI_FALLBACK_ENABLED=true
```

### 7.3 Integración con Notificaciones

**Plataformas Soportadas**:

| Platform | Protocol | Status | Use Case |
|----------|----------|--------|----------|
| **FCM** | Firebase Cloud Messaging | ✅ Active | Android push |
| **APNS** | Apple Push Notification | ✅ Active | iOS push |
| **WebSocket** | Custom protocol | ✅ Active | Web real-time |
| **Email** | SMTP | 🔄 Planned | Email alerts |

**Diagrama de Integración**:
```
┌─────────────────────────────────────────────────────────────────────┐
│                  NOTIFICATION SERVICE                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌──────────────────────────────────────────────────┐             │
│  │         Event Detection                          │             │
│  │  - Order filled                                  │             │
│  │  - Price alert triggered                         │             │
│  │  - Risk limit reached                            │             │
│  │  - Funding rate change                           │             │
│  └──────────────┬───────────────────────────────────┘             │
│                 │                                                  │
│                 ▼                                                  │
│  ┌──────────────────────────────────────────────────┐             │
│  │         Notification Router                      │             │
│  │  - User preferences                              │             │
│  │  - Platform selection                            │             │
│  │  - Message formatting                            │             │
│  └──────────────┬───────────────────────────────────┘             │
│                 │                                                  │
│                 ▼                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐            │
│  │     FCM      │  │     APNS     │  │  WebSocket   │            │
│  │   Sender     │  │   Sender     │  │  Broadcast   │            │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘            │
│         │                 │                  │                    │
└─────────┼─────────────────┼──────────────────┼────────────────────┘
          │                 │                  │
          ▼                 ▼                  ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      CLIENT DEVICES                                 │
├─────────────────────────────────────────────────────────────────────┤
│  ┌──────────┐  ┌──────────┐  ┌──────────┐                          │
│  │ Android  │  │   iOS    │  │   Web    │                          │
│  │  Device  │  │  Device  │  │  Client  │                          │
│  └──────────┘  └──────────┘  └──────────┘                          │
└─────────────────────────────────────────────────────────────────────┘
```

**Tipos de Notificaciones**:

```go
type NotificationType string

const (
    OrderFilled        NotificationType = "order_filled"
    OrderCanceled      NotificationType = "order_canceled"
    PriceAlert         NotificationType = "price_alert"
    FundingRateAlert   NotificationType = "funding_rate_alert"
    RiskLimitReached   NotificationType = "risk_limit_reached"
    PositionLiquidated NotificationType = "position_liquidated"
    BotStarted         NotificationType = "bot_started"
    BotStopped         NotificationType = "bot_stopped"
)
```

### 7.4 Integración con Base de Datos

**Esquema de Base de Datos**:

```sql
-- Users table
CREATE TABLE users (
    id UUID PRIMARY KEY,
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255),
    password_hash VARCHAR(255) NOT NULL,
    tenant_id UUID NOT NULL,
    company_id UUID NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Exchange credentials table
CREATE TABLE exchange_credentials (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    exchange VARCHAR(50) NOT NULL,
    api_key_encrypted TEXT NOT NULL,
    api_secret_encrypted TEXT NOT NULL,
    passphrase_encrypted TEXT,
    sandbox BOOLEAN DEFAULT false,
    label VARCHAR(100),
    created_at TIMESTAMP DEFAULT NOW(),
    last_used TIMESTAMP
);

-- Orders table
CREATE TABLE orders (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    exchange VARCHAR(50) NOT NULL,
    pair VARCHAR(20) NOT NULL,
    side VARCHAR(10) NOT NULL,
    type VARCHAR(20) NOT NULL,
    amount DECIMAL(20, 8) NOT NULL,
    price DECIMAL(20, 8),
    status VARCHAR(20) NOT NULL,
    filled DECIMAL(20, 8) DEFAULT 0,
    remaining DECIMAL(20, 8),
    average_price DECIMAL(20, 8),
    total_cost DECIMAL(20, 8),
    fee DECIMAL(20, 8),
    exchange_order_id VARCHAR(100),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    completed_at TIMESTAMP
);

-- Trades table
CREATE TABLE trades (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    order_id UUID REFERENCES orders(id),
    exchange VARCHAR(50) NOT NULL,
    pair VARCHAR(20) NOT NULL,
    side VARCHAR(10) NOT NULL,
    amount DECIMAL(20, 8) NOT NULL,
    price DECIMAL(20, 8) NOT NULL,
    fee DECIMAL(20, 8),
    pnl DECIMAL(20, 8),
    exchange_trade_id VARCHAR(100),
    executed_at TIMESTAMP DEFAULT NOW()
);

-- Bots table
CREATE TABLE bots (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    name VARCHAR(100) NOT NULL,
    exchange VARCHAR(50) NOT NULL,
    pairs TEXT[] NOT NULL,
    strategy VARCHAR(50) NOT NULL,
    settings JSONB NOT NULL,
    status VARCHAR(20) NOT NULL,
    enabled BOOLEAN DEFAULT true,
    trades_count INTEGER DEFAULT 0,
    win_rate DECIMAL(5, 4),
    pnl_total DECIMAL(20, 8),
    created_at TIMESTAMP DEFAULT NOW(),
    started_at TIMESTAMP,
    stopped_at TIMESTAMP
);

-- Notifications table
CREATE TABLE notifications (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    data JSONB,
    read BOOLEAN DEFAULT false,
    sent BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Notification preferences table
CREATE TABLE notification_preferences (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    platform VARCHAR(20) NOT NULL,
    device_token TEXT NOT NULL,
    enabled BOOLEAN DEFAULT true,
    notification_types TEXT[] NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Audit logs table
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    action VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50) NOT NULL,
    resource_id UUID,
    details JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);
```

**Índices para Performance**:

```sql
-- Orders indexes
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_exchange_pair ON orders(exchange, pair);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);

-- Trades indexes
CREATE INDEX idx_trades_user_id ON trades(user_id);
CREATE INDEX idx_trades_order_id ON trades(order_id);
CREATE INDEX idx_trades_executed_at ON trades(executed_at DESC);

-- Bots indexes
CREATE INDEX idx_bots_user_id ON bots(user_id);
CREATE INDEX idx_bots_status ON bots(status);
```

---

## 8. Seguridad y Autenticación

### 8.1 Autenticación JWT

**Flujo de Autenticación**:

```
1. Usuario envía credenciales (phone + password)
2. Auth Service valida contra base de datos
3. Si válido, genera JWT token con claims:
   - user_id
   - tenant_id
   - company_id
   - permissions
   - exp (expiration)
4. Cliente almacena token
5. Cliente incluye token en cada request
6. Server valida token y extrae claims
```

**Estructura del JWT Token**:

```json
{
  "header": {
    "alg": "HS256",
    "typ": "JWT"
  },
  "payload": {
    "user_id": "user_123",
    "tenant_id": "tenant_456",
    "company_id": "company_789",
    "permissions": ["trading", "portfolio_view", "bot_management"],
    "iat": 1705660800,
    "exp": 1705747200
  },
  "signature": "..."
}
```

**Validación de Token**:

```go
func ValidateJWT(tokenString string) (*Claims, error) {
    token, err := jwt.ParseWithClaims(tokenString, &Claims{}, func(token *jwt.Token) (interface{}, error) {
        return []byte(jwtSecret), nil
    })
    
    if err != nil {
        return nil, err
    }
    
    if claims, ok := token.Claims.(*Claims); ok && token.Valid {
        return claims, nil
    }
    
    return nil, errors.New("invalid token")
}
```

### 8.2 Encriptación de Credenciales

**Almacenamiento Seguro**:

```go
// Encrypt exchange credentials before storing
func EncryptCredentials(apiKey, apiSecret, passphrase string) (string, string, string, error) {
    encryptedKey, err := encrypt(apiKey, encryptionKey)
    if err != nil {
        return "", "", "", err
    }
    
    encryptedSecret, err := encrypt(apiSecret, encryptionKey)
    if err != nil {
        return "", "", "", err
    }
    
    encryptedPassphrase, err := encrypt(passphrase, encryptionKey)
    if err != nil {
        return "", "", "", err
    }
    
    return encryptedKey, encryptedSecret, encryptedPassphrase, nil
}

// Decrypt when needed for API calls
func DecryptCredentials(encryptedKey, encryptedSecret, encryptedPassphrase string) (string, string, string, error) {
    apiKey, err := decrypt(encryptedKey, encryptionKey)
    if err != nil {
        return "", "", "", err
    }
    
    apiSecret, err := decrypt(encryptedSecret, encryptionKey)
    if err != nil {
        return "", "", "", err
    }
    
    passphrase, err := decrypt(encryptedPassphrase, encryptionKey)
    if err != nil {
        return "", "", "", err
    }
    
    return apiKey, apiSecret, passphrase, nil
}
```

**Algoritmo de Encriptación**: AES-256-GCM

### 8.3 Rate Limiting

**Límites por Endpoint**:

| Endpoint Type | Rate Limit | Window |
|--------------|------------|--------|
| **Authentication** | 5 requests | 1 minute |
| **Market Data** | 100 requests | 1 minute |
| **Order Management** | 10 requests | 1 second |
| **Portfolio** | 30 requests | 1 minute |
| **MCP Tools** | 50 requests | 1 minute |
| **WebSocket** | 100 connections | per user |

**Implementación**:

```go
// Rate limiter middleware
func RateLimitMiddleware(limit int, window time.Duration) gin.HandlerFunc {
    limiter := rate.NewLimiter(rate.Every(window/time.Duration(limit)), limit)
    
    return func(c *gin.Context) {
        if !limiter.Allow() {
            c.JSON(http.StatusTooManyRequests, gin.H{
                "error": "rate limit exceeded",
                "retry_after": window.Seconds(),
            })
            c.Abort()
            return
        }
        c.Next()
    }
}
```

### 8.4 Permisos y Autorización

**Niveles de Permiso**:

```go
type Permission string

const (
    PermissionReadPublic      Permission = "read:public"       // Level 1
    PermissionReadPortfolio   Permission = "read:portfolio"    // Level 1
    PermissionManageCredentials Permission = "manage:credentials" // Level 2
    PermissionTrade           Permission = "trade"             // Level 3
    PermissionManageBots      Permission = "manage:bots"       // Level 4
    PermissionAdmin           Permission = "admin"             // Level 4
)
```

**Validación de Permisos**:

```go
func RequirePermission(permission Permission) gin.HandlerFunc {
    return func(c *gin.Context) {
        claims := c.MustGet("claims").(*Claims)
        
        if !hasPermission(claims.Permissions, permission) {
            c.JSON(http.StatusForbidden, gin.H{
                "error": "insufficient permissions",
            })
            c.Abort()
            return
        }
        
        c.Next()
    }
}
```

### 8.5 Auditoría

**Eventos Auditados**:

- Login/Logout
- Credential management (add/delete)
- Order creation/cancellation
- Bot creation/start/stop
- Configuration changes
- Permission changes

**Registro de Auditoría**:

```go
func LogAuditEvent(userID, action, resourceType string, resourceID uuid.UUID, details map[string]interface{}) {
    auditLog := AuditLog{
        ID:           uuid.New(),
        UserID:       userID,
        Action:       action,
        ResourceType: resourceType,
        ResourceID:   resourceID,
        Details:      details,
        IPAddress:    getClientIP(),
        UserAgent:    getUserAgent(),
        CreatedAt:    time.Now(),
    }
    
    db.Create(&auditLog)
}
```


---

## 9. Escalabilidad y Performance

### 9.1 Arquitectura Escalable

**Estrategia de Escalamiento**:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    HORIZONTAL SCALING                               │
└─────────────────────────────────────────────────────────────────────┘

                        ┌──────────────┐
                        │ Load Balancer│
                        │   (Nginx)    │
                        └──────┬───────┘
                               │
                ┌──────────────┼──────────────┐
                │              │              │
                ▼              ▼              ▼
         ┌───────────┐  ┌───────────┐  ┌───────────┐
         │MCP Server │  │MCP Server │  │MCP Server │
         │Instance 1 │  │Instance 2 │  │Instance 3 │
         └─────┬─────┘  └─────┬─────┘  └─────┬─────┘
               │              │              │
               └──────────────┼──────────────┘
                              │
                              ▼
                     ┌─────────────────┐
                     │  Shared Redis   │
                     │     Cache       │
                     └─────────────────┘
                              │
                              ▼
                     ┌─────────────────┐
                     │   PostgreSQL    │
                     │  (Primary +     │
                     │   Replicas)     │
                     └─────────────────┘
```

**Componentes Escalables**:

1. **MCP Server**: Stateless, puede escalar horizontalmente
2. **Redis Cache**: Cluster mode para alta disponibilidad
3. **PostgreSQL**: Primary-Replica setup para lectura escalable
4. **GoCryptoTrader**: Instancia única (stateful)

### 9.2 Caching Strategy

**Niveles de Cache**:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    MULTI-LEVEL CACHING                              │
└─────────────────────────────────────────────────────────────────────┘

Level 1: In-Memory Cache (Application)
├─ Market data (ticker, orderbook) - TTL: 1 second
├─ Technical indicators - TTL: 5 seconds
└─ User sessions - TTL: 15 minutes

Level 2: Redis Cache (Distributed)
├─ Portfolio data - TTL: 10 seconds
├─ Order history - TTL: 30 seconds
├─ Exchange info - TTL: 1 hour
└─ Rate limit counters - TTL: 1 minute

Level 3: Database (Persistent)
├─ User data
├─ Credentials (encrypted)
├─ Historical trades
└─ Audit logs
```

**Implementación de Cache**:

```go
// Cache wrapper with TTL
type CacheManager struct {
    redis *redis.Client
    local *cache.Cache
}

func (cm *CacheManager) Get(key string) (interface{}, bool) {
    // Try local cache first
    if val, found := cm.local.Get(key); found {
        return val, true
    }
    
    // Try Redis cache
    val, err := cm.redis.Get(context.Background(), key).Result()
    if err == nil {
        // Store in local cache
        cm.local.Set(key, val, cache.DefaultExpiration)
        return val, true
    }
    
    return nil, false
}

func (cm *CacheManager) Set(key string, value interface{}, ttl time.Duration) error {
    // Set in local cache
    cm.local.Set(key, value, ttl)
    
    // Set in Redis cache
    return cm.redis.Set(context.Background(), key, value, ttl).Err()
}
```

### 9.3 Performance Optimization

**Optimizaciones Implementadas**:

1. **Connection Pooling**
```go
// Database connection pool
db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{
    PrepareStmt: true,
    ConnPool: &gorm.ConnPool{
        MaxIdleConns: 10,
        MaxOpenConns: 100,
        ConnMaxLifetime: time.Hour,
    },
})
```

2. **Batch Processing**
```go
// Batch insert trades
func BatchInsertTrades(trades []Trade) error {
    return db.CreateInBatches(trades, 100).Error
}
```

3. **Goroutines para Concurrencia**
```go
// Parallel market data fetching
func FetchMultipleMarkets(pairs []string) map[string]*Ticker {
    results := make(map[string]*Ticker)
    var wg sync.WaitGroup
    var mu sync.Mutex
    
    for _, pair := range pairs {
        wg.Add(1)
        go func(p string) {
            defer wg.Done()
            ticker := fetchTicker(p)
            mu.Lock()
            results[p] = ticker
            mu.Unlock()
        }(pair)
    }
    
    wg.Wait()
    return results
}
```

4. **WebSocket Connection Pooling**
```go
// Reuse WebSocket connections
type WSConnectionPool struct {
    connections map[string]*websocket.Conn
    mu          sync.RWMutex
}

func (pool *WSConnectionPool) GetOrCreate(exchange string) (*websocket.Conn, error) {
    pool.mu.RLock()
    if conn, exists := pool.connections[exchange]; exists {
        pool.mu.RUnlock()
        return conn, nil
    }
    pool.mu.RUnlock()
    
    // Create new connection
    conn, err := createWSConnection(exchange)
    if err != nil {
        return nil, err
    }
    
    pool.mu.Lock()
    pool.connections[exchange] = conn
    pool.mu.Unlock()
    
    return conn, nil
}
```

### 9.4 Métricas de Performance

**Targets de Performance**:

| Métrica | Target | Actual |
|---------|--------|--------|
| **API Response Time** | < 100ms | 45ms (avg) |
| **MCP Tool Execution** | < 200ms | 120ms (avg) |
| **Order Execution** | < 500ms | 350ms (avg) |
| **WebSocket Latency** | < 50ms | 25ms (avg) |
| **Database Query** | < 50ms | 30ms (avg) |
| **Cache Hit Rate** | > 80% | 85% |
| **Throughput** | > 1000 req/s | 1500 req/s |
| **Concurrent Users** | > 1000 | 2000 |

**Monitoreo de Performance**:

```go
// Prometheus metrics
var (
    requestDuration = prometheus.NewHistogramVec(
        prometheus.HistogramOpts{
            Name: "http_request_duration_seconds",
            Help: "HTTP request duration in seconds",
        },
        []string{"method", "endpoint", "status"},
    )
    
    mcpToolDuration = prometheus.NewHistogramVec(
        prometheus.HistogramOpts{
            Name: "mcp_tool_duration_seconds",
            Help: "MCP tool execution duration in seconds",
        },
        []string{"tool_name", "status"},
    )
    
    cacheHitRate = prometheus.NewCounterVec(
        prometheus.CounterOpts{
            Name: "cache_hits_total",
            Help: "Total number of cache hits",
        },
        []string{"cache_type"},
    )
)
```

---

## 10. Monitoreo y Observabilidad

### 10.1 Logging

**Niveles de Log**:

```go
type LogLevel string

const (
    LogLevelDebug   LogLevel = "DEBUG"
    LogLevelInfo    LogLevel = "INFO"
    LogLevelWarning LogLevel = "WARNING"
    LogLevelError   LogLevel = "ERROR"
    LogLevelCritical LogLevel = "CRITICAL"
)
```

**Estructura de Logs**:

```json
{
  "timestamp": "2026-01-19T10:30:00Z",
  "level": "INFO",
  "service": "trading-mcp-server",
  "component": "order_manager",
  "message": "Order executed successfully",
  "context": {
    "user_id": "user_123",
    "order_id": "order_456",
    "pair": "BTC-USDT",
    "side": "buy",
    "amount": 0.001,
    "price": 95000.00
  },
  "trace_id": "trace_789",
  "span_id": "span_012"
}
```

**Implementación**:

```go
// Structured logging with context
func LogWithContext(level LogLevel, component, message string, context map[string]interface{}) {
    logEntry := LogEntry{
        Timestamp: time.Now(),
        Level:     level,
        Service:   "trading-mcp-server",
        Component: component,
        Message:   message,
        Context:   context,
        TraceID:   getTraceID(),
        SpanID:    getSpanID(),
    }
    
    logger.Log(logEntry)
}
```

### 10.2 Métricas con Prometheus

**Métricas Expuestas**:

```
# HTTP Metrics
http_requests_total{method="POST",endpoint="/mcp",status="200"} 15234
http_request_duration_seconds{method="POST",endpoint="/mcp",status="200"} 0.045

# MCP Tool Metrics
mcp_tool_calls_total{tool="get_ticker",status="success"} 5432
mcp_tool_duration_seconds{tool="get_ticker",status="success"} 0.120

# Order Metrics
orders_submitted_total{exchange="kucoin",side="buy",status="filled"} 234
orders_execution_duration_seconds{exchange="kucoin"} 0.350

# Cache Metrics
cache_hits_total{cache_type="redis"} 12345
cache_misses_total{cache_type="redis"} 2345
cache_hit_rate{cache_type="redis"} 0.85

# WebSocket Metrics
websocket_connections_active 150
websocket_messages_sent_total 45678
websocket_messages_received_total 56789

# Database Metrics
database_queries_total{operation="select"} 23456
database_query_duration_seconds{operation="select"} 0.030
database_connection_pool_active 45
database_connection_pool_idle 55

# System Metrics
go_goroutines 250
go_memstats_alloc_bytes 125829120
go_memstats_heap_objects 234567
```

**Endpoint de Métricas**:

```
GET /metrics HTTP/1.1
Host: localhost:10600

# Response: Prometheus format
# TYPE http_requests_total counter
http_requests_total{method="POST",endpoint="/mcp",status="200"} 15234
...
```

### 10.3 Dashboards con Grafana

**Dashboards Disponibles**:

1. **System Overview Dashboard**
   - Request rate (req/s)
   - Response time (p50, p95, p99)
   - Error rate
   - Active connections
   - CPU/Memory usage

2. **Trading Dashboard**
   - Orders per minute
   - Order execution time
   - Fill rate
   - Slippage
   - P&L by exchange

3. **MCP Tools Dashboard**
   - Tool usage by type
   - Tool execution time
   - Success/failure rate
   - Most used tools

4. **Performance Dashboard**
   - API latency
   - Database query time
   - Cache hit rate
   - WebSocket latency
   - Throughput

5. **Business Metrics Dashboard**
   - Active users
   - Trading volume
   - Revenue
   - Bot performance
   - User retention

### 10.4 Alertas

**Alertas Configuradas**:

```yaml
# Prometheus Alert Rules
groups:
  - name: trading_mcp_alerts
    interval: 30s
    rules:
      # High error rate
      - alert: HighErrorRate
        expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.05
        for: 5m
        labels:
          severity: critical
        annotations:
          summary: "High error rate detected"
          description: "Error rate is {{ $value }} (threshold: 0.05)"
      
      # Slow response time
      - alert: SlowResponseTime
        expr: histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m])) > 1.0
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Slow response time detected"
          description: "P95 response time is {{ $value }}s (threshold: 1.0s)"
      
      # Low cache hit rate
      - alert: LowCacheHitRate
        expr: rate(cache_hits_total[5m]) / (rate(cache_hits_total[5m]) + rate(cache_misses_total[5m])) < 0.7
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Low cache hit rate"
          description: "Cache hit rate is {{ $value }} (threshold: 0.7)"
      
      # High memory usage
      - alert: HighMemoryUsage
        expr: go_memstats_alloc_bytes / 1024 / 1024 / 1024 > 2.0
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "High memory usage"
          description: "Memory usage is {{ $value }}GB (threshold: 2GB)"
      
      # Database connection pool exhausted
      - alert: DatabasePoolExhausted
        expr: database_connection_pool_active / (database_connection_pool_active + database_connection_pool_idle) > 0.9
        for: 5m
        labels:
          severity: critical
        annotations:
          summary: "Database connection pool nearly exhausted"
          description: "Pool usage is {{ $value }} (threshold: 0.9)"
```

### 10.5 Health Checks

**Health Check Endpoint**:

```go
// GET /health
func HealthCheckHandler(c *gin.Context) {
    health := HealthStatus{
        Status:    "ok",
        Service:   "trading-mcp",
        Version:   "5.0.0",
        Uptime:    time.Since(startTime).Seconds(),
        Timestamp: time.Now(),
    }
    
    // Check GCT connection
    if err := checkGCTConnection(); err != nil {
        health.Status = "degraded"
        health.GCTConnected = false
        health.Errors = append(health.Errors, "GCT connection failed")
    } else {
        health.GCTConnected = true
    }
    
    // Check database connection
    if err := checkDatabaseConnection(); err != nil {
        health.Status = "degraded"
        health.DatabaseConnected = false
        health.Errors = append(health.Errors, "Database connection failed")
    } else {
        health.DatabaseConnected = true
    }
    
    // Check Redis connection
    if err := checkRedisConnection(); err != nil {
        health.Status = "degraded"
        health.RedisConnected = false
        health.Errors = append(health.Errors, "Redis connection failed")
    } else {
        health.RedisConnected = true
    }
    
    // Determine HTTP status code
    statusCode := http.StatusOK
    if health.Status == "degraded" {
        statusCode = http.StatusServiceUnavailable
    }
    
    c.JSON(statusCode, health)
}
```

**Response Example**:

```json
{
  "status": "ok",
  "service": "trading-mcp",
  "version": "5.0.0",
  "uptime_seconds": 3600,
  "gct_connected": true,
  "database_connected": true,
  "redis_connected": true,
  "tools_count": 96,
  "sandbox": {
    "enabled": false,
    "message": "PRODUCTION MODE"
  },
  "timestamp": "2026-01-19T10:30:00Z"
}
```

---

## 11. Deployment y DevOps

### 11.1 Containerización con Docker

**Dockerfile**:

```dockerfile
# Multi-stage build
FROM golang:1.21-alpine AS builder

WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o trading-mcp-server cmd/trading-mcp-server/main.go

# Final stage
FROM alpine:latest

RUN apk --no-cache add ca-certificates
WORKDIR /root/

COPY --from=builder /app/trading-mcp-server .
COPY --from=builder /app/.env .

EXPOSE 10600

CMD ["./trading-mcp-server"]
```

**Docker Compose**:

```yaml
version: '3.8'

services:
  trading-mcp-server:
    build: .
    ports:
      - "10600:10600"
    environment:
      - SERVER_PORT=10600
      - GCT_ADDRESS=gocryptotrader:9052
      - POSTGRES_HOST=postgres
      - REDIS_HOST=redis
    depends_on:
      - gocryptotrader
      - postgres
      - redis
    restart: unless-stopped

  gocryptotrader:
    image: gocryptotrader/gocryptotrader:latest
    ports:
      - "9052:9052"
    volumes:
      - ./gocryptotrader/config.json:/root/.gocryptotrader/config.json
    restart: unless-stopped

  postgres:
    image: postgres:15-alpine
    environment:
      - POSTGRES_DB=trading_mcp
      - POSTGRES_USER=trading
      - POSTGRES_PASSWORD=secure_password
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"
    restart: unless-stopped

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    restart: unless-stopped

  prometheus:
    image: prom/prometheus:latest
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus_data:/prometheus
    restart: unless-stopped

  grafana:
    image: grafana/grafana:latest
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=admin
    volumes:
      - grafana_data:/var/lib/grafana
    depends_on:
      - prometheus
    restart: unless-stopped

volumes:
  postgres_data:
  redis_data:
  prometheus_data:
  grafana_data:
```

### 11.2 CI/CD Pipeline

**GitHub Actions Workflow**:

```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Set up Go
        uses: actions/setup-go@v4
        with:
          go-version: '1.21'
      
      - name: Run tests
        run: go test -v ./...
      
      - name: Run linter
        run: golangci-lint run

  build:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Build binary
        run: go build -o trading-mcp-server cmd/trading-mcp-server/main.go
      
      - name: Build Docker image
        run: docker build -t trading-mcp-server:${{ github.sha }} .

  deploy:
    needs: build
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - name: Deploy to production
        run: |
          ssh user@production-server "cd /app && docker-compose pull && docker-compose up -d"
```

---

## 12. Resumen y Conclusiones

### 12.1 Capacidades del Sistema

Trading MCP es una plataforma completa que proporciona:

✅ **96 herramientas MCP** organizadas en 12 módulos funcionales  
✅ **Integración con 5 exchanges** principales (KuCoin, Binance, Bybit, OKX, Huobi)  
✅ **Análisis técnico avanzado** con 17+ indicadores  
✅ **Trading automatizado** con bots de IA  
✅ **Gestión de riesgo** profesional  
✅ **Notificaciones en tiempo real** (FCM/APNS)  
✅ **WebSocket** para datos en tiempo real  
✅ **Backtesting** y optimización de estrategias  
✅ **Scalping y HFT** capabilities  
✅ **Seguridad robusta** con JWT y encriptación  
✅ **Escalabilidad horizontal**  
✅ **Monitoreo completo** con Prometheus y Grafana  

### 12.2 Arquitectura Robusta

- **Microservicios**: Componentes desacoplados y escalables
- **Alta disponibilidad**: Redundancia y failover automático
- **Performance**: < 100ms response time, > 1000 req/s throughput
- **Seguridad**: Encriptación, JWT, rate limiting, auditoría
- **Observabilidad**: Logging estructurado, métricas, alertas

### 12.3 Próximos Pasos

**Roadmap 2026**:

1. **Q1 2026**
   - ✅ 16 herramientas MCP avanzadas (COMPLETADO)
   - 🔄 Integración con más exchanges (Kraken, Coinbase)
   - 🔄 Machine Learning para predicción de precios

2. **Q2 2026**
   - 📋 Copy trading functionality
   - 📋 Social trading features
   - 📋 Advanced charting library

3. **Q3 2026**
   - 📋 Mobile app nativa (iOS/Android)
   - 📋 Desktop app (Electron)
   - 📋 API pública para terceros

4. **Q4 2026**
   - 📋 Marketplace de estrategias
   - 📋 Backtesting distribuido
   - 📋 Multi-account management

---

**📚 DOCUMENTACIÓN RELACIONADA**:

- [README.md](README.md) - Inicio rápido
- [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) - Guía de deployment
- [API_ENDPOINTS.md](API_ENDPOINTS.md) - Referencia completa de API
- [FLUTTER_INTEGRATION.md](FLUTTER_INTEGRATION.md) - Integración con Flutter
- [NAVIGATION.md](NAVIGATION.md) - Navegación de documentación

---

**✅ DOCUMENTO COMPLETO Y VERIFICADO**  
**📅 Última actualización**: 19 Enero 2026  
**👥 Audiencia**: Desarrolladores, Arquitectos, DevOps, Product Managers  
**🎯 Propósito**: Documentación técnica completa del sistema
