/// Risk Analysis Widget
///
/// Displays comprehensive risk metrics and exposure analysis
/// using MCP risk management tools.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';

/// Risk analysis widget with comprehensive metrics
class RiskAnalysisWidget extends ConsumerStatefulWidget {
  const RiskAnalysisWidget({super.key});

  @override
  ConsumerState<RiskAnalysisWidget> createState() => _RiskAnalysisWidgetState();
}

class _RiskAnalysisWidgetState extends ConsumerState<RiskAnalysisWidget> {
  Map<String, dynamic>? _riskState;
  Map<String, dynamic>? _exposureData;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRiskData();
  }

  Future<void> _loadRiskData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final mcpService = ref.read(mcpServiceProvider);

      // Load risk metrics and exposure data in parallel
      final futures = [
        mcpService.callTool(
          toolName: 'get_portfolio_risk_metrics',
          arguments: {'exchange': 'kucoin'},
        ),
        mcpService.callTool(toolName: 'get_exposure', arguments: {}),
      ];

      final results = await Future.wait(futures);

      setState(() {
        _riskState = results[0];
        _exposureData = results[1];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.security, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Risk Analysis',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadRiskData,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              _buildErrorWidget()
            else
              _buildRiskContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: Colors.red, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Error loading risk data: $_error',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskContent() {
    return Column(
      children: [
        if (_riskState != null) _buildRiskStateSection(),
        if (_riskState != null && _exposureData != null)
          const SizedBox(height: 16),
        if (_exposureData != null) _buildExposureSection(),
      ],
    );
  }

  Widget _buildRiskStateSection() {
    final riskState = _riskState!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Risk State',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),

        // Risk level indicator
        _buildRiskLevelIndicator(riskState),
        const SizedBox(height: 12),

        // Risk metrics
        _buildRiskMetrics(riskState),
      ],
    );
  }

  Widget _buildRiskLevelIndicator(Map<String, dynamic> riskState) {
    final riskLevel = riskState['risk_level'] ?? 'unknown';
    final riskScore = riskState['risk_score']?.toDouble() ?? 0.0;

    Color riskColor;
    IconData riskIcon;

    switch (riskLevel.toLowerCase()) {
      case 'low':
        riskColor = Colors.green;
        riskIcon = Icons.check_circle;
        break;
      case 'medium':
        riskColor = Colors.orange;
        riskIcon = Icons.warning;
        break;
      case 'high':
        riskColor = Colors.red;
        riskIcon = Icons.error;
        break;
      default:
        riskColor = Colors.grey;
        riskIcon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: riskColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: riskColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(riskIcon, color: riskColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Risk Level: ${riskLevel.toUpperCase()}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: riskColor,
                  ),
                ),
                Text(
                  'Risk Score: ${riskScore.toStringAsFixed(1)}/100',
                  style: TextStyle(
                    color: riskColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 60,
            child: LinearProgressIndicator(
              value: riskScore / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(riskColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskMetrics(Map<String, dynamic> riskState) {
    return Column(
      children: [
        _buildMetricRow('Total Exposure',
            '\$${riskState['total_exposure']?.toStringAsFixed(2) ?? 'N/A'}'),
        _buildMetricRow('Max Drawdown',
            '${riskState['max_drawdown']?.toStringAsFixed(2) ?? 'N/A'}%'),
        _buildMetricRow('Value at Risk (VaR)',
            '\$${riskState['var_95']?.toStringAsFixed(2) ?? 'N/A'}'),
        _buildMetricRow('Leverage Ratio',
            '${riskState['leverage_ratio']?.toStringAsFixed(2) ?? 'N/A'}x'),
        _buildMetricRow('Margin Utilization',
            '${riskState['margin_utilization']?.toStringAsFixed(1) ?? 'N/A'}%'),
      ],
    );
  }

  Widget _buildExposureSection() {
    final exposureData = _exposureData!;
    final exposures = exposureData['exposures'] as List<dynamic>? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Asset Exposure',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        if (exposures.isEmpty)
          const Text('No exposure data available')
        else
          ...exposures.take(5).map((exposure) => _buildExposureItem(exposure)),
        if (exposures.length > 5) ...[
          const SizedBox(height: 8),
          Text(
            '... and ${exposures.length - 5} more assets',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  Widget _buildExposureItem(dynamic exposure) {
    final asset = exposure['asset'] ?? 'Unknown';
    final value = exposure['value']?.toDouble() ?? 0.0;
    final percentage = exposure['percentage']?.toDouble() ?? 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              asset,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '\$${value.toStringAsFixed(2)}',
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${percentage.toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: percentage > 20 ? Colors.orange : Colors.grey[600],
                fontWeight:
                    percentage > 20 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
