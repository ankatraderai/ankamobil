# Market Prices WebSocket Channel - Backend Implementation Request

**Date**: January 24, 2026  
**Requested By**: Flutter Team  
**Priority**: Medium  
**Status**: 🟡 Pending Implementation

---

## 📋 Executive Summary

The Flutter app currently displays portfolio assets but cannot show real-time market prices because the WebSocket implementation doesn't include a market prices channel. This document specifies the exact requirements for implementing real-time market price updates via WebSocket.

---

## 🎯 Business Need

### Current Situation
- ✅ Portfolio data loads successfully via HTTP
- ✅ WebSocket connection works for `trades`, `pnl`, and `system` channels
- ❌ No real-time market prices for assets in portfolio
- ❌ Users see static prices calculated from portfolio value

### Desired Outcome
- ✅ Real-time price updates for all assets in user's portfolio
- ✅ Price changes visible immediately without refresh
- ✅ Visual indicators for price movements (up/down)
- ✅ Reduced HTTP polling for price data

---

## 🔧 Technical Specification

### 1. New WebSocket Channel: `market_prices`

#### Channel Name
```
market_prices
```

#### Purpose
Broadcast real-time cryptocurrency market prices to subscribed clients.

#### Subscription Method
```json
{
  "type": "subscribe",
  "channels": ["market_prices"]
}
```

Or subscribe to specific symbols:
```json
{
  "type": "subscribe",
  "channels": ["market_prices"],
  "symbols": ["BTC-USDT", "ETH-USDT", "SHIB-USDT"]
}
```

#### Subscription Confirmation
```json
{
  "type": "subscribed",
  "channels": ["market_prices"],
  "symbols": ["BTC-USDT", "ETH-USDT", "SHIB-USDT"],
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

### 2. Message Format

#### Message Type: `market_price.update`

**Structure**:
```json
{
  "type": "market_price.update",
  "channel": "market_prices",
  "data": {
    "symbol": "BTC-USDT",
    "price": 45123.50,
    "bid": 45120.00,
    "ask": 45127.00,
    "volume_24h": 1234567.89,
    "change_24h": 2.5,
    "change_24h_percent": 0.0556,
    "high_24h": 45500.00,
    "low_24h": 44000.00,
    "last_update": "2026-01-24T13:00:00.123Z",
    "source": "kucoin"
  },
  "timestamp": "2026-01-24T13:00:00.123Z"
}
```

**Field Descriptions**:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `symbol` | string | ✅ Yes | Trading pair (e.g., "BTC-USDT") |
| `price` | number | ✅ Yes | Current market price |
| `bid` | number | ⚠️ Optional | Best bid price |
| `ask` | number | ⚠️ Optional | Best ask price |
| `volume_24h` | number | ⚠️ Optional | 24-hour trading volume |
| `change_24h` | number | ⚠️ Optional | 24-hour price change (absolute) |
| `change_24h_percent` | number | ⚠️ Optional | 24-hour price change (percentage) |
| `high_24h` | number | ⚠️ Optional | 24-hour high |
| `low_24h` | number | ⚠️ Optional | 24-hour low |
| `last_update` | string | ✅ Yes | ISO 8601 timestamp of price update |
| `source` | string | ✅ Yes | Exchange source (e.g., "kucoin", "binance") |

---

### 3. Update Frequency

#### Recommended Behavior

**Option A: Throttled Updates (Recommended)**
- Send updates when price changes by >= 0.1%
- Maximum 1 update per symbol per second
- Reduces bandwidth and processing

**Option B: Periodic Updates**
- Send updates every 5 seconds for each subscribed symbol
- Consistent update rate
- Easier to implement

**Option C: Real-time (High Frequency)**
- Send every price change immediately
- Highest accuracy
- Higher bandwidth usage

**Flutter Team Preference**: Option A (Throttled Updates)

---

### 4. Subscription Management

#### Subscribe to All Portfolio Assets
```json
{
  "type": "subscribe",
  "channels": ["market_prices"],
  "mode": "portfolio"
}
```

**Backend Behavior**:
1. Get user's portfolio assets
2. Subscribe to prices for all assets in portfolio
3. Send initial prices immediately
4. Send updates as prices change

#### Subscribe to Specific Symbols
```json
{
  "type": "subscribe",
  "channels": ["market_prices"],
  "symbols": ["BTC-USDT", "ETH-USDT"]
}
```

#### Unsubscribe from Symbol
```json
{
  "type": "unsubscribe",
  "channel": "market_prices",
  "symbols": ["BTC-USDT"]
}
```

#### Unsubscribe Confirmation
```json
{
  "type": "unsubscribed",
  "channel": "market_prices",
  "symbols": ["BTC-USDT"],
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

### 5. Initial Price Snapshot

When a client subscribes, send immediate snapshot of current prices:

```json
{
  "type": "market_price.snapshot",
  "channel": "market_prices",
  "data": {
    "symbols": [
      {
        "symbol": "BTC-USDT",
        "price": 45123.50,
        "last_update": "2026-01-24T13:00:00Z",
        "source": "kucoin"
      },
      {
        "symbol": "ETH-USDT",
        "price": 2345.67,
        "last_update": "2026-01-24T13:00:00Z",
        "source": "kucoin"
      }
    ]
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

### 6. Error Handling

#### Symbol Not Found
```json
{
  "type": "error",
  "channel": "market_prices",
  "error": "Symbol not found",
  "code": "SYMBOL_NOT_FOUND",
  "details": {
    "symbol": "INVALID-USDT",
    "available_symbols": ["BTC-USDT", "ETH-USDT", "SHIB-USDT"]
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

#### Price Source Unavailable
```json
{
  "type": "market_price.error",
  "channel": "market_prices",
  "data": {
    "symbol": "BTC-USDT",
    "error": "Price source temporarily unavailable",
    "source": "kucoin",
    "retry_after": 30
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

## 🔌 Flutter Implementation (Already Prepared)

### Current Flutter Code Structure

The Flutter app already has the infrastructure ready:

#### 1. WebSocket Service
- ✅ Connection management implemented
- ✅ Subscription handling ready
- ✅ Message routing configured
- ✅ Automatic reconnection working

#### 2. Price Update Provider
```dart
// lib/providers/websocket_subscription_provider.dart
final realtimePriceUpdatesProvider = 
    StateNotifierProvider<RealtimePriceNotifier, Map<String, PriceUpdate>>(
        (ref) => RealtimePriceNotifier(ref)
    );
```

#### 3. Price Display Widget
```dart
// lib/widgets/realtime_price_widget.dart
RealtimePriceWidget(
  symbol: 'BTC-USDT',
  format: PriceDisplayFormat.minimal,
  showChangeIndicator: true,
)
```

### What Flutter Will Do When Backend is Ready

**Step 1**: Subscribe to market_prices channel
```dart
await wsService.subscribe(['market_prices']);
```

**Step 2**: Listen for price updates
```dart
// Already implemented - will automatically work
wsService.messages.listen((message) {
  if (message['type'] == 'market_price.update') {
    final data = message['data'];
    final priceUpdate = PriceUpdate(
      symbol: data['symbol'],
      price: data['price'],
      timestamp: DateTime.parse(data['last_update']),
      source: data['source'],
    );
    // Update UI automatically
  }
});
```

**Step 3**: Display prices in UI
```dart
// Already implemented - will show prices automatically
// No code changes needed in Flutter
```

---

## 📊 Data Flow Diagram

```
┌─────────────────┐
│  Exchange API   │ (KuCoin, Binance, etc.)
│  (Price Source) │
└────────┬────────┘
         │ Fetch prices
         ▼
┌─────────────────┐
│  Backend Server │
│  Price Aggregator│
└────────┬────────┘
         │ WebSocket
         │ market_price.update
         ▼
┌─────────────────┐
│  Flutter App    │
│  WebSocket Hub  │
└────────┬────────┘
         │ Update State
         ▼
┌─────────────────┐
│  UI Components  │
│  Price Widgets  │
└─────────────────┘
```

---

## 🧪 Testing Requirements

### Backend Testing Checklist

- [ ] Subscribe to `market_prices` channel successfully
- [ ] Receive `market_price.snapshot` on subscription
- [ ] Receive `market_price.update` messages
- [ ] Updates contain all required fields
- [ ] Timestamps are in ISO 8601 format
- [ ] Prices are accurate (match exchange)
- [ ] Unsubscribe works correctly
- [ ] Error messages for invalid symbols
- [ ] Handle multiple concurrent subscriptions
- [ ] Performance: 100+ concurrent clients
- [ ] Memory: No leaks over 24 hours
- [ ] Latency: < 100ms from exchange to client

### Integration Testing

**Test Case 1: Basic Subscription**
```bash
# Connect to WebSocket
wscat -c ws://localhost:9090/ws

# Subscribe
> {"type":"subscribe","channels":["market_prices"],"symbols":["BTC-USDT"]}

# Expected: Receive snapshot and updates
< {"type":"market_price.snapshot",...}
< {"type":"market_price.update",...}
```

**Test Case 2: Portfolio Mode**
```bash
# Subscribe to all portfolio assets
> {"type":"subscribe","channels":["market_prices"],"mode":"portfolio"}

# Expected: Receive prices for all assets in user's portfolio
< {"type":"market_price.snapshot","data":{"symbols":[...]}}
```

**Test Case 3: Price Changes**
```bash
# Monitor for price updates
# Expected: Receive updates when prices change
< {"type":"market_price.update","data":{"symbol":"BTC-USDT","price":45200.00,...}}
```

---

## 📈 Performance Requirements

### Scalability
- Support 1,000+ concurrent WebSocket connections
- Handle 100+ symbols per connection
- Process 10,000+ price updates per second

### Latency
- Exchange → Backend: < 50ms
- Backend → Client: < 50ms
- Total latency: < 100ms

### Reliability
- 99.9% uptime
- Automatic failover to backup exchange
- Graceful degradation if exchange unavailable

### Resource Usage
- Memory: < 100MB per 1,000 connections
- CPU: < 50% on 4-core server
- Bandwidth: < 1KB per update per client

---

## 🔐 Security Considerations

### Authentication
- Use existing JWT authentication
- Validate user has access to requested symbols
- Rate limit subscriptions per user

### Data Validation
- Validate symbol format (e.g., "BTC-USDT")
- Sanitize all input data
- Prevent injection attacks

### Rate Limiting
- Max 50 symbols per subscription
- Max 10 subscriptions per minute per user
- Max 1,000 price updates per minute per user

---

## 📝 Implementation Priority

### Phase 1: MVP (Required)
- ✅ Basic `market_prices` channel
- ✅ `market_price.update` messages
- ✅ Subscribe/unsubscribe functionality
- ✅ Initial price snapshot
- ✅ Support for major pairs (BTC, ETH, USDT)

### Phase 2: Enhanced (Nice to Have)
- ⚠️ Portfolio mode subscription
- ⚠️ 24h statistics (volume, high, low)
- ⚠️ Bid/ask prices
- ⚠️ Multiple exchange sources

### Phase 3: Advanced (Future)
- 🔵 Order book depth
- 🔵 Trade history
- 🔵 Candlestick data
- 🔵 Technical indicators

---

## 🚀 Deployment Plan

### Development
1. Implement `market_prices` channel
2. Test with Flutter dev environment
3. Verify message format matches spec
4. Performance testing with load

### Staging
1. Deploy to staging server
2. Flutter team tests integration
3. Load testing with 100+ clients
4. Monitor for 24 hours

### Production
1. Deploy during low-traffic window
2. Enable for 10% of users (canary)
3. Monitor metrics and errors
4. Gradual rollout to 100%

---

## 📞 Contact & Support

### Flutter Team
- **Lead**: [Your Name]
- **Email**: flutter-team@example.com
- **Slack**: #flutter-dev

### Backend Team
- **Lead**: [Backend Lead Name]
- **Email**: backend-team@example.com
- **Slack**: #backend-dev

### Questions?
- Create issue in GitHub: `trading-mcp-server` repo
- Tag: `websocket`, `market-prices`, `flutter-integration`
- Priority: Medium

---

## 📚 References

### Existing Documentation
- [WebSocket API Reference](../websocker/flutter/WEBSOCKET_API_REFERENCE.md)
- [WebSocket Integration Guide](../websocker/flutter/WEBSOCKET_INTEGRATION_GUIDE.md)
- [WebSocket Implementation Summary](../../WEBSOCKET_IMPLEMENTATION_SUMMARY.md)

### Exchange APIs
- [KuCoin WebSocket API](https://docs.kucoin.com/#websocket-feed)
- [Binance WebSocket API](https://binance-docs.github.io/apidocs/spot/en/#websocket-market-streams)

### Similar Implementations
- Coinbase Pro WebSocket Ticker
- Kraken WebSocket Ticker
- Bitfinex WebSocket Ticker

---

## ✅ Acceptance Criteria

### Definition of Done

The implementation is complete when:

- [ ] Flutter app can subscribe to `market_prices` channel
- [ ] Flutter app receives `market_price.update` messages
- [ ] Prices display in real-time in portfolio screen
- [ ] Price changes trigger visual animations
- [ ] No "Loading..." text shown for assets
- [ ] Prices match exchange within 1 second
- [ ] System handles 100+ concurrent users
- [ ] No memory leaks after 24 hours
- [ ] Documentation updated
- [ ] Tests pass (unit + integration)

### Success Metrics

- ✅ 99% of price updates delivered within 100ms
- ✅ 0 crashes or errors in 24 hours
- ✅ < 1% message loss rate
- ✅ User satisfaction: "Prices update instantly"

---

## 🎯 Summary

**What We Need**: A WebSocket channel that broadcasts real-time cryptocurrency prices.

**Why We Need It**: To show live prices in the portfolio screen without HTTP polling.

**When We Need It**: Medium priority - current workaround is functional but not ideal.

**How It Works**: Backend subscribes to exchange APIs, aggregates prices, broadcasts to Flutter clients via WebSocket.

**Flutter Status**: ✅ Ready to consume - no code changes needed when backend is ready.

---

**Document Version**: 1.0  
**Last Updated**: January 24, 2026  
**Status**: 🟡 Awaiting Backend Implementation  
**Estimated Effort**: 2-3 days backend development + 1 day testing

