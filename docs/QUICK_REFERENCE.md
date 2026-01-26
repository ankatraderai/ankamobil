# Quick Reference Guide

## Common Tasks

### Fetch Advanced Metrics

```dart
// Watch metrics with auto-refresh
final metricsAsync = ref.watch(
  advancedMetricsProvider(
    exchange: 'kucoin',
    periodDays: 30,
  ),
);

// Change period
ref.read(advancedMetricsControllerProvider.notifier).changePeriod(90);

// Manual refresh
ref.read(advancedMetricsControllerProvider.notifier).refresh();
```

### Monitor Funding Rates

```dart
// Get funding rate
final fundingRateAsync = ref.watch(
  fundingRateProvider(
    exchange: 'kucoin',
    pair: 'BTC-USDT',
  ),
);

// Create alert
await ref.read(fundingRateServiceProvider).createAlert(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
  threshold: 0.01,
  direction: 'above',
);
```

### Manage Trailing Stops

```dart
// List templates
final templatesAsync = ref.watch(trailingStopTemplatesProvider);

// Create template
await ref.read(trailingStopTemplateControllerProvider.notifier).createTemplate(
  name: 'Conservative',
  trailAmount: 2.0,
  trailType: TrailType.percentage,
);

// Apply template to position
await ref.read(trailingStopTemplateControllerProvider.notifier).applyTemplateToPosition(
  templateId: 'template123',
  positionId: 'position456',
);

// Check status
final statusAsync = ref.watch(
  trailingStopStatusProvider(orderId: 'order123'),
);
```

### Configure Notifications

```dart
// Update preferences
await ref.read(firebaseMessagingServiceProvider).updateNotificationPreferences({
  'price_alerts': true,
  'trade_execution': true,
  'market_updates': false,
});

// Subscribe to topic
await ref.read(firebaseMessagingServiceProvider).subscribeToTopic('btc_alerts');

// Send test notification
await ref.read(firebaseMessagingServiceProvider).sendTestNotification();
```

### Manage WebSocket Subscriptions

```dart
// Get active subscriptions
final subscriptionsAsync = ref.watch(activeWebSocketSubscriptionsProvider);

// Subscribe to market data
await ref.read(mcpServiceProvider).subscribeMarketData(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
  channels: ['ticker', 'orderbook'],
);

// Unsubscribe
await ref.read(mcpServiceProvider).manageUserSubscriptions(
  action: 'unsubscribe',
  subscriptionId: 'sub123',
);

// Check WebSocket status
final statusAsync = ref.watch(websocketStatusProvider);
```

### Run Backtests

```dart
// Walk-forward analysis
final result = await ref.read(mcpServiceProvider).walkForwardAnalysis(
  strategy: 'rsi_scalping',
  symbol: 'BTCUSDT',
  startDate: '2024-01-01',
  endDate: '2024-12-31',
  inSamplePeriod: 30,
  outSamplePeriod: 7,
);

// Compare strategies
final comparison = await ref.read(mcpServiceProvider).compareStrategies(
  strategies: ['rsi_scalping', 'ma_crossover', 'breakout'],
  symbol: 'BTCUSDT',
  startDate: '2024-01-01',
  endDate: '2024-12-31',
);
```

### Detect Patterns

```dart
// Detect patterns
final patternsAsync = ref.watch(
  patternDetectionProviderProvider(
    PatternDetectionParams(
      exchange: 'kucoin',
      pair: 'BTC-USDT',
      timeframe: '1h',
    ),
  ),
);

// Get support/resistance levels
final levelsAsync = ref.watch(
  supportResistanceProviderProvider(
    SupportResistanceParams(
      exchange: 'kucoin',
      pair: 'BTC-USDT',
      timeframe: '1h',
    ),
  ),
);

// Generate trading signals
final signalsAsync = ref.watch(
  tradingSignalsProviderProvider(
    TradingSignalsParams(
      exchange: 'kucoin',
      pair: 'BTC-USDT',
      timeframe: '1h',
    ),
  ),
);
```

### Scalping Operations

```dart
// Analyze opportunity
final opportunityAsync = ref.watch(
  scalpingOpportunityProviderProvider(
    ScalpingOpportunityParams(
      exchange: 'kucoin',
      pair: 'BTC-USDT',
    ),
  ),
);

// Execute scalping trade
await ref.read(mcpServiceProvider).executeScalpingTrade(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
  direction: 'long',
  amount: 0.001,
  entryPrice: 50000.0,
  targetPrice: 50100.0,
  stopLoss: 49950.0,
);

// Start scalping bot
await ref.read(mcpServiceProvider).startScalpingBot(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
  config: {
    'min_profit': 0.2,
    'max_position_size': 0.01,
    'stop_loss_percent': 0.5,
  },
);

// Stop scalping bot
await ref.read(mcpServiceProvider).stopScalpingBot(
  exchange: 'kucoin',
  pair: 'BTC-USDT',
);
```

## Error Handling

### Classify Errors

```dart
try {
  await fetchData();
} catch (e) {
  final classified = ErrorHandler.classify(e);
  
  print('Type: ${classified.type}');
  print('Severity: ${classified.severity}');
  print('User Message: ${classified.userMessage}');
  print('Can Retry: ${classified.canRetry}');
  print('Retry Delay: ${classified.retryDelay}');
}
```

### Retry with Backoff

```dart
final result = await ErrorHandler.withRetry(
  operation: () => fetchData(),
  maxAttempts: 3,
  initialDelay: Duration(seconds: 1),
  backoffMultiplier: 2.0,
  shouldRetry: (error) {
    // Custom retry logic
    return error is NetworkException;
  },
);
```

### Display Errors

```dart
// Full error display
ErrorDisplayWidget(
  error: error,
  onRetry: () => retry(),
  showTechnicalDetails: true,
);

// Compact display
CompactErrorDisplay(
  error: error,
  onRetry: () => retry(),
);

// Snackbar
ErrorSnackBar.show(context, error);
```

## Performance Optimization

### Caching

```dart
// Create cache
final cache = CacheManager<String, MyData>(
  defaultTTL: Duration(minutes: 5),
);

// Set value
cache.set('key', data, ttl: Duration(minutes: 10));

// Get value
final cached = cache.get('key');

// Check if exists
if (cache.has('key')) {
  // Use cached data
}

// Clear cache
cache.clear();

// Clean expired entries
cache.cleanExpired();
```

### Debouncing

```dart
// Create debouncer
final debouncer = Debouncer(
  delay: Duration(milliseconds: 500),
);

// Use in search
onSearchChanged(String query) {
  debouncer.run(() {
    performSearch(query);
  });
}

// Dispose when done
debouncer.dispose();
```

### Throttling

```dart
// Create throttler
final throttler = Throttler(
  interval: Duration(seconds: 1),
);

// Use for rate limiting
onButtonPressed() {
  throttler.run(() {
    performAction();
  });
}
```

### Lazy Loading

```dart
// Use optimized list view
OptimizedListView<Item>(
  loadPage: (page, pageSize) async {
    return await fetchItems(page, pageSize);
  },
  itemBuilder: (context, item, index) {
    return ItemCard(item: item);
  },
  pageSize: 20,
  loadingWidget: CircularProgressIndicator(),
  emptyWidget: Text('No items'),
  errorBuilder: (context, error) {
    return ErrorDisplayWidget(error: error);
  },
);
```

### Performance Monitoring

```dart
// Measure operation time
await PerformanceMonitor.measure(
  'Fetch Data',
  () async {
    return await fetchData();
  },
);

// Manual timing
PerformanceMonitor.start('Operation');
// ... do work ...
PerformanceMonitor.stop('Operation');
```

## Widget Best Practices

### Use Const Constructors

```dart
// ✅ Good
const Text('Hello');
const Icon(Icons.star);
const SizedBox(height: 16);

// ❌ Bad
Text('Hello');
Icon(Icons.star);
SizedBox(height: 16);
```

### Extract Widgets

```dart
// ✅ Good
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _HeaderWidget(),
        _ContentWidget(),
        _FooterWidget(),
      ],
    );
  }
}

// ❌ Bad
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(...), // Inline complex widget
        ListView(...),  // Inline complex widget
        Row(...),       // Inline complex widget
      ],
    );
  }
}
```

### Use Keys for Lists

```dart
// ✅ Good
ListView.builder(
  itemBuilder: (context, index) {
    return KeyedSubtree(
      key: ValueKey(items[index].id),
      child: ItemWidget(item: items[index]),
    );
  },
);

// ❌ Bad
ListView.builder(
  itemBuilder: (context, index) {
    return ItemWidget(item: items[index]);
  },
);
```

## Common Patterns

### Loading State

```dart
asyncValue.when(
  data: (data) => DataWidget(data: data),
  loading: () => Center(child: CircularProgressIndicator()),
  error: (error, stack) => ErrorDisplayWidget(error: error),
);
```

### Pull to Refresh

```dart
RefreshIndicator(
  onRefresh: () async {
    ref.invalidate(myDataProvider);
  },
  child: ListView(...),
);
```

### Empty State

```dart
if (items.isEmpty) {
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.inbox, size: 64, color: Colors.grey),
        SizedBox(height: 16),
        Text('No items yet'),
      ],
    ),
  );
}
```

### Confirmation Dialog

```dart
final confirmed = await showDialog<bool>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('Confirm Action'),
    content: Text('Are you sure?'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text('Confirm'),
      ),
    ],
  ),
);

if (confirmed == true) {
  // Perform action
}
```
