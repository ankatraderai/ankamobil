import 'package:flutter/material.dart';
import '../models/ai_alert.dart';

/// Widget para mostrar una alerta de IA
class AIAlertCard extends StatelessWidget {
  final AIAlert alert;
  final VoidCallback onTap;

  const AIAlertCard({
    super.key,
    required this.alert,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final severityColor = _getSeverityColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: alert.isRead ? 1 : 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icono del tipo de alerta
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: severityColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      alert.type.icon,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Contenido principal
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                alert.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: alert.isRead
                                      ? FontWeight.normal
                                      : FontWeight.bold,
                                ),
                              ),
                            ),
                            if (!alert.isRead)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: severityColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${alert.symbol} • ${alert.type.displayName}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Mensaje
              Text(
                alert.message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: alert.isRead ? Colors.grey[600] : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              // Chips de información
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildInfoChip(
                    alert.severity.icon,
                    alert.severity.displayName,
                    severityColor,
                  ),
                  _buildInfoChip(
                    '🎯',
                    '${(alert.confidence * 100).toInt()}%',
                    _getConfidenceColor(alert.confidence),
                  ),
                  if (alert.tags.isNotEmpty)
                    ...alert.tags.take(2).map((tag) => _buildInfoChip(
                          '🏷️',
                          tag,
                          Colors.blue,
                        )),
                ],
              ),

              const SizedBox(height: 12),

              // Footer
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: Colors.grey[500],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    alert.timeAgoFormatted,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),

                  // Indicador de expiración
                  if (alert.expiresAt != null) ...[
                    const SizedBox(width: 16),
                    Icon(
                      alert.isExpired ? Icons.timer_off : Icons.timer,
                      size: 14,
                      color: alert.isExpired ? Colors.red : Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      alert.isExpired
                          ? 'Expirada'
                          : _formatTimeUntilExpiry(alert.timeUntilExpiry!),
                      style: TextStyle(
                        fontSize: 12,
                        color: alert.isExpired ? Colors.red : Colors.orange,
                      ),
                    ),
                  ],

                  const Spacer(),

                  // Indicador de confianza
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getConfidenceColor(alert.confidence)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _getConfidenceColor(alert.confidence)
                            .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      alert.confidenceText,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _getConfidenceColor(alert.confidence),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor() {
    switch (alert.severity) {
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

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.orange;
    if (confidence >= 0.4) return Colors.red;
    return Colors.grey;
  }

  String _formatTimeUntilExpiry(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d restantes';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h restantes';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m restantes';
    } else {
      return 'Expira pronto';
    }
  }
}
