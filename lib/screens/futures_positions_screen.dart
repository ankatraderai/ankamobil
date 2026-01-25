import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_theme.dart';
import '../models/futures_position.dart';
import '../models/websocket_event.dart';
import '../providers/futures_provider.dart';
import '../providers/websocket_provider.dart';
import '../providers/services_provider.dart';
import '../widgets/funding_rate_widget.dart';

/// Futures Positions Screen
///
/// Displays futures positions with enhanced information:
/// - Mark price and liquidation price
/// - Total PnL (realized + unrealized)
/// - Liquidation warnings
/// - Bulk actions (Close All, Close Losing, Close Profitable)
/// - Advanced features: Funding rates, liquidation monitoring, position calculator
class FuturesPositionsScreen extends ConsumerStatefulWidget {
  const FuturesPositionsScreen({super.key});

  @override
  ConsumerState<FuturesPositionsScreen> createState() =>
      _FuturesPositionsScreenState();
}

class _FuturesPositionsScreenState extends ConsumerState<FuturesPositionsScreen>
    with SingleTickerProviderStateMixin {
  final String _selectedExchange = 'kucoin';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await ref
        .read(futuresPositionsProvider(exchange: _selectedExchange).notifier)
        .refresh();
  }

  Future<void> _closePosition(String symbol) async {
    HapticFeedback.heavyImpact();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Position'),
        content: Text('Are you sure you want to close $symbol?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.lossRed,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref
          .read(futuresPositionsProvider(exchange: _selectedExchange).notifier)
          .closePosition(symbol);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Position $symbol closed successfully'),
            backgroundColor: AppTheme.profitGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.lossRed,
          ),
        );
      }
    }
  }

  Future<void> _closeAllPositions() async {
    HapticFeedback.heavyImpact();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close All Positions'),
        content: const Text(
          'Are you sure you want to close ALL open positions? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.lossRed,
            ),
            child: const Text('Close All'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final results = await ref
          .read(futuresPositionsProvider(exchange: _selectedExchange).notifier)
          .closeAll();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Closed ${results.length} positions'),
            backgroundColor: AppTheme.profitGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.lossRed,
          ),
        );
      }
    }
  }

  Future<void> _closeLosingPositions() async {
    HapticFeedback.mediumImpact();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Losing Positions'),
        content: const Text(
          'Close all positions with negative P&L?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.lossRed,
            ),
            child: const Text('Close Losing'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final results = await ref
          .read(futuresPositionsProvider(exchange: _selectedExchange).notifier)
          .closeLosingPositions();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Closed ${results.length} losing positions'),
            backgroundColor: AppTheme.profitGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.lossRed,
          ),
        );
      }
    }
  }

  Future<void> _closeProfitablePositions() async {
    HapticFeedback.mediumImpact();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Profitable Positions'),
        content: const Text(
          'Close all positions with positive P&L?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.profitGreen,
            ),
            child: const Text('Close Profitable'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final results = await ref
          .read(futuresPositionsProvider(exchange: _selectedExchange).notifier)
          .closeProfitablePositions();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Closed ${results.length} profitable positions'),
            backgroundColor: AppTheme.profitGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.lossRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final positionsAsync =
        ref.watch(futuresPositionsProvider(exchange: _selectedExchange));

    // Watch WebSocket connection status
    final wsConnectionStatus = ref.watch(websocketConnectionStateProvider);

    // Setup WebSocket listeners in build method (Riverpod requirement)
    ref.listen(positionUpdatesStreamProvider, (previous, next) {
      next.whenData((positionUpdate) {
        // Refresh positions when we get position updates
        ref.invalidate(futuresPositionsProvider(exchange: _selectedExchange));
      });
    });

    ref.listen(tradeExecutionStreamProvider, (previous, next) {
      next.whenData((tradeUpdate) {
        // Refresh positions when trades are executed
        ref.invalidate(futuresPositionsProvider(exchange: _selectedExchange));
      });
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('XFutures Trading'),
        actions: [
          // WebSocket connection indicator
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: Icon(
              wsConnectionStatus == WebSocketConnectionState.connected
                  ? Icons.wifi
                  : Icons.wifi_off,
              color: wsConnectionStatus == WebSocketConnectionState.connected
                  ? Colors.green
                  : Colors.red,
              size: 20,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.account_balance_wallet), text: 'Positions'),
            Tab(icon: Icon(Icons.security), text: 'Risk Monitor'),
            Tab(icon: Icon(Icons.calculate), text: 'Calculator'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPositionsTab(positionsAsync),
          _buildRiskMonitorTab(positionsAsync),
          _buildCalculatorTab(positionsAsync),
        ],
      ),
    );
  }

  Widget _buildPositionsTab(
      AsyncValue<FuturesPositionsResponse> positionsAsync) {
    return positionsAsync.when(
      data: (response) {
        if (response.positions.isEmpty) {
          return _buildEmptyState(Theme.of(context));
        }

        final losingCount = response.positions.where((p) => p.isLoss).length;
        final profitableCount =
            response.positions.where((p) => p.isProfit).length;

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildSummaryCard(Theme.of(context), response, losingCount,
                        profitableCount),
                    const SizedBox(height: 16),
                    // Funding Rate Widget (NEW - Task 19.1)
                    if (response.positions.isNotEmpty) ...[
                      FundingRateWidget(
                        exchange: _selectedExchange,
                        pair: response.positions.first.symbol,
                        compact: false,
                        showAlertButton: true,
                      ),
                      const SizedBox(height: 16),
                    ],
                    ...response.positions.map((position) =>
                        _buildPositionCard(Theme.of(context), position)),
                  ],
                ),
              ),
            ),
            if (response.positions.isNotEmpty)
              _buildActionButtons(Theme.of(context), response),
          ],
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stack) => _buildErrorState(Theme.of(context), error),
    );
  }

  Widget _buildRiskMonitorTab(
      AsyncValue<FuturesPositionsResponse> positionsAsync) {
    return positionsAsync.when(
      data: (response) {
        if (response.positions.isEmpty) {
          return _buildEmptyState(Theme.of(context));
        }

        final nearLiquidationPositions =
            response.positions.where((p) => p.isNearLiquidation).toList();

        final highRiskPositions =
            response.positions.where((p) => p.leverage > 10).toList();

        return RefreshIndicator(
          onRefresh: _onRefresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildRiskSummaryCard(
                  response, nearLiquidationPositions, highRiskPositions),
              const SizedBox(height: 16),
              if (nearLiquidationPositions.isNotEmpty) ...[
                _buildSectionHeader('⚠️ Near Liquidation', Colors.red),
                const SizedBox(height: 8),
                ...nearLiquidationPositions
                    .map((position) => _buildRiskPositionCard(position, true)),
                const SizedBox(height: 16),
              ],
              if (highRiskPositions.isNotEmpty) ...[
                _buildSectionHeader('🔥 High Leverage', Colors.orange),
                const SizedBox(height: 8),
                ...highRiskPositions
                    .map((position) => _buildRiskPositionCard(position, false)),
              ],
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(Theme.of(context), error),
    );
  }

  Widget _buildCalculatorTab(
      AsyncValue<FuturesPositionsResponse> positionsAsync) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildPositionSizeCalculator(),
          const SizedBox(height: 16),
          _buildLiquidationCalculator(),
          const SizedBox(height: 16),
          _buildFundingRateCalculator(),
        ],
      ),
    );
  }

  Widget _buildRiskSummaryCard(
    FuturesPositionsResponse response,
    List<FuturesPosition> nearLiquidation,
    List<FuturesPosition> highRisk,
  ) {
    final theme = Theme.of(context);
    final totalExposure = response.positions
        .fold<double>(0, (sum, p) => sum + (p.size * p.currentPrice));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Risk Overview',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildRiskMetric(
                    'Total Exposure',
                    '\$${totalExposure.toStringAsFixed(0)}',
                    Icons.account_balance_wallet,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildRiskMetric(
                    'Near Liquidation',
                    '${nearLiquidation.length}',
                    Icons.warning,
                    nearLiquidation.isNotEmpty ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildRiskMetric(
                    'High Leverage',
                    '${highRisk.length}',
                    Icons.trending_up,
                    highRisk.isNotEmpty ? Colors.orange : Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildRiskMetric(
                    'Total P&L',
                    '\$${response.totalUnrealizedPnl.toStringAsFixed(2)}',
                    Icons.account_balance,
                    response.totalUnrealizedPnl >= 0
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskMetric(
      String label, String value, IconData icon, Color color) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );
  }

  Widget _buildRiskPositionCard(
      FuturesPosition position, bool isLiquidationRisk) {
    final theme = Theme.of(context);
    final riskColor = isLiquidationRisk ? Colors.red : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          isLiquidationRisk ? Icons.warning : Icons.trending_up,
          color: riskColor,
        ),
        title: Text(
          position.symbol,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          isLiquidationRisk
              ? 'Liquidation: \$${position.liquidationPrice.toStringAsFixed(4)}'
              : 'Leverage: ${position.leverage}x',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${position.totalPnl.toStringAsFixed(2)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: position.isProfit ? Colors.green : Colors.red,
              ),
            ),
            if (isLiquidationRisk)
              Text(
                '${position.distanceToLiquidationPercent.toStringAsFixed(1)}%',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: riskColor,
                ),
              ),
          ],
        ),
        onTap: () => _closePosition(position.symbol),
      ),
    );
  }

  Widget _buildPositionSizeCalculator() {
    final theme = Theme.of(context);
    final positionsAsync =
        ref.watch(futuresPositionsProvider(exchange: _selectedExchange));

    // Get first position data if available, otherwise use defaults
    final firstPosition = positionsAsync.whenOrNull(
      data: (response) =>
          response.positions.isNotEmpty ? response.positions.first : null,
    );

    final accountBalanceController = TextEditingController(
        text: firstPosition?.margin.toString() ?? '10000');
    final riskPercentController = TextEditingController(text: '2');
    final entryPriceController = TextEditingController(
        text: firstPosition?.entryPrice.toString() ?? '50000');
    final stopLossController = TextEditingController(
        text: firstPosition != null
            ? (firstPosition.entryPrice * 0.98).toStringAsFixed(0)
            : '49000');
    final leverageController =
        TextEditingController(text: firstPosition?.leverage.toString() ?? '10');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calculate, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Position Size Calculator',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Calculate optimal position size based on risk tolerance',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _showPositionSizeCalculatorDialog(
                accountBalanceController,
                riskPercentController,
                entryPriceController,
                stopLossController,
                leverageController,
              ),
              icon: const Icon(Icons.calculate),
              label: const Text('Open Calculator'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiquidationCalculator() {
    final theme = Theme.of(context);
    final positionsAsync =
        ref.watch(futuresPositionsProvider(exchange: _selectedExchange));

    // Get first position data if available, otherwise use defaults
    final firstPosition = positionsAsync.whenOrNull(
      data: (response) =>
          response.positions.isNotEmpty ? response.positions.first : null,
    );

    final entryPriceController = TextEditingController(
        text: firstPosition?.entryPrice.toString() ?? '50000');
    final positionSizeController =
        TextEditingController(text: firstPosition?.size.toString() ?? '0.1');
    final leverageController =
        TextEditingController(text: firstPosition?.leverage.toString() ?? '10');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.security, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Liquidation Price Calculator',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Calculate liquidation price for different leverage levels',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _showLiquidationCalculatorDialog(
                entryPriceController,
                positionSizeController,
                leverageController,
              ),
              icon: const Icon(Icons.security),
              label: const Text('Open Calculator'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFundingRateCalculator() {
    final theme = Theme.of(context);
    final positionsAsync =
        ref.watch(futuresPositionsProvider(exchange: _selectedExchange));

    // Get first position data if available, otherwise use defaults
    final firstPosition = positionsAsync.whenOrNull(
      data: (response) =>
          response.positions.isNotEmpty ? response.positions.first : null,
    );

    final positionSizeController =
        TextEditingController(text: firstPosition?.size.toString() ?? '0.5');
    final positionValueController = TextEditingController(
        text: firstPosition != null
            ? (firstPosition.size * firstPosition.currentPrice)
                .toStringAsFixed(0)
            : '25000');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Funding Rate Calculator',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Calculate funding costs/earnings for your positions',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _showFundingRateCalculatorDialog(
                positionSizeController,
                positionValueController,
              ),
              icon: const Icon(Icons.schedule),
              label: const Text('Open Calculator'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    ThemeData theme,
    FuturesPositionsResponse response,
    int losingCount,
    int profitableCount,
  ) {
    final totalPnlColor = response.totalUnrealizedPnl >= 0
        ? AppTheme.profitGreen
        : AppTheme.lossRed;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Positions',
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  '${response.count}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Unrealized P&L',
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  '\$${response.totalUnrealizedPnl.toStringAsFixed(2)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: totalPnlColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  theme,
                  'Profitable',
                  profitableCount.toString(),
                  AppTheme.profitGreen,
                ),
                _buildSummaryItem(
                  theme,
                  'Losing',
                  losingCount.toString(),
                  AppTheme.lossRed,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    ThemeData theme,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildPositionCard(ThemeData theme, FuturesPosition position) {
    final pnlColor =
        position.isProfit ? AppTheme.profitGreen : AppTheme.lossRed;
    final sideColor = position.isLong ? AppTheme.profitGreen : AppTheme.lossRed;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          // Header with symbol and side
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: sideColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  position.isLong ? Icons.arrow_upward : Icons.arrow_downward,
                  color: sideColor,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        position.symbol,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${position.side.toUpperCase()} ${position.leverage}x ${position.marginMode}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: sideColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Liquidation Warning
                if (position.isNearLiquidation)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.lossRed,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.warning,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'NEAR LIQ',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Position Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // P&L Display
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total P&L',
                      style: theme.textTheme.titleMedium,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${position.totalPnl.toStringAsFixed(2)}',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: pnlColor,
                          ),
                        ),
                        Text(
                          '${position.pnlPercent >= 0 ? '+' : ''}${position.pnlPercent.toStringAsFixed(2)}%',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: pnlColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),

                // Price Information
                _buildInfoRow(theme, 'Entry Price',
                    '\$${position.entryPrice.toStringAsFixed(4)}'),
                const SizedBox(height: 8),
                _buildInfoRow(theme, 'Mark Price',
                    '\$${(position.markPrice ?? position.currentPrice).toStringAsFixed(4)}'),
                const SizedBox(height: 8),
                _buildInfoRow(
                  theme,
                  'Liquidation Price',
                  '\$${position.liquidationPrice.toStringAsFixed(4)}',
                  valueColor:
                      position.isNearLiquidation ? AppTheme.lossRed : null,
                  trailing: position.isNearLiquidation
                      ? Text(
                          '${position.distanceToLiquidationPercent.toStringAsFixed(1)}%',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.lossRed,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),

                // Position Details
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailItem(
                        theme,
                        'Size',
                        position.size.toStringAsFixed(0),
                      ),
                    ),
                    Expanded(
                      child: _buildDetailItem(
                        theme,
                        'Margin',
                        '\$${position.margin.toStringAsFixed(2)}',
                      ),
                    ),
                    Expanded(
                      child: _buildDetailItem(
                        theme,
                        'Unrealized',
                        '\$${position.unrealizedPnl.toStringAsFixed(2)}',
                        valueColor: position.isProfit
                            ? AppTheme.profitGreen
                            : AppTheme.lossRed,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Close Button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _closePosition(position.symbol),
                icon: const Icon(Icons.close),
                label: const Text('Close Position'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.lossRed,
                  side: const BorderSide(color: AppTheme.lossRed),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    ThemeData theme,
    String label,
    String value, {
    Color? valueColor,
    Widget? trailing,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Row(
          children: [
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing,
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildDetailItem(
    ThemeData theme,
    String label,
    String value, {
    Color? valueColor,
  }) {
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
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    ThemeData theme,
    FuturesPositionsResponse response,
  ) {
    final hasLosingPositions = response.positions.any((p) => p.isLoss);
    final hasProfitablePositions = response.positions.any((p) => p.isProfit);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (hasLosingPositions)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _closeLosingPositions,
                      icon: const Icon(Icons.trending_down),
                      label: const Text('Close Losing'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.lossRed,
                        side: const BorderSide(color: AppTheme.lossRed),
                      ),
                    ),
                  ),
                if (hasLosingPositions && hasProfitablePositions)
                  const SizedBox(width: 8),
                if (hasProfitablePositions)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _closeProfitablePositions,
                      icon: const Icon(Icons.trending_up),
                      label: const Text('Close Profitable'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.profitGreen,
                        side: const BorderSide(color: AppTheme.profitGreen),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _closeAllPositions,
                icon: const Icon(Icons.close_fullscreen),
                label: const Text('Close All Positions'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.lossRed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Open Positions',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your futures positions will appear here',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, Object error) {
    final errorMessage = error.toString();
    final isTimeout = errorMessage.contains('timeout') ||
        errorMessage.contains('SocketException');
    final isConnection = errorMessage.contains('Connection') ||
        errorMessage.contains('Failed host lookup');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: AppTheme.lossRed, size: 64),
            const SizedBox(height: 16),
            Text(
              isTimeout
                  ? 'Backend Timeout'
                  : isConnection
                      ? 'Connection Error'
                      : 'Error Loading Positions',
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppTheme.lossRed,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lossRed,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (isTimeout || isConnection) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.orange),
                    const SizedBox(height: 8),
                    Text(
                      'Backend MCP Server not responding',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Check:\n• MCP Server is running (port 9090)\n• Network connection\n• Server logs',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            ElevatedButton.icon(
              onPressed: _onRefresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Calculator Dialog Methods (added to _FuturesPositionsScreenState)
// ============================================================================

extension _FuturesPositionsScreenStateCalculators
    on _FuturesPositionsScreenState {
  void _showPositionSizeCalculatorDialog(
    TextEditingController accountBalanceController,
    TextEditingController riskPercentController,
    TextEditingController entryPriceController,
    TextEditingController stopLossController,
    TextEditingController leverageController,
  ) {
    // Get current position symbol if available
    final positionsAsync =
        ref.read(futuresPositionsProvider(exchange: _selectedExchange));
    final symbol = positionsAsync.whenOrNull(
          data: (response) => response.positions.isNotEmpty
              ? response.positions.first.symbol
              : null,
        ) ??
        'BTC-USDT';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: _PositionSizeCalculatorDialog(
          accountBalanceController: accountBalanceController,
          riskPercentController: riskPercentController,
          entryPriceController: entryPriceController,
          stopLossController: stopLossController,
          leverageController: leverageController,
          exchange: _selectedExchange,
          symbol: symbol,
        ),
      ),
    );
  }

  void _showLiquidationCalculatorDialog(
    TextEditingController entryPriceController,
    TextEditingController positionSizeController,
    TextEditingController leverageController,
  ) {
    // Get current position data if available
    final positionsAsync =
        ref.read(futuresPositionsProvider(exchange: _selectedExchange));
    final firstPosition = positionsAsync.whenOrNull(
      data: (response) =>
          response.positions.isNotEmpty ? response.positions.first : null,
    );
    final symbol = firstPosition?.symbol ?? 'BTC-USDT';
    final side = firstPosition?.side ?? 'long';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: _LiquidationCalculatorDialog(
          entryPriceController: entryPriceController,
          positionSizeController: positionSizeController,
          leverageController: leverageController,
          exchange: _selectedExchange,
          symbol: symbol,
          initialSide: side,
        ),
      ),
    );
  }

  void _showFundingRateCalculatorDialog(
    TextEditingController positionSizeController,
    TextEditingController positionValueController,
  ) {
    // Get current position data if available
    final positionsAsync =
        ref.read(futuresPositionsProvider(exchange: _selectedExchange));
    final firstPosition = positionsAsync.whenOrNull(
      data: (response) =>
          response.positions.isNotEmpty ? response.positions.first : null,
    );
    final symbol = firstPosition?.symbol ?? 'BTC-USDT';
    final side = firstPosition?.side ?? 'long';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: _FundingRateCalculatorDialog(
          positionSizeController: positionSizeController,
          positionValueController: positionValueController,
          exchange: _selectedExchange,
          symbol: symbol,
          initialSide: side,
        ),
      ),
    );
  }
}

// ============================================================================
// Position Size Calculator Dialog
// ============================================================================

class _PositionSizeCalculatorDialog extends ConsumerStatefulWidget {
  final TextEditingController accountBalanceController;
  final TextEditingController riskPercentController;
  final TextEditingController entryPriceController;
  final TextEditingController stopLossController;
  final TextEditingController leverageController;
  final String exchange;
  final String symbol;

  const _PositionSizeCalculatorDialog({
    required this.accountBalanceController,
    required this.riskPercentController,
    required this.entryPriceController,
    required this.stopLossController,
    required this.leverageController,
    required this.exchange,
    required this.symbol,
  });

  @override
  ConsumerState<_PositionSizeCalculatorDialog> createState() =>
      _PositionSizeCalculatorDialogState();
}

class _PositionSizeCalculatorDialogState
    extends ConsumerState<_PositionSizeCalculatorDialog> {
  Map<String, dynamic>? _result;
  bool _isCalculating = false;
  String? _error;

  Future<void> _calculate() async {
    setState(() {
      _isCalculating = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);
      final result = await mcpService.calculatePositionSize(
        accountBalance: double.parse(widget.accountBalanceController.text),
        riskPercent: double.parse(widget.riskPercentController.text),
        entryPrice: double.parse(widget.entryPriceController.text),
        stopLoss: double.parse(widget.stopLossController.text),
        leverage: int.parse(widget.leverageController.text),
        exchange: widget.exchange,
        pair: widget.symbol, // Use actual position symbol
      );

      setState(() {
        _result = result;
        _isCalculating = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isCalculating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          const Text('Position Size Calculator'),
          const Spacer(),
          Chip(
            label: Text(widget.symbol),
            backgroundColor: theme.colorScheme.primaryContainer,
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: widget.accountBalanceController,
              decoration:
                  const InputDecoration(labelText: 'Account Balance (\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: widget.riskPercentController,
              decoration: const InputDecoration(labelText: 'Risk (%)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: widget.entryPriceController,
              decoration: const InputDecoration(labelText: 'Entry Price (\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: widget.stopLossController,
              decoration: const InputDecoration(labelText: 'Stop Loss (\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: widget.leverageController,
              decoration: const InputDecoration(labelText: 'Leverage (x)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            if (_isCalculating)
              const CircularProgressIndicator()
            else if (_error != null)
              Text(_error!, style: TextStyle(color: theme.colorScheme.error))
            else if (_result != null) ...[
              const Divider(),
              _buildResultItem('Position Size', '${_result!['position_size']}'),
              _buildResultItem(
                  'Position Value', '\$${_result!['position_value_usd']}'),
              _buildResultItem(
                  'Margin Required', '\$${_result!['margin_required']}'),
              _buildResultItem(
                  'Risk Amount', '\$${_result!['risk_amount_usd']}'),
              if (_result!['warnings'] != null &&
                  (_result!['warnings'] as List).isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('⚠️ Warnings:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      ...(_result!['warnings'] as List)
                          .map((w) => Text('• $w')),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: _isCalculating ? null : _calculate,
          child: const Text('Calculate'),
        ),
      ],
    );
  }

  Widget _buildResultItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ============================================================================
// Liquidation Calculator Dialog
// ============================================================================

class _LiquidationCalculatorDialog extends ConsumerStatefulWidget {
  final TextEditingController entryPriceController;
  final TextEditingController positionSizeController;
  final TextEditingController leverageController;
  final String exchange;
  final String symbol;
  final String initialSide;

  const _LiquidationCalculatorDialog({
    required this.entryPriceController,
    required this.positionSizeController,
    required this.leverageController,
    required this.exchange,
    required this.symbol,
    required this.initialSide,
  });

  @override
  ConsumerState<_LiquidationCalculatorDialog> createState() =>
      _LiquidationCalculatorDialogState();
}

class _LiquidationCalculatorDialogState
    extends ConsumerState<_LiquidationCalculatorDialog> {
  Map<String, dynamic>? _result;
  bool _isCalculating = false;
  String? _error;
  late String _side;

  @override
  void initState() {
    super.initState();
    _side = widget.initialSide; // Use actual position side
  }

  Future<void> _calculate() async {
    setState(() {
      _isCalculating = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);
      final result = await mcpService.calculateLiquidationPrice(
        entryPrice: double.parse(widget.entryPriceController.text),
        positionSize: double.parse(widget.positionSizeController.text),
        leverage: int.parse(widget.leverageController.text),
        side: _side,
        exchange: widget.exchange,
        pair: widget.symbol, // Use actual position symbol
      );

      setState(() {
        _result = result;
        _isCalculating = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isCalculating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          const Text('Liquidation Calculator'),
          const Spacer(),
          Chip(
            label: Text(widget.symbol),
            backgroundColor: theme.colorScheme.primaryContainer,
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: widget.entryPriceController,
              decoration: const InputDecoration(labelText: 'Entry Price (\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: widget.positionSizeController,
              decoration: const InputDecoration(labelText: 'Position Size'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: widget.leverageController,
              decoration: const InputDecoration(labelText: 'Leverage (x)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'long', label: Text('LONG')),
                ButtonSegment(value: 'short', label: Text('SHORT')),
              ],
              selected: {_side},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _side = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_isCalculating)
              const CircularProgressIndicator()
            else if (_error != null)
              Text(_error!, style: TextStyle(color: theme.colorScheme.error))
            else if (_result != null) ...[
              const Divider(),
              _buildResultItem('Liquidation Price',
                  '\$${_result!['liquidation_price'].toStringAsFixed(2)}'),
              _buildResultItem('Distance',
                  '${_result!['distance_percentage'].toStringAsFixed(2)}%'),
              _buildResultItem('Risk Level',
                  _result!['risk_level'].toString().toUpperCase()),
              if (_result!['warnings'] != null &&
                  (_result!['warnings'] as List).isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('⚠️ Warnings:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      ...(_result!['warnings'] as List).map((w) =>
                          Text('• $w', style: const TextStyle(fontSize: 12))),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: _isCalculating ? null : _calculate,
          child: const Text('Calculate'),
        ),
      ],
    );
  }

  Widget _buildResultItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ============================================================================
// Funding Rate Calculator Dialog
// ============================================================================

class _FundingRateCalculatorDialog extends ConsumerStatefulWidget {
  final TextEditingController positionSizeController;
  final TextEditingController positionValueController;
  final String exchange;
  final String symbol;
  final String initialSide;

  const _FundingRateCalculatorDialog({
    required this.positionSizeController,
    required this.positionValueController,
    required this.exchange,
    required this.symbol,
    required this.initialSide,
  });

  @override
  ConsumerState<_FundingRateCalculatorDialog> createState() =>
      _FundingRateCalculatorDialogState();
}

class _FundingRateCalculatorDialogState
    extends ConsumerState<_FundingRateCalculatorDialog> {
  Map<String, dynamic>? _result;
  bool _isCalculating = false;
  String? _error;
  late String _side;

  @override
  void initState() {
    super.initState();
    _side = widget.initialSide; // Use actual position side
  }

  Future<void> _calculate() async {
    setState(() {
      _isCalculating = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);
      final result = await mcpService.calculateFundingCosts(
        exchange: widget.exchange,
        pair: widget.symbol, // Use actual position symbol
        positionSize: double.parse(widget.positionSizeController.text),
        positionValueUsd: double.parse(widget.positionValueController.text),
        side: _side,
      );

      setState(() {
        _result = result;
        _isCalculating = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isCalculating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          const Text('Funding Rate Calculator'),
          const Spacer(),
          Chip(
            label: Text(widget.symbol),
            backgroundColor: theme.colorScheme.primaryContainer,
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: widget.positionSizeController,
              decoration: const InputDecoration(labelText: 'Position Size'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: widget.positionValueController,
              decoration:
                  const InputDecoration(labelText: 'Position Value (\$)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'long', label: Text('LONG')),
                ButtonSegment(value: 'short', label: Text('SHORT')),
              ],
              selected: {_side},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _side = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_isCalculating)
              const CircularProgressIndicator()
            else if (_error != null)
              Text(_error!, style: TextStyle(color: theme.colorScheme.error))
            else if (_result != null) ...[
              const Divider(),
              _buildResultItem('Current Rate',
                  '${(_result!['current_funding_rate_percentage'] * 100).toStringAsFixed(4)}%'),
              _buildResultItem(
                  'Next Funding', _result!['time_until_next_funding']),
              _buildResultItem('Single Period',
                  '\$${_result!['single_period_cost']['amount_usd'].toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              const Text('Projections:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              _buildResultItem('Daily',
                  '\$${_result!['projections']['daily']['total_cost_usd'].toStringAsFixed(2)}'),
              _buildResultItem('Weekly',
                  '\$${_result!['projections']['weekly']['total_cost_usd'].toStringAsFixed(2)}'),
              _buildResultItem('Monthly',
                  '\$${_result!['projections']['monthly']['total_cost_usd'].toStringAsFixed(2)}'),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: _isCalculating ? null : _calculate,
          child: const Text('Calculate'),
        ),
      ],
    );
  }

  Widget _buildResultItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
