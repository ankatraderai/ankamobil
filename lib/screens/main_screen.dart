import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/health_provider.dart';
import '../providers/ai_bot_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/enhanced_navigation_widget.dart';
import '../widgets/contextual_help_system.dart';
import '../widgets/enhanced_floating_action_button.dart';
import '../widgets/error_display.dart';
import 'dashboard_page.dart';
import 'positions_screen.dart';
import 'strategies_screen.dart';
import 'risk_screen.dart';
import 'settings_screen.dart';
// Pantallas principales integradas
import 'multi_timeframe_screen.dart';
import 'enhanced_backtesting_screen.dart';
import 'notification_settings_screen.dart';
import 'ai_bot_config_screen.dart';
import 'futures_positions_page.dart';
import 'stop_loss_management_screen.dart';
import 'scalping_screen.dart';
import 'websocket_subscription_screen.dart';
import 'technical_indicators_page.dart';
import 'portfolio_overview_page.dart';
import 'backend_integration_test_screen.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/logout_button.dart';
import '../widgets/symbol_selector.dart';
import '../widgets/connection_status_banner.dart';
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
        body: Column(
          children: [
            // Connection Status Banner - Shows when WebSocket is unavailable
            const ConnectionStatusBanner(),
            // Global Symbol Selector - Available across all screens
            Container(
              // padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SymbolSelector(
                compact: true,
                showExchange: true,
                onSymbolChanged: () {
                  // Trigger refresh on screens that depend on symbol
                  setState(() {});
                },
              ),
            ),
            // Main content
            Expanded(
              child: AnimatedBuilder(
                animation: _slideAnimation,
                builder: (context, child) {
                  return SlideTransition(
                    position: _slideAnimation,
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: _onPageChanged,
                      children: [
                        const DashboardPage(),
                        const PositionsScreen(),
                        const StrategiesScreen(),
                        const RiskScreen(),
                        _buildMoreScreen(),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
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
            const NavigationShortcut(
                key: 'Ctrl+1', description: 'Ir al dashboard'),
            const NavigationShortcut(key: 'R', description: 'Actualizar datos'),
          ],
        ),
        NavigationItem(
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet,
          label: l10n.positions,
          description: 'Gestión de posiciones activas y historial',
          shortcuts: [
            const NavigationShortcut(
                key: 'Ctrl+2', description: 'Ir a posiciones'),
            const NavigationShortcut(key: 'N', description: 'Nueva posición'),
          ],
        ),
        NavigationItem(
          icon: Icons.psychology_outlined,
          selectedIcon: Icons.psychology,
          label: l10n.strategies,
          description: 'Configuración y ejecución de estrategias',
          shortcuts: [
            const NavigationShortcut(
                key: 'Ctrl+3', description: 'Ir a estrategias'),
            const NavigationShortcut(
                key: 'P', description: 'Ejecutar estrategia'),
          ],
        ),
        NavigationItem(
          icon: Icons.security_outlined,
          selectedIcon: Icons.security,
          label: l10n.risk,
          description: 'Monitoreo y gestión de riesgo',
          shortcuts: [
            const NavigationShortcut(key: 'Ctrl+4', description: 'Ir a riesgo'),
            const NavigationShortcut(
                key: 'A', description: 'Análisis de riesgo'),
          ],
        ),
        NavigationItem(
          icon: Icons.more_horiz_outlined,
          selectedIcon: Icons.more_horiz,
          label: l10n.more,
          description: 'Herramientas adicionales y configuración',
          shortcuts: [
            const NavigationShortcut(
                key: 'Ctrl+5', description: 'Ir a más opciones'),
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
                    ListTile(
                      leading: const Icon(Icons.account_balance_wallet),
                      title: const Text('Portfolio Overview'),
                      subtitle: const Text('Advanced metrics & performance'),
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
                            builder: (context) => const PortfolioOverviewPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.candlestick_chart),
                      title: const Text('Technical Indicators'),
                      subtitle:
                          const Text('Pattern detection & trading signals'),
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
                            builder: (context) =>
                                const TechnicalIndicatorsPage(),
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
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'NEW',
                          style: TextStyle(
                              fontSize: 10, fontWeight: FontWeight.bold),
                        ),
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
                            builder: (context) => const FuturesPositionsPage(),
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
                      leading: const Icon(Icons.flash_on),
                      title: const Text('Scalping Tools'),
                      subtitle: const Text('High-frequency trading interface'),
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
                          'FAST',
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
                            builder: (context) => const ScalpingScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.smart_toy),
                      title: const Text('AI Bot Config'),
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
                      leading: const Icon(Icons.notifications),
                      title: const Text('Notification Settings'),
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
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.subscriptions),
                      title: const Text('WebSocket Subscriptions'),
                      subtitle:
                          const Text('Manage real-time data subscriptions'),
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
                          'MCP',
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
                                const WebSocketSubscriptionScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.science_outlined),
                      title: const Text('Backend Integration Tests'),
                      subtitle: const Text('Test MCP backend connectivity'),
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
                          'DEV',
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
                                const BackendIntegrationTestScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.settings),
                      title: Text(l10n.settings),
                      subtitle: Text(l10n.appPreferences),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _onSettingsTap,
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
