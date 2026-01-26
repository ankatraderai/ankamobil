/// Enhanced Backtesting Screen
///
/// Advanced backtesting interface that integrates both REST API and MCP tools
/// Provides comprehensive backtesting, optimization, and strategy comparison
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/backtest.dart';
import '../models/mcp_backtest_models.dart' as mcp;
import '../models/optimization.dart';
import '../providers/backtest_provider.dart';
import '../providers/services_provider.dart';
import '../services/mcp_backtesting_service.dart';
import '../l10n/l10n_export.dart';
import 'backtest_results_screen.dart';
import 'optimization_results_screen.dart';

/// Enhanced Backtesting Screen
///
/// Provides access to both REST API and MCP backtesting tools
class EnhancedBacktestingScreen extends ConsumerStatefulWidget {
  const EnhancedBacktestingScreen({super.key});

  @override
  ConsumerState<EnhancedBacktestingScreen> createState() =>
      _EnhancedBacktestingScreenState();
}

class _EnhancedBacktestingScreenState
    extends ConsumerState<EnhancedBacktestingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Form controllers
  final _symbolController = TextEditingController(text: 'BTCUSDT');
  final _initialCapitalController = TextEditingController(text: '10000');

  // Form state
  String _selectedStrategy = 'rsi_scalping';
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  String _backtestingMode = 'rest'; // 'rest' or 'mcp'

  // Strategy comparison
  final List<String> _selectedStrategies = ['rsi_scalping'];

  // Current results
  BacktestResult? _currentBacktestResult;
  OptimizationResult? _currentOptimizationResult;
  Map<String, dynamic>? _currentComparisonResult;

  // Progress tracking
  bool _isRunningBacktest = false;
  final bool _isRunningOptimization = false;
  final bool _isRunningComparison = false;
  double _progress = 0.0;
  String _progressMessage = '';

  @override
  void initState() {
    super.initState();
    // NEW - Task 23: Add walk-forward and comparison tabs
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _symbolController.dispose();
    _initialCapitalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Enhanced Backtesting'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.analytics), text: 'Backtest'),
            Tab(icon: Icon(Icons.tune), text: 'Optimize'),
            Tab(icon: Icon(Icons.compare), text: 'Compare'),
            Tab(icon: Icon(Icons.settings), text: 'Tools'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBacktestTab(theme, l10n),
          _buildOptimizeTab(theme, l10n),
          _buildCompareTab(theme, l10n),
          _buildToolsTab(theme, l10n),
        ],
      ),
    );
  }

  Widget _buildBacktestTab(ThemeData theme, L10n l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mode Selection Card
          _buildModeSelectionCard(theme, l10n),
          const SizedBox(height: 16),

          // Configuration Card
          _buildBacktestConfigCard(theme, l10n),
          const SizedBox(height: 16),

          // Run Button
          FilledButton.icon(
            onPressed: _isRunningBacktest ? null : () => _runBacktest(l10n),
            icon: _isRunningBacktest
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.play_arrow),
            label: Text(_isRunningBacktest
                ? 'Running...'
                : 'Run ${_backtestingMode.toUpperCase()} Backtest'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),

          // Progress indicator
          if (_isRunningBacktest) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    LinearProgressIndicator(value: _progress),
                    const SizedBox(height: 8),
                    Text(_progressMessage),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Results
          if (_currentBacktestResult != null) ...[
            _buildBacktestResultsCard(theme, l10n, _currentBacktestResult!),
          ],
        ],
      ),
    );
  }

  Widget _buildOptimizeTab(ThemeData theme, L10n l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mode Selection Card
          _buildModeSelectionCard(theme, l10n),
          const SizedBox(height: 16),

          // Optimization Configuration Card
          _buildOptimizationConfigCard(theme, l10n),
          const SizedBox(height: 16),

          // Run Button
          FilledButton.icon(
            onPressed:
                _isRunningOptimization ? null : () => _runOptimization(l10n),
            icon: _isRunningOptimization
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.tune),
            label: Text(_isRunningOptimization
                ? 'Optimizing...'
                : 'Run ${_backtestingMode.toUpperCase()} Optimization'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),

          // Progress indicator
          if (_isRunningOptimization) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    LinearProgressIndicator(value: _progress),
                    const SizedBox(height: 8),
                    Text(_progressMessage),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Results
          if (_currentOptimizationResult != null) ...[
            _buildOptimizationResultsCard(
                theme, l10n, _currentOptimizationResult!),
          ],
        ],
      ),
    );
  }

  Widget _buildCompareTab(ThemeData theme, L10n l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mode Selection Card
          _buildModeSelectionCard(theme, l10n),
          const SizedBox(height: 16),

          // Strategy Selection Card
          _buildStrategyComparisonCard(theme, l10n),
          const SizedBox(height: 16),

          // Configuration Card
          _buildComparisonConfigCard(theme, l10n),
          const SizedBox(height: 16),

          // Run Button
          FilledButton.icon(
            onPressed: _isRunningComparison ? null : () => _runComparison(l10n),
            icon: _isRunningComparison
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.compare),
            label: Text(_isRunningComparison
                ? 'Comparing...'
                : 'Compare Strategies (${_backtestingMode.toUpperCase()})'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),

          // Progress indicator
          if (_isRunningComparison) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    LinearProgressIndicator(value: _progress),
                    const SizedBox(height: 8),
                    Text(_progressMessage),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Results
          if (_currentComparisonResult != null) ...[
            _buildComparisonResultsCard(theme, l10n, _currentComparisonResult!),
          ],
        ],
      ),
    );
  }

  Widget _buildToolsTab(ThemeData theme, L10n l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // MCP Tools Info Card
          _buildMCPToolsInfoCard(theme, l10n),
          const SizedBox(height: 16),

          // Available Strategies Card
          _buildAvailableStrategiesCard(theme, l10n),
          const SizedBox(height: 16),

          // Performance Comparison Card
          _buildPerformanceComparisonCard(theme, l10n),
        ],
      ),
    );
  }

  Widget _buildModeSelectionCard(ThemeData theme, L10n l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Backtesting Mode',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _backtestingMode = 'rest';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _backtestingMode == 'rest'
                              ? theme.colorScheme.primary
                              : theme.dividerColor,
                          width: _backtestingMode == 'rest' ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: _backtestingMode == 'rest'
                            ? theme.colorScheme.primaryContainer
                                .withValues(alpha: 0.2)
                            : null,
                      ),
                      child: Row(
                        children: [
                          Radio<String>(
                            value: 'rest',
                            groupValue: _backtestingMode,
                            onChanged: (value) {
                              setState(() {
                                _backtestingMode = value!;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'REST API',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Traditional backtesting service',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _backtestingMode = 'mcp';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _backtestingMode == 'mcp'
                              ? theme.colorScheme.primary
                              : theme.dividerColor,
                          width: _backtestingMode == 'mcp' ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: _backtestingMode == 'mcp'
                            ? theme.colorScheme.primaryContainer
                                .withValues(alpha: 0.2)
                            : null,
                      ),
                      child: Row(
                        children: [
                          Radio<String>(
                            value: 'mcp',
                            groupValue: _backtestingMode,
                            onChanged: (value) {
                              setState(() {
                                _backtestingMode = value!;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'MCP Tools',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Direct MCP tool access',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _backtestingMode == 'mcp'
                    ? theme.colorScheme.primaryContainer.withValues(alpha: 0.3)
                    : theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    _backtestingMode == 'mcp' ? Icons.flash_on : Icons.api,
                    color: _backtestingMode == 'mcp'
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _backtestingMode == 'mcp'
                          ? 'Using MCP tools for direct backend access with 80+ trading tools'
                          : 'Using REST API for traditional backtesting workflow',
                      style: theme.textTheme.bodySmall,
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

  Widget _buildBacktestConfigCard(ThemeData theme, L10n l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Backtest Configuration',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Symbol
            TextFormField(
              controller: _symbolController,
              decoration: const InputDecoration(
                labelText: 'Symbol',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.currency_bitcoin),
              ),
            ),
            const SizedBox(height: 16),

            // Strategy
            DropdownButtonFormField<String>(
              initialValue: _selectedStrategy,
              decoration: const InputDecoration(
                labelText: 'Strategy',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.psychology),
              ),
              items: [
                'rsi_scalping',
                'macd_crossover',
                'bollinger_bands',
                'moving_average_crossover',
                'mean_reversion',
                'momentum_strategy',
              ].map((strategy) {
                return DropdownMenuItem(
                  value: strategy,
                  child: Text(strategy.replaceAll('_', ' ').toUpperCase()),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStrategy = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Date Range
            Row(
              children: [
                Expanded(
                  child: _buildDateField(
                    theme,
                    'Start Date',
                    _startDate,
                    (date) => setState(() => _startDate = date),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDateField(
                    theme,
                    'End Date',
                    _endDate,
                    (date) => setState(() => _endDate = date),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Initial Capital
            TextFormField(
              controller: _initialCapitalController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Initial Capital',
                border: OutlineInputBorder(),
                prefixText: '\$ ',
                prefixIcon: Icon(Icons.account_balance_wallet),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptimizationConfigCard(ThemeData theme, L10n l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Optimization Configuration',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Basic config (reuse from backtest)
            _buildBacktestConfigCard(theme, l10n),
            const SizedBox(height: 16),

            // Optimization specific settings
            Text(
              'Optimization Settings',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: 'grid_search',
              decoration: const InputDecoration(
                labelText: 'Optimization Method',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                    value: 'grid_search', child: Text('Grid Search')),
                DropdownMenuItem(value: 'random', child: Text('Random Search')),
                DropdownMenuItem(
                    value: 'bayesian', child: Text('Bayesian Optimization')),
              ],
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: 'sharpe_ratio',
              decoration: const InputDecoration(
                labelText: 'Objective',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                    value: 'sharpe_ratio', child: Text('Sharpe Ratio')),
                DropdownMenuItem(value: 'total_pnl', child: Text('Total P&L')),
                DropdownMenuItem(value: 'win_rate', child: Text('Win Rate')),
              ],
              onChanged: (value) {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStrategyComparisonCard(ThemeData theme, L10n l10n) {
    final availableStrategies = [
      'rsi_scalping',
      'macd_crossover',
      'bollinger_bands',
      'moving_average_crossover',
      'mean_reversion',
      'momentum_strategy',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Strategy Selection',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...availableStrategies.map((strategy) {
              return CheckboxListTile(
                title: Text(strategy.replaceAll('_', ' ').toUpperCase()),
                value: _selectedStrategies.contains(strategy),
                onChanged: (selected) {
                  setState(() {
                    if (selected == true) {
                      _selectedStrategies.add(strategy);
                    } else {
                      _selectedStrategies.remove(strategy);
                    }
                  });
                },
              );
            }),
            const SizedBox(height: 8),
            Text(
              'Selected: ${_selectedStrategies.length} strategies',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonConfigCard(ThemeData theme, L10n l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Comparison Configuration',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Symbol and dates (reuse basic config)
            TextFormField(
              controller: _symbolController,
              decoration: const InputDecoration(
                labelText: 'Symbol',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildDateField(
                    theme,
                    'Start Date',
                    _startDate,
                    (date) => setState(() => _startDate = date),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDateField(
                    theme,
                    'End Date',
                    _endDate,
                    (date) => setState(() => _endDate = date),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _initialCapitalController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Initial Capital',
                border: OutlineInputBorder(),
                prefixText: '\$ ',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMCPToolsInfoCard(ThemeData theme, L10n l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flash_on, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'MCP Tools Integration',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'This enhanced backtesting interface provides direct access to MCP (Model Context Protocol) tools, offering:',
            ),
            const SizedBox(height: 12),
            ...[
              '• Direct access to 80+ trading tools',
              '• Real-time backtesting with MCP backend',
              '• Advanced parameter optimization',
              '• Multi-strategy comparison',
              '• Enhanced performance metrics',
              '• Seamless integration with existing workflows',
            ].map((feature) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(feature),
                )),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Switch between REST API and MCP modes to compare performance and capabilities.',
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

  Widget _buildAvailableStrategiesCard(ThemeData theme, L10n l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available Strategies',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
                'The following strategies are available for backtesting:'),
            const SizedBox(height: 12),
            ...[
              (
                'RSI Scalping',
                'Short-term trades based on RSI overbought/oversold levels'
              ),
              (
                'MACD Crossover',
                'Trend following using MACD signal crossovers'
              ),
              (
                'Bollinger Bands',
                'Mean reversion strategy using Bollinger Band boundaries'
              ),
              (
                'Moving Average Crossover',
                'Classic trend following with MA crossovers'
              ),
              (
                'Mean Reversion',
                'Statistical arbitrage based on price mean reversion'
              ),
              (
                'Momentum Strategy',
                'Trend continuation based on price momentum'
              ),
            ].map((strategy) => ListTile(
                  leading: const Icon(Icons.psychology),
                  title: Text(strategy.$1),
                  subtitle: Text(strategy.$2),
                  dense: true,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceComparisonCard(ThemeData theme, L10n l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance Comparison: REST vs MCP',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Table(
              border: TableBorder.all(color: theme.dividerColor),
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                  ),
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Feature',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('REST API',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('MCP Tools',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                ...[
                  ('Speed', 'Standard', 'Faster'),
                  ('Tools Available', '~20', '80+'),
                  ('Real-time Data', 'Limited', 'Full Access'),
                  ('Customization', 'Basic', 'Advanced'),
                  ('Integration', 'REST Endpoints', 'Direct Backend'),
                ].map((row) => TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(row.$1),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(row.$2),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(row.$3),
                        ),
                      ],
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField(
    ThemeData theme,
    String label,
    DateTime currentDate,
    Function(DateTime) onDateSelected,
  ) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: currentDate,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (date != null) {
          onDateSelected(date);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(DateFormat('MMM dd, yyyy').format(currentDate)),
      ),
    );
  }

  Widget _buildBacktestResultsCard(
      ThemeData theme, L10n l10n, BacktestResult result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Backtest Results',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(_backtestingMode.toUpperCase()),
                  backgroundColor: _backtestingMode == 'mcp'
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.secondaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Total P&L',
                    '\$${result.metrics.totalPnl.toStringAsFixed(2)}',
                    result.metrics.totalPnl > 0 ? Colors.green : Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Win Rate',
                    '${result.metrics.winRate.toStringAsFixed(1)}%',
                    result.metrics.winRate > 50 ? Colors.green : Colors.orange,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Sharpe Ratio',
                    result.metrics.sharpeRatio.toStringAsFixed(2),
                    result.metrics.sharpeRatio > 1
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => BacktestResultsScreen(
                            backtestId: result.id,
                            initialResult: _convertToMCPBacktestResult(result),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility),
                    label: const Text('View Details'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _exportBacktestResults(result),
                    icon: const Icon(Icons.download),
                    label: const Text('Export'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptimizationResultsCard(
      ThemeData theme, L10n l10n, OptimizationResult result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Optimization Results',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(_backtestingMode.toUpperCase()),
                  backgroundColor: _backtestingMode == 'mcp'
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.secondaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (result.bestParameters != null) ...[
              Text(
                'Best Parameters:',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(result.bestParameters!.getFormattedParameters()),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricItem(
                      'Best Score',
                      result.bestParameters!.score.toStringAsFixed(4),
                      Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      'Win Rate',
                      '${result.bestParameters!.winRate.toStringAsFixed(1)}%',
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      'Total P&L',
                      '\$${result.bestParameters!.totalPnl.toStringAsFixed(2)}',
                      result.bestParameters!.totalPnl > 0
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => OptimizationResultsScreen(
                      optimizationId: result.id,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.visibility),
              label: const Text('View Detailed Results'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonResultsCard(
      ThemeData theme, L10n l10n, Map<String, dynamic> result) {
    final strategies = result['strategies'] as List<dynamic>? ?? [];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Strategy Comparison Results',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(_backtestingMode.toUpperCase()),
                  backgroundColor: _backtestingMode == 'mcp'
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.secondaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Compared ${strategies.length} strategies:',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...strategies.take(3).map((strategy) {
              final strategyData = strategy as Map<String, dynamic>;
              final name = strategyData['name'] ?? 'Unknown';
              final pnl = strategyData['total_pnl']?.toDouble() ?? 0.0;
              final winRate = strategyData['win_rate']?.toDouble() ?? 0.0;

              return ListTile(
                leading: Icon(
                  pnl > 0 ? Icons.trending_up : Icons.trending_down,
                  color: pnl > 0 ? Colors.green : Colors.red,
                ),
                title: Text(name.toString().replaceAll('_', ' ').toUpperCase()),
                subtitle: Text('Win Rate: ${winRate.toStringAsFixed(1)}%'),
                trailing: Text(
                  '\$${pnl.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: pnl > 0 ? Colors.green : Colors.red,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Future<void> _runBacktest(L10n l10n) async {
    setState(() {
      _isRunningBacktest = true;
      _progress = 0.0;
      _progressMessage = 'Initializing backtest...';
    });

    try {
      HapticFeedback.mediumImpact();

      final symbol = _symbolController.text;
      final initialCapital =
          double.tryParse(_initialCapitalController.text) ?? 10000.0;

      setState(() {
        _progress = 0.2;
        _progressMessage = 'Fetching historical data...';
      });

      if (_backtestingMode == 'mcp') {
        // Use MCP tools
        final mcpService =
            MCPBacktestingService(ref.read(mcpToolsServiceProvider));

        setState(() {
          _progress = 0.4;
          _progressMessage = 'Running MCP backtest...';
        });

        final mcpResult = await mcpService.runBacktest(
          symbol: symbol,
          strategy: _selectedStrategy,
          startDate: _startDate,
          endDate: _endDate,
          initialCapital: initialCapital,
        );

        setState(() {
          _progress = 0.8;
          _progressMessage = 'Processing results...';
        });

        final config = BacktestConfig(
          symbol: symbol,
          strategy: _selectedStrategy,
          startDate: _startDate,
          endDate: _endDate,
          initialCapital: initialCapital,
        );

        final result = mcpService.convertMCPBacktestResult(mcpResult, config);

        setState(() {
          _currentBacktestResult = result;
          _progress = 1.0;
          _progressMessage = 'Complete!';
        });
      } else {
        // Use REST API
        setState(() {
          _progress = 0.4;
          _progressMessage = 'Running REST backtest...';
        });

        final config = BacktestConfig(
          symbol: symbol,
          strategy: _selectedStrategy,
          startDate: _startDate,
          endDate: _endDate,
          initialCapital: initialCapital,
        );

        final backtestId =
            await ref.read(backtestRunnerProvider.notifier).run(config);

        setState(() {
          _progress = 0.7;
          _progressMessage = 'Fetching results...';
        });

        final result =
            await ref.read(backtestResultProvider(backtestId).future);

        setState(() {
          _currentBacktestResult = result;
          _progress = 1.0;
          _progressMessage = 'Complete!';
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${_backtestingMode.toUpperCase()} backtest completed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backtest failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isRunningBacktest = false;
      });
    }
  }

  Future<void> _runOptimization(L10n l10n) async {
    try {
      HapticFeedback.mediumImpact();

      final symbol = _symbolController.text;
      final initialCapital =
          double.tryParse(_initialCapitalController.text) ?? 10000.0;

      if (_backtestingMode == 'mcp') {
        // Use MCP tools
        final mcpService =
            MCPBacktestingService(ref.read(mcpToolsServiceProvider));

        // Get default parameter ranges for the strategy
        final parameterRanges =
            await mcpService.getDefaultParameterRanges(_selectedStrategy);

        final mcpResult = await mcpService.optimizeParameters(
          symbol: symbol,
          strategy: _selectedStrategy,
          startDate: _startDate,
          endDate: _endDate,
          parameterRanges:
              parameterRanges.map((range) => range.toJson()).toList(),
          initialCapital: initialCapital,
        );

        final config = OptimizationConfig(
          strategyName: _selectedStrategy,
          symbol: symbol,
          startDate: _startDate,
          endDate: _endDate,
          parameterRanges: parameterRanges,
          initialCapital: initialCapital,
        );

        final result =
            mcpService.convertMCPOptimizationResult(mcpResult, config);

        setState(() {
          _currentOptimizationResult = result;
        });
      } else {
        // Use REST API - would need to implement optimization config form
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('REST API optimization requires parameter configuration'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${_backtestingMode.toUpperCase()} optimization completed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Optimization failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _runComparison(L10n l10n) async {
    try {
      HapticFeedback.mediumImpact();

      if (_selectedStrategies.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select at least one strategy to compare'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final symbol = _symbolController.text;
      final initialCapital =
          double.tryParse(_initialCapitalController.text) ?? 10000.0;

      if (_backtestingMode == 'mcp') {
        // Use MCP tools
        final mcpService =
            MCPBacktestingService(ref.read(mcpToolsServiceProvider));

        final result = await mcpService.compareStrategies(
          symbol: symbol,
          strategies: _selectedStrategies,
          startDate: _startDate,
          endDate: _endDate,
          initialCapital: initialCapital,
        );

        setState(() {
          _currentComparisonResult = result;
        });
      } else {
        // For REST API, we'd need to run multiple backtests
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('REST API comparison requires individual backtests'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${_backtestingMode.toUpperCase()} strategy comparison completed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Strategy comparison failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Converts a regular BacktestResult to MCP BacktestResult format
  mcp.BacktestResult _convertToMCPBacktestResult(BacktestResult result) {
    // Convert trades
    final mcpTrades = result.trades
        .map((trade) => mcp.BacktestTrade(
              id: '${result.id}_${trade.entryTime.millisecondsSinceEpoch}',
              symbol: result.config.symbol,
              side: trade.side,
              entryPrice: trade.entryPrice,
              exitPrice: trade.exitPrice,
              size: trade.quantity,
              entryTime: trade.entryTime,
              exitTime: trade.exitTime,
              pnl: trade.pnl,
              pnlPercent: trade.pnlPercent,
            ))
        .toList();

    return mcp.BacktestResult(
      roi: result.metrics.totalPnlPercent,
      sharpeRatio: result.metrics.sharpeRatio,
      maxDrawdown: result.metrics.maxDrawdownPercent,
      totalTrades: result.metrics.totalTrades,
      winRate: result.metrics.winRate,
      profitFactor: result.metrics.profitFactor,
      trades: mcpTrades,
    );
  }

  /// Export backtest results to CSV
  Future<void> _exportBacktestResults(BacktestResult result) async {
    try {
      final csv = StringBuffer();

      // Header
      csv.writeln('Backtest Results Export');
      csv.writeln('Generated: ${DateTime.now()}');
      csv.writeln('Symbol: ${result.config.symbol}');
      csv.writeln('Strategy: ${result.config.strategy}');
      csv.writeln(
          'Period: ${DateFormat('yyyy-MM-dd').format(result.config.startDate)} to ${DateFormat('yyyy-MM-dd').format(result.config.endDate)}');
      csv.writeln('');

      // Metrics
      csv.writeln('Metrics');
      csv.writeln('Total P&L,${result.metrics.totalPnl}');
      csv.writeln('Total P&L %,${result.metrics.totalPnlPercent}');
      csv.writeln('Win Rate,${result.metrics.winRate}');
      csv.writeln('Sharpe Ratio,${result.metrics.sharpeRatio}');
      csv.writeln('Max Drawdown,${result.metrics.maxDrawdown}');
      csv.writeln('Max Drawdown %,${result.metrics.maxDrawdownPercent}');
      csv.writeln('Total Trades,${result.metrics.totalTrades}');
      csv.writeln('Winning Trades,${result.metrics.winningTrades}');
      csv.writeln('Losing Trades,${result.metrics.losingTrades}');
      csv.writeln('Profit Factor,${result.metrics.profitFactor}');
      csv.writeln('');

      // Trades
      csv.writeln('Trades');
      csv.writeln(
          'Entry Time,Exit Time,Side,Entry Price,Exit Price,Quantity,P&L,P&L %');
      for (final trade in result.trades) {
        csv.writeln(
            '${trade.entryTime},${trade.exitTime},${trade.side},${trade.entryPrice},${trade.exitPrice},${trade.quantity},${trade.pnl},${trade.pnlPercent}');
      }

      // Copy to clipboard
      await Clipboard.setData(ClipboardData(text: csv.toString()));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Results exported to clipboard'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
