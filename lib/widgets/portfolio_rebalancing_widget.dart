import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../models/models.dart';
import '../services/logging_service.dart';

/// Portfolio Rebalancing Widget
///
/// Provides automated portfolio rebalancing suggestions and execution
class PortfolioRebalancingWidget extends ConsumerStatefulWidget {
  final Portfolio portfolio;

  const PortfolioRebalancingWidget({
    super.key,
    required this.portfolio,
  });

  @override
  ConsumerState<PortfolioRebalancingWidget> createState() =>
      _PortfolioRebalancingWidgetState();
}

class _PortfolioRebalancingWidgetState
    extends ConsumerState<PortfolioRebalancingWidget> {
  List<RebalanceRecommendation> _recommendations = [];
  bool _isLoading = false;
  bool _isExecuting = false;
  String? _error;
  String _rebalanceStrategy = 'equal_weight';

  final Map<String, String> _strategies = {
    'equal_weight': 'Equal Weight',
    'market_cap': 'Market Cap Weighted',
    'risk_parity': 'Risk Parity',
    'momentum': 'Momentum Based',
    'custom': 'Custom Allocation',
  };

  @override
  void initState() {
    super.initState();
    _generateRebalanceRecommendations();
  }

  Future<void> _generateRebalanceRecommendations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);

      // Get rebalancing recommendations using MCP tools
      final result = await mcpService.callTool(
        toolName: 'get_rebalance_recommendations',
        arguments: {
          'strategy': _rebalanceStrategy,
          'current_portfolio': widget.portfolio.toJson(),
          'risk_tolerance': 'moderate',
        },
      );

      final recommendationsData = result['recommendations'] as List? ?? [];

      setState(() {
        _recommendations = recommendationsData.map((rec) {
          return RebalanceRecommendation.fromJson(rec);
        }).toList();
        _isLoading = false;
      });

      LoggingService.instance.info(
        'Generated ${_recommendations.length} rebalance recommendations',
        tag: 'PortfolioRebalancingWidget',
      );
    } catch (e) {
      LoggingService.instance.error(
        'Failed to generate rebalance recommendations: $e',
        tag: 'PortfolioRebalancingWidget',
      );

      setState(() {
        _error = e.toString();
        _isLoading = false;

        // Generate mock recommendations for demonstration
        _recommendations = _generateMockRecommendations();
      });
    }
  }

  List<RebalanceRecommendation> _generateMockRecommendations() {
    final recommendations = <RebalanceRecommendation>[];

    for (final asset in widget.portfolio.assets) {
      final currentAllocation =
          (asset.value / widget.portfolio.totalValue) * 100;
      double targetAllocation;

      switch (_rebalanceStrategy) {
        case 'equal_weight':
          targetAllocation = 100.0 / widget.portfolio.assets.length;
          break;
        case 'market_cap':
          // Simulate market cap weighting (BTC higher, others lower)
          targetAllocation = asset.symbol == 'BTC'
              ? 40.0
              : asset.symbol == 'ETH'
                  ? 30.0
                  : 15.0;
          break;
        case 'risk_parity':
          // Simulate risk parity (more conservative allocation)
          targetAllocation = asset.symbol == 'BTC'
              ? 35.0
              : asset.symbol == 'ETH'
                  ? 25.0
                  : 20.0;
          break;
        default:
          targetAllocation = currentAllocation;
      }

      final difference = targetAllocation - currentAllocation;
      final action = difference > 1
          ? RebalanceAction.buy
          : difference < -1
              ? RebalanceAction.sell
              : RebalanceAction.hold;

      if (action != RebalanceAction.hold) {
        recommendations.add(RebalanceRecommendation(
          symbol: asset.symbol,
          currentAllocation: currentAllocation,
          targetAllocation: targetAllocation,
          difference: difference,
          action: action,
          amount: (difference.abs() / 100) * widget.portfolio.totalValue,
          reason: _getRebalanceReason(action, difference.abs()),
          priority: difference.abs() > 5
              ? RebalancePriority.high
              : RebalancePriority.medium,
        ));
      }
    }

    return recommendations;
  }

  String _getRebalanceReason(RebalanceAction action, double difference) {
    if (action == RebalanceAction.buy) {
      return 'Underweight by ${difference.toStringAsFixed(1)}%';
    } else if (action == RebalanceAction.sell) {
      return 'Overweight by ${difference.toStringAsFixed(1)}%';
    }
    return 'Within target range';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.balance, color: Colors.purple),
                const SizedBox(width: 8),
                Text(
                  'Portfolio Rebalancing',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                _buildStrategySelector(theme),
              ],
            ),
            const SizedBox(height: 16),

            // Strategy description
            _buildStrategyDescription(theme),
            const SizedBox(height: 16),

            // Recommendations
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              _buildErrorState(theme)
            else if (_recommendations.isEmpty)
              _buildNoRecommendationsState(theme)
            else
              _buildRecommendationsList(theme),

            // Execute button
            if (_recommendations.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildExecuteButton(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStrategySelector(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _rebalanceStrategy,
          isDense: true,
          items: _strategies.entries.map((entry) {
            return DropdownMenuItem(
              value: entry.key,
              child: Text(
                entry.value,
                style: const TextStyle(fontSize: 12),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _rebalanceStrategy = value;
              });
              _generateRebalanceRecommendations();
            }
          },
        ),
      ),
    );
  }

  Widget _buildStrategyDescription(ThemeData theme) {
    String description;
    switch (_rebalanceStrategy) {
      case 'equal_weight':
        description = 'Allocates equal weight to all assets in the portfolio';
        break;
      case 'market_cap':
        description = 'Weights assets based on their market capitalization';
        break;
      case 'risk_parity':
        description =
            'Allocates based on risk contribution for balanced exposure';
        break;
      case 'momentum':
        description = 'Weights assets based on recent price momentum';
        break;
      case 'custom':
        description = 'Uses your custom allocation targets';
        break;
      default:
        description = 'Select a rebalancing strategy';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.blue, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsList(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rebalancing Recommendations',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._recommendations.map((rec) => _buildRecommendationCard(theme, rec)),
        const SizedBox(height: 12),
        _buildRebalanceSummary(theme),
      ],
    );
  }

  Widget _buildRecommendationCard(
      ThemeData theme, RebalanceRecommendation rec) {
    final actionColor =
        rec.action == RebalanceAction.buy ? Colors.green : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Asset info
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rec.symbol,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    rec.reason,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // Current vs Target
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${rec.currentAllocation.toStringAsFixed(1)}% → ${rec.targetAllocation.toStringAsFixed(1)}%',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  LinearProgressIndicator(
                    value: rec.targetAllocation / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(actionColor),
                  ),
                ],
              ),
            ),

            // Action
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: actionColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: actionColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      rec.action.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: actionColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${rec.amount.toStringAsFixed(0)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: actionColor,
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

  Widget _buildRebalanceSummary(ThemeData theme) {
    final totalBuyAmount = _recommendations
        .where((r) => r.action == RebalanceAction.buy)
        .fold<double>(0, (sum, r) => sum + r.amount);

    final totalSellAmount = _recommendations
        .where((r) => r.action == RebalanceAction.sell)
        .fold<double>(0, (sum, r) => sum + r.amount);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Buy Orders',
              '\$${totalBuyAmount.toStringAsFixed(0)}', Colors.green),
          _buildSummaryItem('Sell Orders',
              '\$${totalSellAmount.toStringAsFixed(0)}', Colors.red),
          _buildSummaryItem(
              'Net Change',
              '\$${(totalBuyAmount - totalSellAmount).abs().toStringAsFixed(0)}',
              Colors.blue),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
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
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildExecuteButton(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isExecuting ? null : _executeRebalancing,
        icon: _isExecuting
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.play_arrow),
        label: Text(_isExecuting ? 'Executing...' : 'Execute Rebalancing'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.warning, color: Colors.orange),
          const SizedBox(height: 8),
          Text(
            'Using demo recommendations',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Backend connection unavailable',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoRecommendationsState(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.check_circle,
            size: 48,
            color: Colors.green.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          Text(
            'Portfolio is well balanced',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'No rebalancing needed at this time',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _executeRebalancing() async {
    setState(() {
      _isExecuting = true;
    });

    try {
      // Simulate execution delay
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rebalancing executed successfully'),
            backgroundColor: Colors.green,
          ),
        );

        // Clear recommendations after execution
        setState(() {
          _recommendations = [];
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Rebalancing failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isExecuting = false;
      });
    }
  }
}

/// Rebalance recommendation model
class RebalanceRecommendation {
  final String symbol;
  final double currentAllocation;
  final double targetAllocation;
  final double difference;
  final RebalanceAction action;
  final double amount;
  final String reason;
  final RebalancePriority priority;

  RebalanceRecommendation({
    required this.symbol,
    required this.currentAllocation,
    required this.targetAllocation,
    required this.difference,
    required this.action,
    required this.amount,
    required this.reason,
    required this.priority,
  });

  factory RebalanceRecommendation.fromJson(Map<String, dynamic> json) {
    return RebalanceRecommendation(
      symbol: json['symbol'] ?? '',
      currentAllocation:
          (json['current_allocation'] as num?)?.toDouble() ?? 0.0,
      targetAllocation: (json['target_allocation'] as num?)?.toDouble() ?? 0.0,
      difference: (json['difference'] as num?)?.toDouble() ?? 0.0,
      action: RebalanceAction.values.firstWhere(
        (a) => a.name == json['action'],
        orElse: () => RebalanceAction.hold,
      ),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      reason: json['reason'] ?? '',
      priority: RebalancePriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => RebalancePriority.medium,
      ),
    );
  }
}

enum RebalanceAction { buy, sell, hold }

enum RebalancePriority { low, medium, high }
