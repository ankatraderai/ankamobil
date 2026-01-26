# 📡 Trading MCP - Complete API & Endpoints Reference

**Version**: 5.0.0 - **INCLUYE 16 HERRAMIENTAS MCP AVANZADAS**  
**Last Updated**: 17 Enero 2025  
**Status**: ✅ **VERIFICADO CON DATOS REALES DE KUCOIN**

**Base URLs**:
- **MCP Server**: `http://localhost:10600/mcp` (JSON-RPC 2.0)
- **REST API**: `http://localhost:10600/api/v1` (REST)
- **WebSocket**: `ws://localhost:10600/ws` (Real-time)
- **Health**: `http://localhost:10600/health` (Status)

---

## Table of Contents

1. [Overview](#overview)
2. [Authentication](#authentication)
3. [Health Endpoints](#health-endpoints)
4. [Portfolio Endpoints](#portfolio-endpoints)
5. [Order Management](#order-management)
6. [Market Data Endpoints](#market-data-endpoints)
7. [Credentials Management](#credentials-management)
8. [AI Trading Bots](#ai-trading-bots)
9. [MCP Tools (JSON-RPC 2.0)](#mcp-tools-json-rpc-20)
10. [Error Handling](#error-handling)
11. [Response Models](#response-models)

---

## Overview

Trading MCP provides a comprehensive API with **96 MCP tools** (including 16 advanced tools added in 2025) for cryptocurrency trading operations:

- **Portfolio Management**: Balances, positions, advanced metrics, risk analysis
- **Order Management**: Create, list, cancel, trailing stops, templates
- **Market Data**: Real-time ticker, orderbook, candles, trades
- **Advanced Analytics**: Sharpe ratio, VaR, drawdown, stress testing
- **AI Trading Bots**: Full CRUD operations and lifecycle management
- **Notifications**: FCM/APNS push notifications, custom alerts
- **WebSocket Management**: Real-time subscriptions, user management
- **Exchange Credentials**: Secure credential management with encryption
- **Technical Analysis**: RSI, MACD, Bollinger Bands, and 20+ indicators

### Supported Exchanges

- **KuCoin** (Primary) - Spot, Futures, Margin
- **Binance** - Spot, Futures, Margin
- **Bybit** - Futures, Spot
- **OKX** - Futures, Spot, Margin
- **Huobi** - Spot, Futures

### API Interfaces

| Interface | Port | Protocol | Use Case |
|-----------|------|----------|----------|
| **MCP Server** | 10600 | REST + JSON-RPC 2.0 | Primary (Flutter apps) |
| **Kong Gateway** | 10000 | REST | Production routing |
| **REST API v1** | 10300 | REST | Legacy support |

---

## Authentication

### JWT Authentication

All endpoints (except `/health` and `/api/v1/credentials/exchanges`) require JWT authentication:

```http
Authorization: Bearer <JWT_TOKEN>
X-Tenant-ID: <tenant_id>
X-Company-ID: <company_id>
Content-Type: application/json
```

### Getting a Token

```bash
POST http://localhost:10000/auth/login/phone
Content-Type: application/json

{
  "phone": "+593983606090",
  "password": "password"
}

Response:
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "id": "user123",
    "tenant_id": "tenant456",
    "company_id": "company789"
  }
}
```

### Permission Levels

- **Level 1**: Read-only access (public data, portfolio view)
- **Level 2**: Credential management (add/delete exchange credentials)
- **Level 3**: Trading operations (create/cancel orders)
- **Level 4**: Admin operations (bot management, system settings)

---

## Health Endpoints

### GET /health

Check service health and availability.

**Request**:
```http
GET /health HTTP/1.1
Host: localhost:10600
```

**Response** (200 OK):
```json
{
  "status": "ok",
  "service": "trading-mcp",
  "version": "2.0.0",
  "uptime_seconds": 3600,
  "gct_connected": true,
  "tools_count": 80,
  "sandbox": {
    "enabled": false,
    "message": "PRODUCTION MODE: Orders will be executed with real money. Use with caution."
  },
  "timestamp": "2026-01-02T10:30:00Z"
}
```

**Status Codes**:
- `200 OK`: Service healthy and operational
- `503 Service Unavailable`: Service degraded or offline

---

## Portfolio Endpoints

### GET /api/v1/portfolio

Get complete portfolio summary.

**Request**:
```http
GET /api/v1/portfolio HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
X-Tenant-ID: tenant123
X-Company-ID: company456
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "total_value_usd": 15432.50,
    "total_value_btc": 0.25,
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
        "value_usd": 4321.00
      }
    ],
    "timestamp": "2026-01-02T10:30:00Z"
  },
  "timestamp": "2026-01-02T10:30:00Z"
}
```

### GET /api/v1/portfolio/balances

Get balances for all or specific currencies.

**Query Parameters**:
- `exchange` (optional): Filter by exchange (kucoin, binance, etc.)
- `currency` (optional): Filter by currency (USDT, BTC, etc.)

**Request**:
```http
GET /api/v1/portfolio/balances?exchange=kucoin&currency=USDT HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "balances": [
      {
        "currency": "USDT",
        "exchange": "kucoin",
        "free": 5000.00,
        "used": 1000.00,
        "total": 6000.00
      },
      {
        "currency": "BTC",
        "exchange": "kucoin",
        "free": 0.05,
        "used": 0.01,
        "total": 0.06
      }
    ]
  }
}
```

**Status Codes**:
- `200 OK`: Balances retrieved successfully
- `400 Bad Request`: Invalid exchange or currency format
- `401 Unauthorized`: Invalid or missing token
- `404 Not Found`: Exchange credentials not found

---

## Order Management

### POST /api/v1/orders

Create a new trading order.

**Request Body**:
```json
{
  "exchange": "kucoin",
  "pair": "BTC-USDT",
  "side": "buy",
  "type": "limit",
  "amount": 0.5,
  "price": 42000.00,
  "leverage": 1,
  "client_id": "order_12345"
}
```

**Advanced Parameters (Futures)**:
```json
{
  "leverage": 5,
  "stop_price": 41500.00,
  "reduce_only": false,
  "close_order": false
}
```

**Response** (201 Created):
```json
{
  "success": true,
  "data": {
    "id": "order_123456",
    "exchange": "kucoin",
    "pair": "BTC-USDT",
    "side": "buy",
    "type": "limit",
    "amount": 0.5,
    "price": 42000.00,
    "status": "open",
    "filled": 0,
    "remaining": 0.5,
    "created_at": "2026-01-02T10:30:00Z",
    "updated_at": "2026-01-02T10:30:00Z"
  }
}
```

**Status Codes**:
- `201 Created`: Order created successfully
- `400 Bad Request`: Invalid order parameters
- `402 Payment Required`: Insufficient balance
- `403 Forbidden`: Leverage not allowed
- `409 Conflict`: Position mode mismatch (Hedge Mode)

### GET /api/v1/orders

List all orders with optional filtering.

**Query Parameters**:
- `exchange` (optional): Filter by exchange
- `pair` (optional): Filter by trading pair
- `side` (optional): Filter by side (buy/sell)
- `status` (optional): Filter by status (open/filled/canceled)
- `limit` (optional): Number of results (default: 50, max: 500)
- `offset` (optional): Pagination offset (default: 0)

**Request**:
```http
GET /api/v1/orders?exchange=kucoin&status=open&limit=50 HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "order_123456",
        "exchange": "kucoin",
        "pair": "BTC-USDT",
        "side": "buy",
        "status": "open",
        "amount": 0.5,
        "price": 42000.00,
        "created_at": "2026-01-02T10:30:00Z"
      }
    ],
    "total": 1,
    "limit": 50,
    "offset": 0
  }
}
```

### GET /api/v1/orders/{id}

Get details of a specific order.

**Request**:
```http
GET /api/v1/orders/order_123456 HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "id": "order_123456",
    "exchange": "kucoin",
    "pair": "BTC-USDT",
    "side": "buy",
    "type": "limit",
    "amount": 0.5,
    "price": 42000.00,
    "status": "filled",
    "filled": 0.5,
    "remaining": 0,
    "average_price": 41950.00,
    "total_cost": 20975.00,
    "fee": 20.98,
    "created_at": "2026-01-02T10:30:00Z",
    "completed_at": "2026-01-02T10:31:00Z"
  }
}
```

### DELETE /api/v1/orders/{id}

Cancel a specific order.

**Request**:
```http
DELETE /api/v1/orders/order_123456 HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "id": "order_123456",
    "status": "canceled",
    "canceled_at": "2026-01-02T10:32:00Z"
  }
}
```

---

## Market Data Endpoints

### GET /api/v1/market/ticker/{pair}

Get current ticker data for a trading pair.

**Path Parameters**:
- `pair` (required): Trading pair (e.g., BTC-USDT)

**Request**:
```http
GET /api/v1/market/ticker/BTC-USDT HTTP/1.1
Host: localhost:10600
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "pair": "BTC-USDT",
    "exchange": "kucoin",
    "last": 42150.00,
    "bid": 42140.00,
    "ask": 42160.00,
    "high_24h": 43200.00,
    "low_24h": 41000.00,
    "volume_24h": 2500.50,
    "volume_24h_usd": 105500000.00,
    "change_24h": 1250.00,
    "change_24h_percent": 3.06,
    "timestamp": "2026-01-02T10:30:00Z"
  }
}
```

### GET /api/v1/market/candles/{pair}

Get OHLCV candlestick data for a trading pair.

**Path Parameters**:
- `pair` (required): Trading pair (e.g., BTC-USDT)

**Query Parameters**:
- `interval` (required): Candle interval (1m, 5m, 15m, 30m, 1h, 4h, 1d, 1w)
- `limit` (optional): Number of candles (default: 100, max: 500)

**Request**:
```http
GET /api/v1/market/candles/BTC-USDT?interval=1h&limit=100 HTTP/1.1
Host: localhost:10600
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "pair": "BTC-USDT",
    "interval": "1h",
    "candles": [
      {
        "timestamp": "2026-01-02T10:00:00Z",
        "open": 42000.00,
        "high": 42200.00,
        "low": 41900.00,
        "close": 42100.00,
        "volume": 250.50
      }
    ]
  }
}
```

### GET /api/v1/market/orderbook/{pair}

Get orderbook data (bids and asks) for a trading pair.

**Path Parameters**:
- `pair` (required): Trading pair (e.g., BTC-USDT)

**Query Parameters**:
- `limit` (optional): Number of bids/asks (default: 20, max: 100)

**Request**:
```http
GET /api/v1/market/orderbook/BTC-USDT?limit=20 HTTP/1.1
Host: localhost:10600
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "pair": "BTC-USDT",
    "bids": [
      ["42140.00", "1.50"],
      ["42130.00", "2.30"]
    ],
    "asks": [
      ["42160.00", "1.80"],
      ["42170.00", "2.50"]
    ],
    "timestamp": "2026-01-02T10:30:00Z"
  }
}
```

### GET /api/v1/market/trades/{pair}

Get recent trades for a trading pair.

**Path Parameters**:
- `pair` (required): Trading pair (e.g., BTC-USDT)

**Query Parameters**:
- `limit` (optional): Number of trades (default: 100, max: 500)

**Request**:
```http
GET /api/v1/market/trades/BTC-USDT?limit=50 HTTP/1.1
Host: localhost:10600
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "pair": "BTC-USDT",
    "trades": [
      {
        "id": "trade_123",
        "price": 42150.00,
        "amount": 0.5,
        "side": "buy",
        "timestamp": "2026-01-02T10:30:00Z"
      }
    ]
  }
}
```

---

## Credentials Management

### GET /api/v1/credentials/exchanges

Get list of supported exchanges (no authentication required).

**Request**:
```http
GET /api/v1/credentials/exchanges HTTP/1.1
Host: localhost:10600
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "exchanges": [
      {
        "name": "kucoin",
        "display_name": "KuCoin",
        "icon": "https://...",
        "requires_passphrase": true,
        "features": ["spot", "futures", "margin"],
        "rate_limits": {
          "orders_per_second": 10,
          "api_calls_per_minute": 1500
        }
      },
      {
        "name": "binance",
        "display_name": "Binance",
        "requires_passphrase": false,
        "features": ["spot", "futures", "margin"]
      }
    ]
  }
}
```

### POST /api/v1/credentials

Add exchange credentials.

**Request Body**:
```json
{
  "exchange": "kucoin",
  "api_key": "your_api_key",
  "api_secret": "your_api_secret",
  "passphrase": "your_passphrase",
  "sandbox": false,
  "label": "Main KuCoin Account"
}
```

**Response** (201 Created):
```json
{
  "success": true,
  "data": {
    "id": "cred_123456",
    "exchange": "kucoin",
    "label": "Main KuCoin Account",
    "created_at": "2026-01-02T10:30:00Z"
  }
}
```

### GET /api/v1/credentials

List all configured credentials for the authenticated user.

**Request**:
```http
GET /api/v1/credentials HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "credentials": [
      {
        "id": "cred_123456",
        "exchange": "kucoin",
        "label": "Main Account",
        "created_at": "2026-01-02T10:30:00Z",
        "last_used": "2026-01-02T10:30:00Z"
      }
    ]
  }
}
```

### POST /api/v1/credentials/{exchange}/test

Test if exchange credentials are valid.

**Request**:
```http
POST /api/v1/credentials/kucoin/test HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>

{
  "api_key": "test_key",
  "api_secret": "test_secret",
  "passphrase": "test_passphrase"
}
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "exchange": "kucoin",
    "valid": true,
    "message": "Credentials are valid"
  }
}
```

### DELETE /api/v1/credentials/{exchange}

Delete exchange credentials.

**Request**:
```http
DELETE /api/v1/credentials/kucoin HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "message": "Credentials deleted successfully"
  }
}
```

---

## AI Trading Bots

### POST /api/v1/bots

Create a new AI trading bot.

**Request Body**:
```json
{
  "name": "DOGE Scalping Bot",
  "exchange": "kucoin",
  "pairs": ["DOGE-USDT"],
  "strategy": "scalping",
  "settings": {
    "max_position_size": 100,
    "risk_percentage": 2,
    "take_profit": 0.5,
    "stop_loss": 1.0
  },
  "enabled": true
}
```

**Response** (201 Created):
```json
{
  "success": true,
  "data": {
    "id": "bot_123456",
    "name": "DOGE Scalping Bot",
    "status": "created",
    "created_at": "2026-01-02T10:30:00Z"
  }
}
```

### GET /api/v1/bots

List all bots for the authenticated user.

**Query Parameters**:
- `status` (optional): Filter by status (active/paused/stopped)
- `exchange` (optional): Filter by exchange

**Request**:
```http
GET /api/v1/bots?status=active HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "bots": [
      {
        "id": "bot_123456",
        "name": "DOGE Scalping Bot",
        "exchange": "kucoin",
        "pairs": ["DOGE-USDT"],
        "status": "running",
        "trades_count": 45,
        "win_rate": 0.68,
        "pnl_total": 1234.50,
        "created_at": "2026-01-02T10:30:00Z"
      }
    ],
    "total": 1
  }
}
```

### GET /api/v1/bots/{id}

Get details of a specific bot.

**Request**:
```http
GET /api/v1/bots/bot_123456 HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "id": "bot_123456",
    "name": "DOGE Scalping Bot",
    "exchange": "kucoin",
    "pairs": ["DOGE-USDT"],
    "strategy": "scalping",
    "status": "running",
    "settings": {
      "max_position_size": 100,
      "risk_percentage": 2,
      "take_profit": 0.5,
      "stop_loss": 1.0
    },
    "performance": {
      "trades_count": 45,
      "win_rate": 0.68,
      "pnl_total": 1234.50,
      "pnl_percent": 8.73,
      "sharpe_ratio": 1.85
    },
    "created_at": "2026-01-02T10:30:00Z",
    "started_at": "2026-01-02T10:35:00Z"
  }
}
```

### PATCH /api/v1/bots/{id}

Update a bot configuration.

**Request Body**:
```json
{
  "name": "DOGE Scalping Bot v2",
  "settings": {
    "max_position_size": 200,
    "risk_percentage": 3
  }
}
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "id": "bot_123456",
    "message": "Bot updated successfully"
  }
}
```

### POST /api/v1/bots/{id}/start

Start a stopped or paused bot.

**Request**:
```http
POST /api/v1/bots/bot_123456/start HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "id": "bot_123456",
    "status": "running",
    "started_at": "2026-01-02T10:30:00Z"
  }
}
```

### POST /api/v1/bots/{id}/stop

Stop a running bot.

**Request**:
```http
POST /api/v1/bots/bot_123456/stop HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "id": "bot_123456",
    "status": "stopped",
    "stopped_at": "2026-01-02T10:30:00Z"
  }
}
```

### DELETE /api/v1/bots/{id}

Delete a bot configuration.

**Request**:
```http
DELETE /api/v1/bots/bot_123456 HTTP/1.1
Host: localhost:10600
Authorization: Bearer <token>
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "message": "Bot deleted successfully"
  }
}
```

---

## MCP Tools (JSON-RPC 2.0)

The MCP Server supports JSON-RPC 2.0 protocol with **96 trading tools** organized in 12 categories.

### POST / (JSON-RPC 2.0)

Call any of the 96 available MCP tools using JSON-RPC 2.0 format.

**Request Format**:
```json
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "tool_name",
    "arguments": {
      "param1": "value1",
      "param2": "value2"
    }
  },
  "id": 1
}
```

### Available MCP Tools (96 Total)

#### 🆕 Advanced MCP Tools (16 New Tools - 2025)

**Advanced Portfolio Analysis (2 tools)**:
- `get_advanced_portfolio_metrics` - Sharpe ratio, Calmar ratio, VaR, drawdown analysis
- `get_portfolio_risk_metrics` - Risk analysis with stress testing scenarios

**Advanced Stop-Loss & Trailing Stops (5 tools)**:
- `create_trailing_stop` - Create intelligent trailing stop orders
- `modify_trailing_stop` - Modify existing trailing stop parameters
- `get_trailing_stop_status` - Monitor trailing stop status and performance
- `create_stop_loss_template` - Create reusable stop-loss templates
- `get_stop_loss_templates` - Retrieve saved stop-loss templates

**Advanced Notifications (5 tools)**:
- `configure_notifications` - Configure FCM/APNS notification services
- `set_notification_preferences` - Set user-specific notification preferences
- `get_notification_preferences` - Retrieve current notification settings
- `test_notification` - Send test notifications to verify setup
- `create_funding_rate_alert` - Create alerts for funding rate changes

**WebSocket Subscription Management (4 tools)**:
- `subscribe_market_data` - Dynamic market data subscriptions
- `get_active_subscriptions` - View active WebSocket subscriptions
- `manage_user_subscriptions` - Manage user-specific subscriptions
- `get_websocket_status` - Check WebSocket connection status

#### 📊 Market Data Tools (15 tools)
- `get_ticker` - Get current ticker data for a trading pair
- `get_orderbook` - Get orderbook (bids/asks) for a trading pair
- `get_candles` - Get OHLCV candlestick data
- `get_trades` - Get recent trades for a trading pair
- `get_markets` - Get list of available markets
- `get_market_types` - Get supported market types (spot, futures, margin)
- `get_exchange_info` - Get exchange information and limits
- `get_24h_stats` - Get 24-hour statistics for a trading pair
- `get_funding_rate` - Get current funding rate (futures)
- `get_mark_price` - Get mark price (futures)
- `get_index_price` - Get index price (futures)
- `get_open_interest` - Get open interest data (futures)
- `get_liquidations` - Get recent liquidations data
- `get_correlation` - Get correlation between trading pairs
- `get_exposure` - Get current market exposure

#### 📈 Technical Analysis Tools (17 tools)
- `calculate_rsi` - Calculate RSI (Relative Strength Index)
- `calculate_rsi_futures` - Calculate RSI for futures markets
- `calculate_macd` - Calculate MACD (Moving Average Convergence Divergence)
- `calculate_macd_futures` - Calculate MACD for futures markets
- `calculate_bollinger` - Calculate Bollinger Bands
- `calculate_sma` - Calculate Simple Moving Average
- `calculate_ema` - Calculate Exponential Moving Average
- `calculate_stochastic` - Calculate Stochastic Oscillator
- `calculate_atr` - Calculate Average True Range
- `calculate_adx` - Calculate Average Directional Index
- `calculate_cci` - Calculate Commodity Channel Index
- `calculate_mfi` - Calculate Money Flow Index
- `calculate_obv` - Calculate On-Balance Volume
- `calculate_williams_r` - Calculate Williams %R
- `calculate_vwap` - Calculate Volume Weighted Average Price
- `calculate_fibonacci` - Calculate Fibonacci retracement levels
- `calculate_ichimoku` - Calculate Ichimoku Cloud indicators

#### 🎯 Pattern Recognition & Signals (3 tools)
- `detect_patterns` - Detect chart patterns (head & shoulders, triangles, etc.)
- `detect_support_resistance` - Detect support and resistance levels
- `generate_signals` - Generate trading signals based on technical analysis

#### 💼 Portfolio Management Tools (7 tools)
- `get_balance` - Get account balance for specific currency
- `get_portfolio` - Get complete portfolio overview
- `get_positions` - Get all open positions
- `get_pnl` - Get profit and loss summary
- `get_account_info` - Get detailed account information
- `get_trade_history` - Get historical trades
- `get_trade_history_v2` - Get enhanced trade history with filters

#### 📋 Order Management Tools (12 tools)
- `submit_order` - Submit a new order (market/limit/stop)
- `submit_market_order` - Submit market order (quick execution)
- `submit_limit_order` - Submit limit order at specific price
- `submit_stop_order` - Submit stop-loss or stop-limit order
- `simulate_order` - Simulate order without execution (dry-run)
- `cancel_order` - Cancel a specific order
- `cancel_all_orders` - Cancel all open orders
- `modify_order` - Modify existing order parameters
- `get_order_status` - Get status of a specific order
- `get_order_history` - Get historical orders
- `get_open_orders` - Get all currently open orders
- `close_futures_position` - Close a futures position

#### ⚖️ Risk Management Tools (6 tools)
- `validate_trade` - Validate trade parameters before execution
- `check_risk_limits` - Check if trade exceeds risk limits
- `calculate_position_size` - Calculate optimal position size
- `calculate_stop_loss` - Calculate stop-loss price
- `calculate_take_profit` - Calculate take-profit price
- `calculate_drawdown` - Calculate portfolio drawdown
- `calculate_volatility` - Calculate market volatility
- `get_risk_state` - Get current risk state and limits

#### 🤖 AI & LLM Analysis Tools (2 tools)
- `llm_analyze_market` - AI-powered comprehensive market analysis
- `llm_get_provider_status` - Get AI provider status and availability

#### 🔄 Backtesting Tools (4 tools)
- `backtest_strategy` - Backtest a trading strategy with historical data
- `optimize_parameters` - Optimize strategy parameters
- `walk_forward_analysis` - Perform walk-forward analysis
- `compare_strategies` - Compare multiple strategies performance
- `get_backtest_metrics` - Get detailed backtesting metrics

#### ⚡ Scalping & HFT Tools (5 tools)
- `analyze_scalping_opportunity` - Analyze scalping opportunities
- `execute_scalping_trade` - Execute scalping trade with tight parameters
- `get_scalping_signals` - Get real-time scalping signals
- `start_scalping_bot` - Start automated scalping bot
- `stop_scalping_bot` - Stop scalping bot
- `get_scalping_bot_status` - Get scalping bot status and performance

#### 🔧 Trading Pair Utilities (4 tools)
- `convert_trading_pair` - Convert between different pair formats
- `batch_convert_trading_pairs` - Convert multiple pairs at once
- `get_pairs_by_type` - Get pairs filtered by market type
- `get_supported_pair_formats` - Get supported pair format conventions

#### 🎲 Futures Trading Tools (Already listed in Market Data)
- `get_futures_positions` - Get all futures positions
- `close_futures_position` - Close a specific futures position
- `get_funding_rate` - Get current funding rate
- `get_mark_price` - Get mark price
- `get_index_price` - Get index price
- `get_open_interest` - Get open interest

**Total: 96 MCP Tools Available**

**Example: Get Advanced Portfolio Metrics**:
```json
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
```

**Response**:
```json
{
  "jsonrpc": "2.0",
  "result": {
    "success": true,
    "sharpe_ratio": 1.85,
    "calmar_ratio": 2.1,
    "sortino_ratio": 2.3,
    "max_drawdown_percent": 8.5,
    "var_95": 1250.0,
    "var_99": 1850.0,
    "win_rate": 0.68,
    "profit_factor": 1.45,
    "total_trades": 45,
    "analysis_period_days": 30,
    "message": "Analysis completed with real trading data"
  },
  "id": 1
}
```

**Example: Create Trailing Stop**:
```json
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
  "id": 2
}
```

**Response**:
```json
{
  "jsonrpc": "2.0",
  "result": {
    "success": true,
    "order_id": "trail_12345",
    "trail_config": {
      "trail_amount": 2.0,
      "trail_type": "percentage",
      "current_price": 95000.0,
      "trigger_price": 93100.0
    },
    "status": "active"
  },
  "id": 2
}
```

---

## Error Handling

### Error Response Format

All errors follow a standard format:

```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "details": {
      "field": "additional context"
    }
  },
  "timestamp": "2026-01-02T10:30:00Z"
}
```

### Common Error Codes

| Code | HTTP Status | Description |
|------|------------|-------------|
| `INVALID_REQUEST` | 400 | Invalid request parameters |
| `MISSING_REQUIRED_FIELD` | 400 | Required field missing |
| `INVALID_PAIR_FORMAT` | 400 | Invalid trading pair format |
| `INVALID_ORDER_TYPE` | 400 | Invalid order type |
| `INSUFFICIENT_BALANCE` | 402 | Not enough balance for order |
| `UNAUTHORIZED` | 401 | Missing or invalid authentication |
| `PERMISSION_DENIED` | 403 | User lacks required permissions |
| `RESOURCE_NOT_FOUND` | 404 | Order, bot, or credential not found |
| `EXCHANGE_ERROR` | 409 | Exchange returned error |
| `POSITION_MODE_ERROR` | 409 | Hedge Mode / One-Way Mode mismatch |
| `RATE_LIMIT_EXCEEDED` | 429 | Too many requests |
| `INTERNAL_SERVER_ERROR` | 500 | Server error |
| `SERVICE_UNAVAILABLE` | 503 | Service temporarily unavailable |

### Example Error Response

```json
{
  "success": false,
  "error": {
    "code": "INSUFFICIENT_BALANCE",
    "message": "Available balance (1.89 USDT) is less than required margin (14.41 USDT)",
    "details": {
      "available_balance": 1.89,
      "required_margin": 14.41,
      "order_amount": 100,
      "leverage": 5
    }
  }
}
```

---

## Response Models

### Standard Response Wrapper

All successful responses follow this structure:

```json
{
  "success": true,
  "data": {
    // endpoint-specific data
  },
  "timestamp": "2026-01-02T10:30:00Z"
}
```

### Pagination Response

List endpoints support pagination:

```json
{
  "success": true,
  "data": {
    "items": [],
    "total": 100,
    "limit": 50,
    "offset": 0,
    "has_more": true
  }
}
```

### Timestamp Format

All timestamps use ISO 8601 format:
```
2026-01-02T10:30:00Z
```

---

## Code Examples

### Flutter Example: Get Portfolio

```dart
import 'package:dio/dio.dart';

final dio = Dio();
final token = 'your_jwt_token';

try {
  final response = await dio.get(
    'http://localhost:10600/api/v1/portfolio',
    options: Options(
      headers: {
        'Authorization': 'Bearer $token',
        'X-Tenant-ID': 'tenant123',
        'X-Company-ID': 'company456',
      },
    ),
  );

  if (response.statusCode == 200) {
    print('Portfolio: ${response.data['data']}');
  }
} on DioException catch (e) {
  print('Error: ${e.response?.data['error']['message']}');
}
```

### cURL Example: Create Order

```bash
curl -X POST http://localhost:10600/api/v1/orders \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "X-Tenant-ID: tenant123" \
  -H "X-Company-ID: company456" \
  -H "Content-Type: application/json" \
  -d '{
    "exchange": "kucoin",
    "pair": "BTC-USDT",
    "side": "buy",
    "type": "limit",
    "amount": 0.5,
    "price": 42000
  }'
```

### Python Example: Market Data

```python
import requests

headers = {
    'Authorization': f'Bearer {jwt_token}'
}

response = requests.get(
    'http://localhost:10600/api/v1/market/candles/BTC-USDT',
    params={'interval': '1h', 'limit': 100},
    headers=headers
)

data = response.json()
candles = data['data']['candles']
```

---

## Testing

### Postman Collection

A complete Postman collection is available:
- File: `trading-mcp-api.postman_collection.json`
- Import into Postman for interactive testing
- Pre-configured variables for authentication
- Example requests for all endpoints

### Health Check

```bash
curl http://localhost:10600/health
```

### Test with Postman

1. Import: `trading-mcp-api.postman_collection.json`
2. Set variable: `jwt_token` = your authentication token
3. Execute requests in order

---

## Rate Limits

- **Orders**: 10 requests/second
- **Market Data**: 100 requests/second
- **API Calls**: 1500 requests/minute
- **WebSocket**: 100 connections per user

---

## Support

### Documentation
- **Complete API Spec**: `openapi.yaml` (OpenAPI 3.0)
- **AI Endpoints**: `ai-endpoints.md`
- **Schemas**: `ai-schemas.md`
- **Quick Fixes**: `QUICK_FIX_GUIDE.md`

### Testing
- **Postman Collection**: `trading-mcp-api.postman_collection.json`
- **Health Endpoint**: `GET /health`

### Issues

For common issues and solutions, see `QUICK_FIX_GUIDE.md`.

---

**Version**: 2.0.0
**Last Updated**: 2026-01-02
**Status**: ✅ Production Ready
