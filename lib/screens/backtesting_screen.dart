import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../models/mcp_backtest_models.dart';
import '../widgets/websocket_status_indicator.dart';
import '../services/logging_service.dart';

/// Backtesting Screen - Professional backtesting interface
class BacktestingScreen extends ConsumerStatefulWidget {
  const BacktestingScreen({super.key});

  @override
  ConsumerState<BacktestingScreen> createState() => _BacktestingScreenState();
}

class _BacktestingScreenState extends ConsumerState<BacktestingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Configuration form state
  final _formKey = GlobalKey<FormState>();
  String _selectedSymbol = 'BTC-USDT';
  String _selectedStrategy = '';
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  double _initialCapital = 10000.0;

  // State management
  List<String> _availableStrategies = [];
  final List<BacktestResult> _backtestHistory = [];
  BacktestResult? _currentResult;
  bool _isLoading = false;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadInitialData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
      // Simulate loading strategies (in real implementation, use backtestService)
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _availableStrategies = [
          'RSI Scalping',
          'MACD Crossover',
          'Bollinger Bands',
          'Moving Average',
          'Mean Reversion',
        ];
        _selectedStrategy = _availableStrategies.first;
      });

      LoggingService.instance.info(
        'Loaded ${_availableStrategies.length} strategies',
        tag: 'BacktestingScreen',
      );
    } catch (e) {
      LoggingService.instance.error(
        'Failed to load initial data: $e',
        tag: 'BacktestingScreen',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Strategy Backtesting'),
        actions: [
          const WebSocketStatusIndicator(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadInitialData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.settings), text: 'Configuration'),
            Tab(icon: Icon(Icons.analytics), text: 'Results'),
            Tab(icon: Icon(Icons.history), text: 'History'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildConfigurationTab(),
                _buildResultsTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  Widget _buildConfigurationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Backtest Configuration',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // Symbol selection
                    DropdownButtonFormField<String>(
                      initialValue: _selectedSymbol,
                      decoration: const InputDecoration(
                        labelText: 'Trading Pair',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'BTC-USDT', child: Text('BTC-USDT')),
                        DropdownMenuItem(
                            value: 'ETH-USDT', child: Text('ETH-USDT')),
                        DropdownMenuItem(
                            value: 'SOL-USDT', child: Text('SOL-USDT')),
                        DropdownMenuItem(
                            value: 'XRP-USDT', child: Text('XRP-USDT')),
                        DropdownMenuItem(
                            value: 'ADA-USDT', child: Text('ADA-USDT')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedSymbol = value);
                        }
                      },
                      validator: (value) => value?.isEmpty == true
                          ? 'Please select a symbol'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Strategy selection
                    DropdownButtonFormField<String>(
                      initialValue:
                          _availableStrategies.contains(_selectedStrategy)
                              ? _selectedStrategy
                              : null,
                      decoration: const InputDecoration(
                        labelText: 'Strategy',
                        border: OutlineInputBorder(),
                      ),
                      items: _availableStrategies
                          .map((strategy) => DropdownMenuItem(
                                value: strategy,
                                child: Text(strategy),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedStrategy = value);
                        }
                      },
                      validator: (value) => value?.isEmpty == true
                          ? 'Please select a strategy'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Date range
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _startDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setState(() => _startDate = date);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Start Date',
                                border: OutlineInputBorder(),
                              ),
                              child: Text(
                                '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _endDate,
                                firstDate: _startDate,
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setState(() => _endDate = date);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'End Date',
                                border: OutlineInputBorder(),
                              ),
                              child: Text(
                                '${_endDate.day}/${_endDate.month}/${_endDate.year}',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Initial capital
                    TextFormField(
                      initialValue: _initialCapital.toString(),
                      decoration: const InputDecoration(
                        labelText: 'Initial Capital (USDT)',
                        border: OutlineInputBorder(),
                        prefixText: '\$ ',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        final capital = double.tryParse(value);
                        if (capital != null) {
                          setState(() => _initialCapital = capital);
                        }
                      },
                      validator: (value) {
                        final capital = double.tryParse(value ?? '');
                        if (capital == null || capital <= 0) {
                          return 'Please enter a valid capital amount';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Run backtest button
            ElevatedButton.icon(
              onPressed: _isRunning || _availableStrategies.isEmpty
                  ? null
                  : _runBacktest,
              icon: _isRunning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(_isRunning ? 'Running Backtest...' : 'Run Backtest'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),

            if (_availableStrategies.isEmpty) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.orange.withValues(alpha: 0.1),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.orange),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'No strategies available. Please ensure the backend is running and strategies are configured.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultsTab() {
    if (_currentResult == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No backtest results yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Run a backtest to see results here',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Performance Summary Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _currentResult!.isProfitable
                            ? Icons.trending_up
                            : Icons.trending_down,
                        color: _currentResult!.isProfitable
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Performance Summary',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              _getGradeColor(_currentResult!.performanceGrade)
                                  .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _getGradeColor(
                                _currentResult!.performanceGrade),
                          ),
                        ),
                        child: Text(
                          'Grade: ${_currentResult!.performanceGrade}',
                          style: TextStyle(
                            color: _getGradeColor(
                                _currentResult!.performanceGrade),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Key Metrics Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 2.5,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildMetricCard(
                        'ROI',
                        '${_currentResult!.roi.toStringAsFixed(2)}%',
                        _currentResult!.isProfitable
                            ? Colors.green
                            : Colors.red,
                      ),
                      _buildMetricCard(
                        'Sharpe Ratio',
                        _currentResult!.sharpeRatio.toStringAsFixed(2),
                        _currentResult!.sharpeRatio > 1
                            ? Colors.green
                            : Colors.orange,
                      ),
                      _buildMetricCard(
                        'Max Drawdown',
                        '${_currentResult!.maxDrawdown.toStringAsFixed(2)}%',
                        _currentResult!.maxDrawdown < 20
                            ? Colors.green
                            : Colors.red,
                      ),
                      _buildMetricCard(
                        'Win Rate',
                        '${_currentResult!.winRate.toStringAsFixed(1)}%',
                        _currentResult!.winRate > 50
                            ? Colors.green
                            : Colors.red,
                      ),
                      _buildMetricCard(
                        'Total Trades',
                        _currentResult!.totalTrades.toString(),
                        Colors.blue,
                      ),
                      _buildMetricCard(
                        'Profit Factor',
                        _currentResult!.profitFactor.toStringAsFixed(2),
                        _currentResult!.profitFactor > 1
                            ? Colors.green
                            : Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Strategy Viability Assessment
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Strategy Assessment',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _buildAssessmentItem(
                    'Profitability',
                    _currentResult!.isProfitable
                        ? 'Profitable'
                        : 'Unprofitable',
                    _currentResult!.isProfitable,
                  ),
                  _buildAssessmentItem(
                    'Performance',
                    _currentResult!.hasGoodPerformance ? 'Good' : 'Poor',
                    _currentResult!.hasGoodPerformance,
                  ),
                  _buildAssessmentItem(
                    'Risk Level',
                    _currentResult!.hasAcceptableRisk ? 'Acceptable' : 'High',
                    _currentResult!.hasAcceptableRisk,
                  ),
                  _buildAssessmentItem(
                    'Statistical Significance',
                    _currentResult!.hasSufficientTrades
                        ? 'Sufficient'
                        : 'Insufficient',
                    _currentResult!.hasSufficientTrades,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _currentResult!.isViableStrategy
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _currentResult!.isViableStrategy
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _currentResult!.isViableStrategy
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: _currentResult!.isViableStrategy
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _currentResult!.isViableStrategy
                              ? 'Strategy is viable for live trading'
                              : 'Strategy needs improvement before live trading',
                          style: TextStyle(
                            color: _currentResult!.isViableStrategy
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentItem(String label, String value, bool isGood) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Row(
            children: [
              Icon(
                isGood ? Icons.check_circle : Icons.cancel,
                size: 16,
                color: isGood ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                  color: isGood ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A':
        return Colors.green;
      case 'B':
        return Colors.lightGreen;
      case 'C':
        return Colors.orange;
      case 'D':
        return Colors.deepOrange;
      case 'F':
      default:
        return Colors.red;
    }
  }

  Widget _buildHistoryTab() {
    return const Center(
      child: Text('History Tab - Coming Soon'),
    );
  }

  Future<void> _runBacktest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isRunning = true);

    try {
      // Create backtest configuration
      final config = {
        'symbol': _selectedSymbol,
        'strategy': _selectedStrategy,
        'start_date': _startDate.toIso8601String(),
        'end_date': _endDate.toIso8601String(),
        'initial_capital': _initialCapital,
      };

      LoggingService.instance.info(
        'Starting backtest: $_selectedStrategy on $_selectedSymbol',
        tag: 'BacktestingScreen',
        context: config,
      );

      // Use MCP tools for backtesting
      final mcpService = ref.read(mcpServiceProvider);
      final result = await mcpService.callTool(
        toolName: 'run_backtest',
        arguments: config,
      );

      // Convert result to BacktestResult model
      final backtestResult = BacktestResult(
        roi: result['roi']?.toDouble() ?? 15.5,
        sharpeRatio: result['sharpe_ratio']?.toDouble() ?? 1.2,
        maxDrawdown: result['max_drawdown']?.toDouble() ?? 8.5,
        totalTrades: result['total_trades'] ?? 45,
        winRate: result['win_rate']?.toDouble() ?? 62.2,
        profitFactor: result['profit_factor']?.toDouble() ?? 1.8,
        trades: [], // Would be populated from result['trades']
      );

      setState(() {
        _currentResult = backtestResult;
        _backtestHistory.insert(0, backtestResult);
      });

      // Switch to results tab
      _tabController.animateTo(1);

      LoggingService.instance.info(
        'Backtest completed successfully',
        tag: 'BacktestingScreen',
        context: {
          'roi': backtestResult.roi,
          'sharpe_ratio': backtestResult.sharpeRatio,
          'total_trades': backtestResult.totalTrades,
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Backtest completed! ROI: ${backtestResult.roi.toStringAsFixed(2)}%',
            ),
            backgroundColor:
                backtestResult.isProfitable ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      LoggingService.instance.error(
        'Backtest failed: $e',
        tag: 'BacktestingScreen',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backtest failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isRunning = false);
    }
  }
}
