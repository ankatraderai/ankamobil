import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../models/mcp_backtest_models.dart';
import '../widgets/websocket_status_indicator.dart';
import '../services/logging_service.dart';

/// Strategy Optimization Screen - Advanced parameter optimization interface
class StrategyOptimizationScreen extends ConsumerStatefulWidget {
  const StrategyOptimizationScreen({super.key});

  @override
  ConsumerState<StrategyOptimizationScreen> createState() =>
      _StrategyOptimizationScreenState();
}

class _StrategyOptimizationScreenState
    extends ConsumerState<StrategyOptimizationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Configuration state
  final _formKey = GlobalKey<FormState>();
  String _selectedSymbol = 'BTC-USDT';
  String _selectedStrategy = '';
  final DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  final DateTime _endDate = DateTime.now();
  final double _initialCapital = 10000.0;

  // Optimization parameters
  final Map<String, OptimizationParameter> _parameters = {};
  String _optimizationTarget = 'roi'; // roi, sharpe, profit_factor

  // State management
  List<String> _availableStrategies = [];
  OptimizationResult? _currentOptimization;
  final List<OptimizationResult> _optimizationHistory = [];
  bool _isLoading = false;
  bool _isOptimizing = false;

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
      // Load available strategies and their parameters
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

      // Load default parameters for selected strategy
      _loadStrategyParameters(_selectedStrategy);

      LoggingService.instance.info(
        'Loaded ${_availableStrategies.length} strategies for optimization',
        tag: 'StrategyOptimizationScreen',
      );
    } catch (e) {
      LoggingService.instance.error(
        'Failed to load optimization data: $e',
        tag: 'StrategyOptimizationScreen',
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

  void _loadStrategyParameters(String strategy) {
    _parameters.clear();

    // Load strategy-specific parameters (in real implementation, get from backend)
    switch (strategy) {
      case 'RSI Scalping':
        _parameters['rsi_period'] = OptimizationParameter(
          name: 'RSI Period',
          minValue: 10,
          maxValue: 30,
          step: 2,
          defaultValue: 14,
        );
        _parameters['rsi_oversold'] = OptimizationParameter(
          name: 'RSI Oversold',
          minValue: 20,
          maxValue: 40,
          step: 5,
          defaultValue: 30,
        );
        _parameters['rsi_overbought'] = OptimizationParameter(
          name: 'RSI Overbought',
          minValue: 60,
          maxValue: 80,
          step: 5,
          defaultValue: 70,
        );
        break;

      case 'MACD Crossover':
        _parameters['fast_period'] = OptimizationParameter(
          name: 'Fast EMA Period',
          minValue: 8,
          maxValue: 16,
          step: 2,
          defaultValue: 12,
        );
        _parameters['slow_period'] = OptimizationParameter(
          name: 'Slow EMA Period',
          minValue: 20,
          maxValue: 30,
          step: 2,
          defaultValue: 26,
        );
        _parameters['signal_period'] = OptimizationParameter(
          name: 'Signal Period',
          minValue: 7,
          maxValue: 12,
          step: 1,
          defaultValue: 9,
        );
        break;

      case 'Bollinger Bands':
        _parameters['bb_period'] = OptimizationParameter(
          name: 'BB Period',
          minValue: 15,
          maxValue: 25,
          step: 2,
          defaultValue: 20,
        );
        _parameters['bb_std'] = OptimizationParameter(
          name: 'Standard Deviation',
          minValue: 1.5,
          maxValue: 2.5,
          step: 0.1,
          defaultValue: 2.0,
        );
        break;

      default:
        // Default parameters for other strategies
        _parameters['period'] = OptimizationParameter(
          name: 'Period',
          minValue: 10,
          maxValue: 50,
          step: 5,
          defaultValue: 20,
        );
        _parameters['threshold'] = OptimizationParameter(
          name: 'Threshold',
          minValue: 0.1,
          maxValue: 1.0,
          step: 0.1,
          defaultValue: 0.5,
        );
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Strategy Optimization'),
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
            Tab(icon: Icon(Icons.tune), text: 'Parameters'),
            Tab(icon: Icon(Icons.trending_up), text: 'Progress'),
            Tab(icon: Icon(Icons.compare), text: 'Results'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildParametersTab(),
                _buildProgressTab(),
                _buildResultsTab(),
              ],
            ),
    );
  }

  Widget _buildParametersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Basic Configuration Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Optimization Configuration',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // Symbol and Strategy selection
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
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
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedSymbol = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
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
                                _loadStrategyParameters(value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Optimization target
                    DropdownButtonFormField<String>(
                      initialValue: _optimizationTarget,
                      decoration: const InputDecoration(
                        labelText: 'Optimization Target',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'roi', child: Text('Maximize ROI')),
                        DropdownMenuItem(
                            value: 'sharpe',
                            child: Text('Maximize Sharpe Ratio')),
                        DropdownMenuItem(
                            value: 'profit_factor',
                            child: Text('Maximize Profit Factor')),
                        DropdownMenuItem(
                            value: 'min_drawdown',
                            child: Text('Minimize Drawdown')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _optimizationTarget = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Parameters Configuration Card
            if (_parameters.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Parameter Ranges',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 16),
                      ..._parameters.entries.map((entry) =>
                          _buildParameterCard(entry.key, entry.value)),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // Start Optimization Button
            ElevatedButton.icon(
              onPressed: _isOptimizing || _parameters.isEmpty
                  ? null
                  : _startOptimization,
              icon: _isOptimizing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.rocket_launch),
              label:
                  Text(_isOptimizing ? 'Optimizing...' : 'Start Optimization'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),

            if (_parameters.isEmpty) ...[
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
                          'Please select a strategy to configure optimization parameters.',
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

  Widget _buildParameterCard(String key, OptimizationParameter parameter) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    parameter.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  'Current: ${parameter.currentValue.toStringAsFixed(parameter.step < 1 ? 1 : 0)}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Range inputs
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: parameter.minValue.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Min',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    onChanged: (value) {
                      final min = double.tryParse(value);
                      if (min != null) {
                        parameter.minValue = min;
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: parameter.maxValue.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Max',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    onChanged: (value) {
                      final max = double.tryParse(value);
                      if (max != null) {
                        parameter.maxValue = max;
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: parameter.step.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Step',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    onChanged: (value) {
                      final step = double.tryParse(value);
                      if (step != null && step > 0) {
                        parameter.step = step;
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Estimated combinations
            Text(
              'Estimated combinations: ${parameter.estimatedCombinations}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressTab() {
    if (_currentOptimization == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.rocket_launch_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No optimization running',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Start an optimization to see progress here',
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
          // Progress Overview Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _currentOptimization!.isCompleted
                            ? Icons.check_circle
                            : _currentOptimization!.isRunning
                                ? Icons.hourglass_empty
                                : Icons.error,
                        color: _currentOptimization!.isCompleted
                            ? Colors.green
                            : _currentOptimization!.isRunning
                                ? Colors.blue
                                : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Optimization Progress',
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
                          color: _getStatusColor(_currentOptimization!.status)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                _getStatusColor(_currentOptimization!.status),
                          ),
                        ),
                        child: Text(
                          _currentOptimization!.status.toUpperCase(),
                          style: TextStyle(
                            color:
                                _getStatusColor(_currentOptimization!.status),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Progress bar
                  LinearProgressIndicator(
                    value: _currentOptimization!.progress / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getStatusColor(_currentOptimization!.status),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_currentOptimization!.progress.toStringAsFixed(1)}% Complete',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Current Best Results Card
          if (_currentOptimization!.foundViableParameters)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Best Results',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildProgressMetric(
                            'ROI',
                            '${_currentOptimization!.bestROI.toStringAsFixed(2)}%',
                            _currentOptimization!.bestROI > 0
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        Expanded(
                          child: _buildProgressMetric(
                            'Sharpe Ratio',
                            _currentOptimization!.bestSharpeRatio
                                .toStringAsFixed(2),
                            _currentOptimization!.bestSharpeRatio > 1
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Best parameters
                    const Text(
                      'Best Parameters:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    ..._currentOptimization!.bestParameters.entries
                        .map((entry) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(entry.key),
                                  Text(
                                    entry.value.toString(),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            )),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Optimization Steps
          if (_currentOptimization!.steps.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Optimization Steps',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        itemCount: _currentOptimization!.steps.length,
                        itemBuilder: (context, index) {
                          final step = _currentOptimization!.steps[index];
                          return _buildStepCard(step);
                        },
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

  Widget _buildProgressMetric(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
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

  Widget _buildStepCard(OptimizationStep step) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: step.isCompleted ? Colors.green : Colors.grey,
          child: Text(
            step.stepNumber.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text('Step ${step.stepNumber}'),
        subtitle: Text('ROI: ${step.roi.toStringAsFixed(2)}%'),
        trailing: step.isCompleted
            ? const Icon(Icons.check, color: Colors.green)
            : const Icon(Icons.hourglass_empty, color: Colors.grey),
      ),
    );
  }

  Widget _buildResultsTab() {
    if (_optimizationHistory.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No optimization results yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Complete optimizations will appear here',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _optimizationHistory.length,
      itemBuilder: (context, index) {
        final optimization = _optimizationHistory[index];
        return _buildOptimizationResultCard(optimization);
      },
    );
  }

  Widget _buildOptimizationResultCard(OptimizationResult optimization) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  optimization.foundViableParameters
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: optimization.foundViableParameters
                      ? Colors.green
                      : Colors.red,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Optimization ${optimization.optimizationId}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  optimization.status.toUpperCase(),
                  style: TextStyle(
                    color: _getStatusColor(optimization.status),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildResultMetric(
                    'ROI',
                    '${optimization.bestROI.toStringAsFixed(2)}%',
                    optimization.bestROI > 0 ? Colors.green : Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildResultMetric(
                    'Sharpe',
                    optimization.bestSharpeRatio.toStringAsFixed(2),
                    optimization.bestSharpeRatio > 1
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
                Expanded(
                  child: _buildResultMetric(
                    'Steps',
                    optimization.steps.length.toString(),
                    Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultMetric(String label, String value, Color color) {
    return Column(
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
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'running':
        return Colors.blue;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _startOptimization() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isOptimizing = true);

    try {
      // Create optimization configuration
      final config = {
        'symbol': _selectedSymbol,
        'strategy': _selectedStrategy,
        'start_date': _startDate.toIso8601String(),
        'end_date': _endDate.toIso8601String(),
        'initial_capital': _initialCapital,
        'target': _optimizationTarget,
        'parameters': _parameters.map((key, param) => MapEntry(key, {
              'min': param.minValue,
              'max': param.maxValue,
              'step': param.step,
            })),
      };

      LoggingService.instance.info(
        'Starting optimization: $_selectedStrategy on $_selectedSymbol',
        tag: 'StrategyOptimizationScreen',
        context: config,
      );

      // Use MCP tools for optimization
      final mcpService = ref.read(mcpServiceProvider);
      final result = await mcpService.callTool(
        toolName: 'optimize_parameters',
        arguments: config,
      );

      // Convert result to OptimizationResult model
      final optimizationResult = OptimizationResult.fromJson(result);

      setState(() {
        _currentOptimization = optimizationResult;
        if (optimizationResult.isCompleted) {
          _optimizationHistory.insert(0, optimizationResult);
        }
      });

      // Switch to progress tab
      _tabController.animateTo(1);

      LoggingService.instance.info(
        'Optimization completed successfully',
        tag: 'StrategyOptimizationScreen',
        context: {
          'optimization_id': optimizationResult.optimizationId,
          'best_roi': optimizationResult.bestROI,
          'steps': optimizationResult.steps.length,
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Optimization completed! Best ROI: ${optimizationResult.bestROI.toStringAsFixed(2)}%',
            ),
            backgroundColor: optimizationResult.foundViableParameters
                ? Colors.green
                : Colors.orange,
          ),
        );
      }
    } catch (e) {
      LoggingService.instance.error(
        'Optimization failed: $e',
        tag: 'StrategyOptimizationScreen',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Optimization failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isOptimizing = false);
    }
  }
}

/// Optimization parameter configuration
class OptimizationParameter {
  final String name;
  double minValue;
  double maxValue;
  double step;
  final double defaultValue;

  OptimizationParameter({
    required this.name,
    required this.minValue,
    required this.maxValue,
    required this.step,
    required this.defaultValue,
  });

  double get currentValue => defaultValue;

  int get estimatedCombinations {
    if (step <= 0) return 0;
    return ((maxValue - minValue) / step).ceil() + 1;
  }
}
