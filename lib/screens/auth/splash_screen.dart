import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/environment.dart';
import '../../providers/auth_provider.dart';
import '../../models/auth_user.dart';
import '../main_screen.dart';
import 'auth_selection_screen.dart';

/// Pantalla de splash mejorada
///
/// Muestra el logo mientras verifica el estado de autenticación
/// y navega a la pantalla correspondiente.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOut),
      ),
    );

    _animationController.forward();
    _initializeApp();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    // Imprimir configuración en desarrollo
    Environment.printConfig();

    // Validar configuración OAuth en startup
    await _validateOAuthConfiguration();

    // Esperar a que la animación termine
    await Future.delayed(const Duration(milliseconds: 2000));

    if (!mounted) return;

    // Verificar estado de autenticación
    final authState = ref.read(authProvider);

    _navigateToNextScreen(authState);
  }

  Future<void> _validateOAuthConfiguration() async {
    try {
      final authService = ref.read(authServiceProvider);
      final validationResult = await authService.validateConfiguration();

      if (!validationResult.success) {
        debugPrint('⚠️ OAuth Configuration Warning: ${validationResult.error}');
        // Log the configuration info for debugging
        await authService.printConfigurationInfo();
      } else {
        debugPrint('✅ OAuth Configuration validated successfully');
      }
    } catch (e) {
      debugPrint('❌ OAuth Configuration validation failed: $e');
    }
  }

  void _navigateToNextScreen(AuthState authState) {
    if (!mounted) return;

    Widget nextScreen;

    if (authState.isAuthenticated) {
      nextScreen = const MainScreen();
    } else {
      nextScreen = const AuthSelectionScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Escuchar cambios en el estado de autenticación
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (previous?.status == AuthStatus.initial &&
          next.status != AuthStatus.initial) {
        _navigateToNextScreen(next);
      }
    });

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo animado
            ScaleTransition(
              scale: _scaleAnimation,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary,
                      colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.4),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.currency_bitcoin,
                  size: 64,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Nombre de la app
            FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  Text(
                    'Kuri Crypto',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Trading inteligente',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),

            // Indicador de carga
            FadeTransition(
              opacity: _fadeAnimation,
              child: SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: colorScheme.primary,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Texto de estado
            FadeTransition(
              opacity: _fadeAnimation,
              child: Consumer(
                builder: (context, ref, child) {
                  final authState = ref.watch(authProvider);
                  String statusText = 'Iniciando...';

                  if (authState.isLoading) {
                    statusText = 'Verificando sesión...';
                  } else if (authState.isAuthenticated) {
                    statusText = '¡Bienvenido de vuelta!';
                  }

                  return Text(
                    statusText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // Versión en la parte inferior
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Text(
              'v1.0.0',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
