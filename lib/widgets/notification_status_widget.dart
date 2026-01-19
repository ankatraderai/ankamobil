import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notification_integration_provider.dart';
import '../providers/firebase_messaging_provider.dart';

/// Widget que muestra el estado de las notificaciones
class NotificationStatusWidget extends ConsumerWidget {
  const NotificationStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final integrationState = ref.watch(notificationIntegrationProvider);
    final notificationsState = ref.watch(notificationsProvider);
    final integrationReady = ref.watch(integrationReadyProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.notifications_active,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Estado de Notificaciones',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Estado de configuración
            _buildStatusRow(
              'Configuración',
              integrationState.isConfigured ? 'Configurado' : 'Pendiente',
              integrationState.isConfigured ? Colors.green : Colors.orange,
              integrationState.isConfigured
                  ? Icons.check_circle
                  : Icons.pending,
            ),

            // Estado de conexión
            _buildStatusRow(
              'Conexión',
              integrationReady ? 'Conectado' : 'Desconectado',
              integrationReady ? Colors.green : Colors.red,
              integrationReady ? Icons.cloud_done : Icons.cloud_off,
            ),

            // Contador de notificaciones
            _buildStatusRow(
              'Notificaciones',
              '${notificationsState.notifications.length} total, ${notificationsState.unreadCount} sin leer',
              notificationsState.unreadCount > 0 ? Colors.blue : Colors.grey,
              notificationsState.unreadCount > 0
                  ? Icons.mark_email_unread
                  : Icons.mark_email_read,
            ),

            // Error si existe
            if (integrationState.error != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        integrationState.error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Loading indicator
            if (integrationState.isLoading) ...[
              const SizedBox(height: 8),
              const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Configurando...',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(
      String label, String value, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget compacto para mostrar solo el estado esencial
class NotificationStatusCompact extends ConsumerWidget {
  const NotificationStatusCompact({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final integrationReady = ref.watch(integrationReadyProvider);
    final notificationsState = ref.watch(notificationsProvider);
    final integrationState = ref.watch(notificationIntegrationProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: integrationReady ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: integrationReady ? Colors.green[200]! : Colors.red[200]!,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            integrationReady
                ? Icons.notifications_active
                : Icons.notifications_off,
            color: integrationReady ? Colors.green : Colors.red,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            integrationReady ? 'Activo' : 'Inactivo',
            style: TextStyle(
              color: integrationReady ? Colors.green[700] : Colors.red[700],
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (notificationsState.unreadCount > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${notificationsState.unreadCount}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          if (integrationState.isLoading) ...[
            const SizedBox(width: 6),
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}
