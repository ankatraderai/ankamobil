import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Contextual help system with tooltips, tutorials, and smart assistance
class ContextualHelpSystem extends ConsumerStatefulWidget {
  final Widget child;
  final String screenName;
  final List<HelpItem> helpItems;
  final bool showOnboarding;

  const ContextualHelpSystem({
    super.key,
    required this.child,
    required this.screenName,
    this.helpItems = const [],
    this.showOnboarding = false,
  });

  @override
  ConsumerState<ContextualHelpSystem> createState() =>
      _ContextualHelpSystemState();
}

class _ContextualHelpSystemState extends ConsumerState<ContextualHelpSystem>
    with TickerProviderStateMixin {
  late AnimationController _helpButtonController;
  late AnimationController _overlayController;
  late Animation<double> _helpButtonAnimation;
  late Animation<double> _overlayAnimation;

  bool _isHelpOverlayVisible = false;
  bool _showOnboarding = false;
  int _currentOnboardingStep = 0;
  OverlayEntry? _tooltipOverlay;

  @override
  void initState() {
    super.initState();
    _helpButtonController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _overlayController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _helpButtonAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _helpButtonController,
      curve: Curves.elasticOut,
    ));

    _overlayAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _overlayController,
      curve: Curves.easeInOut,
    ));

    // Show help button after a delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _helpButtonController.forward();
      }
    });

    // Show onboarding if requested
    if (widget.showOnboarding) {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          _startOnboarding();
        }
      });
    }
  }

  @override
  void dispose() {
    _helpButtonController.dispose();
    _overlayController.dispose();
    _tooltipOverlay?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,

        // Floating help button
        Positioned(
          bottom: 100,
          right: 16,
          child: AnimatedBuilder(
            animation: _helpButtonAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _helpButtonAnimation.value,
                child: FloatingActionButton(
                  mini: true,
                  heroTag: 'help_${widget.screenName}',
                  backgroundColor: Theme.of(context).colorScheme.tertiary,
                  foregroundColor: Theme.of(context).colorScheme.onTertiary,
                  onPressed: _toggleHelpOverlay,
                  child: const Icon(Icons.help_outline),
                ),
              );
            },
          ),
        ),

        // Help overlay
        if (_isHelpOverlayVisible) _buildHelpOverlay(),

        // Onboarding overlay
        if (_showOnboarding) _buildOnboardingOverlay(),
      ],
    );
  }

  Widget _buildHelpOverlay() {
    return AnimatedBuilder(
      animation: _overlayAnimation,
      builder: (context, child) {
        return Positioned.fill(
          child: Container(
            color:
                Colors.black.withValues(alpha: 0.7 * _overlayAnimation.value),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Header
                    Row(
                      children: [
                        const Icon(
                          Icons.help,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Ayuda - ${widget.screenName}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: _hideHelpOverlay,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Help content
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // Quick actions
                            _buildHelpSection(
                              'Acciones Rápidas',
                              [
                                const HelpItem(
                                  title: 'Navegación',
                                  description:
                                      'Usa los tabs inferiores para navegar entre secciones',
                                  icon: Icons.navigation,
                                ),
                                const HelpItem(
                                  title: 'Actualizar',
                                  description:
                                      'Desliza hacia abajo para actualizar los datos',
                                  icon: Icons.refresh,
                                ),
                                const HelpItem(
                                  title: 'Búsqueda',
                                  description:
                                      'Toca el ícono de búsqueda para encontrar símbolos',
                                  icon: Icons.search,
                                ),
                              ],
                            ),

                            // Screen-specific help
                            if (widget.helpItems.isNotEmpty)
                              _buildHelpSection(
                                'Funciones Específicas',
                                widget.helpItems,
                              ),

                            // Gestures
                            _buildHelpSection(
                              'Gestos',
                              [
                                const HelpItem(
                                  title: 'Mantener presionado',
                                  description:
                                      'Mantén presionado elementos para ver opciones adicionales',
                                  icon: Icons.touch_app,
                                ),
                                const HelpItem(
                                  title: 'Deslizar',
                                  description:
                                      'Desliza en elementos de lista para acciones rápidas',
                                  icon: Icons.swipe,
                                ),
                                const HelpItem(
                                  title: 'Pellizcar',
                                  description:
                                      'Pellizca gráficos para hacer zoom',
                                  icon: Icons.zoom_in,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Footer actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _startOnboarding,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Tutorial'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            foregroundColor:
                                Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _showKeyboardShortcuts,
                          icon: const Icon(Icons.keyboard),
                          label: const Text('Atajos'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHelpSection(String title, List<HelpItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => _buildHelpItemWidget(item)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHelpItemWidget(HelpItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              item.icon,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOnboardingOverlay() {
    if (widget.helpItems.isEmpty) return const SizedBox.shrink();

    final currentItem = widget.helpItems[_currentOnboardingStep];

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.8),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Progress indicator
                LinearProgressIndicator(
                  value: (_currentOnboardingStep + 1) / widget.helpItems.length,
                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 32),

                // Icon
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    currentItem.icon,
                    color: Theme.of(context).colorScheme.primary,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  currentItem.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Description
                Text(
                  currentItem.description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // Navigation buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_currentOnboardingStep > 0)
                      TextButton(
                        onPressed: _previousOnboardingStep,
                        child: const Text(
                          'Anterior',
                          style: TextStyle(color: Colors.white70),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    Text(
                      '${_currentOnboardingStep + 1} de ${widget.helpItems.length}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    ElevatedButton(
                      onPressed:
                          _currentOnboardingStep < widget.helpItems.length - 1
                              ? _nextOnboardingStep
                              : _finishOnboarding,
                      child: Text(
                        _currentOnboardingStep < widget.helpItems.length - 1
                            ? 'Siguiente'
                            : 'Finalizar',
                      ),
                    ),
                  ],
                ),

                // Skip button
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _finishOnboarding,
                  child: const Text(
                    'Saltar tutorial',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _toggleHelpOverlay() {
    HapticFeedback.lightImpact();

    if (_isHelpOverlayVisible) {
      _hideHelpOverlay();
    } else {
      _showHelpOverlay();
    }
  }

  void _showHelpOverlay() {
    setState(() {
      _isHelpOverlayVisible = true;
    });
    _overlayController.forward();
  }

  void _hideHelpOverlay() {
    _overlayController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _isHelpOverlayVisible = false;
        });
      }
    });
  }

  void _startOnboarding() {
    HapticFeedback.mediumImpact();
    _hideHelpOverlay();

    setState(() {
      _showOnboarding = true;
      _currentOnboardingStep = 0;
    });
  }

  void _nextOnboardingStep() {
    HapticFeedback.lightImpact();

    if (_currentOnboardingStep < widget.helpItems.length - 1) {
      setState(() {
        _currentOnboardingStep++;
      });
    }
  }

  void _previousOnboardingStep() {
    HapticFeedback.lightImpact();

    if (_currentOnboardingStep > 0) {
      setState(() {
        _currentOnboardingStep--;
      });
    }
  }

  void _finishOnboarding() {
    HapticFeedback.mediumImpact();

    setState(() {
      _showOnboarding = false;
      _currentOnboardingStep = 0;
    });
  }

  void _showKeyboardShortcuts() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.keyboard, size: 20),
            SizedBox(width: 8),
            Text('Atajos de Teclado'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildShortcutItem('Ctrl + R', 'Actualizar datos'),
            _buildShortcutItem('Ctrl + F', 'Buscar símbolo'),
            _buildShortcutItem('Ctrl + H', 'Mostrar/ocultar ayuda'),
            _buildShortcutItem('Esc', 'Cerrar diálogos'),
            _buildShortcutItem('Tab', 'Navegar entre elementos'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutItem(String shortcut, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              shortcut,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(description)),
        ],
      ),
    );
  }
}

/// Help item model
class HelpItem {
  final String title;
  final String description;
  final IconData icon;
  final String? actionText;
  final VoidCallback? onAction;

  const HelpItem({
    required this.title,
    required this.description,
    required this.icon,
    this.actionText,
    this.onAction,
  });
}
