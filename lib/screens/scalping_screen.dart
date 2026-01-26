import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../providers/scalping_provider.dart';
import '../providers/selected_symbol_provider.dart';
import '../models/scalping_opportunity.dart';
import '../models/pattern_detection.dart';
import '../widgets/scalping_widgets.dart';
import '../widgets/trade_confirmation_dialog.dart';
import '../widgets/scalping_trade_history.dart';
import '../widgets/scalping_performance_chart.dart';
import '../widgets/symbol_selector.dart';

/// Scalping Screen
///
/// Specialized interface for high-frequency scalping operations
/// Features:
/// - Real-time opportunity analysis (5-second refresh)
/// - Quick trade execution
/// - Scalping bot control
/// - Live metrics dashboard
/// - Signal monitoring
///
/// Requirements: 8.1-8.8
class ScalpingScreen extends ConsumerStatefulWidget {
  const ScalpingScreen({super.key});

  @override
  ConsumerState<ScalpingScreen> createState() => _ScalpingScreenState();
}

class _ScalpingScreenState extends ConsumerState<ScalpingScreen> {
  Timer? _analysisTimer;
  bool _isAnalyzing = false;
  String? _lastSymbol;
  String? _lastExchange;

  @override
  void initState() {
    super.initState();
    // Requirement 8.2: Start periodic analysis every 5 seconds
    _startPeriodicAnalysis();
  }

  @override
  void dispose() {
    _analysisTimer?.cancel();
    super.dispose();
  }

  void _startPeriodicAnalysis() {
    _analysisTimer?.cancel();
    _analysisTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _analyzeOpportunity(),
    );
    // Initial analysis
    _analyzeOpportunity();
  }

  /// Handle symbol or exchange change
  void _onSymbolChanged() {
    // Invalidate all providers to force refresh with new symbol
    final selectedSymbol = ref.read(selectedSymbolProvider);
    final selectedExchange = ref.read(selectedExchangeProvider);

    final opportunityParams = ScalpingOpportunityParams(
      exchange: selectedExchange,
      pair: selectedSymbol,
    );
    final botParams = ScalpingBotParams(
      exchange: selectedExchange,
      pair: selectedSymbol,
    );

    // Invalidate all providers
    ref.invalidate(scalpingOpportunityProviderProvider(opportunityParams));
    ref.invalidate(scalpingBotStatusProviderProvider(botParams));
    ref.invalidate(scalpingBotMetricsProviderProvider(botParams));

    // Restart periodic analysis with new symbol
    _startPeriodicAnalysis();

    // Show feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Cambiado a $selectedSymbol en $selectedExchange'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _analyzeOpportunity() async {
    if (_isAnalyzing) return;

    setState(() => _isAnalyzing = true);

    try {
      // Get selected symbol and exchange from global provider
      final selectedSymbol = ref.read(selectedSymbolProvider);
      final selectedExchange = ref.read(selectedExchangeProvider);

      // Requirement 8.2: Analyze scalping opportunity
      final params = ScalpingOpportunityParams(
        exchange: selectedExchange,
        pair: selectedSymbol,
      );
      await ref.read(
        scalpingOpportunityProviderProvider(params).future,
      );
    } catch (e) {
      // Silent fail for periodic updates
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Get selected symbol and exchange from global provider
    final selectedSymbol = ref.watch(selectedSymbolProvider);
    final selectedExchange = ref.watch(selectedExchangeProvider);

    // Check if symbol or exchange changed
    if (_lastSymbol != selectedSymbol || _lastExchange != selectedExchange) {
      _lastSymbol = selectedSymbol;
      _lastExchange = selectedExchange;
      // Trigger refresh on next frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onSymbolChanged();
        }
      });
    }

    final params = ScalpingOpportunityParams(
      exchange: selectedExchange,
      pair: selectedSymbol,
    );
    final opportunityAsync = ref.watch(
      scalpingOpportunityProviderProvider(params),
    );
    final botStatusAsync = ref.watch(
      scalpingBotStatusProviderProvider(
        ScalpingBotParams(exchange: selectedExchange, pair: selectedSymbol),
      ),
    );
    final metricsAsync = ref.watch(
      scalpingBotMetricsProviderProvider(
        ScalpingBotParams(exchange: selectedExchange, pair: selectedSymbol),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Scalping - $selectedSymbol'),
        actions: [
          // Analysis indicator
          if (_isAnalyzing)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Symbol Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: SymbolSelector(
                onSymbolChanged: _onSymbolChanged,
                showExchange: true,
                compact: false,
              ),
            ),
            const SizedBox(height: 8),

            // Requirement 8.2, 8.3: Opportunity analysis display
            _buildOpportunitySection(theme, opportunityAsync),
            const SizedBox(height: 16),

            // Requirement 8.5: Scalping signals panel
            _buildSignalsSection(theme),
            const SizedBox(height: 16),

            // Requirement 8.6, 8.8: Bot control panel
            _buildBotControlSection(theme, botStatusAsync),
            const SizedBox(height: 16),

            // Requirement 8.7: Real-time metrics dashboard
            _buildMetricsSection(theme, metricsAsync),
            const SizedBox(height: 16),

            // Performance Chart
            ScalpingPerformanceChart(
              exchange: selectedExchange,
              pair: selectedSymbol,
            ),
            const SizedBox(height: 16),

            // Trade History
            ScalpingTradeHistory(
              exchange: selectedExchange,
              pair: selectedSymbol,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpportunitySection(
    ThemeData theme,
    AsyncValue<ScalpingOpportunity?> opportunityAsync,
  ) {
    // Get selected symbol and exchange from global provider
    final selectedSymbol = ref.watch(selectedSymbolProvider);
    final selectedExchange = ref.watch(selectedExchangeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.search, color: theme.primaryColor),
            const SizedBox(width: 8),
            Text(
              'Opportunity Analysis',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            // Manual refresh button
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh opportunity',
              onPressed: () {
                final params = ScalpingOpportunityParams(
                  exchange: selectedExchange,
                  pair: selectedSymbol,
                );
                ref.invalidate(scalpingOpportunityProviderProvider(params));
              },
            ),
            Text(
              'Updates every 5s',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        opportunityAsync.when(
          data: (opportunity) {
            return ScalpingOpportunityCard(
              exchange: selectedExchange,
              pair: selectedSymbol,
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    'Error analyzing opportunity',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    error.toString(),
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignalsSection(ThemeData theme) {
    // Get selected symbol and exchange from global provider
    final selectedSymbol = ref.watch(selectedSymbolProvider);
    final selectedExchange = ref.watch(selectedExchangeProvider);

    // For now, show empty signals section
    // TODO: Integrate with pattern recognition or scalping signals provider
    final patternsAsync = AsyncValue<List<PatternDetection>>.data([]);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.signal_cellular_alt, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Scalping Signals',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                // Manual refresh button
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh signals',
                  onPressed: () {
                    // Refresh signals - for now just show snackbar
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Signals refreshed'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                patternsAsync.when(
                  data: (patterns) {
                    // Convert patterns to signals
                    final signals = patterns
                        .where((p) => p.confidence >= 0.7)
                        .map((p) => _convertPatternToSignal(
                            p, selectedExchange, selectedSymbol))
                        .where((s) => s != null)
                        .cast<TradingSignal>()
                        .toList();

                    return Chip(
                      label: Text('${signals.length} signals'),
                      backgroundColor: signals.isEmpty
                          ? Colors.grey[300]
                          : theme.colorScheme.primaryContainer,
                    );
                  },
                  loading: () => const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  error: (_, __) => const Icon(Icons.error, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 16),
            patternsAsync.when(
              data: (patterns) {
                // Convert patterns to signals
                final signals = patterns
                    .where((p) => p.confidence >= 0.7)
                    .map((p) => _convertPatternToSignal(
                        p, selectedExchange, selectedSymbol))
                    .where((s) => s != null)
                    .cast<TradingSignal>()
                    .toList();

                return _buildSignalsList(theme, signals);
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 48),
                      const SizedBox(height: 8),
                      Text(
                        'Error loading signals',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        error.toString(),
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Convert PatternDetection to TradingSignal
  TradingSignal? _convertPatternToSignal(
    PatternDetection pattern,
    String exchange,
    String symbol,
  ) {
    // Determine direction based on pattern type
    final patternType = pattern.patternType.toLowerCase();
    SignalDirection? direction;

    if (patternType.contains('bullish') ||
        patternType.contains('hammer') ||
        patternType.contains('morning star')) {
      direction = SignalDirection.buy;
    } else if (patternType.contains('bearish') ||
        patternType.contains('shooting star') ||
        patternType.contains('evening star')) {
      direction = SignalDirection.sell;
    }

    if (direction == null) return null;

    // Get entry price from pattern points (use first point or target price)
    final entryPrice = pattern.targetPrice ??
        (pattern.points.isNotEmpty ? pattern.points.first.price : 0.0);

    // Use pattern data to create signal
    return TradingSignal(
      id: '${pattern.patternType}_${DateTime.now().millisecondsSinceEpoch}',
      symbol: symbol,
      direction: direction,
      strength: pattern.confidence,
      entryPrice: entryPrice,
      stopLoss: pattern.invalidationPrice, // Use invalidation as stop loss
      takeProfitTargets:
          pattern.targetPrice != null ? [pattern.targetPrice!] : null,
      generatedAt: DateTime.now(),
      timeframe: pattern.timeframe ?? '1m',
      reason: 'Pattern detected: ${pattern.patternType}',
      riskRewardRatio: null,
      confidence: pattern.confidence,
    );
  }

  Widget _buildSignalsList(ThemeData theme, List<TradingSignal> signals) {
    if (signals.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.search, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 8),
              Text(
                'Monitoring for signals...',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 4),
              Text(
                'High-frequency signals will appear here',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Filter for strong signals only (scalping needs high confidence)
    final strongSignals = signals.where((s) => s.isStrong).toList();

    return Column(
      children: [
        if (strongSignals.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.orange),
            ),
            child: Row(
              children: [
                const Icon(Icons.flash_on, color: Colors.orange, size: 16),
                const SizedBox(width: 8),
                Text(
                  '${strongSignals.length} strong signals detected',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...signals.take(5).map((signal) => _buildSignalCard(theme, signal)),
        if (signals.length > 5)
          TextButton(
            onPressed: () {
              // Show all signals dialog
              _showAllSignalsDialog(signals);
            },
            child: Text('View all ${signals.length} signals'),
          ),
      ],
    );
  }

  Widget _buildSignalCard(ThemeData theme, TradingSignal signal) {
    final color = signal.isBuy ? Colors.green : Colors.red;
    final icon = signal.isBuy ? Icons.arrow_upward : Icons.arrow_downward;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: signal.isStrong ? 4 : 1,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Row(
          children: [
            Text(
              signal.isBuy ? 'BUY' : 'SELL',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(width: 8),
            if (signal.isStrong)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.orange, width: 1),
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
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Entry: \$${signal.entryPrice.toStringAsFixed(2)}'),
            if (signal.stopLoss != null)
              Text(
                'Stop: \$${signal.stopLoss!.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 11),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${(signal.strength * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            if (signal.riskRewardRatio != null)
              Text(
                'R:R 1:${signal.riskRewardRatio!.toStringAsFixed(1)}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        onTap: () => _showSignalDetails(signal),
      ),
    );
  }

  void _showSignalDetails(TradingSignal signal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(signal.isBuy ? 'BUY Signal' : 'SELL Signal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Symbol', signal.symbol),
            _buildDetailRow(
                'Strength', '${(signal.strength * 100).toStringAsFixed(1)}%'),
            _buildDetailRow(
                'Entry Price', '\$${signal.entryPrice.toStringAsFixed(2)}'),
            if (signal.stopLoss != null)
              _buildDetailRow(
                  'Stop Loss', '\$${signal.stopLoss!.toStringAsFixed(2)}'),
            if (signal.takeProfitTargets != null &&
                signal.takeProfitTargets!.isNotEmpty)
              _buildDetailRow('Target',
                  '\$${signal.takeProfitTargets!.first.toStringAsFixed(2)}'),
            if (signal.riskRewardRatio != null)
              _buildDetailRow('Risk/Reward',
                  '1:${signal.riskRewardRatio!.toStringAsFixed(2)}'),
            if (signal.reason != null) ...[
              const SizedBox(height: 12),
              const Text(
                'Reason:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(signal.reason!),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _showTradeConfirmationDialog(signal);
            },
            child: const Text('Execute Trade'),
          ),
        ],
      ),
    );
  }

  void _showTradeConfirmationDialog(TradingSignal signal) {
    final selectedExchange = ref.read(selectedExchangeProvider);

    showDialog(
      context: context,
      builder: (context) => TradeConfirmationDialog(
        signal: signal,
        exchange: selectedExchange,
        onSuccess: () {
          // Refresh metrics after successful trade
          final params = ScalpingBotParams(
            exchange: selectedExchange,
            pair: signal.symbol,
          );
          ref.invalidate(scalpingBotMetricsProviderProvider(params));
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showAllSignalsDialog(List<TradingSignal> signals) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('All Signals (${signals.length})'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: signals.length,
            itemBuilder: (context, index) {
              return _buildSignalCard(Theme.of(context), signals[index]);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildBotControlSection(
    ThemeData theme,
    AsyncValue<Map<String, dynamic>> botStatusAsync,
  ) {
    // Get selected symbol and exchange from global provider
    final selectedSymbol = ref.watch(selectedSymbolProvider);
    final selectedExchange = ref.watch(selectedExchangeProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.smart_toy, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Scalping Bot',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                // Manual refresh button
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh bot status',
                  onPressed: () {
                    final params = ScalpingBotParams(
                      exchange: selectedExchange,
                      pair: selectedSymbol,
                    );
                    ref.invalidate(scalpingBotStatusProviderProvider(params));
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            botStatusAsync.when(
              data: (status) => ScalpingBotControl(
                exchange: selectedExchange,
                pair: selectedSymbol,
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Text('Error: $error'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsSection(
    ThemeData theme,
    AsyncValue<Map<String, dynamic>> metricsAsync,
  ) {
    // Get selected symbol and exchange from global provider
    final selectedSymbol = ref.watch(selectedSymbolProvider);
    final selectedExchange = ref.watch(selectedExchangeProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Performance Metrics',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                // Manual refresh button
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh metrics',
                  onPressed: () {
                    final params = ScalpingBotParams(
                      exchange: selectedExchange,
                      pair: selectedSymbol,
                    );
                    ref.invalidate(scalpingBotMetricsProviderProvider(params));
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            metricsAsync.when(
              data: (metrics) => ScalpingMetricsDisplay(
                exchange: selectedExchange,
                pair: selectedSymbol,
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Text('Error: $error'),
            ),
          ],
        ),
      ),
    );
  }
}
