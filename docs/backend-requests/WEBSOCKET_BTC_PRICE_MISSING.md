# WebSocket Market Prices - BTC-USDT Missing

## Problem Report

**Date:** 2026-01-24  
**Severity:** HIGH  
**Component:** WebSocket Market Prices Channel  

## Issue Description

The WebSocket `market_prices` channel is **NOT sending price updates for BTC-USDT**, even though the client is explicitly subscribing to it.

### Current Behavior

When subscribing to market prices with:
```json
{
  "type": "subscribe",
  "channels": ["market_prices"],
  "symbols": ["BTC-USDT", "SHIB-USDT"]
}
```

**Backend Response:**
- ✅ SHIB-USDT: Sending updates correctly
- ❌ BTC-USDT: NO updates received

### Expected Behavior

Backend should send price updates for ALL requested symbols:
- ✅ SHIB-USDT: Price updates
- ✅ BTC-USDT: Price updates

## Diagnostic Evidence

### Test Script Output

```
📤 Sending subscription message:
   {"type":"subscribe","channels":["market_prices"],"symbols":["BTC-USDT","SHIB-USDT"]}

📨 Message #2 received:
   Type: market_price.update
   💰 MARKET PRICE UPDATE:
      Symbol: SHIB-USDT
      Price: $0.000007835
      ✅ SHIB-USDT update received!
   
   Type: market_price.snapshot
   📊 MARKET PRICE SNAPSHOT:
      Symbols count: 1
      - SHIB-USDT: $0.000007835
        ✅ SHIB-USDT in snapshot!
```

**Notice:** Only SHIB-USDT appears in the snapshot. BTC-USDT is completely missing.

### Impact on Frontend

In the Flutter app:
- BTC shows "Loading..." (no price data)
- SHIB shows correct real-time price
- USDT shows $1.00 (stablecoin, correct)

## Root Cause Analysis

Possible causes on backend:

1. **Market data source issue**
   - Backend may not be fetching BTC-USDT from exchange API
   - API key permissions may not include BTC-USDT
   - Exchange may not have BTC-USDT pair (unlikely for major exchanges)

2. **Filtering logic**
   - Backend may be filtering out certain symbols
   - Whitelist/blacklist configuration issue
   - Symbol validation rejecting BTC-USDT

3. **Data availability**
   - Backend may only have SHIB-USDT in its cache/database
   - Market data service may not be initialized for BTC-USDT
   - Exchange connection may be limited to specific pairs

4. **Subscription handling**
   - Backend may be ignoring the `symbols` parameter
   - Backend may be sending only portfolio holdings (user has SHIB but not BTC?)
   - Subscription logic may have a bug

## Required Backend Investigation

Please check:

1. **Exchange API Connection**
   ```python
   # Check if BTC-USDT is being fetched from exchange
   symbols = exchange.fetch_tickers(['BTC-USDT', 'SHIB-USDT'])
   print(symbols)  # Should show both
   ```

2. **Market Data Cache**
   ```python
   # Check what symbols are in the market data cache
   cached_symbols = market_data_service.get_available_symbols()
   print('BTC-USDT' in cached_symbols)  # Should be True
   ```

3. **WebSocket Subscription Handler**
   ```python
   # Check if symbols parameter is being processed
   def handle_market_prices_subscription(symbols):
       print(f"Requested symbols: {symbols}")
       # Should print: ['BTC-USDT', 'SHIB-USDT']
       
       available_data = get_market_data(symbols)
       print(f"Available data: {list(available_data.keys())}")
       # Should include both symbols
   ```

4. **Portfolio Holdings Check**
   ```python
   # Check if backend is only sending prices for held assets
   portfolio = get_portfolio()
   print(f"Holdings: {list(portfolio.holdings.keys())}")
   # If this only shows SHIB, that might be the issue
   ```

## Expected Backend Behavior

### On Subscription

When client sends:
```json
{
  "type": "subscribe",
  "channels": ["market_prices"],
  "symbols": ["BTC-USDT", "SHIB-USDT"]
}
```

Backend should:
1. Validate both symbols exist on exchange
2. Fetch current prices for both symbols
3. Send snapshot with BOTH symbols:
```json
{
  "type": "market_price.snapshot",
  "payload": {
    "symbols": [
      {
        "symbol": "BTC-USDT",
        "price": 95234.50,
        "change_24h": 1234.56,
        "change_24h_percent": 1.31,
        "volume_24h": 12345678.90,
        "source": "kucoin",
        "timestamp": "2026-01-24T18:33:49Z"
      },
      {
        "symbol": "SHIB-USDT",
        "price": 0.000007835,
        "change_24h": -0.000000123,
        "change_24h_percent": -1.54,
        "volume_24h": 987654.32,
        "source": "kucoin",
        "timestamp": "2026-01-24T18:33:49Z"
      }
    ]
  }
}
```

4. Continue sending updates for BOTH symbols periodically

### On Price Update

Send individual updates for each symbol:
```json
{
  "type": "market_price.update",
  "payload": {
    "symbol": "BTC-USDT",
    "price": 95250.00,
    "change_24h": 1250.00,
    "change_24h_percent": 1.33,
    "timestamp": "2026-01-24T18:34:00Z"
  }
}
```

## Temporary Workaround

None available on frontend. This must be fixed on backend.

## Testing After Fix

Run this command to verify:
```bash
dart run test_websocket_market_prices.dart
```

Expected output:
```
✅ BTC-USDT updates are being received correctly
✅ SHIB-USDT updates are being received correctly
```

## Priority

**HIGH** - This affects the main Portfolio screen where users expect to see real-time prices for all their assets.

## Files for Reference

- Test script: `test_websocket_market_prices.dart`
- Frontend implementation: `lib/providers/market_price_provider.dart`
- WebSocket service: `lib/services/websocket_service.dart`

---

**Please investigate and fix the backend to send BTC-USDT price updates.**
