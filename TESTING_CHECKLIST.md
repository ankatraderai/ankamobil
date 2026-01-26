# ✅ Portfolio MCP Tools - Testing Checklist

**Date**: January 24, 2026  
**Purpose**: Verify the portfolio advanced features integration works correctly

---

## 🎯 Pre-Testing Setup

### 1. Backend Verification
```bash
# Check backend is running
curl http://localhost:10600/health

# Expected output:
# {
#   "status": "healthy",
#   "tools_count": 98,
#   "uptime": "..."
# }
```

- [ ] Backend responds to health check
- [ ] Tools count is 98 (includes new tools)
- [ ] Status is "healthy"

### 2. Run Test Script
```bash
# Test backend tools directly
dart run test_portfolio_mcp_tools.dart
```

- [ ] All 5 time periods pass (1d, 7d, 30d, 90d, 1y)
- [ ] All 4 strategies pass (equal_weight, market_cap, risk_parity, momentum)
- [ ] No errors in output
- [ ] Data structure validation passes

---

## 📱 Flutter App Testing

### 1. Launch App
```bash
flutter run
```

- [ ] App launches successfully
- [ ] No compilation errors
- [ ] No runtime errors in console

### 2. Navigate to Portfolio
- [ ] Tap Portfolio tab in bottom navigation
- [ ] Portfolio screen loads
- [ ] Total value displays
- [ ] Assets list shows

### 3. Enable Advanced Features
- [ ] Find 📊 Analytics icon in app bar (top-right)
- [ ] Tap the icon
- [ ] Icon changes from outlined to filled
- [ ] Advanced sections appear below

### 4. Test Performance Chart

#### Basic Display
- [ ] Chart widget is visible
- [ ] Title shows "Portfolio Performance"
- [ ] Period selector shows all 5 options
- [ ] Default period is selected (7d)

#### Period Selection
- [ ] Tap "24 Hours" button
  - [ ] Chart updates
  - [ ] Data points change
  - [ ] No errors
  
- [ ] Tap "7 Days" button
  - [ ] Chart updates
  - [ ] Shows 168 data points
  - [ ] Metrics display
  
- [ ] Tap "30 Days" button
  - [ ] Chart updates
  - [ ] Shows 30 data points
  - [ ] Metrics display
  
- [ ] Tap "3 Months" button
  - [ ] Chart updates
  - [ ] Shows 90 data points
  - [ ] Metrics display
  
- [ ] Tap "1 Year" button
  - [ ] Chart updates
  - [ ] Shows 365 data points
  - [ ] Metrics display

#### Metrics Display
- [ ] Total Return shows value and percentage
- [ ] Max Drawdown shows percentage
- [ ] Current Value shows portfolio value
- [ ] Colors are correct (green for profit, red for loss)

#### Chart Rendering
- [ ] Line chart displays
- [ ] Data points are visible
- [ ] Grid lines show
- [ ] No rendering errors
- [ ] Chart is responsive

#### Error Handling
- [ ] No "Using demo data" message (if backend is running)
- [ ] If backend stops, shows "Using demo data" message
- [ ] Falls back to mock data gracefully
- [ ] No crashes

### 5. Test Rebalancing Widget

#### Basic Display
- [ ] Widget is visible
- [ ] Title shows "Portfolio Rebalancing"
- [ ] Strategy selector shows dropdown
- [ ] Default strategy is selected (equal_weight)

#### Strategy Selection
- [ ] Tap dropdown
  - [ ] Shows all 5 strategies
  - [ ] Can select each one
  
- [ ] Select "Equal Weight"
  - [ ] Description updates
  - [ ] Recommendations load
  - [ ] Summary displays
  
- [ ] Select "Market Cap Weighted"
  - [ ] Description updates
  - [ ] Recommendations load
  - [ ] Summary displays
  
- [ ] Select "Risk Parity"
  - [ ] Description updates
  - [ ] Recommendations load
  - [ ] Summary displays
  
- [ ] Select "Momentum Based"
  - [ ] Description updates
  - [ ] Recommendations load
  - [ ] Summary displays

#### Recommendations Display
- [ ] Each recommendation card shows:
  - [ ] Asset symbol
  - [ ] Current allocation percentage
  - [ ] Target allocation percentage
  - [ ] Action (BUY or SELL)
  - [ ] Amount to trade
  - [ ] Reason text
  
- [ ] Colors are correct:
  - [ ] Green for BUY actions
  - [ ] Red for SELL actions
  
- [ ] Progress bars display correctly

#### Summary Display
- [ ] Total buy amount shows
- [ ] Total sell amount shows
- [ ] Net change shows
- [ ] Number of trades shows
- [ ] Rebalance needed status shows

#### Execute Button
- [ ] Button is visible
- [ ] Button is enabled
- [ ] Tap button
  - [ ] Shows "Executing..." state
  - [ ] Success message appears
  - [ ] Recommendations clear
  - [ ] No errors

#### Error Handling
- [ ] No "Using demo data" message (if backend is running)
- [ ] If backend stops, shows "Using demo data" message
- [ ] Falls back to mock data gracefully
- [ ] No crashes

### 6. Real-Time Updates

#### WebSocket Connection
- [ ] "LIVE" badge shows in green (if connected)
- [ ] "OFFLINE" badge shows in orange (if disconnected)
- [ ] Connection status is accurate

#### Data Refresh
- [ ] Tap refresh icon (🔄) in app bar
  - [ ] Portfolio data refreshes
  - [ ] Charts update
  - [ ] Recommendations update
  
- [ ] Pull down to refresh
  - [ ] Refresh indicator shows
  - [ ] Data reloads
  - [ ] Charts update

### 7. Toggle Advanced Features
- [ ] Tap 📊 icon again
  - [ ] Advanced sections hide
  - [ ] Icon changes to outlined
  - [ ] Basic portfolio view shows
  
- [ ] Tap 📊 icon again
  - [ ] Advanced sections show again
  - [ ] Icon changes to filled
  - [ ] Charts are still loaded

---

## 🔍 Data Validation

### Performance Chart Data
- [ ] Timestamps are valid dates
- [ ] Values are reasonable numbers
- [ ] PnL calculations are correct
- [ ] Percentages make sense
- [ ] Metrics are within expected ranges

### Rebalancing Data
- [ ] Allocations add up to 100%
- [ ] Buy/sell amounts are reasonable
- [ ] Actions make sense (buy underweight, sell overweight)
- [ ] Priorities are assigned correctly
- [ ] Summary totals match recommendations

---

## 🐛 Error Scenarios

### 1. Backend Offline
```bash
# Stop backend
sudo systemctl stop trading-mcp-server
```

- [ ] App doesn't crash
- [ ] Shows "Using demo data" message
- [ ] Mock data displays
- [ ] User can still interact with widgets

```bash
# Restart backend
sudo systemctl start trading-mcp-server
```

- [ ] Tap refresh
- [ ] Real data loads
- [ ] "Using demo data" message disappears

### 2. Network Issues
- [ ] Slow network doesn't crash app
- [ ] Loading indicators show
- [ ] Timeout errors are handled gracefully

### 3. Invalid Data
- [ ] Empty portfolio handled
- [ ] Missing fields don't crash app
- [ ] Invalid values show error message

---

## 📊 Performance Testing

### Response Times
- [ ] Performance chart loads in < 2 seconds
- [ ] Rebalancing widget loads in < 2 seconds
- [ ] Period changes respond in < 1 second
- [ ] Strategy changes respond in < 1 second

### Memory Usage
- [ ] No memory leaks when switching periods
- [ ] No memory leaks when switching strategies
- [ ] App remains responsive

### UI Responsiveness
- [ ] Scrolling is smooth
- [ ] Buttons respond immediately
- [ ] No lag when interacting

---

## 🎨 Visual Testing

### Layout
- [ ] All widgets fit on screen
- [ ] No overflow errors
- [ ] Text is readable
- [ ] Icons are visible
- [ ] Colors are correct

### Responsive Design
- [ ] Works on different screen sizes
- [ ] Portrait mode works
- [ ] Landscape mode works (if supported)
- [ ] Text scales appropriately

### Accessibility
- [ ] Text contrast is sufficient
- [ ] Touch targets are large enough
- [ ] Icons have semantic meaning
- [ ] Colors aren't the only indicator

---

## 📝 Console Logs

### Expected Logs
Look for these in the console:

```
✅ Good Logs:
- "MCPService initialized with URL: http://localhost:10600"
- "Loaded X performance data points for 7d"
- "Generated X rebalance recommendations"
- "MCP Tool Call Success"
- "💰 Market price update: BTC-USDT"

❌ Bad Logs (should not appear):
- "Failed to load performance data"
- "Failed to generate rebalance recommendations"
- "MCP Tool Call Failed"
- "JSON parsing error"
- "Null pointer exception"
```

### Log Verification
- [ ] No error logs appear
- [ ] Success logs appear for tool calls
- [ ] Performance data logs show correct counts
- [ ] Recommendation logs show correct counts

---

## ✅ Final Verification

### Functionality
- [ ] All features work as expected
- [ ] No crashes or errors
- [ ] Data is accurate
- [ ] UI is responsive

### User Experience
- [ ] Features are easy to find
- [ ] Interactions are intuitive
- [ ] Loading states are clear
- [ ] Error messages are helpful

### Integration
- [ ] Backend tools work correctly
- [ ] Flutter widgets receive data
- [ ] Data structure matches expectations
- [ ] Error handling works

---

## 📋 Sign-Off

### Testing Completed By
- **Name**: _______________
- **Date**: _______________
- **Time**: _______________

### Results
- [ ] ✅ All tests passed
- [ ] ⚠️ Some issues found (document below)
- [ ] ❌ Major issues found (document below)

### Issues Found
```
Issue 1:
- Description: 
- Severity: 
- Steps to reproduce:

Issue 2:
- Description:
- Severity:
- Steps to reproduce:
```

### Notes
```
Additional observations:


```

---

## 🚀 Next Steps

### If All Tests Pass ✅
1. Mark integration as complete
2. Deploy to staging environment
3. Schedule user acceptance testing
4. Plan production deployment

### If Issues Found ⚠️
1. Document all issues
2. Prioritize by severity
3. Create Jira tickets
4. Assign to appropriate team
5. Retest after fixes

---

## 📞 Support

### Issues During Testing
- **Backend**: #backend-dev on Slack
- **Flutter**: #flutter-dev on Slack
- **Urgent**: Call on-call engineer

### Documentation
- [Integration Status](PORTFOLIO_MCP_TOOLS_INTEGRATION_STATUS.md)
- [How to Use Guide](HOW_TO_USE_PORTFOLIO_FEATURES.md)
- [Complete Summary](INTEGRATION_COMPLETE_SUMMARY.md)

---

**Good luck with testing! 🎉**
