import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../screens/ai_bot_config_screen.dart';
import '../screens/stop_loss_management_screen.dart';
import '../screens/portfolio_overview_page.dart';
import '../screens/scalping_screen.dart';
import '../screens/technical_indicators_page.dart';
import 'adaptive_card.dart';

/// Enhanced quick access widget with improved UX and gesture support
class QuickAccessCard extends StatefulWidget {
  const QuickAccessCard({super.key});

  @override
  State<QuickAccessCard> createState() => _QuickAccessCardState();
}

class _QuickAccessCardState extends State<QuickAccessCard>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(6),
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
                  'Acceso Rápido',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const Spacer(),
                Tooltip(
                  message: 'Acceso rápido a funcionalidades principales',
                  child: Icon(
                    Icons.help_outline,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Enhanced grid with gesture support
            LayoutBuilder(
              builder: (context, constraints) {
                // Responsive grid configuration
                final width = constraints.maxWidth;
                final isSmallScreen = width < 350;
                final isMediumScreen = width < 500;

                // Calculate responsive values optimized for adaptive cards
                final crossAxisCount = isSmallScreen ? 1 : 2;
                final aspectRatio = isSmallScreen
                    ? 3.0 // Compact single column
                    : isMediumScreen
                        ? 2.0 // Balanced for medium screens
                        : 2.2; // Optimal for larger screens

                final spacing = (width * 0.03).clamp(8.0, 16.0);

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: spacing,
                    crossAxisSpacing: spacing,
                    childAspectRatio: aspectRatio,
                  ),
                  itemCount: 5,
                  itemBuilder: (context, index) {
                    final items = [
                      {
                        'icon': Icons.account_balance_wallet,
                        'label': 'Portfolio',
                        'subtitle': 'Métricas avanzadas',
                        'color': Colors.green,
                        'onTap': () => _navigateToPortfolio(context),
                      },
                      {
                        'icon': Icons.candlestick_chart,
                        'label': 'Indicators',
                        'subtitle': 'Análisis técnico',
                        'color': Colors.purple,
                        'onTap': () => _navigateToIndicators(context),
                      },
                      {
                        'icon': Icons.flash_on,
                        'label': 'Scalping',
                        'subtitle': 'Trading rápido',
                        'color': Colors.orange,
                        'onTap': () => _navigateToScalping(context),
                      },
                      {
                        'icon': Icons.smart_toy,
                        'label': 'AI Bot',
                        'subtitle': 'Trading automático',
                        'color': Colors.blue,
                        'onTap': () => _navigateToBotControl(context),
                      },
                      {
                        'icon': Icons.security,
                        'label': 'Stop-Loss',
                        'subtitle': 'Gestión de riesgo',
                        'color': Colors.red,
                        'onTap': () => _navigateToStopLoss(context),
                      },
                    ];

                    final item = items[index];
                    return _buildEnhancedQuickAccessButton(
                      context,
                      index: index,
                      icon: item['icon'] as IconData,
                      label: item['label'] as String,
                      subtitle: item['subtitle'] as String,
                      color: item['color'] as Color,
                      onTap: item['onTap'] as VoidCallback,
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedQuickAccessButton(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isHovered = _hoveredIndex == index;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() => _hoveredIndex = null),
      child: GestureDetector(
        onTapDown: (_) => _animationController.forward(),
        onTapUp: (_) => _animationController.reverse(),
        onTapCancel: () => _animationController.reverse(),
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        onLongPress: () {
          HapticFeedback.mediumImpact();
          _showQuickActionTooltip(context, label, subtitle);
        },
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _hoveredIndex == index ? _scaleAnimation.value : 1.0,
              child: AdaptiveCard(
                icon: icon,
                title: label,
                subtitle: subtitle,
                color: color,
                isHovered: isHovered,
                onTap: onTap,
              ),
            );
          },
        ),
      ),
    );
  }

  void _showQuickActionTooltip(
      BuildContext context, String title, String subtitle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.info_outline, size: 20),
            const SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(subtitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _navigateToPortfolio(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const PortfolioOverviewPage(),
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

  void _navigateToBotControl(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AiBotConfigScreen(),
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

  void _navigateToIndicators(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const TechnicalIndicatorsPage(),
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

  void _navigateToScalping(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const ScalpingScreen(),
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

  void _navigateToStopLoss(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const StopLossManagementScreen(),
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
}
