# Futures Calculator Tools - Ready for Flutter Integration

**Status**: ✅ COMPLETE AND TESTED  
**Date**: 2026-01-24  
**MCP Server**: http://localhost:10600  
**API Gateway**: http://localhost:9090  

## Overview

Three futures calculator MCP tools have been implemented and are ready for Flutter integration:

1. **calculate_position_size** (Enhanced) - Calculate optimal position size with leverage support
2. **calculate_liquidation_price** - Calculate liquidation prices for futures positions
3. **calculate_funding_costs** - Calculate funding rate costs and projections

All tools have been tested and are working correctly.

---

## 1. Calculate Position Size (Enhanced)

**Tool Name**: `calculate_position_size`

### Description
Calculate optimal position size based on account balance, risk percentage, stop loss, and leverage. Now includes margin calculations, recommendations for different risk profiles, and warnings.

### Input Parameters

```json
{
  "account_balance": 10000,      // Required: Account balance in USD
  "risk_percent": 1,              // Required: Risk percentage (e.g., 1 for 1%)
  "entry_price": 50000,           // Required: Entry price
  "stop_loss": 49000,             // Required: Stop loss price
  "leverage": 10,                 // Optional: Leverage (1-125x, default: 1)
  "exchange": "kucoin",           // Optional: Exchange name
  "pair": "BTC-USDT"              // Optional: Trading pair
}
```

### Response Format

```json
{
  "position_size": 0.4,
  "position_value_usd": 20000,
  "risk_amount_usd": 200,
  "risk_percent": 2,
  "price_risk": 500,
  "leverage": 10,
  "margin_required": 2000,
  "recommendations": {
    "conservative": {
      "position_size": 0.2,
      "risk_percent": 1,
      "leverage": 2,
      "margin_required": 5000
    },
    "moderate": {
      "position_size": 0.3,
      "risk_percent": 1.5,
      "leverage": 5,
      "margin_required": 3000
    },
    "aggressive": {
      "position_size": 0.4,
      "risk_percent": 2,
      "leverage": 10,
      "margin_required": 2000
    }
  },
  "warnings": [
    "High leverage (>10x) significantly increases liquidation risk"
  ],
  "exchange": "kucoin",
  "pair": "BTC-USDT"
}
```

### Example Usage

```bash
curl -X POST "http://localhost:9090/mcp/tools/call" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "calculate_position_size",
    "arguments": {
      "account_balance": 10000,
      "risk_percent": 2,
      "entry_price": 50000,
      "stop_loss": 49500,
      "leverage": 10,
      "exchange": "kucoin",
      "pair": "BTC-USDT"
    }
  }'
```

---

## 2. Calculate Liquidation Price

**Tool Name**: `calculate_liquidation_price`

### Description
Calculate liquidation price for futures positions with different leverage scenarios, margin adjustments, and risk warnings.

### Input Parameters

```json
{
  "entry_price": 50000,           // Required: Entry price
  "position_size": 0.1,           // Required: Position size in base currency
  "leverage": 10,                 // Required: Leverage (1-125x)
  "side": "long",                 // Required: "long" or "short"
  "margin_mode": "isolated",      // Optional: "isolated" or "cross" (default: isolated)
  "initial_margin": 5000,         // Optional: Initial margin amount
  "maintenance_margin_rate": 0.005, // Optional: Maintenance margin rate (default: 0.5%)
  "exchange": "kucoin",           // Optional: Exchange name
  "pair": "BTC-USDT"              // Optional: Trading pair
}
```

### Response Format

```json
{
  "liquidation_price": 45250,
  "distance_to_liquidation": 4750,
  "distance_percentage": 9.5,
  "bankruptcy_price": 45000,
  "margin_ratio": 0.1,
  "scenarios": {
    "leverage_5x": {
      "leverage": 5,
      "liquidation_price": 40250,
      "distance_percentage": 19.5
    },
    "leverage_10x": {
      "leverage": 10,
      "liquidation_price": 45250,
      "distance_percentage": 9.5
    },
    "leverage_20x": {
      "leverage": 20,
      "liquidation_price": 47750,
      "distance_percentage": 4.5
    }
  },
  "margin_adjustments": {
    "add_1000_usd": {
      "new_liquidation_price": 33583.33,
      "new_distance_percentage": 32.83,
      "new_leverage": 3
    },
    "add_5000_usd": {
      "new_liquidation_price": 250,
      "new_distance_percentage": 99.5,
      "new_leverage": 1
    }
  },
  "risk_level": "high",
  "warnings": [
    "HIGH RISK: Liquidation price is within 10% of entry price",
    "Consider adding margin or reducing leverage"
  ],
  "margin_mode": "isolated",
  "leverage": 10,
  "side": "long"
}
```

### Risk Levels

- **critical**: Distance < 5% (immediate danger)
- **high**: Distance < 10% (dangerous)
- **moderate**: Distance < 20% (caution needed)
- **low**: Distance >= 20% (safe)

### Example Usage

```bash
curl -X POST "http://localhost:9090/mcp/tools/call" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "calculate_liquidation_price",
    "arguments": {
      "entry_price": 50000,
      "position_size": 0.1,
      "leverage": 10,
      "side": "long",
      "margin_mode": "isolated"
    }
  }'
```

---

## 3. Calculate Funding Costs

**Tool Name**: `calculate_funding_costs`

### Description
Calculate funding rate costs, projections, historical analysis, and arbitrage opportunities across exchanges.

### Input Parameters

```json
{
  "exchange": "kucoin",           // Required: Exchange name
  "pair": "BTC-USDT",             // Required: Trading pair
  "position_size": 0.5,           // Required: Position size in base currency
  "position_value_usd": 25000,    // Required: Position value in USD
  "side": "long",                 // Required: "long" or "short"
  "holding_periods": {            // Optional: Custom holding periods
    "hours": 24,
    "days": 7,
    "weeks": 4
  }
}
```

### Response Format

```json
{
  "current_funding_rate": 0.0001,
  "current_funding_rate_percentage": 0.01,
  "next_funding_time": "2026-01-25T08:00:00Z",
  "time_until_next_funding": "3h 25m",
  "single_period_cost": {
    "amount_usd": 2.5,
    "is_cost": true,
    "description": "You will PAY $2.50 in 3h 25m"
  },
  "projections": {
    "daily": {
      "periods": 3,
      "total_cost_usd": 7.5,
      "average_rate": 0.0001,
      "is_cost": true
    },
    "weekly": {
      "periods": 21,
      "total_cost_usd": 52.5,
      "average_rate": 0.0001,
      "is_cost": true
    },
    "monthly": {
      "periods": 90,
      "total_cost_usd": 225,
      "average_rate": 0.0001,
      "is_cost": true
    }
  },
  "historical_analysis": {
    "last_24h": {
      "average_rate": 0.00008,
      "min_rate": 0.00005,
      "max_rate": 0.00015,
      "volatility": "low"
    },
    "last_7d": {
      "average_rate": 0.0001,
      "min_rate": -0.00002,
      "max_rate": 0.0003,
      "volatility": "moderate"
    }
  },
  "comparison": {
    "kucoin": {
      "current_rate": 0.0001,
      "cost_per_day": 7.5,
      "is_available": true
    },
    "binance": {
      "current_rate": 0.00012,
      "cost_per_day": 9,
      "is_available": true
    },
    "bybit": {
      "current_rate": 0.00009,
      "cost_per_day": 6.75,
      "is_available": true
    }
  },
  "arbitrage_opportunities": [],
  "recommendations": [
    "Current funding rate is positive - LONG positions pay funding"
  ],
  "risk_level": "low",
  "warnings": [
    "You are paying funding - consider timing of position"
  ],
  "position_value_usd": 25000,
  "side": "long"
}
```

### Funding Rate Interpretation

- **Positive rate + Long position**: You PAY funding
- **Positive rate + Short position**: You RECEIVE funding
- **Negative rate + Long position**: You RECEIVE funding
- **Negative rate + Short position**: You PAY funding

### Example Usage

```bash
curl -X POST "http://localhost:9090/mcp/tools/call" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "calculate_funding_costs",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT",
      "position_size": 0.5,
      "position_value_usd": 25000,
      "side": "long"
    }
  }'
```

---

## Integration Notes

### API Gateway Endpoint

All tools are accessible through the unified API Gateway:

```
POST http://localhost:9090/mcp/tools/call
Content-Type: application/json

{
  "name": "tool_name",
  "arguments": { ... }
}
```

### Error Handling

All tools return standard MCP error format:

```json
{
  "jsonrpc": "2.0",
  "error": {
    "code": -32602,
    "message": "Invalid params",
    "data": "Detailed error description"
  },
  "id": 1
}
```

### Common Error Codes

- `-32602`: Invalid parameters
- `-32603`: Internal error
- `-32600`: Invalid request

### Best Practices

1. **Position Size Calculator**:
   - Always validate leverage is within exchange limits
   - Show warnings prominently in UI
   - Display all three risk profiles (conservative/moderate/aggressive)
   - Highlight margin_required for user awareness

2. **Liquidation Price Calculator**:
   - Display risk_level with color coding (critical=red, high=orange, moderate=yellow, low=green)
   - Show distance_percentage prominently
   - Display scenarios to help users understand leverage impact
   - Show margin_adjustments to educate users on risk reduction

3. **Funding Costs Calculator**:
   - Clearly indicate if user is paying or receiving funding
   - Show projections for different time periods
   - Display exchange comparison to help users choose best exchange
   - Highlight arbitrage opportunities when available

---

## Testing

All tools have been tested with 10 test cases covering:
- Basic calculations
- Leverage scenarios (1x to 125x)
- Long and short positions
- Different margin modes
- Edge cases and warnings
- Multi-exchange comparisons

**Test Results**: ✅ 10/10 PASSED

Test script available at: `test-futures-calculators.sh`

---

## Support

For issues or questions:
- Check server logs: `sudo journalctl -u trading-mcp-server -f`
- Verify server status: `sudo systemctl status trading-mcp-server`
- Test tools directly: `./test-futures-calculators.sh`

---

## Changelog

### 2026-01-24 - Initial Release
- ✅ Enhanced calculate_position_size with leverage, margin, recommendations, and warnings
- ✅ Implemented calculate_liquidation_price with scenarios and margin adjustments
- ✅ Implemented calculate_funding_costs with projections and exchange comparison
- ✅ All tools tested and verified
- ✅ Documentation complete
