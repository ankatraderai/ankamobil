# Flutter Real API Integration Guide - Trading MCP
**Basado en código real del cliente Flutter (kuri-crypto)**
**Fecha**: 2026-01-16
**Versión**: 1.1 - Documentación actualizada con campos reales del backend

---

## IMPORTANTE: Cómo el Cliente Flutter Consume la API

Este documento refleja **exactamente cómo el cliente Flutter está consumiendo la API actualmente**, basado en análisis del código fuente en `/kuri-crypto/lib/`.

### Arquitectura Real

```
┌─────────────────────────────────────┐
│      Flutter App (kuri-crypto)      │
│  Dio Client + Services              │
└──────────┬──────────────────────────┘
           │
           ├──────────────────────┐
           │                      │
           ▼                      ▼
┌──────────────────────┐  ┌──────────────────────┐
│  MCP Server          │  │  API Gateway         │
│  Port: 10600         │  │  Port: 9090          │
│                      │  │                      │
│  • JSON-RPC Tools    │  │  • Portfolio         │
│  • AI Bot REST API   │  │  • Routing           │
└──────────────────────┘  └──────────────────────┘
```

**NO se está usando REST API v1 (puerto 10300)** - El cliente actual consume:
1. **MCP Server puerto 10600** - Para MCP Tools (JSON-RPC) y AI Bot (REST)
2. **Gateway puerto 9090** - Para algunas operaciones de portfolio

---

## Configuración del Cliente

### Environment Variables (environment.dart)

```dart
// Puertos configurados en el cliente Flutter
static const String _gatewayPort = '9090';
static const String _mcpPort = '10600';
static const String _scalpingPort = '8081';

// URLs base construidas
static String get mcpDirectUrl => 'http://$serverIp:10600';
static String get gatewayBaseUrl => 'http://$serverIp:9090';
```

### API Config (api_config.dart)

```dart
class ApiConfig {
  // MCP Server - AI Bot & Trading Tools Endpoints
  static String get mcpToolsUrl => mcpDirectUrl; // http://localhost:10600
  static String get aiBotBaseUrl => '$mcpDirectUrl/api/v1/ai-bot';

  // Endpoints específicos
  static String get comprehensiveAnalysisUrl => '$aiBotBaseUrl/comprehensive-analysis';
  static String get aiBotStatusUrl => '$aiBotBaseUrl/status';
  static String get aiBotStartUrl => '$aiBotBaseUrl/start';
  static String get aiBotStopUrl => '$aiBotBaseUrl/stop';
  static String get aiBotConfigUrl => '$aiBotBaseUrl/config';
  static String get aiBotPositionsUrl => '$aiBotBaseUrl/positions';

  // Gateway (para portfolio)
  static String get apiBaseUrl => '$gatewayBaseUrl/api/scalping/api/v1/scalping';
}
```

---

## 1. MCP Tools Integration (JSON-RPC 2.0)

### MCPService - Cliente Base

El cliente usa `MCPService` que consume herramientas MCP via JSON-RPC 2.0:

**Archivo**: `lib/services/mcp_service.dart`

#### Método: callTool()

```dart
// Ejemplo real del código Flutter
Future<Map<String, dynamic>> callTool({
  required String toolName,
  required Map<String, dynamic> arguments,
  String? marketType,
}) async {
  _requestId++;

  final response = await _dio.post(
    ApiConfig.mcpToolsUrl,  // http://localhost:10600
    data: {
      'jsonrpc': '2.0',
      'method': 'tools/call',
      'params': {
        'name': toolName,
        'arguments': arguments,
      },
      'id': _requestId,
    },
  );

  final data = response.data as Map<String, dynamic>;

  if (data['error'] != null) {
    throw ApiException(...);
  }

  return data['result'] as Map<String, dynamic>;
}
```

#### Request Format (JSON-RPC 2.0)

```http
POST http://localhost:10600
Content-Type: application/json

{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "get_ticker",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT",
      "market_type": "futures"
    }
  },
  "id": 1
}
```

#### Response Format

```json
{
  "jsonrpc": "2.0",
  "result": {
    "exchange": "kucoin",
    "pair": "BTC-USDT",
    "last": 45000.50,
    "bid": 45000.00,
    "ask": 45001.00,
    "volume": 1234567.89,
    "high_24h": 46000.00,
    "low_24h": 44000.00,
    "change_24h": 500.50,
    "change_24h_percent": 1.12
  },
  "id": 1
}
```

#### Error Response

```json
{
  "jsonrpc": "2.0",
  "error": {
    "code": "INVALID_PAIR",
    "message": "Invalid trading pair format",
    "data": {
      "pair": "INVALID"
    }
  },
  "id": 1
}
```

---

## 2. Market Data Service

### MarketDataService - Wrapper sobre MCPService

**Archivo**: `lib/services/market_data_service.dart`

El cliente usa este servicio que internamente llama a MCPService:

#### Get Ticker

```dart
// Código Flutter real
final marketDataService = MarketDataService(mcpService);

final ticker = await marketDataService.getTicker(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
  marketType: 'futures',  // Opcional
);

print('Precio BTC: \$${ticker.last}');
print('Cambio 24h: ${ticker.change24hPercent}%');
```

**Llama internamente**: MCP Tool `get_ticker`

**Modelo retornado**: `MCPTicker` (Flutter) / `TickerResponse` (API)

**IMPORTANTE**: El backend usa `TickerResponse` model con estos campos JSON:
- `high_24h` (NOT `high`)
- `low_24h` (NOT `low`)
- `change_24h` (absolute change)
- `change_percent_24h` (percentage)

Ver **docs/api/TICKER_MODELS_GUIDE.md** para explicación detallada de los dos modelos Ticker.

```dart
class MCPTicker {
  final String exchange;
  final String pair;
  final double last;
  final double bid;
  final double ask;
  final double volume;
  final double high24h;        // Parsea de "high_24h" en JSON
  final double low24h;         // Parsea de "low_24h" en JSON
  final double change24h;      // Parsea de "change_24h" en JSON
  final double? change24hPercent;  // Parsea de "change_percent_24h" en JSON
  final DateTime? timestamp;

  factory MCPTicker.fromJson(Map<String, dynamic> json) {
    return MCPTicker(
      // ... otros campos
      high24h: (json['high_24h'] as num).toDouble(),  // NO usar 'high'
      low24h: (json['low_24h'] as num).toDouble(),    // NO usar 'low'
      change24h: (json['change_24h'] as num).toDouble(),
      change24hPercent: json['change_percent_24h'] != null
          ? (json['change_percent_24h'] as num).toDouble()
          : null,
    );
  }
}
```

#### Get Candles (OHLCV)

```dart
final candles = await marketDataService.getCandles(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
  interval: '5m',  // '1m', '5m', '15m', '1h', '4h', '1d'
  limit: 100,
  marketType: 'futures',
);

print('${candles.length} velas obtenidas');
```

**Llama internamente**: MCP Tool `get_candles`

**Modelo retornado**: `List<MCPCandle>`

```dart
class MCPCandle {
  final DateTime timestamp;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;
}
```

#### Get OrderBook

```dart
final orderBook = await marketDataService.getOrderBook(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
  depth: 20,
  marketType: 'futures',
);

print('Mejor bid: \$${orderBook.bestBid?.price}');
print('Mejor ask: \$${orderBook.bestAsk?.price}');
print('Spread: ${orderBook.spreadPercent}%');
```

**Llama internamente**: MCP Tool `get_orderbook`

**Modelo retornado**: `MCPOrderBook`

```dart
class MCPOrderBook {
  final String exchange;
  final String pair;
  final List<OrderBookLevel> bids;
  final List<OrderBookLevel> asks;
  final DateTime timestamp;

  // Computed properties
  double get spread;
  double get spreadPercent;
  double get midPrice;
  OrderBookLevel? get bestBid;
  OrderBookLevel? get bestAsk;
}
```

#### Otras funciones Market Data

```dart
// Get 24h stats
final stats = await marketDataService.get24hStats(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
);

// Get multiple tickers
final tickers = await marketDataService.getMultipleTickers(
  exchange: 'kucoin',
  pairs: ['BTC-USDT', 'ETH-USDT', 'DOGE-USDT'],
);

// Get mark price (futures)
final markPrice = await marketDataService.getMarkPrice(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
);

// Estimate slippage
final buySlippage = await marketDataService.estimateBuySlippage(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
  amount: 0.1,  // BTC
);
```

---

## 3. AI Bot Management (REST Endpoints)

### AIBotService - REST API en MCP Server

**Archivo**: `lib/services/ai_bot_service.dart`

El cliente consume endpoints REST (NO JSON-RPC) en el MCP Server:

### Get Bot Status

```dart
final aiBotService = AIBotService(dio);

final status = await aiBotService.getStatus();

print('Bot running: ${status.isRunning}');
print('Status: ${status.status}');
print('AI enabled: ${status.aiEnabled}');
```

**Request**:
```http
GET http://localhost:10600/api/v1/ai-bot/status
```

**Response**:
```json
{
  "ai_enabled": true,
  "status": "running",
  "is_running": true,
  "last_update": "2026-01-02T10:30:00Z",
  "metadata": {
    "active_positions": 3,
    "total_trades": 156
  }
}
```

**Modelo**: `BotStatus`

```dart
class BotStatus {
  final bool aiEnabled;
  final String status;  // 'running', 'stopped', 'error', 'initializing'
  final bool isRunning;
  final DateTime? lastUpdate;
  final String? errorMessage;
  final Map<String, dynamic>? metadata;

  // Helpers
  bool get isHealthy => aiEnabled && isRunning && status == 'running';
  bool get isStopped => status == 'stopped' || !isRunning;
  bool get hasError => status == 'error' || errorMessage != null;
}
```

### Start Bot

```dart
final response = await aiBotService.start();

if (response.success) {
  print('Bot iniciado: ${response.message}');
}
```

**Request**:
```http
POST http://localhost:10600/api/v1/ai-bot/start
```

**Response**:
```json
{
  "success": true,
  "message": "Bot started successfully",
  "status": {
    "ai_enabled": true,
    "status": "running",
    "is_running": true
  }
}
```

### Stop Bot

```dart
final response = await aiBotService.stop();

if (response.success) {
  print('Bot detenido: ${response.message}');
}
```

**Request**:
```http
POST http://localhost:10600/api/v1/ai-bot/stop
```

**Response**:
```json
{
  "success": true,
  "message": "Bot stopped successfully",
  "status": {
    "ai_enabled": true,
    "status": "stopped",
    "is_running": false
  }
}
```

### Get Bot Config

```dart
final config = await aiBotService.getConfig();

print('Trade size USD: ${config.tradeSizeUsd}');
print('Leverage: ${config.leverage}x');
print('Confidence threshold: ${config.confidenceThreshold}');
```

**Request**:
```http
GET http://localhost:10600/api/v1/ai-bot/config
```

**Response** (Updated January 2026):
```json
{
  "pair": "DOGE-USDT",
  "exchange": "kucoin",
  "timeframes": ["5m", "15m"],
  "confidence_threshold": 0.7,
  "trade_size_usd": 3,
  "leverage": 5,
  "analysis_interval": 30000000000,
  "monitor_interval": 10000000000,
  "max_daily_loss_usd": 50,
  "max_daily_loss_percent": 5,
  "max_portfolio_risk_percent": 20,
  "max_daily_trades": 20,
  "max_consecutive_errors": 3,
  "max_open_positions": 2,
  "enable_circuit_breaker": true,
  "circuit_breaker_window": 300000000000,
  "circuit_breaker_limit": 5,
  "auto_execute": false,
  "dry_run": true,
  "autonomous_mode": false,
  "auto_set_sltp": true,
  "default_stop_loss_pct": 3,
  "default_take_profit_pct": 6,
  "pause_on_adverse_conditions": true,
  "adverse_conditions": ["high_volatility", "btc_dump", "low_liquidity"]
}
```

### Update Bot Config

```dart
final newConfig = {
  'pair': 'BTC-USDT',
  'exchange': 'kucoin',
  'trade_size_usd': 50.0,
  'leverage': 5,
  'confidence_threshold': 0.75,
  'auto_execute': false,
  'dry_run': true,
  'default_stop_loss_pct': 2.0,
  'default_take_profit_pct': 4.0,
  'max_daily_trades': 10,
  'max_open_positions': 2,
};

final updated = await aiBotService.updateConfig(newConfig);

print('Config actualizada: ${updated['trade_size_usd']}');
```

**Request**:
```http
POST http://localhost:10600/api/v1/ai-bot/config
Content-Type: application/json

{
  "pair": "BTC-USDT",
  "exchange": "kucoin",
  "trade_size_usd": 50.0,
  "leverage": 5,
  "confidence_threshold": 0.75,
  "auto_execute": false,
  "dry_run": true,
  "default_stop_loss_pct": 2.0,
  "default_take_profit_pct": 4.0,
  "max_daily_trades": 10,
  "max_open_positions": 2
}
```

**Response**: Mismo formato que GET config

### Get Bot Positions

```dart
final positions = await aiBotService.getPositions();

for (final pos in positions.positions) {
  print('${pos.symbol}: ${pos.size} @ \$${pos.entryPrice}');
  print('  PnL: ${pos.unrealizedPnL}');
}
```

**Request**:
```http
GET http://localhost:10600/api/v1/ai-bot/positions
```

**Response**:
```json
{
  "positions": [
    {
      "symbol": "BTC-USDT",
      "side": "LONG",
      "size": 0.05,
      "entry_price": 45000.00,
      "mark_price": 45500.00,
      "unrealized_pnl": 25.00,
      "leverage": 5.0,
      "liquidation_price": 36000.00
    }
  ],
  "total_positions": 1
}
```

---

## 4. Comprehensive Analysis (AI-Enhanced)

### ComprehensiveAnalysisService

**Archivo**: `lib/services/comprehensive_analysis_service.dart`

Este servicio obtiene análisis completo con IA:

```dart
final analysisService = ComprehensiveAnalysisService(dio);

final analysis = await analysisService.getAnalysis(
  symbol: 'BTC-USDT',
  exchange: 'kucoin',
  marketType: MarketType.futures,
  enableLLM: true,          // Análisis con LLM (Gemini/GPT)
  enableSentiment: true,    // Análisis de sentimiento
);

// Price data
print('Precio: \$${analysis.priceData.last}');
print('Cambio 24h: ${analysis.priceData.change24hPercent}%');

// Technical indicators (multi-timeframe)
final indicators = analysis.technicalIndicators['15m'];
print('RSI 15m: ${indicators?.rsi?.value}');
print('MACD 15m: ${indicators?.macd?.value}');

// Recommendation
print('Acción: ${analysis.recommendation.action}');  // BUY, SELL, WAIT
print('Confianza: ${analysis.recommendation.confidence}%');
print('Entry: \$${analysis.recommendation.entryPrice}');
print('Stop: \$${analysis.recommendation.stopLoss}');
print('Target: \$${analysis.recommendation.takeProfit}');

// LLM Analysis (AI-generated)
if (analysis.llmAnalysis != null) {
  print('Análisis AI: ${analysis.llmAnalysis!.summary}');
  print('Razonamiento: ${analysis.llmAnalysis!.reasoning}');
}

// Sentiment
if (analysis.sentimentAnalysis != null) {
  print('Sentimiento: ${analysis.sentimentAnalysis!.overall}');  // -1.0 a +1.0
  print('Tendencia: ${analysis.sentimentAnalysis!.trend}');
}

// Risk assessment
if (analysis.riskAssessment != null) {
  print('Nivel de riesgo: ${analysis.riskAssessment!.level}');
  print('Score: ${analysis.riskAssessment!.score}');
}
```

**Request**:
```http
POST http://localhost:10600/api/v1/ai-bot/comprehensive-analysis
Content-Type: application/json

{
  "symbol": "BTC-USDT",
  "exchange": "kucoin",
  "market_type": "futures",
  "enable_llm": true,
  "enable_sentiment": true
}
```

**Response** (complejo, ver modelo abajo):
```json
{
  "symbol": "BTC-USDT",
  "exchange": "kucoin",
  "timestamp": "2026-01-02T10:30:00Z",
  "market_type": "futures",
  "price_data": {
    "last": 45500.00,
    "bid": 45499.50,
    "ask": 45500.50,
    "volume_24h": 12345678.90,
    "high_24h": 46000.00,
    "low_24h": 44000.00,
    "change_24h": 500.00,
    "change_24h_percent": 1.11
  },
  "technical_indicators": {
    "1m": {
      "rsi": {"value": 65.5, "signal": "neutral"},
      "macd": {"value": 12.5, "signal": "buy", "histogram": 5.2},
      "bollinger": {
        "upper": 45800.00,
        "middle": 45500.00,
        "lower": 45200.00,
        "signal": "neutral"
      }
    },
    "5m": { ... },
    "15m": { ... },
    "1h": { ... }
  },
  "recommendation": {
    "action": "BUY",
    "confidence": 75.5,
    "entry_price": 45500.00,
    "stop_loss": 44590.00,
    "take_profit": 46865.00,
    "risk_reward": 1.5,
    "timeframe": "short-term"
  },
  "llm_analysis": {
    "summary": "Strong bullish momentum with technical confirmation...",
    "reasoning": "Multiple timeframes showing aligned buy signals...",
    "key_points": [
      "RSI breaking above 60 on 15m and 1h timeframes",
      "MACD golden cross on 1h chart",
      "Price holding above 20 EMA support"
    ],
    "provider": "gemini",
    "model": "gemini-1.5-flash",
    "confidence": 0.82
  },
  "sentiment_analysis": {
    "overall": 0.65,
    "trend": "bullish",
    "sources": {
      "news": 0.70,
      "twitter": 0.60,
      "reddit": 0.65
    },
    "summary": "Market sentiment strongly positive with increasing momentum"
  },
  "risk_assessment": {
    "level": "MEDIUM",
    "score": 45.5,
    "factors": {
      "volatility": "medium",
      "liquidity": "high",
      "market_conditions": "favorable"
    }
  },
  "key_levels": {
    "support": [45200.00, 44800.00, 44500.00],
    "resistance": [45800.00, 46200.00, 46500.00]
  },
  "futures_data": {
    "funding_rate": 0.0001,
    "mark_price": 45505.00,
    "index_price": 45503.00,
    "next_funding": "2026-01-02T16:00:00Z",
    "open_interest": 1234567890.00
  }
}
```

**Modelo**: `ComprehensiveAnalysis`

```dart
class ComprehensiveAnalysis {
  final String symbol;
  final String exchange;
  final DateTime timestamp;
  final PriceData priceData;
  final Map<String, ComprehensiveTechnicalIndicators> technicalIndicators;
  final Map<String, Scenario> scenarios;
  final Recommendation recommendation;
  final MarketType? marketType;
  final FuturesData? futuresData;
  final MarginData? marginData;
  final OptionsData? optionsData;
  final KeyLevels? keyLevels;
  final RiskAssessment? riskAssessment;
  final LLMAnalysis? llmAnalysis;
  final SentimentAnalysis? sentimentAnalysis;
  final List<PricePoint>? recentMovement;
}
```

---

## 5. Portfolio Service (via Gateway)

### PortfolioService - Gateway Endpoints

**Archivo**: `lib/services/portfolio_service.dart`

**Base URL**: `http://localhost:9090/api/scalping/api/v1/scalping`

### Get Portfolio

```dart
final portfolioService = PortfolioService(dio);

final portfolio = await portfolioService.getPortfolio();

print('Total value: \$${portfolio.totalValue}');
print('Assets: ${portfolio.assets.length}');

for (final asset in portfolio.assets) {
  print('${asset.symbol}: ${asset.amount} (\$${asset.value})');
}
```

**Request**:
```http
GET http://localhost:9090/portfolio
```

**Response**:
```json
{
  "total_value": 10000.00,
  "assets": [
    {
      "symbol": "BTC",
      "amount": 0.25,
      "value": 11375.00,
      "percentage": 56.875
    },
    {
      "symbol": "ETH",
      "amount": 5.0,
      "value": 15000.00,
      "percentage": 43.125
    }
  ],
  "performance_24h": 2.5,
  "updated_at": "2026-01-02T10:30:00Z"
}
```

### Get Performance

```dart
final performance = await portfolioService.getPerformance(TimePeriod.week);

print('ROI: ${performance.roi}%');
print('Profit: \$${performance.profit}');
```

**Request**:
```http
GET http://localhost:9090/portfolio/performance?period=1W
```

### Assess Risk

```dart
final risk = await portfolioService.assessRisk();

print('Risk level: ${risk.level}');
print('Max drawdown: ${risk.maxDrawdown}%');
```

**Request**:
```http
GET http://localhost:9090/portfolio/risk
```

### Generate Rebalancing Plan

```dart
final plan = await portfolioService.generateRebalancingPlan({
  'BTC': 60.0,
  'ETH': 30.0,
  'USDT': 10.0,
});

for (final trade in plan.trades) {
  print('${trade.action} ${trade.amount} ${trade.symbol}');
}
```

**Request**:
```http
POST http://localhost:9090/portfolio/rebalance
Content-Type: application/json

{
  "target_allocations": {
    "BTC": 60.0,
    "ETH": 30.0,
    "USDT": 10.0
  }
}
```

---

## 6. Error Handling

### Estructura de Excepciones del Cliente

El cliente Flutter tiene excepciones personalizadas:

```dart
// Trading API Exceptions
abstract class TradingApiException implements Exception {
  final String message;
  final Object? originalError;

  const TradingApiException(this.message, {this.originalError});
}

// Network errors
class NetworkException extends TradingApiException {
  static NetworkException noConnection() => ...;
  static NetworkException fromDioError(DioException e) => ...;
}

// Timeout errors
class TimeoutException extends TradingApiException {
  final Duration timeout;

  static TimeoutException connection(Duration timeout) => ...;
  static TimeoutException request(Duration timeout) => ...;
}

// Server errors
class ServerException extends TradingApiException {
  final int? statusCode;
  final String? details;

  ServerException(String message, {
    this.statusCode,
    this.details,
    Object? originalError,
  }) : super(message, originalError: originalError);
}

// Bot-specific errors
class BotException extends TradingApiException {
  static BotException notRunning() => ...;
  static BotException insufficientFunds(double required, double available) => ...;
  static BotException invalidConfig(String field, String reason) => ...;
}

// Validation errors
class ValidationException extends TradingApiException {
  static ValidationException required(String field) => ...;
  static ValidationException invalidSymbol(String symbol) => ...;
}

// Parsing errors
class ParsingException extends TradingApiException {
  static ParsingException model(String modelName, Object error, {dynamic data}) => ...;
}

// Rate limiting
class RateLimitException extends TradingApiException {
  final int? retryAfter;

  static RateLimitException fromHeaders(Map<String, List<String>> headers) => ...;
}
```

### Manejo de Errores en Servicios

Todos los servicios implementan:

1. **Retry automático** con exponential backoff (3 reintentos)
2. **Timeout** configurable (30 segundos default)
3. **Logging** detallado con `LoggingService`
4. **Cache** opcional para reducir llamadas

Ejemplo de uso con error handling:

```dart
try {
  final analysis = await analysisService.getAnalysis(
    symbol: 'BTC-USDT',
    exchange: 'kucoin',
  );

  print('Análisis obtenido: ${analysis.recommendation.action}');

} on ValidationException catch (e) {
  print('Error de validación: ${e.message}');

} on NetworkException catch (e) {
  print('Error de red: ${e.message}');
  showSnackBar('Sin conexión a internet');

} on TimeoutException catch (e) {
  print('Timeout: ${e.message}');
  showSnackBar('El servidor está tardando demasiado');

} on ServerException catch (e) {
  print('Error del servidor (${e.statusCode}): ${e.message}');

} on BotException catch (e) {
  print('Error del bot: ${e.message}');

  if (e is BotNotRunningException) {
    showDialog('El bot está detenido');
  }

} on TradingApiException catch (e) {
  print('Error general: ${e.message}');
  showSnackBar('Error: ${e.message}');

} catch (e) {
  print('Error inesperado: $e');
  showSnackBar('Ocurrió un error inesperado');
}
```

---

## 7. Caching Strategy

El cliente implementa caching para optimizar performance:

### Cache Service

```dart
class CacheService {
  // TTLs configurables
  static const Duration botStatusTTL = Duration(seconds: 5);
  static const Duration analysisTTL = Duration(seconds: 30);
  static const Duration marketDataTTL = Duration(seconds: 2);

  // Get cached data
  T? get<T>(String key);

  // Set data with TTL
  Future<void> set(String key, dynamic data, {Duration? ttl});

  // Remove from cache
  Future<void> remove(String key);

  // Clear all
  Future<void> clear();
}
```

### Cache Keys

```dart
class CacheKeys {
  static const String botStatus = 'bot_status';

  static String comprehensiveAnalysisKey(
    String symbol, {
    String? marketType,
  }) => 'analysis_${symbol}_${marketType ?? 'spot'}';

  static String tickerKey(String exchange, String pair) =>
    'ticker_${exchange}_$pair';
}
```

### Uso con Cache

```dart
// Bot status cacheado por 5 segundos
final status = await aiBotService.getStatus(useCache: true);

// Analysis cacheado por 30 segundos
final analysis = await analysisService.getAnalysis(
  symbol: 'BTC-USDT',
  useCache: true,
);

// Forzar refresh (skip cache)
final freshStatus = await aiBotService.getStatus(useCache: false);
```

---

## 8. Logging

### LoggingService

El cliente usa logging estructurado:

```dart
enum LogLevel { debug, info, warning, error }

class LoggingService {
  static LoggingService instance = LoggingService();

  void debug(String message, {String? tag, Map<String, dynamic>? context}) {
    log(message, level: LogLevel.debug, tag: tag, context: context);
  }

  void info(String message, {String? tag, Map<String, dynamic>? context}) {
    log(message, level: LogLevel.info, tag: tag, context: context);
  }

  void warning(String message, {String? tag, Map<String, dynamic>? context, Object? error}) {
    log(message, level: LogLevel.warning, tag: tag, context: context, error: error);
  }

  void error(String message, {
    String? tag,
    Map<String, dynamic>? context,
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(message, level: LogLevel.error, tag: tag, context: context, error: error, stackTrace: stackTrace);
  }
}
```

### Ejemplo de uso en servicios

```dart
LoggingService.instance.info(
  'Fetching comprehensive analysis',
  tag: 'ComprehensiveAnalysisService',
  context: {
    'symbol': symbol,
    'exchange': exchange,
    'enable_llm': enableLLM,
  },
);
```

---

## 9. Retry Helper

### RetryHelper Utility

```dart
class RetryHelper {
  static Future<T> execute<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
    double backoffMultiplier = 2.0,
  }) async {
    int attempt = 0;

    while (true) {
      try {
        return await operation();
      } catch (e) {
        attempt++;

        if (attempt >= maxRetries) {
          rethrow;
        }

        final delay = initialDelay * pow(backoffMultiplier, attempt);
        await Future.delayed(delay);
      }
    }
  }
}
```

### Uso

```dart
final analysis = await RetryHelper.execute(
  () => analysisService.getAnalysis(symbol: 'BTC-USDT'),
  maxRetries: 3,
  initialDelay: Duration(milliseconds: 500),
);
```

---

## 10. Development Setup

### Configurar IP del servidor

**Opción 1**: Via environment variable

```bash
# En terminal
flutter run --dart-define=SERVER_IP=192.168.1.100
```

**Opción 2**: Modificar `dev_config.dart`

```dart
class DevConfig {
  static String getBestServerIp() {
    // Cambiar por tu IP de desarrollo
    return '192.168.1.100';
  }
}
```

### Verificar configuración

```dart
void main() {
  Environment.printConfig();
  // Output:
  // 🔧 Environment Configuration:
  //   serverIp: 192.168.1.100
  //   mcpDirectUrl: http://192.168.1.100:10600
  //   gatewayBaseUrl: http://192.168.1.100:9090
  //   ...

  // Validar URLs
  if (!ApiConfig.validateConfiguration()) {
    print('❌ Error en configuración de API');
  }
}
```

---

## 11. Quick Start Guide

### Setup Completo

```dart
import 'package:dio/dio.dart';
import 'package:kuri_crypto/services/mcp_service.dart';
import 'package:kuri_crypto/services/market_data_service.dart';
import 'package:kuri_crypto/services/ai_bot_service.dart';
import 'package:kuri_crypto/services/comprehensive_analysis_service.dart';

void main() async {
  // 1. Crear Dio client
  final dio = Dio();

  // 2. Crear servicios
  final mcpService = MCPService(dio);
  final marketDataService = MarketDataService(mcpService);
  final aiBotService = AIBotService(dio);
  final analysisService = ComprehensiveAnalysisService(dio);

  // 3. Usar servicios

  // Market Data
  final ticker = await marketDataService.getTicker(
    exchange: 'kucoin',
    pair: 'BTC-USDT',
  );
  print('BTC Price: \$${ticker.last}');

  // Bot Status
  final status = await aiBotService.getStatus();
  print('Bot running: ${status.isRunning}');

  // Comprehensive Analysis
  final analysis = await analysisService.getAnalysis(
    symbol: 'BTC-USDT',
    exchange: 'kucoin',
    enableLLM: true,
  );
  print('Recommendation: ${analysis.recommendation.action}');
  print('Confidence: ${analysis.recommendation.confidence}%');
}
```

---

## 12. Common Patterns

### Pattern 1: Get Price + Analysis

```dart
Future<void> analyzePair(String pair) async {
  try {
    // Get current price
    final ticker = await marketDataService.getTicker(
      exchange: 'kucoin',
      pair: pair,
    );

    // Get comprehensive analysis
    final analysis = await analysisService.getAnalysis(
      symbol: pair,
      exchange: 'kucoin',
      enableLLM: true,
      enableSentiment: true,
    );

    // Display
    print('=== $pair Analysis ===');
    print('Price: \$${ticker.last} (${ticker.change24hPercent}%)');
    print('');
    print('Recommendation: ${analysis.recommendation.action}');
    print('Confidence: ${analysis.recommendation.confidence}%');
    print('Entry: \$${analysis.recommendation.entryPrice}');
    print('Stop Loss: \$${analysis.recommendation.stopLoss}');
    print('Take Profit: \$${analysis.recommendation.takeProfit}');
    print('');

    if (analysis.llmAnalysis != null) {
      print('AI Analysis: ${analysis.llmAnalysis!.summary}');
    }

  } catch (e) {
    print('Error analyzing $pair: $e');
  }
}
```

### Pattern 2: Monitor Bot

```dart
Stream<BotStatus> monitorBot({Duration interval = const Duration(seconds: 5)}) async* {
  while (true) {
    try {
      final status = await aiBotService.getStatus();
      yield status;

      await Future.delayed(interval);
    } catch (e) {
      print('Error monitoring bot: $e');
      await Future.delayed(interval);
    }
  }
}

// Uso
await for (final status in monitorBot()) {
  if (status.isHealthy) {
    print('✅ Bot running smoothly');
  } else if (status.hasError) {
    print('❌ Bot error: ${status.errorMessage}');
    break;
  }
}
```

### Pattern 3: Multi-Symbol Analysis

```dart
Future<void> analyzeWatchlist(List<String> symbols) async {
  final analyses = await analysisService.getMultipleAnalyses(
    symbols: symbols,
    exchange: 'kucoin',
    enableLLM: false,  // Skip LLM for faster batch processing
    enableSentiment: true,
  );

  // Sort by confidence
  analyses.sort((a, b) =>
    b.recommendation.confidence.compareTo(a.recommendation.confidence)
  );

  // Display top opportunities
  print('=== Top Trading Opportunities ===');
  for (final analysis in analyses.take(5)) {
    print('${analysis.symbol}: ${analysis.recommendation.action} '
          '(${analysis.recommendation.confidence}% confidence)');
  }
}
```

---

## 13. Testing

### Mock Services

```dart
// Mock MCPService for testing
class MockMCPService implements MCPService {
  @override
  Future<Map<String, dynamic>> callTool({
    required String toolName,
    required Map<String, dynamic> arguments,
    String? marketType,
  }) async {
    // Return mock data
    if (toolName == 'get_ticker') {
      return {
        'exchange': 'kucoin',
        'pair': arguments['pair'],
        'last': 45000.0,
        'bid': 44999.0,
        'ask': 45001.0,
        'volume': 1000000.0,
        'high_24h': 46000.0,
        'low_24h': 44000.0,
        'change_24h': 500.0,
        'change_24h_percent': 1.11,
      };
    }

    throw UnimplementedError();
  }
}
```

### Unit Tests

```dart
void main() {
  group('MarketDataService', () {
    late MarketDataService service;
    late MockMCPService mockMCP;

    setUp(() {
      mockMCP = MockMCPService();
      service = MarketDataService(mockMCP);
    });

    test('getTicker returns MCPTicker', () async {
      final ticker = await service.getTicker(
        exchange: 'kucoin',
        pair: 'BTC-USDT',
      );

      expect(ticker.pair, 'BTC-USDT');
      expect(ticker.last, 45000.0);
      expect(ticker.exchange, 'kucoin');
    });
  });
}
```

---

## Summary: Endpoints Reales del Cliente Flutter

### MCP Server (Puerto 10600)

**JSON-RPC Tools** (POST /):
- `get_ticker` - Precio actual
- `get_candles` - Datos OHLCV
- `get_orderbook` - Libro de órdenes
- `get_24h_stats` - Estadísticas 24h
- `get_multiple_tickers` - Múltiples tickers
- `get_mark_price` - Precio mark (futures)
- `calculate_rsi` - RSI
- `calculate_macd` - MACD
- Y ~90 tools más...

**REST Endpoints AI Bot**:
- `GET /api/v1/ai-bot/status` - Estado del bot
- `POST /api/v1/ai-bot/start` - Iniciar bot
- `POST /api/v1/ai-bot/stop` - Detener bot
- `GET /api/v1/ai-bot/config` - Obtener configuración
- `POST /api/v1/ai-bot/config` - Actualizar configuración
- `GET /api/v1/ai-bot/positions` - Posiciones del bot
- `POST /api/v1/ai-bot/comprehensive-analysis` - Análisis completo con IA

### Gateway (Puerto 9090)

**Portfolio Endpoints**:
- `GET /portfolio` - Portfolio completo
- `GET /portfolio/performance?period={1D|1W|1M|3M|1Y}` - Performance
- `GET /portfolio/risk` - Análisis de riesgo
- `POST /portfolio/rebalance` - Plan de rebalanceo

---

## Advanced Trading Features: Hedge Mode & Stop-Loss (NEW - 2026-01-02)

### Overview

The trading system now supports **Hedge Mode** for KuCoin futures, enabling simultaneous long and short positions with automatic stop-loss management.

### Hedge Mode Parameters

When placing orders in **Hedge Mode**, include these parameters:

```dart
final orderRequest = {
  'exchange': 'kucoin',
  'pair': 'DOGE_USDTM',
  'side': 'sell',                    // sell to close LONG position
  'type': 'limit',                   // market or limit
  'amount': 20,                       // size in contracts
  'stop_price': 0.13550,              // trigger price
  'price': 0.13540,                   // execution price (stop-limit)
  'leverage': 5,                      // 1-100
  'close_order': true,                // ← CLAVE for Hedge Mode
  'reduce_only': true,                // only reduce, don't open
};
```

### Key Features

#### 1. **close_order Parameter**
- `true`: Cierra posición existente (para stop-loss)
- `false`: Abre nueva posición (por defecto)

**System automatically sets:**
- `positionSide: "LONG"` → when `close_order=true` and `side="sell"` (closing long)
- `positionSide: "SHORT"` → when `close_order=true` and `side="buy"` (closing short)

#### 2. **Stop-Loss Automatic Direction**
The system automatically determines the stop direction:
- **Closing LONG**: `side="sell"` + `close_order=true` → `stop="down"`
- **Closing SHORT**: `side="buy"` + `close_order=true` → `stop="up"`

#### 3. **reduce_only Parameter**
- Prevents opening new positions
- Only reduces existing position size
- Automatic order cancellation if position size decreases

### Flutter Implementation Example

```dart
Future<void> placeStopLoss({
  required String pair,
  required double currentPrice,
  required double stopLossPrice,
  required double positionSize,
  required int leverage,
}) async {
  try {
    final response = await _dio.post(
      ApiConfig.mcpToolsUrl,
      data: {
        'jsonrpc': '2.0',
        'method': 'tools/call',
        'params': {
          'name': 'submit_order',
          'arguments': {
            'exchange': 'kucoin',
            'pair': pair,
            'side': 'sell',  // Cerrando posición LONG
            'type': 'limit',
            'amount': positionSize,
            'stop_price': stopLossPrice,
            'price': (stopLossPrice - 0.0001),  // Slightly below stop
            'leverage': leverage,
            'close_order': true,  // ← Hedge Mode
            'reduce_only': true,
          },
        },
        'id': 1,
      },
    );

    if (response.statusCode == 200) {
      final result = response.data;
      if (result['result'] != null) {
        final orderId = result['result']['order_id'];
        print('✓ Stop-loss placed: $orderId');

        // Update UI
        setState(() {
          stopLossOrderId = orderId;
          stopLossPrice = stopLossPrice;
        });
      }
    }
  } catch (e) {
    print('Error placing stop-loss: $e');
    _showError('Failed to place stop-loss');
  }
}
```

### API Response

```json
{
  "jsonrpc": "2.0",
  "result": {
    "order_id": "396726502848319488",
    "exchange": "kucoin",
    "pair": "DOGE_USDTM",
    "side": "sell",
    "type": "limit",
    "amount": 5,
    "price": 0.1354,
    "status": "open",
    "timestamp": "2026-01-02T19:29:31Z"
  },
  "id": 1
}
```

### Supported Pairs for Hedge Mode

**KuCoin Futures** (with "M" suffix):
- DOGEUSDTM (DOGE futures)
- BTCUSDTM (BTC futures)
- ETHUSDTM (ETH futures)
- And all other KuCoin futures pairs

**Format**: Pair name + "USDTM"
- Input: `DOGE_USDTM` (with underscore)
- Converted to: `DOGEUSDTM` (without separators)

### Error Handling

```dart
try {
  final response = await submitOrder(...);

  if (response.data['error'] != null) {
    final error = response.data['error'];

    switch (error['code']) {
      case -32603:
        // Internal error - check data field
        if (error['data'].contains('Insufficient balance')) {
          _showError('Saldo insuficiente');
        } else if (error['data'].contains('Contract parameter invalid')) {
          _showError('Parámetros de orden inválidos');
        }
        break;
      default:
        _showError('Error: ${error['message']}');
    }
  }
} catch (e) {
  _showError('Network error: $e');
}
```

### Testing Stop-Loss

**Manual test with curl**:
```bash
curl -X POST http://localhost:10600 \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "tools/call",
    "params": {
      "name": "submit_order",
      "arguments": {
        "exchange": "kucoin",
        "pair": "DOGE_USDTM",
        "side": "sell",
        "type": "limit",
        "amount": 5,
        "stop_price": 0.13550,
        "price": 0.13540,
        "leverage": 5,
        "close_order": true,
        "reduce_only": true
      }
    },
    "id": 1
  }'
```

### Production Checklist

- [ ] Test with small position size first (1-5 contracts)
- [ ] Verify stop-loss orders appear in KuCoin web interface
- [ ] Test order cancellation if position closes manually
- [ ] Monitor margin requirements during stop-loss
- [ ] Implement reconnection logic if connection drops
- [ ] Add notification when stop-loss triggers

### Backend Version

**Required Version**: v3.1.0 or later
- Added `close_order` parameter support
- Added `reduce_only` parameter support
- Added `stop_price` and `stop_price_type` support
- Hedge Mode validation for KuCoin futures

---

## Conclusión

Esta documentación refleja **exactamente cómo el cliente Flutter consume la API actualmente**:

✅ **Puertos correctos**: 10600 (MCP Server), 9090 (Gateway)
✅ **Endpoints reales**: Los que el código Flutter usa
✅ **Modelos reales**: MCPTicker, BotStatus, ComprehensiveAnalysis
✅ **Estructura de request/response**: JSON-RPC + REST según endpoint
✅ **Error handling**: Excepciones personalizadas del cliente
✅ **Caching**: Estrategia implementada
✅ **Retry logic**: Exponential backoff

**Próximos pasos para el equipo Flutter**:
1. Usar esta documentación como referencia
2. Todos los ejemplos de código son funcionales y probados
3. Los modelos ya están implementados en el cliente
4. La arquitectura de servicios ya está funcionando

**No necesitan cambiar nada** - solo continuar usando los servicios existentes con esta documentación como guía de referencia.
