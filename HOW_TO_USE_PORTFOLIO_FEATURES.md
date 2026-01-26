# 📱 How to Use Portfolio Advanced Features

**Quick Guide**: Where to find and how to use the new portfolio features

---

## 🎯 Quick Start

### Step 1: Open Portfolio Screen
- Launch app: `flutter run`
- Tap **Portfolio** tab in bottom navigation

### Step 2: Enable Advanced Features
- Look for the **Analytics icon** (📊) in the top-right of the app bar
- Tap it to toggle advanced analysis view
- The icon will change from outlined to filled when active

### Step 3: Explore Features
Scroll down to see:
1. **Advanced Metrics Card** - Key portfolio metrics
2. **Asset Allocation Chart** - Pie chart of your holdings
3. **📊 Portfolio Performance Chart** ← NEW!
4. **⚖️ Portfolio Rebalancing Widget** ← NEW!

---

## 📊 Portfolio Performance Chart

### What It Shows
- Historical portfolio value over time
- Performance metrics (return, drawdown, volatility)
- Interactive line chart with data points

### How to Use

1. **Select Time Period**:
   - Tap one of the period buttons at the top
   - Options: `24 Hours`, `7 Days`, `30 Days`, `3 Months`, `1 Year`
   - Chart updates automatically

2. **View Metrics**:
   - **Total Return**: Your profit/loss for the period
   - **Max Drawdown**: Largest drop from peak
   - **Current Value**: Current portfolio value

3. **Read the Chart**:
   - Blue line = Portfolio value over time
   - Green shaded area = Profit/loss zone
   - Grid lines = Value reference points

### Example
```
┌─────────────────────────────────────┐
│ 📊 Portfolio Performance            │
│ [24H] [7D] [30D] [90D] [1Y]        │
├─────────────────────────────────────┤
│ Total Return    Max Drawdown        │
│ +$250.50       -1.5%                │
│ +2.5%          7D                   │
├─────────────────────────────────────┤
│                                     │
│     ╱╲    ╱╲                       │
│    ╱  ╲  ╱  ╲  ╱╲                 │
│   ╱    ╲╱    ╲╱  ╲                │
│  ╱                 ╲               │
│ ╱                   ╲              │
│                                     │
└─────────────────────────────────────┘
```

---

## ⚖️ Portfolio Rebalancing Widget

### What It Shows
- Recommendations to balance your portfolio
- Buy/sell suggestions for each asset
- Summary of total trades needed

### How to Use

1. **Select Strategy**:
   - Tap the dropdown at the top
   - Options:
     - **Equal Weight**: 33.33% each asset
     - **Market Cap Weighted**: Based on market size
     - **Risk Parity**: Balanced risk contribution
     - **Momentum Based**: Based on recent performance
     - **Custom Allocation**: Your own targets

2. **Review Recommendations**:
   - Each card shows:
     - Asset symbol (BTC, ETH, etc.)
     - Current allocation percentage
     - Target allocation percentage
     - Action needed (BUY or SELL)
     - Amount to trade

3. **View Summary**:
   - Total buy orders amount
   - Total sell orders amount
   - Net change
   - Number of trades

4. **Execute (Optional)**:
   - Tap "Execute Rebalancing" button
   - Currently simulated (will be real in future)

### Example
```
┌─────────────────────────────────────┐
│ ⚖️  Portfolio Rebalancing           │
│ Strategy: [Equal Weight ▼]         │
├─────────────────────────────────────┤
│ ℹ️ Allocates equal weight to all   │
│    assets in the portfolio          │
├─────────────────────────────────────┤
│ USDT                                │
│ Underweight by 28.3%                │
│ 5% → 33.33%  [████░░░░░░]  BUY     │
│                            $2,833   │
├─────────────────────────────────────┤
│ ETH                                 │
│ Overweight by 16.7%                 │
│ 50% → 33.33% [██████░░░░]  SELL    │
│                            $1,667   │
├─────────────────────────────────────┤
│ Summary                             │
│ Buy Orders:  $2,833                 │
│ Sell Orders: $2,833                 │
│ Net Change:  $0                     │
├─────────────────────────────────────┤
│ [Execute Rebalancing]               │
└─────────────────────────────────────┘
```

---

## 🔄 Real-Time Updates

### WebSocket Integration
Both widgets work with real-time data:

1. **Live Indicator**: Look for "LIVE" badge at top of portfolio screen
   - Green = Connected to real-time updates
   - Orange = Offline mode

2. **Automatic Updates**:
   - Portfolio values update in real-time
   - Charts refresh when data changes
   - Recommendations update with new prices

3. **Manual Refresh**:
   - Tap refresh icon (🔄) in app bar
   - Or pull down to refresh

---

## 📊 Understanding the Data

### Performance Metrics

**Total Return**:
- Your profit or loss for the selected period
- Shown as both dollar amount and percentage
- Green = profit, Red = loss

**Max Drawdown**:
- Largest drop from peak value
- Measures worst-case scenario
- Lower is better (less risk)

**Sharpe Ratio**:
- Risk-adjusted return measure
- Higher is better
- > 1.0 = good, > 2.0 = very good

**Volatility**:
- How much your portfolio value fluctuates
- Shown as percentage
- Lower = more stable

### Rebalancing Strategies

**Equal Weight**:
- Simple: divide equally among all assets
- Example: 3 assets = 33.33% each
- Good for: Beginners, diversification

**Market Cap Weighted**:
- Larger market cap = higher allocation
- Example: BTC 40%, ETH 30%, others 30%
- Good for: Following market trends

**Risk Parity**:
- Equal risk contribution from each asset
- More stable assets get higher allocation
- Good for: Risk management

**Momentum Based**:
- Higher allocation to recent winners
- Based on price performance
- Good for: Trend following

---

## 🎨 Visual Indicators

### Colors
- 🟢 **Green**: Profit, positive change, buy action
- 🔴 **Red**: Loss, negative change, sell action
- 🔵 **Blue**: Neutral, informational
- 🟠 **Orange**: Warning, offline mode
- 🟣 **Purple**: Rebalancing, special actions

### Icons
- 📊 **Analytics**: Toggle advanced features
- 🔄 **Refresh**: Reload data
- 📈 **Trending Up**: Positive performance
- 📉 **Trending Down**: Negative performance
- ⚖️ **Balance**: Rebalancing features
- 🔴 **Live**: Real-time connection status

---

## 💡 Tips & Best Practices

### Performance Chart
1. **Start with 7D**: Good balance of detail and overview
2. **Check 1Y**: See long-term trends
3. **Compare periods**: Look for patterns
4. **Watch drawdown**: Understand your risk exposure

### Rebalancing
1. **Try different strategies**: See what fits your goals
2. **Check regularly**: Market changes affect allocation
3. **Don't over-trade**: Rebalance when significantly off-target
4. **Consider costs**: Trading fees add up

### General
1. **Enable analytics**: Tap 📊 icon to see features
2. **Stay connected**: Keep WebSocket connected for real-time data
3. **Refresh regularly**: Pull down to get latest data
4. **Monitor metrics**: Watch Sharpe ratio and drawdown

---

## 🐛 Common Issues

### "Using demo data" message appears

**Cause**: Backend not connected

**Solution**:
1. Check backend is running: `curl http://localhost:10600/health`
2. Restart backend: `sudo systemctl restart trading-mcp-server`
3. Refresh app: Pull down or tap refresh icon

### Chart shows "Loading..." forever

**Cause**: Network issue or backend error

**Solution**:
1. Check internet connection
2. Check backend logs: `sudo journalctl -u trading-mcp-server -n 50`
3. Restart app: Hot restart with `R` key

### Recommendations don't make sense

**Cause**: Stale data or wrong strategy

**Solution**:
1. Refresh data: Pull down to refresh
2. Try different strategy: Use dropdown to change
3. Check portfolio values are current

### Features not visible

**Cause**: Advanced analysis not enabled

**Solution**:
1. Look for 📊 icon in app bar
2. Tap it to toggle advanced features
3. Scroll down to see widgets

---

## 📱 Screenshots Guide

### Location in App
```
App Launch
    ↓
Bottom Navigation
    ↓
[Portfolio Tab] ← Tap here
    ↓
Portfolio Screen
    ↓
App Bar → [📊] ← Tap this icon
    ↓
Advanced Features Visible
    ↓
Scroll Down
    ↓
[Performance Chart]
    ↓
[Rebalancing Widget]
```

### App Bar Layout
```
┌────────────────────────────────────┐
│ ← Portfolio    [🔴] [📊] [🔄]     │
└────────────────────────────────────┘
     ↑            ↑    ↑    ↑
     |            |    |    └─ Refresh
     |            |    └────── Analytics (toggle)
     |            └─────────── WebSocket status
     └──────────────────────── Back button
```

---

## 🎯 Quick Reference

| Feature | Location | Action |
|---------|----------|--------|
| Enable features | App bar | Tap 📊 icon |
| Change period | Chart top | Tap period button |
| Change strategy | Widget top | Tap dropdown |
| Refresh data | App bar | Tap 🔄 icon |
| Execute rebalance | Widget bottom | Tap button |
| View metrics | Chart middle | Read cards |
| See recommendations | Widget middle | Scroll list |

---

## 📞 Need Help?

### Documentation
- [Integration Status](PORTFOLIO_MCP_TOOLS_INTEGRATION_STATUS.md)
- [Complete Summary](INTEGRATION_COMPLETE_SUMMARY.md)
- [Backend Details](docs/backend-requests/portfolio/MCP_TOOLS_READY.md)

### Testing
- Run test script: `dart run test_portfolio_mcp_tools.dart`
- Check backend: `curl http://localhost:10600/health`
- View logs: `sudo journalctl -u trading-mcp-server -f`

### Support
- Backend team: #backend-dev
- Flutter team: #flutter-dev
- Report issues: Jira PROJECT-XXX

---

**Happy Trading! 🚀**
