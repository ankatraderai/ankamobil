/// Modelo para alertas de precio
class PriceAlert {
  final String id;
  final String symbol;
  final String exchange;
  final AlertType type;
  final double targetPrice;
  final AlertCondition condition;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? triggeredAt;
  final String? message;
  final Map<String, dynamic>? metadata;

  const PriceAlert({
    required this.id,
    required this.symbol,
    required this.exchange,
    required this.type,
    required this.targetPrice,
    required this.condition,
    this.isActive = true,
    required this.createdAt,
    this.triggeredAt,
    this.message,
    this.metadata,
  });

  /// Crea una alerta desde JSON
  factory PriceAlert.fromJson(Map<String, dynamic> json) {
    return PriceAlert(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      exchange: json['exchange'] as String? ?? 'kucoin',
      type: AlertType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AlertType.price,
      ),
      targetPrice: (json['target_price'] as num).toDouble(),
      condition: AlertCondition.values.firstWhere(
        (e) => e.name == json['condition'],
        orElse: () => AlertCondition.above,
      ),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      triggeredAt: json['triggered_at'] != null
          ? DateTime.parse(json['triggered_at'] as String)
          : null,
      message: json['message'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convierte a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'exchange': exchange,
      'type': type.name,
      'target_price': targetPrice,
      'condition': condition.name,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'triggered_at': triggeredAt?.toIso8601String(),
      'message': message,
      'metadata': metadata,
    };
  }

  /// Crea una copia con valores modificados
  PriceAlert copyWith({
    String? id,
    String? symbol,
    String? exchange,
    AlertType? type,
    double? targetPrice,
    AlertCondition? condition,
    bool? isActive,
    DateTime? createdAt,
    DateTime? triggeredAt,
    String? message,
    Map<String, dynamic>? metadata,
  }) {
    return PriceAlert(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      exchange: exchange ?? this.exchange,
      type: type ?? this.type,
      targetPrice: targetPrice ?? this.targetPrice,
      condition: condition ?? this.condition,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      triggeredAt: triggeredAt ?? this.triggeredAt,
      message: message ?? this.message,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Verifica si la alerta debe dispararse con el precio actual
  bool shouldTrigger(double currentPrice) {
    if (!isActive || triggeredAt != null) return false;

    switch (condition) {
      case AlertCondition.above:
        return currentPrice >= targetPrice;
      case AlertCondition.below:
        return currentPrice <= targetPrice;
      case AlertCondition.crosses:
        // Para crosses necesitaríamos el precio anterior
        return false;
    }
  }

  /// Obtiene el texto descriptivo de la alerta
  String get description {
    final conditionText = condition.displayName;
    return '$symbol $conditionText \$${targetPrice.toStringAsFixed(4)}';
  }

  /// Obtiene el estado de la alerta
  AlertStatus get status {
    if (!isActive) return AlertStatus.disabled;
    if (triggeredAt != null) return AlertStatus.triggered;
    return AlertStatus.active;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PriceAlert && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'PriceAlert(id: $id, symbol: $symbol, condition: $condition, targetPrice: $targetPrice, isActive: $isActive)';
  }
}

/// Tipos de alertas
enum AlertType {
  price,
  volume,
  change,
  technical,
  ai,
}

/// Condiciones de alerta
enum AlertCondition {
  above,
  below,
  crosses,
}

/// Estados de alerta
enum AlertStatus {
  active,
  triggered,
  disabled,
}

/// Extensiones para los enums
extension AlertTypeExtension on AlertType {
  String get displayName {
    switch (this) {
      case AlertType.price:
        return 'Precio';
      case AlertType.volume:
        return 'Volumen';
      case AlertType.change:
        return 'Cambio %';
      case AlertType.technical:
        return 'Técnico';
      case AlertType.ai:
        return 'IA';
    }
  }

  String get icon {
    switch (this) {
      case AlertType.price:
        return '💰';
      case AlertType.volume:
        return '📊';
      case AlertType.change:
        return '📈';
      case AlertType.technical:
        return '🔧';
      case AlertType.ai:
        return '🤖';
    }
  }
}

extension AlertConditionExtension on AlertCondition {
  String get displayName {
    switch (this) {
      case AlertCondition.above:
        return 'por encima de';
      case AlertCondition.below:
        return 'por debajo de';
      case AlertCondition.crosses:
        return 'cruza';
    }
  }

  String get symbol {
    switch (this) {
      case AlertCondition.above:
        return '≥';
      case AlertCondition.below:
        return '≤';
      case AlertCondition.crosses:
        return '⚡';
    }
  }
}

extension AlertStatusExtension on AlertStatus {
  String get displayName {
    switch (this) {
      case AlertStatus.active:
        return 'Activa';
      case AlertStatus.triggered:
        return 'Disparada';
      case AlertStatus.disabled:
        return 'Deshabilitada';
    }
  }

  String get icon {
    switch (this) {
      case AlertStatus.active:
        return '🟢';
      case AlertStatus.triggered:
        return '🔴';
      case AlertStatus.disabled:
        return '⚫';
    }
  }
}
