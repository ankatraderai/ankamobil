/// Scalping Widgets
///
/// Widgets for scalping opportunities, bot control, and metrics display
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/scalping_opportunity.dart';
import '../providers/scalping_provider.dart';

/// Card widget for displaying scalping opportunity
///
/// Requirements: 8.3
class ScalpingOpportunityCard extends ConsumerWidget {
  final String exchange;
  final String pair;
  final VoidCallback? onExecute;

  const ScalpingOpportunityCard({
    super.key,
    required this.exchange,
    required this.pair,
    this.onExecute,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = ScalpingOpportunityParams(
      exchange: exchange,
      pair: pair,
    );

    final opportunityAsync =
        ref.watch(scalpingOpportunityProviderProvider(params));

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.flash_on,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Scalping Opportunity',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref
                      .read(
                          scalpingOpportunityProviderProvider(params).notifier)
                      .refresh(params),
                ),
              ],
            ),
            const SizedBox(height: 16),
            opportunityAsync.when(
              data: (opportunity) {
                if (opportunity == null) {
                  return _buildNoOpportunity(context);
                }
                return _buildOpportunityContent(context, opportunity);
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator.adaptive(),
                ),
              ),
              error: (error, _) => _buildError(context, error),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpportunityContent(
    BuildContext context,
    ScalpingOpportunity opportunity,
  ) {
    final theme = Theme.of(context);
    final qualityColor = Color(opportunity.quality.colorValue);

    return Column(
      children: [
        // Score display
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: qualityColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: qualityColor.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star,
                    size: 32,
                    color: qualityColor,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    opportunity.opportunityScore.toStringAsFixed(1),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: qualityColor,
                    ),
                  ),
                  Text(
                    ' / 10',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                opportunity.quality.displayName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: qualityColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Direction and prices
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                context,
                'Direction',
                opportunity.direction.toUpperCase(),
                opportunity.isLong ? Icons.arrow_upward : Icons.arrow_downward,
                opportunity.isLong ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                context,
                'Confidence',
                opportunity.confidence.toUpperCase(),
                Icons.verified,
                Color(opportunity.confidenceLevel.colorValue),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Entry and target
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                context,
                'Entry',
                '\$${opportunity.entryPrice.toStringAsFixed(2)}',
                Icons.login,
                theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                context,
                'Target',
                '\$${opportunity.targetPrice.toStringAsFixed(2)}',
                Icons.flag,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Stop loss and profit
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                context,
                'Stop Loss',
                '\$${opportunity.stopLoss.toStringAsFixed(2)}',
                Icons.block,
                Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                context,
                'Profit',
                '${opportunity.expectedProfitPercent.toStringAsFixed(2)}%',
                Icons.trending_up,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Risk/Reward
        _buildMetricTile(
          context,
          'Risk/Reward Ratio',
          opportunity.riskRewardRatio.toStringAsFixed(2),
          Icons.balance,
          opportunity.hasFavorableRiskReward ? Colors.green : Colors.orange,
        ),

        // Factors
        if (opportunity.factors.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Key Factors',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: opportunity.factors
                .map((factor) => Chip(
                      label: Text(
                        factor,
                        style: theme.textTheme.bodySmall,
                      ),
                      visualDensity: VisualDensity.compact,
                    ))
                .toList(),
          ),
        ],

        // Execute button
        if (onExecute != null) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: opportunity.isGoodOpportunity ? onExecute : null,
              icon: const Icon(Icons.flash_on),
              label: const Text('Execute Trade'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMetricTile(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildNoOpportunity(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(
              Icons.search_off,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No opportunity found',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Market conditions are not favorable for scalping',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error loading opportunity',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget for controlling scalping bot
///
/// Requirements: 8.6, 8.8
class ScalpingBotControl extends ConsumerWidget {
  final String exchange;
  final String pair;

  const ScalpingBotControl({
    super.key,
    required this.exchange,
    required this.pair,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = ScalpingBotParams(
      exchange: exchange,
      pair: pair,
    );

    final statusAsync = ref.watch(scalpingBotStatusProviderProvider(params));

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Scalping Bot',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                statusAsync.when(
                  data: (status) => _buildStatusChip(
                    context,
                    status['running'] as bool? ?? false,
                  ),
                  loading: () => const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                  ),
                  error: (_, __) => const Icon(Icons.error, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 16),
            statusAsync.when(
              data: (status) => _buildBotControls(context, ref, status, params),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator.adaptive(),
                ),
              ),
              error: (error, _) => Text('Error: $error'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, bool isRunning) {
    final theme = Theme.of(context);
    final color = isRunning ? Colors.green : Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isRunning ? 'RUNNING' : 'STOPPED',
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotControls(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> status,
    ScalpingBotParams params,
  ) {
    final isRunning = status['running'] as bool? ?? false;

    return Column(
      children: [
        if (isRunning) ...[
          _buildInfoRow(
            context,
            'Uptime',
            status['uptime'] as String? ?? 'N/A',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            context,
            'Active Trades',
            (status['active_trades'] as int? ?? 0).toString(),
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            context,
            'Total Trades',
            (status['total_trades'] as int? ?? 0).toString(),
          ),
          const SizedBox(height: 16),
        ],
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _toggleBot(context, ref, isRunning, params),
            icon: Icon(isRunning ? Icons.stop : Icons.play_arrow),
            label: Text(isRunning ? 'Stop Bot' : 'Start Bot'),
            style: FilledButton.styleFrom(
              backgroundColor: isRunning ? Colors.red : Colors.green,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Future<void> _toggleBot(
    BuildContext context,
    WidgetRef ref,
    bool isRunning,
    ScalpingBotParams params,
  ) async {
    try {
      if (isRunning) {
        // Show confirmation dialog before stopping
        final confirmed = await _showStopConfirmationDialog(
          context,
          ref,
          params,
        );
        if (confirmed != true) return;

        await ref
            .read(scalpingBotStatusProviderProvider(params).notifier)
            .stop(params);
      } else {
        // Show configuration dialog before starting
        _showConfigDialog(context, ref, params);
        return;
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(isRunning ? 'Bot stopped successfully' : 'Bot started'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<bool?> _showStopConfirmationDialog(
    BuildContext context,
    WidgetRef ref,
    ScalpingBotParams params,
  ) async {
    // Get current metrics to show in dialog
    final metricsAsync = ref.read(scalpingBotMetricsProviderProvider(params));
    final statusAsync = ref.read(scalpingBotStatusProviderProvider(params));

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.orange),
            const SizedBox(width: 8),
            const Text('Stop Scalping Bot?'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Are you sure you want to stop the scalping bot?',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),

            // Show current status
            statusAsync.when(
              data: (status) {
                final activeTrades = status['active_trades'] as int? ?? 0;
                final uptime = status['uptime'] as String? ?? 'N/A';

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Status',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                          context, 'Active Trades', activeTrades.toString()),
                      const SizedBox(height: 4),
                      _buildInfoRow(context, 'Uptime', uptime),
                    ],
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 12),

            // Show metrics
            metricsAsync.when(
              data: (metrics) {
                final dailyPnl =
                    (metrics['daily_pnl'] as num?)?.toDouble() ?? 0.0;
                final totalPnl =
                    (metrics['total_pnl'] as num?)?.toDouble() ?? 0.0;

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (dailyPnl >= 0 ? Colors.green : Colors.red)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: (dailyPnl >= 0 ? Colors.green : Colors.red)
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Performance',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        context,
                        'Daily P&L',
                        '\${dailyPnl.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 4),
                      _buildInfoRow(
                        context,
                        'Total P&L',
                        '\${totalPnl.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 20, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Active positions will remain open. You can manage them manually.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.blue[900],
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Stop Bot'),
          ),
        ],
      ),
    );
  }

  void _showConfigDialog(
    BuildContext context,
    WidgetRef ref,
    ScalpingBotParams params,
  ) {
    showDialog(
      context: context,
      builder: (context) => _ScalpingBotConfigDialog(
        exchange: exchange,
        pair: pair,
      ),
    );
  }
}

/// Dialog for configuring scalping bot
class _ScalpingBotConfigDialog extends ConsumerStatefulWidget {
  final String exchange;
  final String pair;

  const _ScalpingBotConfigDialog({
    required this.exchange,
    required this.pair,
  });

  @override
  ConsumerState<_ScalpingBotConfigDialog> createState() =>
      _ScalpingBotConfigDialogState();
}

class _ScalpingBotConfigDialogState
    extends ConsumerState<_ScalpingBotConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  final _positionSizeController = TextEditingController(text: '100');
  final _minProfitController = TextEditingController(text: '0.5');
  final _maxLossController = TextEditingController(text: '0.3');
  final _maxTradesController = TextEditingController(text: '3');
  bool _isLoading = false;
  String? _balanceWarning;

  @override
  void dispose() {
    _positionSizeController.dispose();
    _minProfitController.dispose();
    _maxLossController.dispose();
    _maxTradesController.dispose();
    super.dispose();
  }

  String? _validatePositionSize(String? value) {
    if (value == null || value.isEmpty) return 'Required';
    final amount = double.tryParse(value);
    if (amount == null) return 'Invalid number';
    if (amount < 10) return 'Minimum \$10';
    if (amount > 10000) return 'Maximum \$10,000';
    return null;
  }

  String? _validateProfit(String? value) {
    if (value == null || value.isEmpty) return 'Required';
    final percent = double.tryParse(value);
    if (percent == null) return 'Invalid number';
    if (percent < 0.1) return 'Minimum 0.1%';
    if (percent > 5.0) return 'Maximum 5%';
    return null;
  }

  String? _validateLoss(String? value) {
    if (value == null || value.isEmpty) return 'Required';
    final percent = double.tryParse(value);
    if (percent == null) return 'Invalid number';
    if (percent < 0.1) return 'Minimum 0.1%';
    if (percent > 3.0) return 'Maximum 3%';

    // Validate profit > loss
    final profitValue = double.tryParse(_minProfitController.text);
    if (profitValue != null && percent >= profitValue) {
      return 'Loss must be < profit';
    }
    return null;
  }

  String? _validateMaxTrades(String? value) {
    if (value == null || value.isEmpty) return 'Required';
    final trades = int.tryParse(value);
    if (trades == null) return 'Invalid number';
    if (trades < 1) return 'Minimum 1';
    if (trades > 10) return 'Maximum 10';
    return null;
  }

  bool _isRiskyConfiguration() {
    final profit = double.tryParse(_minProfitController.text) ?? 0;
    final loss = double.tryParse(_maxLossController.text) ?? 0;
    final riskReward = profit / loss;
    return riskReward < 1.5; // Risk/Reward should be at least 1.5
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Configure Scalping Bot'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Position Size
              TextFormField(
                controller: _positionSizeController,
                decoration: InputDecoration(
                  labelText: 'Max Position Size',
                  prefixIcon: const Icon(Icons.attach_money),
                  suffixText: 'USDT',
                  helperText: 'Amount per trade (\$10 - \$10,000)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: _validatePositionSize,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              // Min Profit
              TextFormField(
                controller: _minProfitController,
                decoration: InputDecoration(
                  labelText: 'Min Profit Target',
                  prefixIcon: const Icon(Icons.trending_up),
                  suffixText: '%',
                  helperText: 'Target profit (0.1% - 5%)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: _validateProfit,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              // Max Loss
              TextFormField(
                controller: _maxLossController,
                decoration: InputDecoration(
                  labelText: 'Max Stop Loss',
                  prefixIcon: const Icon(Icons.trending_down),
                  suffixText: '%',
                  helperText: 'Maximum loss (0.1% - 3%)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: _validateLoss,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              // Max Trades
              TextFormField(
                controller: _maxTradesController,
                decoration: InputDecoration(
                  labelText: 'Max Concurrent Trades',
                  prefixIcon: const Icon(Icons.numbers),
                  helperText: 'Simultaneous positions (1-10)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: _validateMaxTrades,
                onChanged: (_) => setState(() {}),
              ),

              // Risk/Reward Display
              if (_minProfitController.text.isNotEmpty &&
                  _maxLossController.text.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildRiskRewardDisplay(theme),
              ],

              // Risky Configuration Warning
              if (_isRiskyConfiguration()) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Risky configuration! Risk/Reward ratio should be at least 1.5:1',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.orange[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Balance Warning
              if (_balanceWarning != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: theme.colorScheme.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _balanceWarning!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _startBot,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Start Bot'),
        ),
      ],
    );
  }

  Widget _buildRiskRewardDisplay(ThemeData theme) {
    final profit = double.tryParse(_minProfitController.text) ?? 0;
    final loss = double.tryParse(_maxLossController.text) ?? 0;

    if (profit == 0 || loss == 0) return const SizedBox.shrink();

    final riskReward = profit / loss;
    final isGood = riskReward >= 1.5;
    final color = isGood ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.balance, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Risk/Reward Ratio',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '1 : ${riskReward.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isGood ? Icons.check_circle : Icons.warning,
            color: color,
          ),
        ],
      ),
    );
  }

  Future<void> _startBot() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _balanceWarning = null;
    });

    final config = ScalpingBotConfig(
      symbol: widget.pair,
      exchange: widget.exchange,
      maxPositionSize: double.parse(_positionSizeController.text),
      minProfitPercent: double.parse(_minProfitController.text),
      maxLossPercent: double.parse(_maxLossController.text),
      maxConcurrentTrades: int.parse(_maxTradesController.text),
      enabled: true,
    );

    try {
      final params = ScalpingBotParams(
        exchange: widget.exchange,
        pair: widget.pair,
      );

      await ref.read(scalpingBotStatusProviderProvider(params).notifier).start(
            config: config,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scalping bot started successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _balanceWarning = 'Failed to start bot: $e';
        _isLoading = false;
      });
    }
  }
}

/// Widget for displaying scalping metrics
///
/// Requirements: 8.7
class ScalpingMetricsDisplay extends ConsumerWidget {
  final String exchange;
  final String pair;

  const ScalpingMetricsDisplay({
    super.key,
    required this.exchange,
    required this.pair,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = ScalpingBotParams(
      exchange: exchange,
      pair: pair,
    );

    final metricsAsync = ref.watch(scalpingBotMetricsProviderProvider(params));

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scalping Metrics',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            metricsAsync.when(
              data: (metrics) => _buildMetricsContent(context, metrics),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator.adaptive(),
                ),
              ),
              error: (error, _) => Text('Error: $error'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsContent(
    BuildContext context,
    Map<String, dynamic> metrics,
  ) {
    final totalTrades = metrics['total_trades'] as int? ?? 0;
    final winRate = (metrics['win_rate'] as num?)?.toDouble() ?? 0.0;
    final totalPnl = (metrics['total_pnl'] as num?)?.toDouble() ?? 0.0;
    final dailyPnl = (metrics['daily_pnl'] as num?)?.toDouble() ?? 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                context,
                Icons.swap_horiz,
                'Total Trades',
                totalTrades.toString(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                context,
                Icons.check_circle,
                'Win Rate',
                '${winRate.toStringAsFixed(1)}%',
                winRate >= 50 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                context,
                Icons.account_balance_wallet,
                'Total P&L',
                '\$${totalPnl.toStringAsFixed(2)}',
                totalPnl >= 0 ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                context,
                Icons.today,
                'Daily P&L',
                '\$${dailyPnl.toStringAsFixed(2)}',
                dailyPnl >= 0 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricTile(
    BuildContext context,
    IconData icon,
    String label,
    String value, [
    Color? valueColor,
  ]) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: valueColor ?? theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
