# Flutter Backend Integration - Complete Guide

## Overview

This document describes the complete integration between the Flutter mobile app and the Trading MCP (Model Context Protocol) backend. The integration provides access to 96+ MCP tools for advanced trading functionality.

## Architecture

### Components

1. **Models** (`lib/models/`)
   - Data models for all trading entities
   - JSON serialization/deserialization
   - Type-safe data structures

2. **Services** (`lib/services/`)
   - `MCPService`: Main service for MCP tool communication
   - `FundingRateService`: Specialized funding rate operations
   - `PatternRecognitionService`: Technical analysis services

3. **Providers** (`lib/providers/`)
   - Riverpod-based state management
   - Automatic caching and error handling
   - Real-time WebSocket integration

4. **Widgets** (`lib/widgets/`)
   - Reusable UI components
   - Optimized for performance
   - Consistent design patterns

5. **Screens** (`lib/screens/`)
   - Complete feature implementations
   - Integrated with providers and services

## Features

### 1. Advanced Portfolio Metrics

**Screen**: `portfolio_overview_screen.dart`

**Features**:
- Sharpe Ratio, Calmar Ratio, Sortino Ratio
- Value at Risk (VaR) 95% and 99%
- Maximum Drawdown tracking
- Win Rate and Profit Factor
- Period selection (7, 14, 30, 60, 90, 180, 365 days)

**MCP Tools Used**:
- `get_advanced_portfolio_metrics`

**Usage**:
```dart
final metricsAsync = ref.watch(
  advancedMetricsProvider(exchange: 'kucoin', periodDays: 30),
);
```

### 2. Funding Rate Monitoring

**Screen**: `futures_positions_screen.dart`

**Features**:
- Real-time funding rate display
- Funding rate alerts
- WebSocket live updates
- Direction indicators (longs pay shorts / shorts pay longs)
- Next funding time countdown

**MCP Tools Used**:
- `get_funding_rate`
- `create_funding_rate_alert`

**Usage**:
```dart
final fundingRateAsync = ref.watch(
  fundingRateProvider(exchange: 'kucoin', pair: 'BTC-USDT'),
);
```

### 3. Trailing Stop Loss Management

**Screen**: `stop_loss_management_screen.dart`

**Features**:
- Template creation and management
- Apply templates to positions
- Real-time trailing stop status
- Trigger price monitoring
- Peak price tracking

**MCP Tools Used**:
- `create_stop_loss_template`
- `modify_trailing_stop`
- `get_trailing_stop_status`

**Usage**:
```dart
final templatesAsync = ref.watch(trailingStopTemplatesProvider);
final statusAsync = ref.watch(
  trailingStopStatusProvider(orderId: 'order123'),
);
```

### 4. Push Notifications

**Screen**: `notification_settings_screen.dart`

**Features**:
- Configure notification preferences
- Topic subscription management
- Test notifications
- Notification history
- Event tracking

**MCP Tools Used**:
- `configure_notifications`
- `set_notification_preferences`
- `test_notification`
- `subscribe_to_topic`
- `unsubscribe_from_topic`
- `track_notification_received`

### 5. WebSocket Subscription Management

**Screen**: `websocket_subscription_screen.dart`

**Features**:
- View active subscriptions
- Subscribe to market data
- Unsubscribe from channels
- Connection status monitoring
- Resource usage warnings

**MCP Tools Used**:
- `subscribe_market_data`
- `get_active_subscriptions`
- `manage_user_subscriptions`
- `get_websocket_status`

### 6. Enhanced Backtesting

**Screen**: `enhanced_backtesting_screen.dart`

**Features**:
- Walk-forward analysis
- Strategy comparison
- Progress indicators
- Export functionality (JSON/CSV)
- Multiple timeframes

**MCP Tools Used**:
- `walk_forward_analysis`
- `compare_strategies`

### 7. Pattern Recognition

**Screen**: `technical_indicators_screen.dart`

**Features**:
- Automatic pattern detection
- Support/resistance levels
- Trading signals generation
- Pattern completion notifications
- Chart annotations

**MCP Tools Used**:
- `detect_patterns`
- `detect_support_resistance`
- `generate_signals`

### 8. Scalping Tools

**Screen**: `scalping_screen.dart`

**Features**:
- Real-time opportunity analysis (5-second refresh)
- Quick trade execution
- Scalping bot control
- Live performance metrics
- Signal monitoring

**MCP Tools Used**:
- `analyze_scalping_opportunity`
- `execute_scalping_trade`
- `get_scalping_signals`
- `start_scalping_bot`
- `stop_scalping_bot`

## Performance Optimizations

### Caching

All providers implement intelligent caching:
- **Advanced Metrics**: 5-minute TTL
- **Funding Rates**: 2-minute TTL
- **Pattern Detection**: 3-minute TTL

**Usage**:
```dart
final cache = CacheManager<String, MyData>(
  defaultTTL: Duration(minutes: 5),
);
cache.set('key', data);
final cached = cache.get('key');
```

### Error Handling

Automatic error classification and retry logic:
- Network errors: 3 retries with exponential backoff
- Timeout errors: 2-second retry delay
- Rate limit errors: 10-second retry delay

**Usage**:
```dart
final result = await ErrorHandler.withRetry(
  operation: () => fetchData(),
  maxAttempts: 3,
  initialDelay: Duration(seconds: 1),
);
```

### Debouncing

User input debouncing for search and filters:

```dart
final debouncer = Debouncer(delay: Duration(milliseconds: 500));
debouncer.run(() {
  // Perform search
});
```

### Lazy Loading

Efficient list rendering with pagination:

```dart
OptimizedListView<Item>(
  loadPage: (page, pageSize) async {
    return await fetchItems(page, pageSize);
  },
  itemBuilder: (context, item, index) {
    return ItemCard(item: item);
  },
  pageSize: 20,
);
```

## Error Handling

### Error Classification

Errors are automatically classified into types:
- **Network**: Connection issues
- **Authentication**: Auth failures
- **Validation**: Invalid input
- **Server Error**: Backend issues
- **Timeout**: Request timeouts
- **Rate Limit**: Too many requests

### User-Friendly Messages

All errors are translated to user-friendly messages:

```dart
final classified = ErrorHandler.classify(error);
print(classified.userMessage); // "No internet connection. Please check your network."
print(classified.canRetry); // true
print(classified.retryDelay); // Duration(seconds: 3)
```

### Error Display Widgets

Reusable error display components:

```dart
// Full error display
ErrorDisplayWidget(
  error: error,
  onRetry: () => retry(),
  showTechnicalDetails: true,
);

// Compact inline display
CompactErrorDisplay(
  error: error,
  onRetry: () => retry(),
);

// Snackbar
ErrorSnackBar.show(context, error);
```

## Testing

### Unit Tests

Run unit tests:
```bash
flutter test
```

### Widget Tests

Test individual widgets:
```bash
flutter test test/widgets/
```

### Integration Tests

Test complete flows:
```bash
flutter test integration_test/
```

## Configuration

### MCP Service Configuration

Configure the MCP service endpoint in `lib/services/mcp_service.dart`:

```dart
final mcpService = MCPService(
  baseUrl: 'http://your-backend-url',
  apiKey: 'your-api-key',
);
```

### WebSocket Configuration

Configure WebSocket connection in `lib/services/websocket_service.dart`:

```dart
final wsService = WebSocketService(
  url: 'ws://your-backend-url/ws',
);
```

## Best Practices

### 1. Always Use Providers

Don't call services directly. Use providers for automatic caching and error handling:

```dart
// ✅ Good
final data = ref.watch(myDataProvider);

// ❌ Bad
final data = await myService.getData();
```

### 2. Handle Loading and Error States

Always handle all AsyncValue states:

```dart
dataAsync.when(
  data: (data) => DataWidget(data: data),
  loading: () => CircularProgressIndicator(),
  error: (error, stack) => ErrorDisplayWidget(error: error),
);
```

### 3. Use Const Constructors

Optimize widget rebuilds with const constructors:

```dart
const MyWidget(
  title: 'Fixed Title',
  icon: Icons.star,
);
```

### 4. Implement Pull-to-Refresh

Add refresh capability to all data screens:

```dart
RefreshIndicator(
  onRefresh: () async {
    ref.invalidate(myDataProvider);
  },
  child: ListView(...),
);
```

### 5. Show Loading Indicators

Always show loading state for async operations:

```dart
if (isLoading) {
  return const CircularProgressIndicator();
}
```

## Troubleshooting

### Common Issues

**Issue**: "No internet connection" error
**Solution**: Check network connectivity and backend URL configuration

**Issue**: "Authentication failed" error
**Solution**: Verify API key and authentication credentials

**Issue**: "Rate limit exceeded" error
**Solution**: Implement request throttling or wait before retrying

**Issue**: Slow performance
**Solution**: Enable caching and check cache TTL settings

**Issue**: WebSocket disconnects
**Solution**: Implement reconnection logic with exponential backoff

## API Reference

See `docs/API_REFERENCE.md` for complete API documentation.

## Contributing

See `CONTRIBUTING.md` for contribution guidelines.

## License

See `LICENSE` file for license information.
