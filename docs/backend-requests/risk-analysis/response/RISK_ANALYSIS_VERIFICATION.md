# 🧪 Risk Analysis Tools - Verification Guide

Quick verification guide for Flutter team to test the updated risk analysis tools.

---

## ✅ Quick Health Check

```bash
curl http://localhost:10600/health | jq '.'
```

**Expected**:
```json
{
  "status": "ok",
  "tools_count": 98,
  "gct_connected": true
}
```

---

## 🔍 Test Tool 1: get_portfolio_risk_metrics

### Request

```bash
curl -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "tools/call",
    "params": {
      "name": "get_portfolio_risk_metrics",
      "arguments": {"exchange": "kucoin"}
    },
    "id": 1
  }' | jq '.result'
```

### Expected Fields

```json
{
  "success": true,
  "risk_level": "high",           // ✓ string: "low", "medium", "high"
  "risk_score": 70.37,            // ✓ float: 0-100
  "total_exposure": 270699.61,    // ✓ float: > 0
  "max_drawdown": 3.7,            // ✓ float: >= 0
  "var_95": 0.04,                 // ✓ float: >= 0
  "leverage_ratio": 1.0,          // ✓ float: >= 1.0
  "margin_utilization": 0.0,      // ✓ float: 0-100
  "concentration_risk": 0.999,    // ✓ float: 0-1
  "diversification": 0.0001,      // ✓ float: 0-1
  "number_of_assets": 3           // ✓ int: >= 0
}
```

### Validation Checklist

- [ ] Response has `success: true`
- [ ] `risk_level` is one of: "low", "medium", "high"
- [ ] `risk_score` is between 0-100
- [ ] `total_exposure` is a positive number
- [ ] `max_drawdown` is >= 0
- [ ] `var_95` is >= 0
- [ ] `leverage_ratio` is >= 1.0
- [ ] `margin_utilization` is between 0-100
- [ ] All fields are present (no missing fields)
- [ ] No fields are null, NaN, or Infinity

---

## 🔍 Test Tool 2: get_exposure

### Request

```bash
curl -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "tools/call",
    "params": {
      "name": "get_exposure",
      "arguments": {}
    },
    "id": 1
  }' | jq '.result'
```

### Expected Structure

```json
{
  "success": true,
  "exposures": [                  // ✓ array (not object!)
    {
      "asset": "SHIB",            // ✓ string
      "value": 270693.9586,       // ✓ float
      "percentage": 100.0         // ✓ float: 0-100
    },
    {
      "asset": "USDT",
      "value": 5.6517522,
      "percentage": 0.0
    }
  ],
  "total_exposure": 270699.61,    // ✓ float
  "timestamp": "2026-01-24T..."   // ✓ ISO 8601 string
}
```

### Validation Checklist

- [ ] Response has `success: true`
- [ ] `exposures` is an array (not an object)
- [ ] Each exposure has `asset`, `value`, `percentage`
- [ ] Array is sorted by `value` descending (highest first)
- [ ] Percentages sum to approximately 100%
- [ ] `total_exposure` equals sum of all values
- [ ] `timestamp` is a valid ISO 8601 string
- [ ] No null, NaN, or Infinity values

---

## 🧮 Validation Script

Run the automated test script:

```bash
cd /home/wsi/developer/project/rantipay/services/trading-mcp
./test-risk-tools-simple.sh
```

**Expected Output**:
```
==========================================
Risk Analysis Tools - Simple Test
==========================================

Test 1: get_portfolio_risk_metrics
-----------------------------------
✓ risk_level: high
✓ risk_score: 70.37 (should be 0-100)
✓ total_exposure: 270699.61
✓ max_drawdown: 3.7
✓ var_95: 0.04
✓ leverage_ratio: 1
✓ margin_utilization: 0

Test 2: get_exposure
-----------------------------------
✓ exposures type: "array" (should be 'array')
✓ Number of exposures: 3
✓ First exposure:
  - asset: SHIB
  - value: 270693.9586
  - percentage: 100%

==========================================
✓ ALL TESTS COMPLETED SUCCESSFULLY
==========================================
```

---

## 🐛 Troubleshooting

### Issue: Connection Refused

```bash
# Check if server is running
sudo systemctl status trading-mcp-server

# If not running, start it
sudo systemctl start trading-mcp-server

# Check logs
sudo journalctl -u trading-mcp-server -n 50
```

### Issue: Wrong Response Structure

```bash
# Verify server version
curl http://localhost:10600/health | jq '.tools_count'
# Should return: 98

# Check which binary is running
ps aux | grep trading-mcp-server
# Should show: /home/wsi/.../trading-mcp-server
```

### Issue: Missing Fields

```bash
# Test specific tool
curl -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"tools/call","params":{"name":"get_portfolio_risk_metrics","arguments":{"exchange":"kucoin"}},"id":1}' \
  | jq '.result | keys'

# Should include: risk_score, max_drawdown, var_95, leverage_ratio, margin_utilization
```

---

## 📊 Example Responses

### Balanced Portfolio (Low Risk)

```json
{
  "risk_level": "low",
  "risk_score": 25.3,
  "total_exposure": 10000.00,
  "max_drawdown": 5.2,
  "var_95": 250.00,
  "exposures": [
    {"asset": "BTC", "value": 3500.00, "percentage": 35.0},
    {"asset": "ETH", "value": 3000.00, "percentage": 30.0},
    {"asset": "USDT", "value": 2000.00, "percentage": 20.0}
  ]
}
```

### Concentrated Portfolio (High Risk)

```json
{
  "risk_level": "high",
  "risk_score": 85.7,
  "total_exposure": 270699.61,
  "max_drawdown": 25.8,
  "var_95": 13534.98,
  "exposures": [
    {"asset": "SHIB", "value": 270693.96, "percentage": 99.99},
    {"asset": "USDT", "value": 5.65, "percentage": 0.002}
  ]
}
```

### Empty Portfolio

```json
{
  "risk_level": "low",
  "risk_score": 0.0,
  "total_exposure": 0.0,
  "max_drawdown": 0.0,
  "var_95": 0.0,
  "exposures": []
}
```

---

## ✅ Integration Checklist

Before integrating into Flutter app:

- [ ] Health check passes
- [ ] Both tools return correct structure
- [ ] All required fields present
- [ ] No null/NaN/Infinity values
- [ ] Percentages sum to ~100%
- [ ] Array is sorted correctly
- [ ] Empty portfolio handled gracefully
- [ ] Response time < 500ms
- [ ] No errors in server logs

---

## 📞 Support

If any tests fail or you encounter issues:

1. **Check server status**: `sudo systemctl status trading-mcp-server`
2. **View logs**: `sudo journalctl -u trading-mcp-server -n 100`
3. **Contact backend team**: Slack #backend-dev
4. **Documentation**: `docs/flutter/RISK_ANALYSIS_TOOLS_READY.md`

---

**Last Updated**: January 24, 2026  
**Server Version**: 98 tools  
**Status**: ✅ Production Ready
