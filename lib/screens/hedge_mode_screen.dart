import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hedge_mode_provider.dart';
import '../widgets/hedge_position_card.dart';
import '../widgets/hedge_position_form.dart';
import '../widgets/hedge_analytics_widget.dart';
import '../utils/error_handler.dart';

/// Hedge Mode Interface Screen
///
/// Provides comprehensive hedge mode trading functionality:
/// - View and manage hedge positions (simultaneous LONG/SHORT)
/// - Create new hedge positions with different strategies
/// - Advanced stop-loss and take-profit management
/// - Real-time hedge ratio monitoring and rebalancing
/// - Risk management and analytics
class HedgeModeScreen extends ConsumerStatefulWidget {
  const HedgeModeScreen({super.key});

  @override
  ConsumerState<HedgeModeScreen> createState() => _HedgeModeScreenState();
}

class _HedgeModeScreenState extends ConsumerState<HedgeModeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Load hedge positions on screen init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(hedgeModeProvider.notifier).loadHedgePositions();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hedgeState = ref.watch(hedgeModeProvider);

    // Listen for errors and show snackbars
    ref.listen<HedgeModeState>(hedgeModeProvider, (previous, current) {
      if (current.error != null &&
          (previous?.error != current.error) &&
          mounted) {
        showErrorSnackbar(context, current.error!);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hedge Mode Trading'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.account_balance),
              text: 'Positions',
            ),
            Tab(
              icon: Icon(Icons.add_circle_outline),
              text: 'Create',
            ),
            Tab(
              icon: Icon(Icons.analytics),
              text: 'Analytics',
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: hedgeState.isLoading
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    ref.read(hedgeModeProvider.notifier).refresh();
                  },
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'close_all',
                child: ListTile(
                  leading: Icon(Icons.close_fullscreen),
                  title: Text('Close All Positions'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'rebalance_all',
                child: ListTile(
                  leading: Icon(Icons.balance),
                  title: Text('Rebalance All'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPositionsTab(hedgeState),
          _buildCreateTab(),
          _buildAnalyticsTab(hedgeState),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                _tabController.animateTo(1);
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildPositionsTab(HedgeModeState hedgeState) {
    if (hedgeState.isLoading && hedgeState.positions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (hedgeState.positions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No Hedge Positions',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first hedge position to start trading',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                _tabController.animateTo(1);
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Hedge Position'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(hedgeModeProvider.notifier).refresh(),
      child: Column(
        children: [
          // Summary Card
          _buildSummaryCard(hedgeState),

          // Positions List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: hedgeState.positions.length,
              itemBuilder: (context, index) {
                final position = hedgeState.positions[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HedgePositionCard(
                    position: position,
                    onClose: () => _closePosition(position.symbol),
                    onRebalance: () => _rebalancePosition(position.symbol),
                    onSetStopLoss: (side) =>
                        _showStopLossDialog(position.symbol, side),
                    onSetTakeProfit: (side) =>
                        _showTakeProfitDialog(position.symbol, side),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(HedgeModeState hedgeState) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.dashboard,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Hedge Portfolio Summary',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryItem(
                      'Active Positions',
                      '${hedgeState.activePositionsCount}',
                      Icons.account_balance,
                    ),
                  ),
                  Expanded(
                    child: _buildSummaryItem(
                      'Fully Hedged',
                      '${hedgeState.fullyHedgedCount}',
                      Icons.shield,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryItem(
                      'Total PnL',
                      '\$${hedgeState.totalPnl.toStringAsFixed(2)}',
                      Icons.trending_up,
                      valueColor:
                          hedgeState.totalPnl >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                  Expanded(
                    child: _buildSummaryItem(
                      'Total Margin',
                      '\$${hedgeState.totalMargin.toStringAsFixed(2)}',
                      Icons.account_balance_wallet,
                    ),
                  ),
                ],
              ),
              if (hedgeState.positionsNeedingRebalance.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${hedgeState.positionsNeedingRebalance.length} positions need rebalancing',
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _handleMenuAction('rebalance_all'),
                        child: const Text('Rebalance All'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon,
      {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Theme.of(context).colorScheme.outline),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
        ),
      ],
    );
  }

  Widget _buildCreateTab() {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: HedgePositionForm(),
    );
  }

  Widget _buildAnalyticsTab(HedgeModeState hedgeState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hedge Analytics',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          // Risk Overview
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.security,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Risk Overview',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildRiskMetrics(hedgeState),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Individual Position Analytics
          if (hedgeState.positions.isNotEmpty) ...[
            Text(
              'Position Analytics',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ...hedgeState.positions.map((position) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HedgeAnalyticsWidget(position: position),
                )),
          ],
        ],
      ),
    );
  }

  Widget _buildRiskMetrics(HedgeModeState hedgeState) {
    final highRiskCount = hedgeState.highRiskPositions.length;
    final totalPositions = hedgeState.positions.length;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildRiskItem(
                'High Risk Positions',
                '$highRiskCount / $totalPositions',
                highRiskCount > 0 ? Colors.red : Colors.green,
              ),
            ),
            Expanded(
              child: _buildRiskItem(
                'Hedge Effectiveness',
                '${((hedgeState.fullyHedgedCount / (totalPositions > 0 ? totalPositions : 1)) * 100).toStringAsFixed(1)}%',
                hedgeState.fullyHedgedCount == totalPositions
                    ? Colors.green
                    : Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildRiskItem(
                'Positions Needing Rebalance',
                '${hedgeState.positionsNeedingRebalance.length}',
                hedgeState.positionsNeedingRebalance.isEmpty
                    ? Colors.green
                    : Colors.orange,
              ),
            ),
            Expanded(
              child: _buildRiskItem(
                'Portfolio Correlation',
                'N/A', // This would come from analytics
                Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRiskItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }

  void _handleMenuAction(String action) async {
    HapticFeedback.lightImpact();

    switch (action) {
      case 'close_all':
        final confirmed = await _showConfirmDialog(
          'Close All Positions',
          'Are you sure you want to close all hedge positions? This action cannot be undone.',
        );
        if (confirmed) {
          await ref.read(hedgeModeProvider.notifier).closeAllHedgePositions();
        }
        break;

      case 'rebalance_all':
        final confirmed = await _showConfirmDialog(
          'Rebalance All Positions',
          'This will rebalance all positions to their target hedge ratios.',
        );
        if (confirmed) {
          await ref
              .read(hedgeModeProvider.notifier)
              .rebalanceAllHedgePositions();
        }
        break;
    }
  }

  Future<void> _closePosition(String symbol) async {
    final confirmed = await _showConfirmDialog(
      'Close Hedge Position',
      'Are you sure you want to close the hedge position for $symbol?',
    );

    if (confirmed) {
      await ref
          .read(hedgeModeProvider.notifier)
          .closeHedgePosition(symbol: symbol);
    }
  }

  Future<void> _rebalancePosition(String symbol) async {
    await ref
        .read(hedgeModeProvider.notifier)
        .rebalanceHedgePosition(symbol: symbol);
  }

  void _showStopLossDialog(String symbol, String side) {
    // This would show a dialog to configure stop-loss
    // Implementation would be similar to the form widgets
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set Stop-Loss for $symbol ($side)'),
        content: const Text('Stop-loss configuration dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Set Stop-Loss'),
          ),
        ],
      ),
    );
  }

  void _showTakeProfitDialog(String symbol, String side) {
    // This would show a dialog to configure take-profit
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set Take-Profit for $symbol ($side)'),
        content: const Text('Take-profit configuration dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Set Take-Profit'),
          ),
        ],
      ),
    );
  }

  Future<bool> _showConfirmDialog(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    return result ?? false;
  }
}
