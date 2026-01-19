import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/price_alert.dart';
import '../models/ai_alert.dart';
import '../providers/alert_provider.dart';
import '../widgets/price_alert_card.dart';
import '../widgets/ai_alert_card.dart';
import '../widgets/create_alert_dialog.dart';

/// Pantalla principal de gestión de alertas
class AlertsManagementScreen extends ConsumerStatefulWidget {
  const AlertsManagementScreen({super.key});

  @override
  ConsumerState<AlertsManagementScreen> createState() =>
      _AlertsManagementScreenState();
}

class _AlertsManagementScreenState extends ConsumerState<AlertsManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alertStats = ref.watch(alertStatsProvider);
    final hasCriticalAlerts = ref.watch(hasCriticalAlertsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Alertas'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              text: 'Precio',
              icon: Badge(
                label: Text('${alertStats['active_price_alerts']}'),
                child: const Icon(Icons.monetization_on),
              ),
            ),
            Tab(
              text: 'IA',
              icon: Badge(
                label: Text('${alertStats['unread_ai_alerts']}'),
                backgroundColor: hasCriticalAlerts ? Colors.red : null,
                child: const Icon(Icons.psychology),
              ),
            ),
            const Tab(
              text: 'Estadísticas',
              icon: Icon(Icons.analytics),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_alert),
            onPressed: () => _showCreateAlertDialog(),
            tooltip: 'Crear Alerta',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPriceAlertsTab(),
          _buildAIAlertsTab(),
          _buildStatsTab(),
        ],
      ),
    );
  }

  Widget _buildPriceAlertsTab() {
    return Consumer(
      builder: (context, ref, child) {
        final priceAlertsState = ref.watch(priceAlertsProvider);

        if (priceAlertsState.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (priceAlertsState.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(priceAlertsState.error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.read(priceAlertsProvider.notifier).clearError();
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (priceAlertsState.alerts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No hay alertas de precio',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _showCreateAlertDialog(),
                  icon: const Icon(Icons.add_alert),
                  label: const Text('Crear Primera Alerta'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            // Refresh logic here
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: priceAlertsState.alerts.length,
            itemBuilder: (context, index) {
              final alert = priceAlertsState.alerts[index];
              return PriceAlertCard(
                alert: alert,
                onToggle: (isActive) {
                  ref
                      .read(priceAlertsProvider.notifier)
                      .toggleAlert(alert.id, isActive);
                },
                onDelete: () {
                  _showDeleteConfirmation(alert);
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAIAlertsTab() {
    return Consumer(
      builder: (context, ref, child) {
        final aiAlertsState = ref.watch(aiAlertsProvider);

        if (aiAlertsState.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (aiAlertsState.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(aiAlertsState.error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.read(aiAlertsProvider.notifier).clearError();
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (aiAlertsState.alerts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.psychology_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No hay alertas de IA',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Las alertas de IA aparecerán automáticamente cuando el sistema detecte patrones importantes',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            // Refresh logic here
          },
          child: Column(
            children: [
              // Botón para marcar todas como leídas
              if (aiAlertsState.unreadCount > 0)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(aiAlertsProvider.notifier).markAllAsRead();
                    },
                    icon: const Icon(Icons.done_all),
                    label: Text(
                        'Marcar todas como leídas (${aiAlertsState.unreadCount})'),
                  ),
                ),

              // Lista de alertas
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: aiAlertsState.alerts.length,
                  itemBuilder: (context, index) {
                    final alert = aiAlertsState.alerts[index];
                    return AIAlertCard(
                      alert: alert,
                      onTap: () {
                        if (!alert.isRead) {
                          ref
                              .read(aiAlertsProvider.notifier)
                              .markAsRead(alert.id);
                        }
                        _showAIAlertDetails(alert);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsTab() {
    return Consumer(
      builder: (context, ref, child) {
        final alertStats = ref.watch(alertStatsProvider);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Estadísticas de Alertas',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Alertas de Precio
              _buildStatsCard(
                'Alertas de Precio',
                Icons.monetization_on,
                Colors.green,
                [
                  _buildStatRow('Activas',
                      '${alertStats['active_price_alerts']}', Colors.green),
                  _buildStatRow('Disparadas',
                      '${alertStats['triggered_price_alerts']}', Colors.orange),
                  _buildStatRow('Total', '${alertStats['total_price_alerts']}',
                      Colors.grey),
                ],
              ),

              const SizedBox(height: 16),

              // Alertas de IA
              _buildStatsCard(
                'Alertas de IA',
                Icons.psychology,
                Colors.purple,
                [
                  _buildStatRow('Sin leer', '${alertStats['unread_ai_alerts']}',
                      Colors.blue),
                  _buildStatRow('Críticas',
                      '${alertStats['critical_ai_alerts']}', Colors.red),
                  _buildStatRow(
                      'Total', '${alertStats['total_ai_alerts']}', Colors.grey),
                ],
              ),

              const SizedBox(height: 24),

              // Acciones rápidas
              const Text(
                'Acciones Rápidas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showCreateAlertDialog(),
                      icon: const Icon(Icons.add_alert),
                      label: const Text('Nueva Alerta'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref.read(aiAlertsProvider.notifier).markAllAsRead();
                      },
                      icon: const Icon(Icons.done_all),
                      label: const Text('Marcar Leídas'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsCard(
      String title, IconData icon, Color color, List<Widget> stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...stats,
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateAlertDialog() {
    showDialog(
      context: context,
      builder: (context) => const CreateAlertDialog(),
    );
  }

  void _showDeleteConfirmation(PriceAlert alert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Alerta'),
        content: Text(
            '¿Estás seguro de que deseas eliminar la alerta para ${alert.description}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(priceAlertsProvider.notifier).deleteAlert(alert.id);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showAIAlertDetails(AIAlert alert) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(24),
            child: ListView(
              controller: scrollController,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Header
                Row(
                  children: [
                    Text(
                      alert.type.icon,
                      style: const TextStyle(fontSize: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alert.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${alert.symbol} • ${alert.type.displayName}',
                            style: TextStyle(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Mensaje
                Text(
                  alert.message,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),

                // Razonamiento de IA
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.psychology, color: Colors.blue),
                          SizedBox(width: 8),
                          Text(
                            'Análisis de IA',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(alert.aiReasoning),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Detalles
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailChip(
                        'Confianza',
                        alert.confidenceText,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildDetailChip(
                        'Severidad',
                        alert.severity.displayName,
                        _getSeverityColor(alert.severity),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Timestamp
                Text(
                  'Creado ${alert.timeAgoFormatted}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(AIAlertSeverity severity) {
    switch (severity) {
      case AIAlertSeverity.low:
        return Colors.green;
      case AIAlertSeverity.medium:
        return Colors.orange;
      case AIAlertSeverity.high:
        return Colors.red;
      case AIAlertSeverity.critical:
        return Colors.purple;
    }
  }
}
