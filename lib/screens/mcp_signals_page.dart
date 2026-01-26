import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/comprehensive_analysis_provider.dart';
import '../providers/websocket_provider.dart';
import '../providers/selected_symbol_provider.dart' as symbol_provider;
import '../models/comprehensive_analysis.dart';
import '../models/technical_indicators.dart';
import '../widgets/scenarios_widget.dart';
import '../widgets/recommendation_widget.dart';
import '../widgets/websocket_status_indicator.dart';
import '../widgets/realtime_price_widget.dart';
import '../widgets/multi_timeframe_widget.dart';
import '../widgets/symbol_selector.dart';
import '../utils/logging_service.dart';

/// Screen for displaying comprehensive market signals and analysis
class McpSignalsPage extends ConsumerStatefulWidget {
  /// Optional exchange parameter - if not provided, uses global selected exchange
  final String? exchange;

  /// Optional pair parameter - if not provided, uses global selected symbol
  final String? pair;

  const McpSignalsPage({
    super.key,
    this.exchange,
    this.pair,
  });

  @override
  ConsumerState<McpSignalsPage> createState() => _McpSignalsScreenState();
}

class _McpSignalsScreenState extends ConsumerState<McpSignalsPage> {
  // Local state to track current symbol being displayed
  String? _displaySymbol;

  @override
  void initState() {
    super.initState();
    // Load analysis on init and setup WebSocket
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // If symbol/exchange was provided as parameter, update global state
      if (widget.pair != null) {
        ref
            .read(symbol_provider.selectedSymbolProvider.notifier)
            .setSymbol(widget.pair!);
      }
      if (widget.exchange != null) {
        ref
            .read(symbol_provider.selectedExchangeProvider.notifier)
            .setExchange(widget.exchange!);
      }

      // Set initial display symbol
      _displaySymbol =
          widget.pair ?? ref.read(symbol_provider.selectedSymbolProvider);

      // Connect WebSocket for real-time updates
      final wsNotifier = ref.read(websocketConnectionStateProvider.notifier);
      if (!wsNotifier.isConnected) {
        wsNotifier.connect();
      }
    });
  }

  /// Handle symbol change from selector
  void _onSymbolChanged() {
    // Get the new symbol
    final newSymbol = ref.read(symbol_provider.selectedSymbolProvider);

    LoggingService.info('[McpSignalsScreen] Symbol changed to: $newSymbol');

    // Update display symbol to trigger rebuild with new symbol
    setState(() {
      _displaySymbol = newSymbol;
    });

    // Invalidate the provider for the new symbol to force fresh data
    ref.invalidate(comprehensiveAnalysisNotifierProvider(newSymbol));

    LoggingService.info(
        '[McpSignalsScreen] Display symbol updated and provider invalidated for: $newSymbol');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Watch global symbol
    final currentSymbol = ref.watch(symbol_provider.selectedSymbolProvider);

    // Use display symbol if set, otherwise use current symbol
    final symbol = _displaySymbol ?? currentSymbol;

    LoggingService.info(
        '[McpSignalsScreen] Building with symbol: $symbol (current: $currentSymbol, display: $_displaySymbol)');

    final analysisAsync =
        ref.watch(comprehensiveAnalysisNotifierProvider(symbol));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Análisis con IA X'),
        actions: [
          // WebSocket connection indicator
          const WebSocketStatusIndicator(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Invalidate the current symbol's analysis
              LoggingService.info(
                  '[McpSignalsScreen] Refreshing analysis for: $symbol');
              ref.invalidate(comprehensiveAnalysisNotifierProvider(symbol));
            },
          ),
        ],
      ),
      body: analysisAsync.when(
        data: (analysis) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Symbol Selector
                SymbolSelector(
                  key: const ValueKey('symbol_selector'),
                  onSymbolChanged: _onSymbolChanged,
                  showExchange: true,
                  compact: false,
                ),
                const SizedBox(height: 16),
                _buildPriceCard(analysis, theme, symbol),
                const SizedBox(height: 16),
                RecommendationWidget(
                  key: ValueKey('recommendation_$symbol'),
                  recommendation: analysis.recommendation,
                ),
                const SizedBox(height: 16),
                ScenariosWidget(
                  key: ValueKey('scenarios_$symbol'),
                  scenarios: analysis.scenarios.values.toList(),
                ),
                const SizedBox(height: 16),
                MultiTimeframeWidget(
                  key: ValueKey('multi_timeframe_$symbol'),
                  technicalIndicators: _convertTechnicalIndicators(
                      analysis.technicalIndicators,
                      ref.watch(symbol_provider.selectedExchangeProvider),
                      symbol),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              const Text(
                'Error',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  // Invalidate the current symbol's analysis
                  LoggingService.info(
                      '[McpSignalsScreen] Retrying analysis for: $symbol');
                  ref.invalidate(comprehensiveAnalysisNotifierProvider(symbol));
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceCard(
      ComprehensiveAnalysis analysis, ThemeData theme, String symbol) {
    final priceData = analysis.priceData;
    final changeColor = priceData.isRising ? Colors.green : Colors.red;

    return Card(
      // Add key to force rebuild when symbol changes
      key: ValueKey('price_card_$symbol'),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  analysis.symbol,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // Real-time price widget with key to force rebuild
                RealtimePriceWidget(
                  key: ValueKey('realtime_price_$symbol'),
                  symbol: symbol,
                  format: PriceDisplayFormat.compact,
                  showChangeIndicator: true,
                  priceStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '\$${priceData.last.toStringAsFixed(4)}',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: changeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    priceData.isRising
                        ? Icons.arrow_upward
                        : Icons.arrow_downward,
                    color: changeColor,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${priceData.isRising ? '+' : ''}${priceData.changePercent24h.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: changeColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPriceMetric(
                  'High 24h',
                  '\$${priceData.high24h.toStringAsFixed(4)}',
                  theme,
                ),
                _buildPriceMetric(
                  'Low 24h',
                  '\$${priceData.low24h.toStringAsFixed(4)}',
                  theme,
                ),
                _buildPriceMetric(
                  'Volume',
                  priceData.volume.toStringAsFixed(0),
                  theme,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceMetric(String label, String value, ThemeData theme) {
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Convert ComprehensiveTechnicalIndicators to TechnicalIndicators
  Map<String, TechnicalIndicators> _convertTechnicalIndicators(
      Map<String, ComprehensiveTechnicalIndicators> comprehensive,
      String exchange,
      String symbol) {
    final converted = <String, TechnicalIndicators>{};

    for (final entry in comprehensive.entries) {
      final comp = entry.value;
      converted[entry.key] = TechnicalIndicators(
        rsi: comp.rsi?.value,
        bollingerBands: comp.bollingerBands != null
            ? BollingerBands(
                upper: comp.bollingerBands!.upper,
                middle: comp.bollingerBands!.middle,
                lower: comp.bollingerBands!.lower,
                bandwidth:
                    (comp.bollingerBands!.upper - comp.bollingerBands!.lower) /
                        comp.bollingerBands!.middle,
                percentB: (comp.bollingerBands!.currentPrice -
                        comp.bollingerBands!.lower) /
                    (comp.bollingerBands!.upper - comp.bollingerBands!.lower),
              )
            : null,
        macd: comp.macd != null
            ? MACD(
                macd: comp.macd!.macd,
                signal: comp.macd!.signal,
                histogram: comp.macd!.histogram,
                trend: comp.macd!.trend,
              )
            : null,
        timestamp: DateTime.now(),
        symbol: '$exchange:$symbol',
        timeframe: comp.timeframe,
      );
    }

    return converted;
  }
}
