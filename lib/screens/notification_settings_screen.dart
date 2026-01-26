import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/firebase_messaging_provider.dart';
import '../providers/services_provider.dart';
import '../models/push_notification.dart';

/// Notification Settings Screen
///
/// Provides comprehensive notification configuration:
/// - Enable/disable notifications
/// - Configure notification preferences by type
/// - Test notifications
/// - Manage topic subscriptions
/// - Track notification events
///
/// Requirements: 4.1-4.7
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

          // NEW - Task 21.4: Notification history (Requirement 4.6)
          _buildNotificationHistory(),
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

  Widget _buildNotificationHistory() {
    final notificationsState = ref.watch(notificationsProvider);
    final notificationsList = notificationsState.notifications;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Historial de Notificaciones',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (notificationsList.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No hay notificaciones recientes',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children: notificationsList.take(5).map((notification) {
                  return ListTile(
                    leading: Icon(
                      _getNotificationIcon(notification.type),
                      color: _getNotificationColor(notification.type),
                    ),
                    title: Text(
                      notification.title,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      notification.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      _formatTimestamp(notification.timestamp),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  );
                }).toList(),
              ),
            if (notificationsList.length > 5)
              TextButton(
                onPressed: () {
                  // Navigate to full notification history
                  Navigator.pushNamed(context, '/notifications');
                },
                child: const Text('Ver todas las notificaciones'),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.priceAlert:
        return Icons.monetization_on;
      case NotificationType.tradeExecution:
        return Icons.trending_up;
      case NotificationType.marketUpdate:
        return Icons.show_chart;
      case NotificationType.positionUpdate:
        return Icons.account_balance_wallet;
      case NotificationType.accountUpdate:
        return Icons.account_circle;
      case NotificationType.systemAlert:
        return Icons.warning;
      case NotificationType.promotion:
        return Icons.local_offer;
      case NotificationType.general:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.priceAlert:
        return Colors.orange;
      case NotificationType.tradeExecution:
        return Colors.green;
      case NotificationType.marketUpdate:
        return Colors.blue;
      case NotificationType.positionUpdate:
        return Colors.purple;
      case NotificationType.accountUpdate:
        return Colors.teal;
      case NotificationType.systemAlert:
        return Colors.red;
      case NotificationType.promotion:
        return Colors.pink;
      case NotificationType.general:
        return Colors.grey;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'Ahora';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else {
      return '${difference.inDays}d';
    }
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
      final fcmToken = ref.read(fcmTokenProvider).value;

      if (fcmToken == null) {
        throw Exception('Token FCM no disponible');
      }

      // NEW - Task 21.4: Use MCP service for topic management (Requirement 4.5)
      final mcpService = ref.read(mcpServiceProvider);

      if (subscribe) {
        await mcpService.subscribeToNotificationTopic(
          token: fcmToken,
          topic: topic,
        );
        await topicsNotifier.subscribe(topic);
      } else {
        await mcpService.unsubscribeFromNotificationTopic(
          token: fcmToken,
          topic: topic,
        );
        await topicsNotifier.unsubscribe(topic);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              subscribe ? '✓ Suscrito a $topic' : '✓ Desuscrito de $topic',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() => _error = 'Error al gestionar suscripción: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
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

      // NEW - Task 21.2: Use MCP service for backend configuration
      final mcpService = ref.read(mcpServiceProvider);

      // Configure notifications via MCP tool (Requirement 4.2)
      await mcpService.configureNotifications(
        fcmServerKey:
            'YOUR_FCM_SERVER_KEY', // TODO: Get from secure configuration
        enabled: true,
      );

      // Set notification preferences via MCP tool (Requirement 4.3)
      final preferences = {
        'price_alerts': _priceAlertsEnabled,
        'trade_execution': _tradeExecutionEnabled,
        'market_updates': _marketUpdatesEnabled,
        'position_updates': _positionUpdatesEnabled,
        'account_updates': _accountUpdatesEnabled,
        'system_alerts': _systemAlertsEnabled,
        'ai_notifications': _aiNotificationsEnabled,
      };

      await mcpService.updateNotificationPreferences(
        token: fcmToken,
        preferences: preferences,
      );

      // Subscribe to enabled topics (Requirement 4.5)
      for (final topic in _getEnabledTopics()) {
        await mcpService.subscribeToNotificationTopic(
          token: fcmToken,
          topic: topic,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notificaciones configuradas correctamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() => _error = 'Error al configurar notificaciones: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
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
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // NEW - Task 21.3: Use MCP service for test notification (Requirement 4.4)
      final mcpService = ref.read(mcpServiceProvider);
      final fcmToken = ref.read(fcmTokenProvider).value;

      if (fcmToken == null) {
        throw Exception('Token FCM no disponible');
      }

      await mcpService.sendTestNotification(fcmToken);

      // Track notification sent (Requirement 4.6)
      await mcpService.trackNotificationReceived(
        notificationId: 'test_${DateTime.now().millisecondsSinceEpoch}',
        type: 'test',
        timestamp: DateTime.now(),
        opened: false,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Notificación de prueba enviada correctamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // Fallback: crear notificación local
      try {
        final notifier = ref.read(notificationsProvider.notifier);
        final testNotification = PushNotification(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: 'Notificación de Prueba (Local)',
          body:
              'Esta es una notificación de prueba local. El backend no está disponible.',
          timestamp: DateTime.now(),
          type: NotificationType.systemAlert,
        );

        notifier.addNotification(testNotification);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('⚠ Notificación de prueba local enviada'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } catch (localError) {
        setState(() => _error = 'Error al enviar notificación: $localError');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $localError'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
