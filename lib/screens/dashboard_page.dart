import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/l10n_export.dart';
import '../widgets/metric_card.dart';
import '../widgets/tiktok_modal.dart';
import '../widgets/smooth_data_widget.dart';
import '../widgets/quick_access_card.dart';
import '../widgets/gesture_trading_controls.dart';
import '../providers/system_provider.dart';
import '../screens/ai_bot_config_screen.dart';
import 'portfolio_overview_page.dart';
import '../screens/scalping_screen.dart';
import 'technical_indicators_page.dart';
import 'futures_positions_page.dart';
import '../screens/stop_loss_management_screen.dart';
import '../screens/enhanced_backtesting_screen.dart';
import 'mcp_signals_page.dart';
import '../providers/selected_symbol_provider.dart';

/// Enhanced dashboard screen with improved UX and gesture controls
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardPage> {
  bool _isTogglingEngine = false;

  Future<void> _onRefresh() async {
    // Use refreshWithLoading for user-initiated refresh to show loading indicator
    final futures = <Future<void>>[];

    futures.add(ref.read(systemStatusProvider.notifier).refreshWithLoading());
    futures.add(ref.read(metricsProvider.notifier).refreshWithLoading());
    futures.add(ref.read(healthProvider.notifier).refreshWithLoading());

    // Wait for all providers to reload
    await Future.wait(futures);
  }

  void _toggleEngine(bool isRunning) {
    HapticFeedback.mediumImpact();
    final l10n = context.l10n;

    showTikTokModal(
      context: context,
      title: isRunning ? l10n.stopEngine : l10n.startEngine,
      message: isRunning ? l10n.stopEngineMessage : l10n.startEngineMessage,
      actions: [
        TikTokModalButton(
          text: isRunning ? l10n.stop : l10n.start,
          isPrimary: true,
          icon: isRunning ? Icons.stop_circle : Icons.play_circle_filled,
          backgroundColor:
              isRunning ? const Color(0xFFF44336) : const Color(0xFF4CAF50),
          onPressed: () {
            Navigator.pop(context);
            _performEngineToggle(isRunning);
          },
        ),
        TikTokModalButton(
          text: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Future<void> _performEngineToggle(bool isRunning) async {
    if (_isTogglingEngine) return;

    setState(() => _isTogglingEngine = true);

    try {
      final notifier = ref.read(systemStatusProvider.notifier);

      if (isRunning) {
        await notifier.stopEngine();
      } else {
        await notifier.startEngine();
      }

      if (mounted) {
        HapticFeedback.heavyImpact();
        final l10n = context.l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isRunning ? l10n.engineStoppedSuccess : l10n.engineStartedSuccess,
            ),
            backgroundColor: const Color(0xFF4CAF50),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final l10n = context.l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: const Color(0xFFF44336),
            action: SnackBarAction(
              label: l10n.refresh,
              textColor: Colors.white,
              onPressed: () => _performEngineToggle(isRunning),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTogglingEngine = false);
      }
    }
  }

  Color _getHealthColor(String status) {
    switch (status.toLowerCase()) {
      case 'healthy':
        return const Color(0xFF4CAF50);
      case 'degraded':
        return Colors.orange;
      case 'down':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  // Enhanced gesture action handlers
  void _handleBuyAction(BuildContext context) {
    HapticFeedback.mediumImpact();
    _showTradingDialog(context, 'Comprar', Colors.green, Icons.trending_up);
  }

  void _handleSellAction(BuildContext context) {
    HapticFeedback.mediumImpact();
    _showTradingDialog(context, 'Vender', Colors.red, Icons.trending_down);
  }

  void _handleCloseAction(BuildContext context) {
    HapticFeedback.mediumImpact();
    _showTradingDialog(context, 'Cerrar Posición', Colors.orange, Icons.close);
  }

  void _handleAnalyzeAction(BuildContext context) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const TechnicalIndicatorsPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: animation.drive(
              Tween(begin: const Offset(0.0, 1.0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeInOut)),
            ),
            child: child,
          );
        },
      ),
    );
  }

  void _showTradingDialog(
      BuildContext context, String action, Color color, IconData icon) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(action),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('¿Confirmar acción de $action?'),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Símbolo: '),
                Chip(
                  label: const Text('BTC/USDT'),
                  backgroundColor: color.withValues(alpha: 0.1),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$action ejecutado'),
                  backgroundColor: color,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: color),
            child: Text(action),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    final systemStatusAsync = ref.watch(systemStatusProvider);
    final metricsAsync = ref.watch(metricsProvider);
    final healthAsync = ref.watch(healthProvider);

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: Scaffold(
        body: systemStatusAsync.smoothWhen(
          data: (systemStatus) {
            final isEngineRunning = systemStatus.running;

            return ListView(
              padding: const EdgeInsets.all(6),
              children: [
                // Enhanced Quick Access Card
                const QuickAccessCard(),
                const SizedBox(height: 16),

                // Gesture Trading Controls
                GestureTradingControls(
                  currentSymbol: 'BTC/USDT', // This should come from a provider
                  onBuy: () => _handleBuyAction(context),
                  onSell: () => _handleSellAction(context),
                  onClose: () => _handleCloseAction(context),
                  onAnalyze: () => _handleAnalyzeAction(context),
                  enabled: isEngineRunning,
                ),
                const SizedBox(height: 16),

                // System Status Card
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(
                                    isEngineRunning
                                        ? Icons.play_circle_filled
                                        : Icons.stop_circle,
                                    size: 32,
                                    color: isEngineRunning
                                        ? const Color(0xFF4CAF50)
                                        : Colors.grey,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.scalpingEngine,
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          isEngineRunning
                                              ? l10n.running
                                              : l10n.stopped,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            healthAsync.smoothWhen(
                              data: (health) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _getHealthColor(health.status)
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: _getHealthColor(health.status),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      health.status.toUpperCase(),
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: _getHealthColor(health.status),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              loading: const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                              error: (_, __) =>
                                  const Icon(Icons.error, color: Colors.red),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 12),
                        metricsAsync.smoothWhen(
                          data: (metrics) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatusInfo(
                                l10n.uptime,
                                systemStatus.uptime,
                                theme,
                              ),
                              _buildStatusInfo(
                                l10n.activePositions,
                                metrics.activePositions.toString(),
                                theme,
                              ),
                              _buildStatusInfo(
                                l10n.avgLatency,
                                '${metrics.avgLatencyMs.toStringAsFixed(0)}${l10n.ms}',
                                theme,
                              ),
                            ],
                          ),
                          loading: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          error: (e, _) => Center(
                            child: Text(
                              'Error: ${e.toString()}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Quick Access Card
                _buildQuickAccessCard(context),
                const SizedBox(height: 20),

                // Metrics Grid
                Text(
                  l10n.keyMetrics,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                metricsAsync.smoothWhen(
                  data: (metrics) => GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio:
                        1.6, // Increased from 1.4 to give more width
                    children: [
                      MetricCard(
                        icon: Icons.attach_money,
                        title: l10n.totalPnl,
                        value:
                            '${metrics.totalPnl >= 0 ? '+' : ''}\$${metrics.totalPnl.toStringAsFixed(2)}',
                        change:
                            '${metrics.dailyPnl >= 0 ? '+' : ''}${metrics.dailyPnl.toStringAsFixed(1)}% ${l10n.today}',
                        changeColor: metrics.dailyPnl >= 0
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFF44336),
                        isLoading: false,
                      ),
                      MetricCard(
                        icon: Icons.percent,
                        title: l10n.winRate,
                        value: '${metrics.winRate.toStringAsFixed(1)}%',
                        change: metrics.winRate >= 50
                            ? l10n.aboveTarget
                            : l10n.belowTarget,
                        changeColor: metrics.winRate >= 50
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFF44336),
                        isLoading: false,
                      ),
                      MetricCard(
                        icon: Icons.account_balance_wallet,
                        title: l10n.activePositions,
                        value: metrics.activePositions.toString(),
                        change: l10n.openTrades,
                        isLoading: false,
                      ),
                      MetricCard(
                        icon: Icons.speed,
                        title: l10n.avgLatency,
                        value:
                            '${metrics.avgLatencyMs.toStringAsFixed(0)}${l10n.ms}',
                        change: metrics.avgLatencyMs < 100
                            ? l10n.excellent
                            : l10n.good,
                        changeColor: metrics.avgLatencyMs < 100
                            ? const Color(0xFF4CAF50)
                            : Colors.orange,
                        isLoading: false,
                      ),
                    ],
                  ),
                  loading: const Center(
                    child: Padding(
                      padding: EdgeInsets.all(48.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.error, color: Colors.red, size: 48),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${e.toString()}',
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _onRefresh,
                            icon: const Icon(Icons.refresh),
                            label: Text(l10n.refresh),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Quick Actions
                Text(
                  l10n.quickActions,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.refresh),
                        title: Text(l10n.refreshData),
                        subtitle: Text(l10n.lastUpdatedNow),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _onRefresh();
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.analytics),
                        title: Text(l10n.viewAnalytics),
                        subtitle: Text(l10n.detailedCharts),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          // Navigate to analytics
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
          loading: const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${e.toString()}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _onRefresh,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.refresh),
                  ),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: systemStatusAsync.maybeWhen(
          data: (systemStatus) => FloatingActionButton.extended(
            heroTag: "dashboard_fab", // Unique hero tag to prevent conflicts
            onPressed: _isTogglingEngine
                ? null
                : () => _toggleEngine(systemStatus.running),
            icon: Icon(
              systemStatus.running ? Icons.stop : Icons.play_arrow,
            ),
            label:
                Text(systemStatus.running ? l10n.stopEngine : l10n.startEngine),
            backgroundColor: systemStatus.running
                ? const Color(0xFFF44336)
                : const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
          ),
          orElse: () => null,
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }

  Widget _buildStatusInfo(String label, String value, ThemeData theme) {
    return Flexible(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessCard(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.flash_on,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Acceso Rápido - Nuevas Funciones',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Grid de accesos rápidos - Pantallas Integradas
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.5,
            children: [
              _buildQuickAccessButton(
                context,
                icon: Icons.account_balance_wallet,
                label: 'Portfolio',
                badge: 'PRO',
                badgeColor: Colors.green,
                color: Colors.green,
                onTap: () => _navigateToPortfolio(context),
              ),
              _buildQuickAccessButton(
                context,
                icon: Icons.flash_on,
                label: 'Scalping',
                badge: 'FAST',
                badgeColor: Colors.orange,
                color: Colors.orange,
                onTap: () => _navigateToScalping(context),
              ),
              _buildQuickAccessButton(
                context,
                icon: Icons.candlestick_chart,
                label: 'Indicadores',
                badge: 'AI',
                badgeColor: Colors.purple,
                color: Colors.purple,
                onTap: () => _navigateToIndicators(context),
              ),
              _buildQuickAccessButton(
                context,
                icon: Icons.account_balance,
                label: 'Futures',
                badge: 'NEW',
                badgeColor: Colors.blue,
                color: Colors.blue,
                onTap: () => _navigateToFutures(context),
              ),
              _buildQuickAccessButton(
                context,
                icon: Icons.security,
                label: 'Stop-Loss',
                badge: 'ADV',
                badgeColor: Colors.red,
                color: Colors.red,
                onTap: () => _navigateToStopLoss(context),
              ),
              _buildQuickAccessButton(
                context,
                icon: Icons.analytics,
                label: 'Backtesting',
                badge: 'MCP',
                badgeColor: Colors.teal,
                color: Colors.teal,
                onTap: () => _navigateToBacktesting(context),
              ),
              _buildQuickAccessButton(
                context,
                icon: Icons.psychology,
                label: 'Análisis IA',
                badge: 'AI',
                badgeColor: Colors.deepPurple,
                color: Colors.deepPurple,
                onTap: () => _navigateToAIAnalysis(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),

          // Sección de funciones clásicas
          Text(
            'Funciones Principales',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.5,
            children: [
              _buildQuickAccessButton(
                context,
                icon: Icons.account_balance_wallet,
                label: 'Portfolio',
                color: Colors.green,
                onTap: () => _navigateToPortfolio(context),
              ),
              _buildQuickAccessButton(
                context,
                icon: Icons.candlestick_chart,
                label: 'Indicators',
                color: Colors.purple,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const TechnicalIndicatorsPage(),
                  ),
                ),
              ),
              _buildQuickAccessButton(
                context,
                icon: Icons.flash_on,
                label: 'Scalping',
                color: Colors.orange,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ScalpingScreen(),
                  ),
                ),
              ),
              _buildQuickAccessButton(
                context,
                icon: Icons.smart_toy,
                label: 'AI Bot',
                color: Colors.blue,
                onTap: () => _navigateToBotControl(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    String? badge,
    Color? badgeColor,
  }) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeColor ?? color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToBotControl(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AiBotConfigScreen(),
      ),
    );
  }

  void _navigateToPortfolio(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PortfolioOverviewPage(),
      ),
    );
  }

  void _navigateToScalping(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ScalpingScreen(),
      ),
    );
  }

  void _navigateToIndicators(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TechnicalIndicatorsPage(),
      ),
    );
  }

  void _navigateToFutures(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const FuturesPositionsPage(),
      ),
    );
  }

  void _navigateToStopLoss(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const StopLossManagementScreen(),
      ),
    );
  }

  void _navigateToBacktesting(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const EnhancedBacktestingScreen(),
      ),
    );
  }

  void _navigateToAIAnalysis(BuildContext context) {
    // Get current selected symbol from global state
    final symbol = ref.read(selectedSymbolProvider);
    final exchange = ref.read(selectedExchangeProvider);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => McpSignalsPage(
          exchange: exchange,
          pair: symbol,
        ),
      ),
    );
  }
}
