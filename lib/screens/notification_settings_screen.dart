import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/firebase_messaging_provider.dart';
import '../services/notification_integration_service.dart';
import '../models/push_notification.dart';

/// Pantalla de configuración de notificaciones push
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _isLoading = false;
  String? _error;

  // Estados de configuración
  bool _priceAlertsEnabled = true;
  bool _tradeExecutionEnabled = true;
  bool _marketUpdatesEnabled = true;
  bool _positionUpdatesEnabled = true;
  bool _accountUpdatesEnabled = true;
  bool _systemAlertsEnabled = true;
  bool _aiNotificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // Aquí puedes cargar la configuración guardada
    // Por ahora usamos valores por defecto
  }

  @override
  Widget build(BuildContext context) {
    final fcmInitialized = ref.watch(fcmInitializationProvider);
    final notificationsEnabled = ref.watch(notificationsEnabledProvider);
    final fcmToken = ref.watch(fcmTokenProvider);
    final subscribedTopics = ref.watch(subscribedTopicsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de Notificaciones'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: fcmInitialized.when(
        data: (initialized) {
          if (!initialized) {
            return _buildErrorState(
              'Error al inicializar notificaciones',
              'No se pudo inicializar Firebase Messaging',
            );
          }
          return _buildSettingsBody(
              context, notificationsEnabled, fcmToken, subscribedTopics);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorState(
          'Error de inicialización',
          error.toString(),
        ),
      ),
    );
  }

  Widget _buildErrorState(String title, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => setState(() {}),
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsBody(
    BuildContext context,
    AsyncValue<bool> notificationsEnabled,
    AsyncValue<String?> fcmToken,
    Set<String> subscribedTopics,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Estado de permisos
          _buildPermissionStatus(notificationsEnabled),
          const SizedBox(height: 24),

          // Error si existe
          if (_error != null) _buildErrorCard(),

          // Configuración de tipos de notificaciones
          _buildNotificationTypes(subscribedTopics),
          const SizedBox(height: 24),

          // Topics suscritos
          _buildSubscribedTopics(subscribedTopics),
          const SizedBox(height: 24),

          // Botones de acción
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildPermissionStatus(AsyncValue<bool> notificationsEnabled) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.security,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Estado de Permisos',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            notificationsEnabled.when(
              data: (enabled) => Row(
                children: [
                  Icon(
                    enabled ? Icons.check_circle : Icons.cancel,
                    color: enabled ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    enabled
                        ? 'Notificaciones habilitadas'
                        : 'Notificaciones deshabilitadas',
                    style: TextStyle(
                      color: enabled ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              loading: () => const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text('Verificando permisos...'),
                ],
              ),
              error: (error, stack) => Row(
                children: [
                  const Icon(Icons.error, color: Colors.red),
                  const SizedBox(width: 8),
                  Text('Error: $error'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _error = null),
              icon: const Icon(Icons.close, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTypes(Set<String> subscribedTopics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tipos de Notificaciones',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildNotificationSwitch(
              'Alertas de Precio',
              'Recibir notificaciones cuando los precios alcancen niveles configurados',
              Icons.monetization_on,
              _priceAlertsEnabled,
              'price_alerts',
              subscribedTopics,
              (value) => setState(() => _priceAlertsEnabled = value),
            ),
            _buildNotificationSwitch(
              'Ejecución de Trades',
              'Notificaciones cuando se ejecuten órdenes de trading',
              Icons.trending_up,
              _tradeExecutionEnabled,
              'trade_execution',
              subscribedTopics,
              (value) => setState(() => _tradeExecutionEnabled = value),
            ),
            _buildNotificationSwitch(
              'Actualizaciones de Mercado',
              'Noticias y cambios importantes del mercado',
              Icons.show_chart,
              _marketUpdatesEnabled,
              'market_updates',
              subscribedTopics,
              (value) => setState(() => _marketUpdatesEnabled = value),
            ),
            _buildNotificationSwitch(
              'Actualizaciones de Posiciones',
              'Cambios en tus posiciones abiertas',
              Icons.account_balance_wallet,
              _positionUpdatesEnabled,
              'position_updates',
              subscribedTopics,
              (value) => setState(() => _positionUpdatesEnabled = value),
            ),
            _buildNotificationSwitch(
              'Actualizaciones de Cuenta',
              'Cambios en balance y configuración de cuenta',
              Icons.account_circle,
              _accountUpdatesEnabled,
              'account_updates',
              subscribedTopics,
              (value) => setState(() => _accountUpdatesEnabled = value),
            ),
            _buildNotificationSwitch(
              'Alertas del Sistema',
              'Mantenimiento, errores y avisos importantes',
              Icons.warning,
              _systemAlertsEnabled,
              'system_alerts',
              subscribedTopics,
              (value) => setState(() => _systemAlertsEnabled = value),
            ),
            _buildNotificationSwitch(
              'Notificaciones de IA',
              'Análisis y recomendaciones generadas por IA',
              Icons.psychology,
              _aiNotificationsEnabled,
              'ai_notifications',
              subscribedTopics,
              (value) => setState(() => _aiNotificationsEnabled = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSwitch(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    String topic,
    Set<String> subscribedTopics,
    ValueChanged<bool> onChanged,
  ) {
    final isSubscribed = subscribedTopics.contains(topic);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                if (isSubscribed)
                  Text(
                    'Suscrito',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (newValue) {
              onChanged(newValue);
              _toggleTopicSubscription(topic, newValue);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubscribedTopics(Set<String> subscribedTopics) {
    if (subscribedTopics.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Topics Suscritos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: subscribedTopics
                  .map((topic) => Chip(
                        label: Text(topic),
                        backgroundColor: Colors.green[100],
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () => _toggleTopicSubscription(topic, false),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _configureBackendNotifications,
            icon: const Icon(Icons.cloud_upload),
            label: const Text('Configurar en Backend'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _testNotification,
            icon: const Icon(Icons.notifications_active),
            label: const Text('Probar Notificación'),
          ),
        ),
      ],
    );
  }

  Future<void> _toggleTopicSubscription(String topic, bool subscribe) async {
    try {
      final topicsNotifier = ref.read(subscribedTopicsProvider.notifier);

      if (subscribe) {
        await topicsNotifier.subscribe(topic);
      } else {
        await topicsNotifier.unsubscribe(topic);
      }
    } catch (e) {
      setState(() => _error = 'Error al gestionar suscripción: $e');
    }
  }

  Future<void> _configureBackendNotifications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fcmToken = ref.read(fcmTokenProvider).value;
      if (fcmToken == null) {
        throw Exception('Token FCM no disponible');
      }

      // Usar el servicio de integración
      final integrationService = NotificationIntegrationService();

      // Registrar token
      await integrationService.registerFCMToken(fcmToken);

      // Configurar notificaciones en el backend
      await integrationService.configureBackendNotifications(
        fcmServerKey:
            'YOUR_FCM_SERVER_KEY', // Esto debería venir de configuración
        enabled: true,
        enabledTopics: _getEnabledTopics(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notificaciones configuradas correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _error = 'Error al configurar notificaciones: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<String> _getEnabledTopics() {
    final topics = <String>[];
    if (_priceAlertsEnabled) topics.add('price_alerts');
    if (_tradeExecutionEnabled) topics.add('trade_execution');
    if (_marketUpdatesEnabled) topics.add('market_updates');
    if (_positionUpdatesEnabled) topics.add('position_updates');
    if (_accountUpdatesEnabled) topics.add('account_updates');
    if (_systemAlertsEnabled) topics.add('system_alerts');
    if (_aiNotificationsEnabled) topics.add('ai_notifications');
    return topics;
  }

  Future<void> _testNotification() async {
    try {
      // Usar el servicio de integración para enviar notificación de prueba
      final integrationService = NotificationIntegrationService();
      await integrationService.sendTestNotification();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notificación de prueba enviada desde el backend'),
            backgroundColor: Colors.blue,
          ),
        );
      }
    } catch (e) {
      // Fallback: crear notificación local
      final notifier = ref.read(notificationsProvider.notifier);
      final testNotification = PushNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Notificación de Prueba',
        body:
            'Esta es una notificación de prueba para verificar que el sistema funciona correctamente.',
        timestamp: DateTime.now(),
        type: NotificationType.systemAlert,
      );

      notifier.addNotification(testNotification);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notificación de prueba local enviada'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }
}
