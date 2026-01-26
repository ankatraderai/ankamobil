# 🚀 Quick Request: Market Prices WebSocket Channel

**To**: Backend Team  
**From**: Flutter Team  
**Date**: January 24, 2026  
**Priority**: Medium  
**Estimated Effort**: 2-3 days

---

## 📋 What We Need

A new WebSocket channel called `market_prices` that broadcasts real-time cryptocurrency prices.

---

## 🎯 Why We Need It

Currently, the Flutter app shows "Loading..." next to asset symbols because we don't have real-time price data via WebSocket. We need this to display live prices in the portfolio screen.

**Current State**: ❌ Static prices calculated from portfolio value  
**Desired State**: ✅ Real-time prices updating every few seconds

---

## 🔧 Technical Requirements (TL;DR)

### 1. New Channel
```
Channel name: market_prices
```

### 2. Subscription
```json
{
  "type": "subscribe",
  "channels": ["market_prices"],
  "symbols": ["BTC-USDT", "ETH-USDT", "SHIB-USDT"]
}
```

### 3. Price Update Message
```json
{
  "type": "market_price.update",
  "channel": "market_prices",
  "data": {
    "symbol": "BTC-USDT",
    "price": 45123.50,
    "last_update": "2026-01-24T13:00:00.123Z",
    "source": "kucoin"
  },
  "timestamp": "2026-01-24T13:00:00.123Z"
}
```

### 4. Required Fields (Minimum)
- ✅ `symbol` (string) - Trading pair
- ✅ `price` (number) - Current price
- ✅ `last_update` (ISO 8601) - Timestamp
- ✅ `source` (string) - Exchange name

### 5. Optional Fields (Nice to Have)
- ⚠️ `change_24h_percent` - 24h change
- ⚠️ `volume_24h` - 24h volume
- ⚠️ `bid` / `ask` - Order book prices

---

## ✅ Flutter Status

**Good News**: Flutter side is already 100% ready!

- ✅ WebSocket connection working
- ✅ Subscription management implemented
- ✅ Price display widgets ready
- ✅ UI animations prepared
- ✅ State management configured

**When backend is ready**: We just subscribe to the channel and prices will display automatically. **Zero code changes needed in Flutter.**

---

## 📊 Expected Behavior

1. Flutter subscribes: `subscribe(['market_prices'])`
2. Backend sends initial snapshot with current prices
3. Backend sends updates when prices change (throttled to ~1/second per symbol)
4. Flutter displays prices in real-time with animations

---

## 🧪 How to Test

```bash
# Connect to WebSocket
wscat -c ws://localhost:9090/ws

# Subscribe to prices
> {"type":"subscribe","channels":["market_prices"],"symbols":["BTC-USDT"]}

# Should receive:
< {"type":"market_price.snapshot",...}
< {"type":"market_price.update",...}
```

---

## 📈 Performance Targets

- **Latency**: < 100ms from exchange to Flutter
- **Update Rate**: 1 update per symbol per second (max)
- **Scalability**: Support 1,000+ concurrent connections
- **Reliability**: 99.9% uptime

---

## 🎯 MVP Scope (Phase 1)

**Must Have**:
- ✅ Basic `market_prices` channel
- ✅ Subscribe/unsubscribe
- ✅ Price updates for BTC, ETH, USDT, SHIB
- ✅ Initial price snapshot

**Can Wait for Phase 2**:
- ⚠️ Portfolio mode (auto-subscribe to user's assets)
- ⚠️ 24h statistics
- ⚠️ Multiple exchange sources

---

## 📝 Full Specification

See detailed spec: [`MARKET_PRICES_WEBSOCKET_SPEC.md`](./MARKET_PRICES_WEBSOCKET_SPEC.md)

Includes:
- Complete message format
- Error handling
- Security considerations
- Testing requirements
- Performance benchmarks
- Integration examples

---

## 🤝 Next Steps

1. **Backend Team**: Review this request
2. **Estimate**: Confirm 2-3 day estimate
3. **Questions**: Ask in #backend-dev or #flutter-dev
4. **Implementation**: Follow detailed spec
5. **Testing**: Coordinate with Flutter team
6. **Deploy**: Staging → Production

---

## 📞 Questions?

**Flutter Team**:
- Slack: #flutter-dev
- Email: flutter-team@example.com

**Backend Team**:
- Slack: #backend-dev
- Email: backend-team@example.com

---

## 🎉 Impact

**User Experience**:
- ✅ Live prices updating in real-time
- ✅ Visual feedback on price changes
- ✅ No more "Loading..." text
- ✅ Professional trading app feel

**Technical Benefits**:
- ✅ Reduced HTTP polling
- ✅ Lower server load
- ✅ Better user engagement
- ✅ Foundation for future features

---

**Status**: 🟡 Awaiting Backend Implementation  
**Priority**: Medium  
**Blocking**: No (workaround in place)  
**Nice to Have**: Yes (improves UX significantly)

