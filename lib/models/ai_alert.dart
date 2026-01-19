/// Modelo para alertas generadas por IA
class AIAlert {
  final String id;
  final String symbol;
  final String exchange;
  final AIAlertType type;
  final String title;
  final String message;
  final String aiReasoning;
  final double confidence;
  final AIAlertSeverity severity;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isRead;
  final Map<String, dynamic>? data;
  final List<String> tags;

  const AIAlert({
    required this.id,
    required this.symbol,
    required this.exchange,
    required this.type,
    required this.title,
    required this.message,
    required this.aiReasoning,
    required this.confidence,
    required this.severity,
    required this.createdAt,
    this.expiresAt,
    this.isRead = false,
    this.data,
    this.tags = const [],
  });

  /// Crea una alerta desde JSON
  factory AIAlert.fromJson(Map<String, dynamic> json) {
    return AIAlert(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      exchange: json['exchange'] as String? ?? 'kucoin',
      type: AIAlertType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AIAlertType.signal,
      ),
      title: json['title'] as String,
      message: json['message'] as String,
      aiReasoning: json['ai_reasoning'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      severity: AIAlertSeverity.values.firstWhere(
        (e) => e.name == json['severity'],
        orElse: () => AIAlertSeverity.medium,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
      isRead: json['is_read'] as bool? ?? false,
      data: json['data'] as Map<String, dynamic>?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  /// Convierte a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'exchange': exchange,
      'type': type.name,
      'title': title,
      'message': message,
      'ai_reasoning': aiReasoning,
      'confidence': confidence,
      'severity': severity.name,
      'created_at': createdAt.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
      'is_read': isRead,
      'data': data,
      'tags': tags,
    };
  }

  /// Crea una copia con valores modificados
  AIAlert copyWith({
    String? id,
    String? symbol,
    String? exchange,
    AIAlertType? type,
    String? title,
    String? message,
    String? aiReasoning,
    double? confidence,
    AIAlertSeverity? severity,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isRead,
    Map<String, dynamic>? data,
    List<String>? tags,
  }) {
    return AIAlert(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      exchange: exchange ?? this.exchange,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      aiReasoning: aiReasoning ?? this.aiReasoning,
      confidence: confidence ?? this.confidence,
      severity: severity ?? this.severity,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
      tags: tags ?? this.tags,
    );
  }

  /// Verifica si la alerta ha expirado
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  /// Obtiene el tiempo restante hasta expirar
  Duration? get timeUntilExpiry {
    if (expiresAt == null) return null;
    final now = DateTime.now();
    if (now.isAfter(expiresAt!)) return Duration.zero;
    return expiresAt!.difference(now);
  }

  /// Obtiene el tiempo transcurrido desde la creación
  String get timeAgoFormatted {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inSeconds < 60) {
      return 'Hace ${difference.inSeconds}s';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours}h';
    } else {
      return 'Hace ${difference.inDays}d';
    }
  }

  /// Obtiene el nivel de confianza como texto
  String get confidenceText {
    if (confidence >= 0.8) return 'Alta';
    if (confidence >= 0.6) return 'Media';
    if (confidence >= 0.4) return 'Baja';
    return 'Muy Baja';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AIAlert && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'AIAlert(id: $id, symbol: $symbol, type: $type, severity: $severity, confidence: $confidence)';
  }
}

/// Tipos de alertas de IA
enum AIAlertType {
  signal,
  pattern,
  anomaly,
  sentiment,
  risk,
  opportunity,
}

/// Severidad de alertas de IA
enum AIAlertSeverity {
  low,
  medium,
  high,
  critical,
}

/// Extensiones para los enums
extension AIAlertTypeExtension on AIAlertType {
  String get displayName {
    switch (this) {
      case AIAlertType.signal:
        return 'Señal de Trading';
      case AIAlertType.pattern:
        return 'Patrón Detectado';
      case AIAlertType.anomaly:
        return 'Anomalía';
      case AIAlertType.sentiment:
        return 'Sentimiento';
      case AIAlertType.risk:
        return 'Riesgo';
      case AIAlertType.opportunity:
        return 'Oportunidad';
    }
  }

  String get icon {
    switch (this) {
      case AIAlertType.signal:
        return '📡';
      case AIAlertType.pattern:
        return '🔍';
      case AIAlertType.anomaly:
        return '⚠️';
      case AIAlertType.sentiment:
        return '😊';
      case AIAlertType.risk:
        return '🚨';
      case AIAlertType.opportunity:
        return '💎';
    }
  }
}

extension AIAlertSeverityExtension on AIAlertSeverity {
  String get displayName {
    switch (this) {
      case AIAlertSeverity.low:
        return 'Baja';
      case AIAlertSeverity.medium:
        return 'Media';
      case AIAlertSeverity.high:
        return 'Alta';
      case AIAlertSeverity.critical:
        return 'Crítica';
    }
  }

  String get icon {
    switch (this) {
      case AIAlertSeverity.low:
        return '🟢';
      case AIAlertSeverity.medium:
        return '🟡';
      case AIAlertSeverity.high:
        return '🟠';
      case AIAlertSeverity.critical:
        return '🔴';
    }
  }
}
