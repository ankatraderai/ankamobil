import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_theme.dart';
import '../models/futures_position.dart';
import '../models/websocket_event.dart';
import '../providers/futures_provider.dart';
import '../providers/websocket_provider.dart';
import '../widgets/funding_rate_widget.dart';

/// Futures Positions Screen
///
/// Displays futures positions with enhanced information:
/// - Mark price and liquidation price
/// - Total PnL (realized + unrealized)
/// - Liquidation warnings
/// - Bulk actions (Close All, Close Losing, Close Profitable)
/// - Advanced features: Funding rates, liquidation monitoring, position calculator
class FuturesPositionsPage extends ConsumerStatefulWidget {
  const FuturesPositionsPage({super.key});

  @override
  ConsumerState<FuturesPositionsPage> createState() =>
      _FuturesPositionsScreenState();
}

class _FuturesPositionsScreenState extends ConsumerState<FuturesPositionsPage>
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

  // ==================== TIKTOK STYLE MODAL ====================
  Future<bool?> _showTikTokModal({
    required String title,
    required String message,
    required String confirmText,
    required Color confirmColor,
    String cancelText = 'Cancel',
    IconData? icon,
  }) async {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              // Icon (optional)
              if (icon != null) ...[
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: confirmColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 32,
                    color: confirmColor,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Title
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              // Message
              Text(
                message,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(cancelText),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: confirmColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(confirmText),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _closePosition(String symbol) async {
    HapticFeedback.heavyImpact();

    final confirmed = await _showTikTokModal(
      title: 'Close Position',
      message: 'Are you sure you want to close $symbol?',
      confirmText: 'Close',
      confirmColor: AppTheme.lossRed,
      icon: Icons.close_fullscreen,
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

    final confirmed = await _showTikTokModal(
      title: 'Close All Positions',
      message:
          'Are you sure you want to close ALL open positions? This action cannot be undone.',
      confirmText: 'Close All',
      confirmColor: AppTheme.lossRed,
      icon: Icons.warning_rounded,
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

    final confirmed = await _showTikTokModal(
      title: 'Close Losing Positions',
      message: 'Close all positions with negative P&L?',
      confirmText: 'Close Losing',
      confirmColor: AppTheme.lossRed,
      icon: Icons.trending_down,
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

    final confirmed = await _showTikTokModal(
      title: 'Close Profitable Positions',
      message: 'Close all positions with positive P&L?',
      confirmText: 'Close Profitable',
      confirmColor: AppTheme.profitGreen,
      icon: Icons.trending_up,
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

  // ==================== CALCULATOR MODALS ====================
  void _showPositionSizeCalculatorDialog(
    TextEditingController accountBalanceController,
    TextEditingController riskPercentController,
    TextEditingController entryPriceController,
    TextEditingController stopLossController,
    TextEditingController leverageController,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Drag Handle
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.calculate,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Position Size Calculator',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        Text(
                          'Calculate optimal position size',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCalculatorTextField(
                      controller: accountBalanceController,
                      label: 'Account Balance',
                      prefix: '\$',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildCalculatorTextField(
                      controller: riskPercentController,
                      label: 'Risk Percentage',
                      suffix: '%',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildCalculatorTextField(
                      controller: entryPriceController,
                      label: 'Entry Price',
                      prefix: '\$',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildCalculatorTextField(
                      controller: stopLossController,
                      label: 'Stop Loss',
                      prefix: '\$',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildCalculatorTextField(
                      controller: leverageController,
                      label: 'Leverage',
                      suffix: 'x',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 24),

                    // Calculate Button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final accountBalance =
                              double.tryParse(accountBalanceController.text) ??
                                  0;
                          final riskPercent =
                              double.tryParse(riskPercentController.text) ?? 0;
                          final entryPrice =
                              double.tryParse(entryPriceController.text) ?? 0;
                          final stopLoss =
                              double.tryParse(stopLossController.text) ?? 0;
                          final leverage =
                              double.tryParse(leverageController.text) ?? 0;

                          final riskAmount =
                              accountBalance * (riskPercent / 100);
                          final priceDistance = (entryPrice - stopLoss).abs();
                          final positionSize =
                              (riskAmount / priceDistance) * leverage;

                          _showResultModal(
                            title: 'Position Size Result',
                            results: [
                              {
                                'label': 'Risk Amount',
                                'value': '\$${riskAmount.toStringAsFixed(2)}'
                              },
                              {
                                'label': 'Position Size',
                                'value': positionSize.toStringAsFixed(4)
                              },
                              {
                                'label': 'Total Value',
                                'value':
                                    '\$${(positionSize * entryPrice).toStringAsFixed(2)}'
                              },
                              {
                                'label': 'Required Margin',
                                'value':
                                    '\$${((positionSize * entryPrice) / leverage).toStringAsFixed(2)}'
                              },
                            ],
                          );
                        },
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Calculate'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLiquidationCalculatorDialog(
    TextEditingController entryPriceController,
    TextEditingController positionSizeController,
    TextEditingController leverageController,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Drag Handle
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.lossRed.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.security,
                      color: AppTheme.lossRed,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Liquidation Calculator',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        Text(
                          'Calculate liquidation price',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildCalculatorTextField(
                      controller: entryPriceController,
                      label: 'Entry Price',
                      prefix: '\$',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildCalculatorTextField(
                      controller: positionSizeController,
                      label: 'Position Size',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildCalculatorTextField(
                      controller: leverageController,
                      label: 'Leverage',
                      suffix: 'x',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 24),

                    // Calculate Button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final entryPrice =
                              double.tryParse(entryPriceController.text) ?? 0;
                          final leverage =
                              double.tryParse(leverageController.text) ?? 0;

                          final longLiquidation =
                              entryPrice * (1 - 1 / leverage);
                          final shortLiquidation =
                              entryPrice * (1 + 1 / leverage);

                          _showResultModal(
                            title: 'Liquidation Results',
                            results: [
                              {
                                'label': 'Entry Price',
                                'value': '\$${entryPrice.toStringAsFixed(2)}'
                              },
                              {'label': 'Leverage', 'value': '${leverage}x'},
                              {
                                'label': 'Long Liquidation',
                                'value':
                                    '\$${longLiquidation.toStringAsFixed(2)}'
                              },
                              {
                                'label': 'Short Liquidation',
                                'value':
                                    '\$${shortLiquidation.toStringAsFixed(2)}'
                              },
                            ],
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.lossRed,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Calculate'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFundingRateCalculatorDialog(
    TextEditingController positionSizeController,
    TextEditingController positionValueController,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Drag Handle
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.schedule,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Funding Rate Calculator',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        Text(
                          'Calculate funding costs',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildCalculatorTextField(
                      controller: positionSizeController,
                      label: 'Position Size',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildCalculatorTextField(
                      controller: positionValueController,
                      label: 'Position Value',
                      prefix: '\$',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Info Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.blue.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.info_outline,
                                  color: Colors.blue, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Funding rates typically range from -0.01% to 0.01% and are paid every 8 hours.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Calculate Button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final positionValue =
                              double.tryParse(positionValueController.text) ??
                                  0;
                          const fundingRate = 0.01; // 0.01% example

                          final fundingCost8h =
                              positionValue * (fundingRate / 100);
                          final fundingCostDaily = fundingCost8h * 3;
                          final fundingCostMonthly = fundingCostDaily * 30;

                          _showResultModal(
                            title: 'Funding Cost Results',
                            results: [
                              {
                                'label': 'Position Value',
                                'value': '\$${positionValue.toStringAsFixed(2)}'
                              },
                              {
                                'label': 'Funding Rate',
                                'value': '${fundingRate}%'
                              },
                              {
                                'label': 'Cost per 8h',
                                'value': '\$${fundingCost8h.toStringAsFixed(2)}'
                              },
                              {
                                'label': 'Daily Cost',
                                'value':
                                    '\$${fundingCostDaily.toStringAsFixed(2)}'
                              },
                              {
                                'label': 'Monthly Cost',
                                'value':
                                    '\$${fundingCostMonthly.toStringAsFixed(2)}'
                              },
                            ],
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Calculate'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Result Modal Helper
  void _showResultModal({
    required String title,
    required List<Map<String, String>> results,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              // Success Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.profitGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 32,
                  color: AppTheme.profitGreen,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 20),

              // Results
              ...results.map((result) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          result['label']!,
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                        Text(
                          result['value']!,
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 20),

              // Close Button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalculatorTextField({
    required TextEditingController controller,
    required String label,
    String? prefix,
    String? suffix,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        suffixText: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor:
            Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
      ),
    );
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 80,
            color: AppTheme.lossRed,
          ),
          const SizedBox(height: 16),
          Text(
            'Error Loading Positions',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              error.toString(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
