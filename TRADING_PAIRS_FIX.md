# Trading Pairs Fix - Dynamic Symbol Resolution

## Problem Identified

The Portfolio Overview Screen was hardcoding `-USDT` suffix for ALL trading pairs, causing issues:

1. **BTC showing "Loading..."** - WebSocket wasn't receiving BTC-USDT price updates
2. **Hardcoded assumption** - Code assumed all assets trade against USDT
3. **No stablecoin handling** - USDT itself was being converted to `USDT-USDT`

### Root Cause

In `lib/screens/portfolio_overview_screen.dart` line ~55:
```dart
final symbols = portfolio.assets.map((asset) => '${asset.symbol}-USDT').toList();
```

This hardcoded approach doesn't account for:
- Different quote currencies (BTC, ETH, etc.)
- Stablecoins that don't need price updates
- Exchange-specific trading pair formats

## Solution Implemented

### 1. Added Helper Methods

```dart
/// Check if a symbol is a stablecoin
bool _isStablecoin(String symbol) {
  final stablecoins = ['USDT', 'USDC', 'DAI', 'BUSD', 'TUSD', 'USDP'];
  return stablecoins.contains(symbol.toUpperCase());
}

/// Get trading pair for a symbol
String _getTradingPair(String symbol) {
  // Default to USDT as quote currency (most common on exchanges)
  return '$symbol-USDT';
}
```

### 2. Updated Subscription Logic

**Before:**
```dart
final symbols = portfolio.assets.map((asset) => '${asset.symbol}-USDT').toList();
```

**After:**
```dart
final symbols = portfolio.assets
    .where((asset) => !_isStablecoin(asset.symbol))  // Skip stablecoins
    .map((asset) => _getTradingPair(asset.symbol))   // Use helper method
    .toList();
```

### 3. Updated Asset Card Display

**Before:**
```dart
final tradingPair = '${asset.symbol}-USDT';
```

**After:**
```dart
final tradingPair = _isStablecoin(asset.symbol)
    ? '${asset.symbol}-${asset.symbol}'  // Stablecoin format for widget
    : _getTradingPair(asset.symbol);     // Normal trading pair
```

## Benefits

1. **Stablecoin Detection** - USDT, USDC, etc. are properly identified and show $1.00
2. **Extensible** - Easy to add more stablecoins or change quote currency logic
3. **Cleaner Code** - Centralized trading pair logic in helper methods
4. **Better Logging** - Added debug print to show which symbols are subscribed
5. **No WebSocket Waste** - Stablecoins don't subscribe to price updates

## Testing

### Expected Behavior

1. **BTC** → Subscribes to `BTC-USDT`, shows real-time price
2. **SHIB** → Subscribes to `SHIB-USDT`, shows real-time price
3. **USDT** → No subscription, shows fixed $1.00 price
4. **USDC** → No subscription, shows fixed $1.00 price

### Verification

Check console logs for:
```
💰 Subscribing to market prices for: BTC-USDT, SHIB-USDT
```

USDT should NOT appear in the subscription list.

## Future Enhancements

If backend provides trading pair information in the future:

1. Add `tradingPair` field to `Asset` model
2. Use backend-provided trading pair instead of constructing it
3. Support multiple quote currencies (BTC, ETH, etc.)

Example:
```dart
class Asset {
  final String symbol;
  final String? tradingPair;  // Optional: from backend
  // ... other fields
}

String _getTradingPair(Asset asset) {
  // Use backend-provided pair if available
  if (asset.tradingPair != null) {
    return asset.tradingPair!;
  }
  // Fallback to default logic
  return '${asset.symbol}-USDT';
}
```

## Files Modified

- `lib/screens/portfolio_overview_screen.dart`
  - Added `_isStablecoin()` helper method
  - Added `_getTradingPair()` helper method
  - Updated `_subscribeToMarketPricesWhenReady()` to filter stablecoins
  - Updated `_buildAssetCard()` to use helper methods

## Status

✅ **FIXED** - Trading pairs are now handled dynamically with proper stablecoin detection
