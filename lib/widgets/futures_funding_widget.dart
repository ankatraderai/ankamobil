import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../models/futures_data.dart';
import '../services/logging_service.dart';

/// Widget for displaying futures funding rate information
class FuturesFundingWidget extends ConsumerStatefulWidget {
  final String symbol;
  final String exchange;

  const FuturesFundingWidget({
    super.key,
    required this.symbol,
    this.exchange = 'kucoin',
  });

  @override
  ConsumerState<FuturesFundingWidget> createState() =>
      _FuturesFundingWidgetState();
}

class _FuturesFundingWidgetState extends ConsumerState<FuturesFundingWidget> {
  FuturesData? _fundingData;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFundingData();
  }

  Future<void> _loadFundingData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);

      // Try to get funding rate data using comprehensive analysis
      final result = await mcpService.callTool(
        toolName: 'get_complete_analysis',
        arguments: {
          'exchange': widget.exchange,
          'symbol': widget.symbol,
          'timeframes': ['1h'], // Minimal timeframe for funding data
        },
      );

      // Extract futures data if available
      if (result['futures_data'] != null) {
        _fundingData = FuturesData.fromJson(result['futures_data']);
      } else {
        // Fallback: create mock funding data for demonstration
        _fundingData = FuturesData(
          fundingRate: 0.0001, // 0.01%
          nextFundingTime: DateTime.now().add(const Duration(hours: 4)),
          markPrice: 0.0,
          indexPrice: 0.0,
          liquidationPrice: 0.0,
          openInterest: 0.0,
        );
      }

      LoggingService.instance.info(
        'Loaded funding data for ${widget.symbol}',
        tag: 'FuturesFundingWidget',
        context: {
          'funding_rate': _fundingData?.fundingRate,
          'next_funding': _fundingData?.nextFundingTime.toIso8601String(),
        },
      );
    } catch (e) {
      LoggingService.instance.error(
        'Failed to load funding data: $e',
        tag: 'FuturesFundingWidget',
      );

      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text(
                'Loading funding data...',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Funding Data Error',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _loadFundingData,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_fundingData == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                'No funding data available',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Funding Information',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _loadFundingData,
                  icon: const Icon(Icons.refresh, size: 20),
                  tooltip: 'Refresh funding data',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Funding Rate Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getFundingRateColor().withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getFundingRateColor().withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Current Funding Rate',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            _fundingData!.isPositiveFunding
                                ? Icons.arrow_upward
                                : _fundingData!.isNegativeFunding
                                    ? Icons.arrow_downward
                                    : Icons.remove,
                            color: _getFundingRateColor(),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _fundingData!.fundingRatePercent,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _getFundingRateColor(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _getFundingRateDescription(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _getFundingRateColor(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Next Funding Time
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Next Funding',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatFundingTime(_fundingData!.nextFundingTime),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _getTimeUntilFunding(_fundingData!.nextFundingTime),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Funding Impact Explanation
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.blue.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Colors.blue,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _getFundingImpactExplanation(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.blue,
                      ),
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

  Color _getFundingRateColor() {
    if (_fundingData!.isPositiveFunding) {
      return Colors.red; // Longs pay shorts
    } else if (_fundingData!.isNegativeFunding) {
      return Colors.green; // Shorts pay longs
    } else {
      return Colors.grey; // Neutral
    }
  }

  String _getFundingRateDescription() {
    if (_fundingData!.isPositiveFunding) {
      return 'Long positions pay short positions';
    } else if (_fundingData!.isNegativeFunding) {
      return 'Short positions pay long positions';
    } else {
      return 'No funding payment';
    }
  }

  String _getFundingImpactExplanation() {
    if (_fundingData!.isPositiveFunding) {
      return 'If you hold a long position, you will pay funding. If you hold a short position, you will receive funding.';
    } else if (_fundingData!.isNegativeFunding) {
      return 'If you hold a short position, you will pay funding. If you hold a long position, you will receive funding.';
    } else {
      return 'No funding payments will be made at the next funding time.';
    }
  }

  String _formatFundingTime(DateTime fundingTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final fundingDate =
        DateTime(fundingTime.year, fundingTime.month, fundingTime.day);

    String timeStr =
        '${fundingTime.hour.toString().padLeft(2, '0')}:${fundingTime.minute.toString().padLeft(2, '0')}';

    if (fundingDate == today) {
      return 'Today $timeStr';
    } else if (fundingDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow $timeStr';
    } else {
      return '${fundingTime.day}/${fundingTime.month} $timeStr';
    }
  }

  String _getTimeUntilFunding(DateTime fundingTime) {
    final now = DateTime.now();
    final difference = fundingTime.difference(now);

    if (difference.isNegative) {
      return 'Overdue';
    }

    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;

    if (hours > 0) {
      return 'in ${hours}h ${minutes}m';
    } else {
      return 'in ${minutes}m';
    }
  }
}
