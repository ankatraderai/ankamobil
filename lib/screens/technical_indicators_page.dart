/// Technical Indicators Screen
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../providers/pattern_recognition_provider.dart';
import '../providers/selected_symbol_provider.dart';
import '../providers/market_price_provider.dart';
import '../models/pattern_detection.dart';
import '../widgets/websocket_status_indicator.dart';
import '../widgets/realtime_price_widget.dart';
import '../widgets/symbol_selector.dart';
import '../utils/logging_service.dart';

class TechnicalIndicatorsPage extends ConsumerStatefulWidget {
  /// Optional symbol parameter - if not provided, uses global selected symbol
  final String? symbol;

  /// Optional exchange parameter - if not provided, uses global selected exchange
  final String? exchange;

  const TechnicalIndicatorsPage({
    super.key,
    this.symbol,
    this.exchange,
  });

  @override
  ConsumerState<TechnicalIndicatorsPage> createState() =>
      _TechnicalIndicatorsScreenState();
}

class _TechnicalIndicatorsScreenState
    extends ConsumerState<TechnicalIndicatorsPage> {
  Map<String, dynamic> _indicatorData = {};
  bool _isLoading = false;
  String? _error;
  String _selectedTimeframe = '1h';
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // If symbol was provided as parameter, update global state
      if (widget.symbol != null) {
        ref.read(selectedSymbolProvider.notifier).setSymbol(widget.symbol!);
      }
      if (widget.exchange != null) {
        ref
            .read(selectedExchangeProvider.notifier)
            .setExchange(widget.exchange!);
      }

      // Subscribe to market prices for the current symbol
      _subscribeToMarketPrice();

      _loadIndicators();
    });
  }

  /// Subscribe to market price updates for current symbol
  void _subscribeToMarketPrice() {
    try {
      final symbol = _currentSymbol;
      LoggingService.info(
          '[TechnicalIndicators] Subscribing to market price for: $symbol');
      ref.read(marketPriceProvider.notifier).subscribeToSymbols([symbol]);
    } catch (e) {
      LoggingService.error(
          '[TechnicalIndicators] Failed to subscribe to market price',
          error: e);
    }
  }

  /// Get current symbol from global state or widget parameter
  String get _currentSymbol {
    return widget.symbol ?? ref.read(selectedSymbolProvider);
  }

  /// Get current exchange from global state or widget parameter
  String get _currentExchange {
    return widget.exchange ?? ref.read(selectedExchangeProvider);
  }

  Future<void> _loadIndicators() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);

      final rsi = await mcpService.calculateRSI(
        symbol: _currentSymbol,
        exchange: _currentExchange,
      );

      final macd = await mcpService.calculateMACD(
        symbol: _currentSymbol,
        exchange: _currentExchange,
      );

      setState(() {
        _indicatorData = {
          'rsi': rsi,
          'macd': macd,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  /// Handle symbol change from selector
  void _onSymbolChanged() {
    // Subscribe to market price for new symbol
    _subscribeToMarketPrice();

    // Reload all data with new symbol
    _loadIndicators();

    // Invalidate pattern providers to reload with new symbol
    final patternParams = PatternDetectionParams(
      exchange: _currentExchange,
      pair: _currentSymbol,
      timeframe: _selectedTimeframe,
    );
    ref.invalidate(patternDetectionProviderProvider(patternParams));

    final srParams = SupportResistanceParams(
      exchange: _currentExchange,
      pair: _currentSymbol,
      timeframe: _selectedTimeframe,
    );
    ref.invalidate(supportResistanceProviderProvider(srParams));

    final signalsParams = TradingSignalsParams(
      exchange: _currentExchange,
      pair: _currentSymbol,
      timeframe: _selectedTimeframe,
      minConfidence: 0.6,
    );
    ref.invalidate(tradingSignalsProviderProvider(signalsParams));
  }

  @override
  Widget build(BuildContext context) {
    // Watch global symbol and exchange
    final currentSymbol = ref.watch(selectedSymbolProvider);
    final currentExchange = ref.watch(selectedExchangeProvider);

    // Use widget parameters if provided, otherwise use global state
    final symbol = widget.symbol ?? currentSymbol;
    final exchange = widget.exchange ?? currentExchange;

    // Watch pattern recognition providers
    final patternParams = PatternDetectionParams(
      exchange: exchange,
      pair: symbol,
      timeframe: _selectedTimeframe,
    );
    final patternsAsync =
        ref.watch(patternDetectionProviderProvider(patternParams));

    final srParams = SupportResistanceParams(
      exchange: exchange,
      pair: symbol,
      timeframe: _selectedTimeframe,
    );
    final levelsAsync = ref.watch(supportResistanceProviderProvider(srParams));

    final signalsParams = TradingSignalsParams(
      exchange: exchange,
      pair: symbol,
      timeframe: _selectedTimeframe,
      minConfidence: 0.6,
    );
    final signalsAsync =
        ref.watch(tradingSignalsProviderProvider(signalsParams));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Análisis Técnico'),
        actions: [
          const WebSocketStatusIndicator(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadIndicators();
              ref.invalidate(patternDetectionProviderProvider(patternParams));
              ref.invalidate(supportResistanceProviderProvider(srParams));
              ref.invalidate(tradingSignalsProviderProvider(signalsParams));
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: _buildTimeframeSelector(),
        ),
      ),
      body: Column(
        children: [
          // Symbol Selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: SymbolSelector(
              onSymbolChanged: _onSymbolChanged,
              showExchange: true,
              compact: false,
            ),
          ),
          // Price Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: RealtimePriceCard(
              symbol: symbol,
              title: '$symbol - ${exchange.toUpperCase()}',
              showMetrics: true,
            ),
          ),
          const SizedBox(height: 16),
          // Tab Bar
          _buildTabBar(),
          // Content
          Expanded(
            child: _buildTabContent(patternsAsync, levelsAsync, signalsAsync),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeframeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: ['5m', '15m', '1h', '4h', '1d'].map((timeframe) {
            final isSelected = _selectedTimeframe == timeframe;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(timeframe),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedTimeframe = timeframe);
                  }
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Row(
        children: [
          _buildTab('Indicators', 0),
          _buildTab('Patterns', 1),
          _buildTab('Levels', 2),
          _buildTab('Signals', 3),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(
    AsyncValue<List<PatternDetection>> patternsAsync,
    AsyncValue<List<SupportResistanceLevel>> levelsAsync,
    AsyncValue<List<TradingSignal>> signalsAsync,
  ) {
    switch (_selectedTabIndex) {
      case 0:
        return _buildIndicatorsTab();
      case 1:
        return _buildPatternsTab(patternsAsync);
      case 2:
        return _buildLevelsTab(levelsAsync);
      case 3:
        return _buildSignalsTab(signalsAsync);
      default:
        return _buildIndicatorsTab();
    }
  }

  Widget _buildIndicatorsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _buildErrorState(_error!);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildRSICard(),
        const SizedBox(height: 16),
        _buildMACDCard(),
      ],
    );
  }

  Widget _buildPatternsTab(AsyncValue<List<PatternDetection>> patternsAsync) {
    return patternsAsync.when(
      data: (patterns) {
        if (patterns.isEmpty) {
          return _buildEmptyState('No patterns detected', Icons.show_chart);
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: patterns.length,
          itemBuilder: (context, index) {
            final pattern = patterns[index];
            return _buildPatternCard(pattern);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildLevelsTab(AsyncValue<List<SupportResistanceLevel>> levelsAsync) {
    return levelsAsync.when(
      data: (levels) {
        if (levels.isEmpty) {
          return _buildEmptyState(
              'No support/resistance levels found', Icons.horizontal_rule);
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: levels.length,
          itemBuilder: (context, index) {
            final level = levels[index];
            return _buildLevelCard(level);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildSignalsTab(AsyncValue<List<TradingSignal>> signalsAsync) {
    return signalsAsync.when(
      data: (signals) {
        if (signals.isEmpty) {
          return _buildEmptyState(
              'No trading signals available', Icons.trending_up);
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: signals.length,
          itemBuilder: (context, index) {
            final signal = signals[index];
            return _buildSignalCard(signal);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Error',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadIndicators,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRSICard() {
    final rsiData = _indicatorData['rsi'];
    if (rsiData == null) return const Card(child: Text('Loading RSI...'));

    final rsi = rsiData['rsi']?.toDouble() ?? 0.0;

    // Determine RSI status
    Color rsiColor;
    String rsiStatus;
    if (rsi >= 70) {
      rsiColor = Colors.red;
      rsiStatus = 'Overbought';
    } else if (rsi <= 30) {
      rsiColor = Colors.green;
      rsiStatus = 'Oversold';
    } else {
      rsiColor = Colors.blue;
      rsiStatus = 'Neutral';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'RSI (Relative Strength Index)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rsi.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: rsiColor,
                      ),
                    ),
                    Text(
                      rsiStatus,
                      style: TextStyle(
                        fontSize: 14,
                        color: rsiColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildRSIIndicator(rsi),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: rsi / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(rsiColor),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const Text('30',
                    style: TextStyle(color: Colors.green, fontSize: 12)),
                const Text('70',
                    style: TextStyle(color: Colors.red, fontSize: 12)),
                Text('100',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRSIIndicator(double rsi) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: rsi >= 70
            ? Colors.red.withValues(alpha: 0.1)
            : rsi <= 30
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: rsi >= 70
              ? Colors.red
              : rsi <= 30
                  ? Colors.green
                  : Colors.blue,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            rsi >= 70
                ? Icons.arrow_upward
                : rsi <= 30
                    ? Icons.arrow_downward
                    : Icons.remove,
            size: 16,
            color: rsi >= 70
                ? Colors.red
                : rsi <= 30
                    ? Colors.green
                    : Colors.blue,
          ),
          const SizedBox(width: 4),
          Text(
            rsi >= 70
                ? 'SELL'
                : rsi <= 30
                    ? 'BUY'
                    : 'HOLD',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: rsi >= 70
                  ? Colors.red
                  : rsi <= 30
                      ? Colors.green
                      : Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMACDCard() {
    final macdData = _indicatorData['macd'];
    if (macdData == null) return const Card(child: Text('Loading MACD...'));

    final macd = macdData['macd']?.toDouble() ?? 0.0;
    final signal = macdData['signal']?.toDouble() ?? 0.0;
    final histogram = macd - signal;

    // Determine MACD status
    final isBullish = macd > signal;
    final color = isBullish ? Colors.green : Colors.red;
    final status = isBullish ? 'Bullish' : 'Bearish';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'MACD (Moving Average Convergence Divergence)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMACDValue('MACD', macd, Colors.blue),
                ),
                Expanded(
                  child: _buildMACDValue('Signal', signal, Colors.orange),
                ),
                Expanded(
                  child: _buildMACDValue('Histogram', histogram, color),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color),
              ),
              child: Row(
                children: [
                  Icon(
                    isBullish ? Icons.trending_up : Icons.trending_down,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    isBullish ? 'BUY Signal' : 'SELL Signal',
                    style: TextStyle(
                      fontSize: 14,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMACDValue(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.toStringAsFixed(4),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildPatternCard(PatternDetection pattern) {
    final color = pattern.isBullish ? Colors.green : Colors.red;
    final icon = pattern.isBullish ? Icons.trending_up : Icons.trending_down;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(
          pattern.patternType,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
                'Confidence: ${(pattern.confidence * 100).toStringAsFixed(1)}%'),
            if (pattern.isComplete)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'COMPLETE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              pattern.isBullish ? 'BULLISH' : 'BEARISH',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            if (pattern.targetPrice != null && pattern.targetPrice != null)
              Text(
                'Target: \$${pattern.targetPrice!.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(SupportResistanceLevel level) {
    final isSupport = level.type == LevelType.support;
    final color = isSupport ? Colors.green : Colors.red;
    final icon = isSupport ? Icons.arrow_upward : Icons.arrow_downward;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(
          '\$${level.price.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              isSupport ? 'Support Level' : 'Resistance Level',
              style: TextStyle(color: color),
            ),
            Text('Strength: ${(level.strength * 100).toStringAsFixed(0)}%'),
            Text('Touches: ${level.touches}'),
          ],
        ),
        trailing: level.isStrong
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.orange),
                ),
                child: const Text(
                  'STRONG',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildSignalCard(TradingSignal signal) {
    final color = signal.isBuy ? Colors.green : Colors.red;
    final icon = signal.isBuy ? Icons.arrow_upward : Icons.arrow_downward;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.2),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        signal.isBuy ? 'BUY SIGNAL' : 'SELL SIGNAL',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        signal.reason ?? 'No description',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (signal.isStrong)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: const Text(
                      'STRONG',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: Colors.grey[300]),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSignalMetric(
                    'Strength',
                    '${(signal.strength * 100).toStringAsFixed(0)}%',
                    Icons.fitness_center,
                  ),
                ),
                Expanded(
                  child: _buildSignalMetric(
                    'Entry',
                    '\$${signal.entryPrice.toStringAsFixed(2)}',
                    Icons.login,
                  ),
                ),
                if (signal.takeProfitTargets != null &&
                    signal.takeProfitTargets!.isNotEmpty)
                  Expanded(
                    child: _buildSignalMetric(
                      'Target',
                      '\$${signal.takeProfitTargets!.first.toStringAsFixed(2)}',
                      Icons.flag,
                    ),
                  ),
                if (signal.stopLoss != null)
                  Expanded(
                    child: _buildSignalMetric(
                      'Stop Loss',
                      '\$${signal.stopLoss!.toStringAsFixed(2)}',
                      Icons.block,
                    ),
                  ),
              ],
            ),
            if (signal.riskRewardRatio != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: signal.hasGoodRiskReward
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.balance,
                      size: 16,
                      color: signal.hasGoodRiskReward
                          ? Colors.green
                          : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Risk/Reward: 1:${signal.riskRewardRatio!.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: signal.hasGoodRiskReward
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSignalMetric(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
