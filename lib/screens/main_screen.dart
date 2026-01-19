import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/health_provider.dart';
import '../providers/ai_bot_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/enhanced_navigation_widget.dart';
import '../widgets/contextual_help_system.dart';
import '../widgets/enhanced_floating_action_button.dart';
import '../utils/error_handler.dart';
import 'dashboard_screen.dart';
import 'positions_screen.dart';
import 'strategies_screen.dart';
import 'risk_screen.dart';
import 'settings_screen.dart';
import 'multi_timeframe_screen.dart';
import 'backtest_screen.dart';
import 'enhanced_backtesting_screen.dart';
import 'optimization_screen.dart';
import 'strategy_optimization_screen.dart';
import 'trading_pairs_screen.dart';
import 'alerts_management_screen.dart';
import 'notifications_screen.dart';
import 'notification_settings_screen.dart';
import 'execution_stats_screen.dart';
import 'performance_charts_screen.dart';
import 'ai_bot_config_screen.dart';
import 'comprehensive_analysis_screen.dart';
import 'futures_positions_screen.dart';
import 'trading_hub_screen.dart';
import 'mcp_main_screen.dart';
import 'market_type_demo_screen.dart';
import 'ai_dashboard_screen.dart';
import 'websocket_test_screen.dart';
import 'hedge_mode_screen.dart';
import 'stop_loss_management_screen.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/logout_button.dart';
import '../l10n/l10n_export.dart';

/// Enhanced main screen with improved UX, gestures, and contextual help
class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  late AnimationController _pageTransitionController;
  late Animation<Offset> _slideAnimation;

  // Screen names for contextual help
  final List<String> _screenNames = [
    'Dashboard',
    'Positions',
    'Strategies',
    'Risk',
    'More',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pageTransitionController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _pageTransitionController,
      curve: Curves.easeInOut,
    ));

    _pageTransitionController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pageTransitionController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Trigger page transition animation
    _pageTransitionController.reset();
    _pageTransitionController.forward();
  }

  void _onTabTapped(int index) {
    HapticFeedback.lightImpact();
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onSettingsTap() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SettingsScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: animation.drive(
              Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeInOut)),
            ),
            child: child,
          );
        },
      ),
    );
  }

  String _getAppBarTitle(BuildContext context) {
    final l10n = context.l10n;
    switch (_currentIndex) {
      case 0:
        return l10n.tradingDashboard;
      case 1:
        return l10n.positions;
      case 2:
        return l10n.strategies;
      case 3:
        return l10n.riskMonitor;
      case 4:
        return l10n.more;
      default:
        return l10n.tradingMCP;
    }
  }

  List<HelpItem> _getHelpItemsForCurrentScreen() {
    switch (_currentIndex) {
      case 0: // Dashboard
        return [
          const HelpItem(
            title: 'Vista General',
            description:
                'Monitorea el estado del sistema y métricas clave en tiempo real',
            icon: Icons.dashboard,
          ),
          const HelpItem(
            title: 'Acceso Rápido',
            description:
                'Usa las tarjetas de acceso rápido para navegar a funciones principales',
            icon: Icons.flash_on,
          ),
          const HelpItem(
            title: 'Estado del Sistema',
            description:
                'Verifica el estado de conexión y rendimiento en la barra superior',
            icon: Icons.info,
          ),
        ];
      case 1: // Positions
        return [
          const HelpItem(
            title: 'Gestión de Posiciones',
            description: 'Ve y gestiona todas tus posiciones activas',
            icon: Icons.account_balance_wallet,
          ),
          const HelpItem(
            title: 'Acciones Rápidas',
            description: 'Desliza elementos para acceder a acciones rápidas',
            icon: Icons.swipe,
          ),
        ];
      case 2: // Strategies
        return [
          const HelpItem(
            title: 'Estrategias de Trading',
            description: 'Configura y ejecuta estrategias automatizadas',
            icon: Icons.psychology,
          ),
          const HelpItem(
            title: 'Optimización',
            description: 'Optimiza parámetros para mejorar el rendimiento',
            icon: Icons.tune,
          ),
        ];
      case 3: // Risk
        return [
          const HelpItem(
            title: 'Monitoreo de Riesgo',
            description: 'Supervisa el riesgo de tu portfolio en tiempo real',
            icon: Icons.security,
          ),
          const HelpItem(
            title: 'Alertas',
            description: 'Configura alertas para niveles de riesgo críticos',
            icon: Icons.warning,
          ),
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final connectivityStatus = ref.watch(connectivityStatusProvider);

    // Listen for AI Bot errors and show snackbars
    ref.listen<AIBotState>(aiBotProvider, (previous, current) {
      if (current.error != null &&
          (previous?.error != current.error) &&
          mounted) {
        showErrorSnackbar(context, current.userFriendlyError ?? current.error!);
      }
    });

    // Determine connection status and system status from health data
    final isConnected = connectivityStatus.isConnected;

    final systemStatus = connectivityStatus == ConnectivityStatus.connected
        ? 'running'
        : connectivityStatus == ConnectivityStatus.checking
            ? 'connecting'
            : 'error';

    return ContextualHelpSystem(
      screenName: _screenNames[_currentIndex],
      helpItems: _getHelpItemsForCurrentScreen(),
      child: Scaffold(
        appBar: CustomAppBar(
          title: _getAppBarTitle(context),
          status: systemStatus,
          isConnected: isConnected,
          onSettingsTap: _onSettingsTap,
        ),
        body: AnimatedBuilder(
          animation: _slideAnimation,
          builder: (context, child) {
            return SlideTransition(
              position: _slideAnimation,
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                children: [
                  const DashboardScreen(),
                  const PositionsScreen(),
                  const StrategiesScreen(),
                  const RiskScreen(),
                  _buildMoreScreen(),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: _buildEnhancedBottomNavigation(),
        floatingActionButton: SmartFloatingActionButton(
          screenName: _screenNames[_currentIndex],
        ),
      ),
    );
  }

  Widget _buildEnhancedBottomNavigation() {
    final l10n = context.l10n;

    return EnhancedNavigationWidget(
      selectedIndex: _currentIndex,
      onItemSelected: _onTabTapped,
      items: [
        NavigationItem(
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard,
          label: l10n.home,
          description: 'Vista general del sistema y métricas principales',
          shortcuts: [
            const NavigationShortcut(key: 'Ctrl+1', description: 'Ir al dashboard'),
            const NavigationShortcut(key: 'R', description: 'Actualizar datos'),
          ],
        ),
        NavigationItem(
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet,
          label: l10n.positions,
          description: 'Gestión de posiciones activas y historial',
          shortcuts: [
            const NavigationShortcut(key: 'Ctrl+2', description: 'Ir a posiciones'),
            const NavigationShortcut(key: 'N', description: 'Nueva posición'),
          ],
        ),
        NavigationItem(
          icon: Icons.psychology_outlined,
          selectedIcon: Icons.psychology,
          label: l10n.strategies,
          description: 'Configuración y ejecución de estrategias',
          shortcuts: [
            const NavigationShortcut(key: 'Ctrl+3', description: 'Ir a estrategias'),
            const NavigationShortcut(key: 'P', description: 'Ejecutar estrategia'),
          ],
        ),
        NavigationItem(
          icon: Icons.security_outlined,
          selectedIcon: Icons.security,
          label: l10n.risk,
          description: 'Monitoreo y gestión de riesgo',
          shortcuts: [
            const NavigationShortcut(key: 'Ctrl+4', description: 'Ir a riesgo'),
            const NavigationShortcut(key: 'A', description: 'Análisis de riesgo'),
          ],
        ),
        NavigationItem(
          icon: Icons.more_horiz_outlined,
          selectedIcon: Icons.more_horiz,
          label: l10n.more,
          description: 'Herramientas adicionales y configuración',
          shortcuts: [
            const NavigationShortcut(key: 'Ctrl+5', description: 'Ir a más opciones'),
            const NavigationShortcut(key: 'S', description: 'Configuración'),
          ],
        ),
      ],
    );
  }

  Widget _buildMoreScreen() {
    return Builder(builder: (context) {
      final l10n = context.l10n;
      return Consumer(
        builder: (context, ref, child) {
          final authState = ref.watch(authProvider);
          final currentUser = authState.user;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Sección: Cuenta (si está autenticado)
              if (currentUser != null) ...[
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.account_circle,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Mi Cuenta',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(
                            Icons.person,
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          ),
                        ),
                        title: Text(
                          currentUser.displayName ??
                              currentUser.email ??
                              currentUser.phoneNumber ??
                              'Usuario',
                        ),
                        subtitle: Text(
                          currentUser.email ??
                              currentUser.phoneNumber ??
                              'Nivel ${currentUser.level}',
                        ),
                      ),
                      const Divider(height: 1),
                      const LogoutButton(),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              // Nueva sección: Funcionalidades Avanzadas
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Funcionalidades Avanzadas',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.psychology),
                      title: const Text('Dashboard de IA'),
                      subtitle:
                          const Text('Análisis inteligente y recomendaciones'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'AI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AIDashboardScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.smart_toy),
                      title: const Text('Bot Autónomo'),
                      subtitle:
                          const Text('Control y monitoreo del bot de trading'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'BOT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AiBotConfigScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.insights),
                      title: const Text('Análisis Comprensivo'),
                      subtitle:
                          const Text('Análisis técnico multi-temporal con IA'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'PRO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const ComprehensiveAnalysisScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.dashboard_customize),
                      title: const Text('Trading Hub'),
                      subtitle: const Text('Interfaz unificada de trading'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'NEW',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const TradingHubScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sección: Herramientas de Análisis
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.analytics,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Herramientas de Análisis',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.analytics),
                      title: Text(l10n.multiTimeframeAnalysis),
                      subtitle: Text(l10n.technicalAnalysisMultipleTimeframes),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const MultiTimeframeScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.history),
                      title: Text(l10n.backtesting),
                      subtitle: Text(l10n.testStrategiesWithHistoricalData),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const BacktestScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.flash_on),
                      title: const Text('Enhanced Backtesting'),
                      subtitle: const Text(
                          'Advanced backtesting with MCP tools integration'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'NEW',
                              style: TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const EnhancedBacktestingScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.tune),
                      title: Text(l10n.parameterOptimization),
                      subtitle: Text(l10n.optimizeStrategyParameters),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const OptimizationScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.rocket_launch),
                      title: const Text('Strategy Optimization'),
                      subtitle: const Text(
                          'Advanced parameter optimization with MCP tools'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const StrategyOptimizationScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.speed),
                      title: Text(l10n.executionStats),
                      subtitle: Text(l10n.viewLatencyPerformance),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ExecutionStatsScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.show_chart),
                      title: Text(l10n.performanceCharts),
                      subtitle: Text(l10n.detailedCharts),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const PerformanceChartsScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.paid),
                      title: Text(l10n.tradingPairs),
                      subtitle: Text(l10n.manageTradingPairs),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const TradingPairsScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Consumer(
                        builder: (context, ref, child) {
                          return const NotificationBadge(
                            child: Icon(Icons.notifications),
                            showZero: false,
                          );
                        },
                      ),
                      title: Text(l10n.alerts),
                      subtitle: Text(l10n.configureNotifications),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const AlertsManagementScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.settings),
                      title: const Text('Configurar Notificaciones'),
                      subtitle: const Text('Gestionar tipos y permisos'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const NotificationSettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sección: Trading Avanzado
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.trending_up,
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Trading Avanzado',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.tertiary,
                                ),
                          ),
                        ],
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.account_balance),
                      title: const Text('Posiciones Futures'),
                      subtitle: const Text('Gestión de posiciones de futuros'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const FuturesPositionsScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.swap_horizontal_circle),
                      title: const Text('Hedge Mode Trading'),
                      subtitle: const Text(
                          'Advanced hedge positions with LONG/SHORT'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'PRO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const HedgeModeScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.security),
                      title: const Text('Advanced Stop-Loss'),
                      subtitle: const Text('Professional stop-loss management'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'ADV',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const StopLossManagementScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.swap_horiz),
                      title: const Text('Tipos de Mercado'),
                      subtitle: const Text('Spot, Futures, Margin, Options'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'DEMO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const MarketTypeDemoScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.analytics),
                      title: const Text('MCP Trading'),
                      subtitle: const Text('Señales y análisis MCP'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const MCPMainScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.settings_suggest),
                      title: const Text('Configuración del Bot'),
                      subtitle:
                          const Text('Configurar parámetros del bot de IA'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AiBotConfigScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sección: Configuración
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.settings,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Configuración',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                          ),
                        ],
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.settings),
                      title: Text(l10n.settings),
                      subtitle: Text(l10n.appPreferences),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        // Navigate to settings
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.wifi),
                      title: const Text('WebSocket Test'),
                      subtitle:
                          const Text('Test real-time WebSocket connection'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const WebSocketTestScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(l10n.about),
                      subtitle: Text(l10n.appInformation),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _showAboutDialog();
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
    });
  }

  void _showAboutDialog() {
    final l10n = context.l10n;
    showAboutDialog(
      context: context,
      applicationName: l10n.tradingMCP,
      applicationVersion: l10n.appVersion,
      applicationIcon: const Icon(
        Icons.currency_bitcoin,
        size: 48,
        color: Color(0xFF4CAF50),
      ),
      children: [
        Text(l10n.appDescription),
        const SizedBox(height: 16),
        Text(l10n.backendVersion),
      ],
    );
  }
}
