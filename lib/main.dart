import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'config/app_theme.dart';
import 'l10n/l10n_export.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart' as theme_provider;
import 'providers/firebase_messaging_provider.dart';
import 'providers/notification_integration_provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/main_screen.dart';
import 'screens/auth/auth_selection_screen.dart';
import 'models/adapters/position_adapter.dart';
import 'models/adapters/trade_adapter.dart';
import 'models/adapters/strategy_adapter.dart';
import 'models/adapters/risk_state_adapter.dart';
import 'models/adapters/metrics_adapter.dart';
import 'models/adapters/system_status_adapter.dart';
import 'services/cache_service.dart';

/// Handler para mensajes en background de FCM
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('📩 Background message: ${message.messageId}');
}

/// Punto de entrada principal de la aplicación Kuri Crypto
void main() async {
  // Asegurar que los bindings de Flutter estén inicializados
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Configurar handler de mensajes en background
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Inicializar Hive para almacenamiento local
  await Hive.initFlutter();

  // Registrar adaptadores de Hive para caché local
  Hive.registerAdapter(PositionAdapter());
  Hive.registerAdapter(TradeAdapter());
  Hive.registerAdapter(StrategyAdapter());
  Hive.registerAdapter(StrategyPerformanceAdapter());
  Hive.registerAdapter(RiskStateAdapter());
  Hive.registerAdapter(MetricsAdapter());
  Hive.registerAdapter(SystemStatusAdapter());

  // Inicializar el servicio de caché
  await CacheService.instance.initialize();

  // Ejecutar la aplicación envuelta en ProviderScope para Riverpod
  runApp(
    const ProviderScope(
      child: KuriCryptoApp(),
    ),
  );
}

/// Widget raíz de la aplicación
class KuriCryptoApp extends ConsumerWidget {
  const KuriCryptoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(theme_provider.themeProvider);

    // Inicializar Firebase Messaging
    ref.watch(fcmInitializationProvider);

    // Inicializar integración de notificaciones
    ref.watch(notificationIntegrationProvider);

    // Escuchar el token FCM (sin exponer token en logs)
    ref.listen(fcmTokenProvider, (previous, next) {
      next.whenData((token) {
        if (token != null) {
          // Token recibido y procesado internamente
          // No exponer token en logs por seguridad
        }
      });
    });

    // Escuchar notificaciones recibidas
    ref.listen(notificationsStreamProvider, (previous, next) {
      next.whenData((notification) {
        debugPrint('🔔 Notificación recibida: ${notification.title}');
        // La integración se encarga automáticamente del procesamiento
      });
    });

    // Convertir nuestro ThemeMode al ThemeMode de Flutter
    final flutterThemeMode = _convertThemeMode(themeMode);

    return MaterialApp(
      title: 'Kuri Crypto',
      debugShowCheckedModeBanner: false,

      // Localization
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      locale: locale,

      // Temas usando AppTheme
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: flutterThemeMode,

      // Pantalla inicial - Splash con verificación de auth
      home: const SplashScreen(),

      // Rutas nombradas
      routes: {
        '/home': (context) => const MainScreen(),
        '/auth': (context) => const AuthSelectionScreen(),
      },
    );
  }

  ThemeMode _convertThemeMode(theme_provider.ThemeMode mode) {
    switch (mode) {
      case theme_provider.ThemeMode.light:
        return ThemeMode.light;
      case theme_provider.ThemeMode.dark:
        return ThemeMode.dark;
      case theme_provider.ThemeMode.system:
        return ThemeMode.system;
    }
  }
}
