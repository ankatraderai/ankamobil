/// Scalping Trade History Widget
///
/// Displays historical trades from the scalping bot with filtering and details
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Model for a scalping trade history entry
class ScalpingTradeHistoryEntry {
  final String id;
  final DateTime timestamp;
  final String symbol;
  final String direction; // 'long' or 'short'
  final double entryPrice;
  final double exitPrice;
  final double quantity;
  final double pnl;
  final double pnlPercent;
  final int durationSeconds;
  final String status; // 'completed', 'stopped', 'target_hit'
  final String? reason;

  const ScalpingTradeHistoryEntry({
    required this.id,
    required this.timestamp,
    required this.symbol,
    required this.direction,
    required this.entryPrice,
    required this.exitPrice,
    required this.quantity,
    required this.pnl,
    required this.pnlPercent,
    required this.durationSeconds,
    required this.status,
    this.reason,
  });

  bool get isProfit => pnl > 0;
  bool get isLoss => pnl < 0;
  bool get isLong => direction.toLowerCase() == 'long';
  bool get isShort => direction.toLowerCase() == 'short';

  String get formattedDuration {
    if (durationSeconds < 60) {
      return '${durationSeconds}s';
    } else if (durationSeconds < 3600) {
      return '${(durationSeconds / 60).floor()}m';
    } else {
      return '${(durationSeconds / 3600).floor()}h';
    }
  }

  factory ScalpingTradeHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ScalpingTradeHistoryEntry(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      symbol: json['symbol'] as String,
      direction: json['direction'] as String,
      entryPrice: (json['entry_price'] as num).toDouble(),
      exitPrice: (json['exit_price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toDouble(),
      pnl: (json['pnl'] as num).toDouble(),
      pnlPercent: (json['pnl_percent'] as num).toDouble(),
      durationSeconds: json['duration_seconds'] as int,
      status: json['status'] as String,
      reason: json['reason'] as String?,
    );
  }
}

/// Filter options for trade history
enum TradeHistoryFilter {
  all('All Trades'),
  profit('Profitable'),
  loss('Losses'),
  long('Long'),
  short('Short');

  const TradeHistoryFilter(this.displayName);
  final String displayName;
}

/// Widget for displaying scalping trade history
class ScalpingTradeHistory extends ConsumerStatefulWidget {
  final String exchange;
  final String pair;

  const ScalpingTradeHistory({
    super.key,
    required this.exchange,
    required this.pair,
  });

  @override
  ConsumerState<ScalpingTradeHistory> createState() =>
      _ScalpingTradeHistoryState();
}

class _ScalpingTradeHistoryState extends ConsumerState<ScalpingTradeHistory> {
  TradeHistoryFilter _selectedFilter = TradeHistoryFilter.all;
  final DateFormat _dateFormat = DateFormat('MMM dd, HH:mm');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // TODO: Replace with actual provider when backend endpoint is available
    // For now, show sample data
    final trades = _getSampleTrades();
    final filteredTrades = _filterTrades(trades);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.history, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Trade History',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh history',
                  onPressed: () {
                    // TODO: Refresh from provider
                    setState(() {});
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: TradeHistoryFilter.values.map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter.displayName),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Summary stats
            _buildSummaryStats(theme, filteredTrades),
            const SizedBox(height: 16),

            // Trade list
            if (filteredTrades.isEmpty)
              _buildEmptyState(theme)
            else
              _buildTradeList(theme, filteredTrades),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStats(
    ThemeData theme,
    List<ScalpingTradeHistoryEntry> trades,
  ) {
    final totalTrades = trades.length;
    final profitableTrades = trades.where((t) => t.isProfit).length;
    final winRate =
        totalTrades > 0 ? (profitableTrades / totalTrades * 100) : 0.0;
    final totalPnl = trades.fold<double>(0, (sum, t) => sum + t.pnl);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            theme,
            'Total',
            totalTrades.toString(),
            Icons.swap_horiz,
          ),
          _buildStatItem(
            theme,
            'Win Rate',
            '${winRate.toStringAsFixed(1)}%',
            Icons.check_circle,
            winRate >= 50 ? Colors.green : Colors.red,
          ),
          _buildStatItem(
            theme,
            'Total P&L',
            '\$${totalPnl.toStringAsFixed(2)}',
            Icons.account_balance_wallet,
            totalPnl >= 0 ? Colors.green : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    ThemeData theme,
    String label,
    String value,
    IconData icon, [
    Color? valueColor,
  ]) {
    return Column(
      children: [
        Icon(icon, size: 20, color: valueColor ?? theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTradeList(
    ThemeData theme,
    List<ScalpingTradeHistoryEntry> trades,
  ) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: trades.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final trade = trades[index];
        return _buildTradeCard(theme, trade);
      },
    );
  }

  Widget _buildTradeCard(ThemeData theme, ScalpingTradeHistoryEntry trade) {
    final pnlColor = trade.isProfit ? Colors.green : Colors.red;
    final directionColor = trade.isLong ? Colors.green : Colors.red;

    return Card(
      elevation: 1,
      child: InkWell(
        onTap: () => _showTradeDetails(trade),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  // Direction badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: directionColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: directionColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      trade.direction.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: directionColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Symbol
                  Text(
                    trade.symbol,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  // P&L
                  Text(
                    '${trade.isProfit ? '+' : ''}\$${trade.pnl.toStringAsFixed(2)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: pnlColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Details row
              Row(
                children: [
                  _buildDetailChip(
                    theme,
                    Icons.login,
                    '\$${trade.entryPrice.toStringAsFixed(2)}',
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.arrow_forward,
                      size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  _buildDetailChip(
                    theme,
                    Icons.logout,
                    '\$${trade.exitPrice.toStringAsFixed(2)}',
                  ),
                  const Spacer(),
                  _buildDetailChip(
                    theme,
                    Icons.timer,
                    trade.formattedDuration,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Footer row
              Row(
                children: [
                  Icon(Icons.calendar_today,
                      size: 12, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    _dateFormat.format(trade.timestamp),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  // P&L percentage
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: pnlColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${trade.isProfit ? '+' : ''}${trade.pnlPercent.toStringAsFixed(2)}%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: pnlColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailChip(ThemeData theme, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.history_toggle_off,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No trades found',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _selectedFilter == TradeHistoryFilter.all
                  ? 'Start the bot to see trade history'
                  : 'No trades match the selected filter',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showTradeDetails(ScalpingTradeHistoryEntry trade) {
    final pnlColor = trade.isProfit ? Colors.green : Colors.red;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Text(trade.symbol),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (trade.isLong ? Colors.green : Colors.red)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: (trade.isLong ? Colors.green : Colors.red)
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                trade.direction.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: trade.isLong ? Colors.green : Colors.red,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Trade ID', trade.id),
              const Divider(height: 16),
              _buildDetailRow(
                  'Entry Price', '\$${trade.entryPrice.toStringAsFixed(2)}'),
              const Divider(height: 16),
              _buildDetailRow(
                  'Exit Price', '\$${trade.exitPrice.toStringAsFixed(2)}'),
              const Divider(height: 16),
              _buildDetailRow('Quantity', trade.quantity.toStringAsFixed(4)),
              const Divider(height: 16),
              _buildDetailRow('Duration', trade.formattedDuration),
              const Divider(height: 16),
              _buildDetailRow('Timestamp', _dateFormat.format(trade.timestamp)),
              const Divider(height: 16),
              _buildDetailRow('Status', trade.status.toUpperCase()),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('P&L',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${trade.isProfit ? '+' : ''}\$${trade.pnl.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: pnlColor,
                        ),
                      ),
                      Text(
                        '${trade.isProfit ? '+' : ''}${trade.pnlPercent.toStringAsFixed(2)}%',
                        style: TextStyle(
                          fontSize: 14,
                          color: pnlColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (trade.reason != null) ...[
                const Divider(height: 16),
                const Text('Reason',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(trade.reason!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }

  List<ScalpingTradeHistoryEntry> _filterTrades(
    List<ScalpingTradeHistoryEntry> trades,
  ) {
    switch (_selectedFilter) {
      case TradeHistoryFilter.all:
        return trades;
      case TradeHistoryFilter.profit:
        return trades.where((t) => t.isProfit).toList();
      case TradeHistoryFilter.loss:
        return trades.where((t) => t.isLoss).toList();
      case TradeHistoryFilter.long:
        return trades.where((t) => t.isLong).toList();
      case TradeHistoryFilter.short:
        return trades.where((t) => t.isShort).toList();
    }
  }

  // TODO: Remove this when backend endpoint is available
  List<ScalpingTradeHistoryEntry> _getSampleTrades() {
    final now = DateTime.now();
    return [
      ScalpingTradeHistoryEntry(
        id: 'trade_001',
        timestamp: now.subtract(const Duration(hours: 2)),
        symbol: widget.pair,
        direction: 'long',
        entryPrice: 43250.50,
        exitPrice: 43380.75,
        quantity: 0.01,
        pnl: 1.30,
        pnlPercent: 0.30,
        durationSeconds: 180,
        status: 'target_hit',
        reason: 'Target price reached',
      ),
      ScalpingTradeHistoryEntry(
        id: 'trade_002',
        timestamp: now.subtract(const Duration(hours: 4)),
        symbol: widget.pair,
        direction: 'short',
        entryPrice: 43500.00,
        exitPrice: 43450.25,
        quantity: 0.01,
        pnl: 0.50,
        pnlPercent: 0.11,
        durationSeconds: 120,
        status: 'completed',
      ),
      ScalpingTradeHistoryEntry(
        id: 'trade_003',
        timestamp: now.subtract(const Duration(hours: 6)),
        symbol: widget.pair,
        direction: 'long',
        entryPrice: 43100.00,
        exitPrice: 43050.00,
        quantity: 0.01,
        pnl: -0.50,
        pnlPercent: -0.12,
        durationSeconds: 90,
        status: 'stopped',
        reason: 'Stop loss triggered',
      ),
    ];
  }
}
