# 🔧 Missing MCP Tools - Backend Implementation Request

**Date**: January 24, 2026  
**Priority**: Medium  
**Estimated Implementation Time**: 4-6 hours  
**Status**: ⏳ Pending Backend Implementation

---

## 📋 Summary

Flutter app is calling two MCP tools that don't exist yet in the backend:

1. ❌ `get_portfolio_history` - For portfolio performance chart
2. ❌ `get_rebalance_recommendations` - For portfolio rebalancing suggestions

Both widgets are currently using **mock data** and showing "Using demo data" / "Backend connection unavailable" messages.

---

## 🎯 Tool 1: get_portfolio_history

### Purpose
Provides historical portfolio value data for performance charts and analysis.

### Tool Name
```
get_portfolio_history
```

### Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `period` | string | No | `"7d"` | Time period for history |
| `include_metrics` | boolean | No | `true` | Include performance metrics |
| `exchange` | string | No | `null` | Filter by exchange |

### Valid Period Values
- `"1d"` - Last 24 hours
- `"7d"` - Last 7 days
- `"30d"` - Last 30 days
- `"90d"` - Last 90 days (3 months)
- `"1y"` - Last year

### Response Format

```json
{
  "history": [
    {
      "timestamp": "2026-01-24T10:00:00Z",
      "total_value": 10250.50,
      "pnl": 250.50,
      "pnl_percent": 2.5,
      "assets": {
        "BTC": 5000.00,
        "ETH": 3000.00,
        "USDT": 2250.50
      }
    },
    {
      "timestamp": "2026-01-24T11:00:00Z",
      "total_value": 10300.75,
      "pnl": 300.75,
      "pnl_percent": 3.0,
      "assets": {
        "BTC": 5050.00,
        "ETH": 3000.00,
        "USDT": 2250.75
      }
    }
  ],
  "metrics": {
    "total_return": 300.75,
    "total_return_percent": 3.0,
    "max_drawdown": -1.5,
    "max_drawdown_percent": -0.15,
    "volatility": 2.3,
    "sharpe_ratio": 1.5,
    "best_day": {
      "date": "2026-01-23",
      "return": 150.25,
      "return_percent": 1.5
    },
    "worst_day": {
      "date": "2026-01-22",
      "return": -50.00,
      "return_percent": -0.5
    }
  },
  "period": "7d",
  "data_points": 168,
  "success": true
}
```

### Data Requirements

#### Minimum Data Points
- `1d`: 24 data points (hourly)
- `7d`: 168 data points (hourly) or 7 (daily)
- `30d`: 30 data points (daily)
- `90d`: 90 data points (daily)
- `1y`: 365 data points (daily) or 52 (weekly)

#### Calculation Logic
1. **total_value**: Sum of all asset values at that timestamp
2. **pnl**: total_value - initial_value (first data point)
3. **pnl_percent**: (pnl / initial_value) * 100
4. **assets**: Individual asset values at that timestamp

#### Metrics Calculation
- **total_return**: Final value - Initial value
- **max_drawdown**: Largest peak-to-trough decline
- **volatility**: Standard deviation of returns
- **sharpe_ratio**: (Average return - Risk-free rate) / Volatility

### Implementation Notes

1. **Data Storage**:
   - Store portfolio snapshots periodically (hourly/daily)
   - Or calculate from trade history + current holdings

2. **Performance**:
   - Cache results for 5-10 minutes
   - Pre-calculate daily snapshots

3. **Missing Data**:
   - If no historical data exists, return empty array
   - Include `"message": "No historical data available"` in response

### Example Request

```json
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "get_portfolio_history",
    "arguments": {
      "period": "7d",
      "include_metrics": true
    }
  },
  "id": 1
}
```

### Example Response (No Data)

```json
{
  "jsonrpc": "2.0",
  "result": {
    "history": [],
    "metrics": null,
    "period": "7d",
    "data_points": 0,
    "message": "No historical data available - portfolio tracking started recently",
    "success": true
  },
  "id": 1
}
```

---

## 🎯 Tool 2: get_rebalance_recommendations

### Purpose
Generates portfolio rebalancing recommendations based on selected strategy.

### Tool Name
```
get_rebalance_recommendations
```

### Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `strategy` | string | Yes | - | Rebalancing strategy |
| `current_portfolio` | object | Yes | - | Current portfolio state |
| `risk_tolerance` | string | No | `"moderate"` | Risk tolerance level |
| `min_trade_amount` | number | No | `10.0` | Minimum trade amount USD |

### Valid Strategy Values
- `"equal_weight"` - Equal allocation to all assets
- `"market_cap"` - Weight by market capitalization
- `"risk_parity"` - Equal risk contribution
- `"momentum"` - Weight by recent performance
- `"custom"` - User-defined targets

### Valid Risk Tolerance Values
- `"conservative"` - Lower volatility, more stable assets
- `"moderate"` - Balanced approach
- `"aggressive"` - Higher risk, higher potential return

### Current Portfolio Format

```json
{
  "id": "portfolio-123",
  "total_value": 10000.00,
  "assets": [
    {
      "symbol": "BTC",
      "quantity": 0.1,
      "current_price": 45000.00,
      "value": 4500.00,
      "allocation": 45.0
    },
    {
      "symbol": "ETH",
      "quantity": 2.0,
      "current_price": 2500.00,
      "value": 5000.00,
      "allocation": 50.0
    },
    {
      "symbol": "USDT",
      "quantity": 500.00,
      "current_price": 1.00,
      "value": 500.00,
      "allocation": 5.0
    }
  ]
}
```

### Response Format

```json
{
  "recommendations": [
    {
      "symbol": "BTC",
      "current_allocation": 45.0,
      "target_allocation": 33.33,
      "difference": -11.67,
      "action": "sell",
      "amount": 1167.00,
      "quantity": 0.026,
      "reason": "Overweight by 11.7%",
      "priority": "high",
      "estimated_cost": 2.50
    },
    {
      "symbol": "ETH",
      "current_allocation": 50.0,
      "target_allocation": 33.33,
      "difference": -16.67,
      "action": "sell",
      "amount": 1667.00,
      "quantity": 0.667,
      "reason": "Overweight by 16.7%",
      "priority": "high",
      "estimated_cost": 3.50
    },
    {
      "symbol": "USDT",
      "current_allocation": 5.0,
      "target_allocation": 33.33,
      "difference": 28.33,
      "action": "buy",
      "amount": 2833.00,
      "quantity": 2833.00,
      "reason": "Underweight by 28.3%",
      "priority": "high",
      "estimated_cost": 0.50
    }
  ],
  "summary": {
    "total_buy_amount": 2833.00,
    "total_sell_amount": 2834.00,
    "net_change": 1.00,
    "estimated_total_cost": 6.50,
    "number_of_trades": 3,
    "rebalance_needed": true
  },
  "strategy": "equal_weight",
  "risk_tolerance": "moderate",
  "success": true
}
```

### Strategy Implementation

#### 1. Equal Weight
```
target_allocation = 100% / number_of_assets
```

#### 2. Market Cap Weighted
```
target_allocation = (asset_market_cap / total_market_cap) * 100%
```
- Fetch market caps from exchange API
- Larger market cap = higher allocation

#### 3. Risk Parity
```
target_allocation = (1 / asset_volatility) / sum(1 / all_volatilities) * 100%
```
- Calculate volatility from price history
- Lower volatility = higher allocation

#### 4. Momentum
```
target_allocation = (asset_return / sum(all_returns)) * 100%
```
- Calculate returns over last 30 days
- Higher momentum = higher allocation

#### 5. Custom
- Use user-defined target allocations
- Stored in user preferences

### Action Determination

```python
difference = target_allocation - current_allocation

if abs(difference) < 1.0:
    action = "hold"
elif difference > 0:
    action = "buy"
else:
    action = "sell"
```

### Priority Calculation

```python
if abs(difference) > 10.0:
    priority = "high"
elif abs(difference) > 5.0:
    priority = "medium"
else:
    priority = "low"
```

### Implementation Notes

1. **Minimum Trade Amount**:
   - Skip recommendations below `min_trade_amount`
   - Prevents dust trades

2. **Trading Fees**:
   - Include estimated trading costs
   - Use exchange fee structure

3. **Market Conditions**:
   - Consider current liquidity
   - Avoid recommendations during high volatility

4. **Risk Tolerance Impact**:
   - Conservative: Favor stablecoins, lower volatility
   - Moderate: Balanced allocation
   - Aggressive: Favor high-growth assets

### Example Request

```json
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "get_rebalance_recommendations",
    "arguments": {
      "strategy": "equal_weight",
      "current_portfolio": {
        "id": "portfolio-123",
        "total_value": 10000.00,
        "assets": [...]
      },
      "risk_tolerance": "moderate",
      "min_trade_amount": 10.0
    }
  },
  "id": 2
}
```

### Example Response (No Rebalancing Needed)

```json
{
  "jsonrpc": "2.0",
  "result": {
    "recommendations": [],
    "summary": {
      "total_buy_amount": 0,
      "total_sell_amount": 0,
      "net_change": 0,
      "estimated_total_cost": 0,
      "number_of_trades": 0,
      "rebalance_needed": false
    },
    "message": "Portfolio is well balanced - no rebalancing needed",
    "strategy": "equal_weight",
    "risk_tolerance": "moderate",
    "success": true
  },
  "id": 2
}
```

---

## 🧪 Testing

### Test Cases for get_portfolio_history

1. **No Historical Data**
   - New portfolio with no history
   - Should return empty array with message

2. **1 Day Period**
   - Should return hourly data points
   - Verify metrics calculation

3. **7 Day Period**
   - Should return daily or hourly data
   - Verify max drawdown calculation

4. **Invalid Period**
   - Should return error or default to 7d

### Test Cases for get_rebalance_recommendations

1. **Equal Weight Strategy**
   - 3 assets with unequal allocation
   - Should recommend equal 33.33% each

2. **Well Balanced Portfolio**
   - Assets already at target allocation
   - Should return empty recommendations

3. **Single Asset Portfolio**
   - Only one asset
   - Should recommend diversification

4. **Below Minimum Trade Amount**
   - Small differences < min_trade_amount
   - Should skip recommendations

---

## 📊 Priority & Timeline

### Priority: Medium
- Widgets currently work with mock data
- Not blocking core functionality
- Improves user experience significantly

### Estimated Timeline
- **get_portfolio_history**: 2-3 hours
  - Data model design: 30 min
  - Implementation: 1-2 hours
  - Testing: 30 min

- **get_rebalance_recommendations**: 2-3 hours
  - Strategy algorithms: 1 hour
  - Implementation: 1 hour
  - Testing: 1 hour

**Total**: 4-6 hours

### Dependencies
- Portfolio data storage
- Historical price data
- Market cap data (for market_cap strategy)
- Volatility calculations (for risk_parity strategy)

---

## 🚀 Flutter Integration Status

### Current State
- ✅ Widgets implemented and working with mock data
- ✅ Error handling in place
- ✅ UI shows "Using demo data" message
- ✅ Graceful degradation

### After Backend Implementation
- Flutter code requires **NO CHANGES**
- Widgets will automatically use real data
- Mock data fallback remains for errors
- "Demo data" message will disappear

---

## 📝 Additional Notes

### Data Persistence
Consider storing:
- Daily portfolio snapshots for history
- User rebalancing preferences
- Historical rebalancing actions

### Future Enhancements
- Automated rebalancing execution
- Scheduled rebalancing (weekly/monthly)
- Backtesting rebalancing strategies
- Custom strategy builder
- Rebalancing alerts/notifications

---

## 📞 Questions?

If you need clarification on:
- Response format
- Calculation methods
- Strategy implementation
- Test cases

Contact Flutter team or create an issue with tag `mcp-tools`.

---

**Document**: Missing MCP Tools Specification  
**Version**: 1.0  
**Date**: January 24, 2026  
**For**: Backend Team  
**From**: Flutter Team
