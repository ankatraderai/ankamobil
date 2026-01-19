import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Enhanced floating action button with contextual actions and smart behavior
class EnhancedFloatingActionButton extends ConsumerStatefulWidget {
  final List<FloatingAction> actions;
  final String? tooltip;
  final bool autoHide;
  final Duration autoHideDelay;

  const EnhancedFloatingActionButton({
    super.key,
    required this.actions,
    this.tooltip,
    this.autoHide = true,
    this.autoHideDelay = const Duration(seconds: 3),
  });

  @override
  ConsumerState<EnhancedFloatingActionButton> createState() =>
      _EnhancedFloatingActionButtonState();
}

class _EnhancedFloatingActionButtonState
    extends ConsumerState<EnhancedFloatingActionButton>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _expandController;
  late Animation<double> _mainAnimation;
  late Animation<double> _expandAnimation;
  late Animation<double> _rotationAnimation;

  bool _isExpanded = false;
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _expandController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );

    _mainAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: Curves.elasticOut,
    ));

    _expandAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.125, // 45 degrees
    ).animate(CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOut,
    ));

    // Show FAB after a delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _mainController.forward();
      }
    });

    // Auto-hide if enabled
    if (widget.autoHide) {
      _startAutoHideTimer();
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _expandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: Listenable.merge([_mainAnimation, _expandAnimation]),
      builder: (context, child) {
        return Stack(
          alignment: Alignment.bottomRight,
          children: [
            // Action buttons
            ..._buildActionButtons(),

            // Main FAB
            Transform.scale(
              scale: _mainAnimation.value,
              child: Transform.rotate(
                angle: _rotationAnimation.value * 2 * 3.14159,
                child: FloatingActionButton(
                  heroTag: 'enhanced_fab_main',
                  onPressed: _toggleExpanded,
                  tooltip: widget.tooltip ?? 'Acciones rápidas',
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      _isExpanded ? Icons.close : Icons.add,
                      key: ValueKey(_isExpanded),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildActionButtons() {
    if (!_isExpanded) return [];

    return widget.actions.asMap().entries.map((entry) {
      final index = entry.key;
      final action = entry.value;
      final offset = (index + 1) * 70.0;

      return Transform.translate(
        offset: Offset(0, -offset * _expandAnimation.value),
        child: Transform.scale(
          scale: _expandAnimation.value,
          child: Opacity(
            opacity: _expandAnimation.value,
            child: FloatingActionButton(
              mini: true,
              heroTag: 'enhanced_fab_action_$index',
              backgroundColor: action.backgroundColor ??
                  Theme.of(context).colorScheme.secondary,
              foregroundColor: action.foregroundColor ??
                  Theme.of(context).colorScheme.onSecondary,
              onPressed: () => _executeAction(action),
              tooltip: action.tooltip,
              child: Icon(action.icon),
            ),
          ),
        ),
      );
    }).toList();
  }

  void _toggleExpanded() {
    HapticFeedback.lightImpact();

    setState(() {
      _isExpanded = !_isExpanded;
    });

    if (_isExpanded) {
      _expandController.forward();
    } else {
      _expandController.reverse();
    }

    // Reset auto-hide timer
    if (widget.autoHide) {
      _startAutoHideTimer();
    }
  }

  void _executeAction(FloatingAction action) {
    HapticFeedback.mediumImpact();

    // Collapse first
    _expandController.reverse();
    setState(() {
      _isExpanded = false;
    });

    // Execute action after a short delay
    Future.delayed(const Duration(milliseconds: 100), () {
      action.onPressed();
    });

    // Show feedback
    if (action.showFeedback) {
      _showActionFeedback(action);
    }

    // Reset auto-hide timer
    if (widget.autoHide) {
      _startAutoHideTimer();
    }
  }

  void _showActionFeedback(FloatingAction action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              action.icon,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(action.feedbackMessage ?? action.tooltip),
          ],
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _startAutoHideTimer() {
    Future.delayed(widget.autoHideDelay, () {
      if (mounted && !_isExpanded) {
        _hideFAB();
      }
    });
  }

  void _hideFAB() {
    _mainController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _isVisible = false;
        });
      }
    });
  }

  void _showFAB() {
    setState(() {
      _isVisible = true;
    });
    _mainController.forward();
  }
}

/// Floating action model
class FloatingAction {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool showFeedback;
  final String? feedbackMessage;

  const FloatingAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.showFeedback = true,
    this.feedbackMessage,
  });
}

/// Smart FAB that adapts to screen context
class SmartFloatingActionButton extends ConsumerWidget {
  final String screenName;

  const SmartFloatingActionButton({
    super.key,
    required this.screenName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = _getActionsForScreen(screenName, context);

    if (actions.isEmpty) return const SizedBox.shrink();

    return EnhancedFloatingActionButton(
      actions: actions,
      tooltip: 'Acciones para $screenName',
    );
  }

  List<FloatingAction> _getActionsForScreen(
      String screenName, BuildContext context) {
    switch (screenName.toLowerCase()) {
      case 'dashboard':
        return [
          FloatingAction(
            icon: Icons.refresh,
            tooltip: 'Actualizar datos',
            onPressed: () => _refreshData(context),
          ),
          FloatingAction(
            icon: Icons.analytics,
            tooltip: 'Análisis rápido',
            onPressed: () => _quickAnalysis(context),
          ),
          FloatingAction(
            icon: Icons.notifications,
            tooltip: 'Alertas',
            onPressed: () => _showAlerts(context),
          ),
        ];

      case 'positions':
        return [
          FloatingAction(
            icon: Icons.add,
            tooltip: 'Nueva posición',
            onPressed: () => _newPosition(context),
            backgroundColor: Colors.green,
          ),
          FloatingAction(
            icon: Icons.close_fullscreen,
            tooltip: 'Cerrar todas',
            onPressed: () => _closeAllPositions(context),
            backgroundColor: Colors.red,
          ),
          FloatingAction(
            icon: Icons.calculate,
            tooltip: 'Calculadora',
            onPressed: () => _showCalculator(context),
          ),
        ];

      case 'strategies':
        return [
          FloatingAction(
            icon: Icons.play_arrow,
            tooltip: 'Ejecutar estrategia',
            onPressed: () => _executeStrategy(context),
            backgroundColor: Colors.blue,
          ),
          FloatingAction(
            icon: Icons.tune,
            tooltip: 'Optimizar',
            onPressed: () => _optimizeStrategy(context),
          ),
          FloatingAction(
            icon: Icons.history,
            tooltip: 'Backtest',
            onPressed: () => _runBacktest(context),
          ),
        ];

      case 'risk':
        return [
          FloatingAction(
            icon: Icons.security,
            tooltip: 'Análisis de riesgo',
            onPressed: () => _riskAnalysis(context),
          ),
          FloatingAction(
            icon: Icons.warning,
            tooltip: 'Alertas de riesgo',
            onPressed: () => _riskAlerts(context),
            backgroundColor: Colors.orange,
          ),
        ];

      default:
        return [
          FloatingAction(
            icon: Icons.help,
            tooltip: 'Ayuda',
            onPressed: () => _showHelp(context),
          ),
        ];
    }
  }

  // Action implementations
  void _refreshData(BuildContext context) {
    // Implement refresh logic
  }

  void _quickAnalysis(BuildContext context) {
    Navigator.pushNamed(context, '/comprehensive-analysis');
  }

  void _showAlerts(BuildContext context) {
    Navigator.pushNamed(context, '/alerts');
  }

  void _newPosition(BuildContext context) {
    // Show new position dialog
  }

  void _closeAllPositions(BuildContext context) {
    // Show confirmation dialog for closing all positions
  }

  void _showCalculator(BuildContext context) {
    // Show position size calculator
  }

  void _executeStrategy(BuildContext context) {
    // Execute selected strategy
  }

  void _optimizeStrategy(BuildContext context) {
    Navigator.pushNamed(context, '/optimization');
  }

  void _runBacktest(BuildContext context) {
    Navigator.pushNamed(context, '/backtest');
  }

  void _riskAnalysis(BuildContext context) {
    // Show risk analysis
  }

  void _riskAlerts(BuildContext context) {
    // Show risk alerts
  }

  void _showHelp(BuildContext context) {
    // Show contextual help
  }
}
