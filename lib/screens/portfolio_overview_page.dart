import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/portfolio_provider.dart';
import '../providers/websocket_provider.dart';
import '../providers/services_provider.dart';
import '../providers/market_price_provider.dart';
import '../models/websocket_event.dart';
import '../widgets/websocket_status_indicator.dart';
import '../widgets/position_sizing_calculator.dart';
import '../widgets/risk_analysis_widget.dart';
import '../widgets/asset_allocation_chart.dart';
import '../widgets/portfolio_performance_chart.dart';
import '../widgets/portfolio_rebalancing_widget.dart';
import '../widgets/advanced_metrics_card.dart';
import '../widgets/realtime_price_widget.dart';
import '../models/models.dart';

/// Portfolio overview screen showing total value and assets with advanced analysis
class PortfolioOverviewPage extends ConsumerStatefulWidget {
  const PortfolioOverviewPage({super.key});

  @override
  ConsumerState<PortfolioOverviewPage> createState() =>
      _PortfolioOverviewScreenState();
}

class _PortfolioOverviewScreenState
    extends ConsumerState<PortfolioOverviewPage> {
  bool _showAdvancedAnalysis = false;
  Map<String, dynamic>? _portfolioAnalysis;
  Map<String, dynamic>? _riskState;
  bool _isLoadingAnalysis = false;

  @override
  void initState() {
    super.initState();

    // Connect WebSocket for real-time updates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final wsNotifier = ref.read(websocketConnectionStateProvider.notifier);
      if (!wsNotifier.isConnected) {
        wsNotifier.connect();
      }
    });

    _loadAdvancedData();
  }

  /// Subscribe to market prices when portfolio data is available
  void _subscribeToMarketPricesWhenReady(Portfolio portfolio) {
    try {
      // Extract symbols from portfolio assets and convert to trading pairs
      // Skip stablecoins as they don't need price updates (always $1.00)
      final symbols = portfolio.assets
          .where((asset) => !_isStablecoin(asset.symbol))
          .map((asset) => _getTradingPair(asset.symbol))
          .toList();

      if (symbols.isNotEmpty) {
        debugPrint(
            '💰 Subscribing to market prices for: ${symbols.join(', ')}');
        // Subscribe to market prices
        ref.read(marketPriceProvider.notifier).subscribeToSymbols(symbols);
      }
    } catch (e) {
      // Silently fail - market prices are optional
      debugPrint('Error subscribing to market prices: $e');
    }
  }

  /// Check if a symbol is a stablecoin
  bool _isStablecoin(String symbol) {
    final stablecoins = ['USDT', 'USDC', 'DAI', 'BUSD', 'TUSD', 'USDP'];
    return stablecoins.contains(symbol.toUpperCase());
  }

  /// Get trading pair for a symbol
  /// Most crypto assets trade against USDT on exchanges
  String _getTradingPair(String symbol) {
    // Default to USDT as quote currency (most common on exchanges)
    return '$symbol-USDT';
  }

  Future<void> _loadAdvancedData() async {
    setState(() {
      _isLoadingAnalysis = true;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);

      // Load portfolio using MCP tools
      final portfolioResult = await mcpService.callTool(
        toolName: 'get_portfolio',
        arguments: {},
      );

      // Load advanced portfolio metrics (requires exchange parameter)
      final metricsResult = await mcpService.callTool(
        toolName: 'get_advanced_portfolio_metrics',
        arguments: {
          'exchange': 'kucoin',
        },
      );

      // Load risk metrics (requires exchange parameter)
      final riskResult = await mcpService.callTool(
        toolName: 'get_portfolio_risk_metrics',
        arguments: {
          'exchange': 'kucoin',
        },
      );

      setState(() {
        _portfolioAnalysis = {
          ...portfolioResult,
          ...metricsResult,
        };
        _riskState = riskResult;
        _isLoadingAnalysis = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingAnalysis = false;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading advanced analysis: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final portfolioAsync = ref.watch(portfolioProvider);

    // Listen to portfolio changes and subscribe to market prices when data is available
    ref.listen(portfolioProvider, (previous, next) {
      next.whenData((portfolio) {
        _subscribeToMarketPricesWhenReady(portfolio);
      });
    });

    // Listen to WebSocket connection state changes
    ref.listen(websocketConnectionStateProvider, (previous, next) {
      if (next == WebSocketConnectionState.connected && mounted) {
        // Refresh data when WebSocket connects
        ref.read(portfolioProvider.notifier).refresh();
        _loadAdvancedData();
      }
    });

    // Listen to WebSocket position updates for real-time portfolio changes
    ref.listen(positionUpdatesStreamProvider, (previous, next) {
      next.when(
        data: (position) {
          // Refresh portfolio when positions change
          ref.read(portfolioProvider.notifier).refresh();
        },
        loading: () {},
        error: (error, stack) {},
      );
    });

    // Listen to WebSocket metrics updates
    ref.listen(metricsUpdatesStreamProvider, (previous, next) {
      next.when(
        data: (metrics) {
          // Refresh advanced data when metrics update
          _loadAdvancedData();
        },
        loading: () {},
        error: (error, stack) {},
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('XPortfolio'),
        actions: [
          // WebSocket connection indicator
          const WebSocketStatusIndicator(showDetails: true),
          IconButton(
            icon: Icon(_showAdvancedAnalysis
                ? Icons.analytics
                : Icons.analytics_outlined),
            onPressed: () {
              setState(() {
                _showAdvancedAnalysis = !_showAdvancedAnalysis;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(portfolioProvider.notifier).refresh();
              _loadAdvancedData();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(portfolioProvider.notifier).refresh();
          await _loadAdvancedData();
        },
        child: portfolioAsync.when(
          data: (portfolio) => _buildPortfolioContent(context, portfolio),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: $error'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.read(portfolioProvider.notifier).refresh();
                    _loadAdvancedData();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortfolioContent(BuildContext context, Portfolio portfolio) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Total Value Card with real-time updates
        Card(
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Portfolio Value',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    // Real-time update indicator
                    Consumer(
                      builder: (context, ref, child) {
                        final wsState =
                            ref.watch(websocketConnectionStateProvider);
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: wsState == WebSocketConnectionState.connected
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            wsState == WebSocketConnectionState.connected
                                ? 'LIVE'
                                : 'OFFLINE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color:
                                  wsState == WebSocketConnectionState.connected
                                      ? Colors.green
                                      : Colors.orange,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  portfolio.totalValue.toStringAsFixed(2),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      portfolio.change24h >= 0
                          ? Icons.trending_up
                          : Icons.trending_down,
                      color:
                          portfolio.change24h >= 0 ? Colors.green : Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${portfolio.change24h >= 0 ? '+' : ''}${portfolio.change24h.toStringAsFixed(2)} (${portfolio.change24hPercent.toStringAsFixed(2)}%)',
                      style: TextStyle(
                        color: portfolio.change24h >= 0
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // PnL Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total P&L',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          portfolio.totalPnl.toStringAsFixed(2),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: portfolio.totalPnl >= 0
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Assets',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${portfolio.totalAssets}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Advanced Analysis Section (if enabled)
        if (_showAdvancedAnalysis) ...[
          // Advanced Metrics Card (NEW - Task 18.1)
          const AdvancedMetricsCard(
            exchange: 'kucoin',
          ),
          const SizedBox(height: 16),

          _buildAdvancedAnalysisSection(),
          const SizedBox(height: 16),

          // Asset Allocation Chart
          AssetAllocationChart(portfolio: portfolio),
          const SizedBox(height: 16),

          // Portfolio Performance Chart
          const PortfolioPerformanceChart(),
          const SizedBox(height: 16),

          // Portfolio Rebalancing Widget
          PortfolioRebalancingWidget(portfolio: portfolio),
          const SizedBox(height: 16),
        ],

        // Assets List
        Text(
          'Assets',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        ...portfolio.assets.map((asset) => _buildAssetCard(context, asset)),
      ],
    );
  }

  Widget _buildAssetCard(BuildContext context, Asset asset) {
    // Convert asset symbol to trading pair format (e.g., BTC -> BTC-USDT)
    // For stablecoins, use the symbol itself (will show $1.00)
    final tradingPair = _isStablecoin(asset.symbol)
        ? '${asset.symbol}-${asset.symbol}'
        : _getTradingPair(asset.symbol);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(asset.symbol.substring(0, 1)),
        ),
        title: Row(
          children: [
            Text(asset.symbol),
            const SizedBox(width: 8),
            // Show real-time price from WebSocket
            Expanded(
              child: RealtimePriceWidget(
                symbol: tradingPair,
                format: PriceDisplayFormat.minimal,
                showChangeIndicator: false,
              ),
            ),
          ],
        ),
        subtitle: Text('${asset.quantity.toStringAsFixed(6)} ${asset.symbol}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              asset.value.toStringAsFixed(2),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${asset.pnlPercent >= 0 ? '+' : ''}${asset.pnlPercent.toStringAsFixed(2)}%',
              style: TextStyle(
                color: asset.pnlPercent >= 0 ? Colors.green : Colors.red,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedAnalysisSection() {
    if (_isLoadingAnalysis) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Portfolio Analysis Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.analytics, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      'Advanced Portfolio Analysis',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Portfolio Analysis Metrics
                if (_portfolioAnalysis != null) ...[
                  _buildAnalysisMetric(
                    'Sharpe Ratio',
                    _portfolioAnalysis!['sharpe_ratio']?.toStringAsFixed(2) ??
                        'N/A',
                    Icons.trending_up,
                    Colors.green,
                  ),
                  const SizedBox(height: 8),
                  _buildAnalysisMetric(
                    'Max Drawdown',
                    '${_portfolioAnalysis!['max_drawdown']?.toStringAsFixed(2) ?? 'N/A'}%',
                    Icons.trending_down,
                    Colors.red,
                  ),
                  const SizedBox(height: 8),
                  _buildAnalysisMetric(
                    'Volatility',
                    '${_portfolioAnalysis!['volatility']?.toStringAsFixed(2) ?? 'N/A'}%',
                    Icons.show_chart,
                    Colors.orange,
                  ),
                  const SizedBox(height: 16),
                ],

                // Risk State
                if (_riskState != null) ...[
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.security, color: Colors.orange),
                      const SizedBox(width: 8),
                      Text(
                        'Risk Management',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildAnalysisMetric(
                    'Risk Level',
                    _riskState!['risk_level']?.toString().toUpperCase() ??
                        'N/A',
                    Icons.warning,
                    _getRiskColor(_riskState!['risk_level']),
                  ),
                  const SizedBox(height: 8),
                  _buildAnalysisMetric(
                    'Total Exposure',
                    '${_riskState!['total_exposure']?.toStringAsFixed(2) ?? 'N/A'}',
                    Icons.account_balance,
                    Colors.blue,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Risk Analysis Widget
        const RiskAnalysisWidget(),
        const SizedBox(height: 16),

        // Position Sizing Calculator
        const PositionSizingCalculator(),
      ],
    );
  }

  Widget _buildAnalysisMetric(
      String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Color _getRiskColor(String? riskLevel) {
    switch (riskLevel?.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
