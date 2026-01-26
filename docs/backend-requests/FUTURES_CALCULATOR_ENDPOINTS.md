# Futures Calculator Endpoints - Backend Development Request

## Estado: 🔴 PENDIENTE DE DESARROLLO

## Resumen
La pantalla de Futures Positions tiene un tab "Calculator" con 3 calculadoras que actualmente no están implementadas porque faltan los endpoints en el backend. Este documento especifica los endpoints necesarios.

## Ubicación en la App
- **Pantalla**: `lib/screens/futures_positions_screen.dart`
- **Tab**: Calculator (tercer tab)
- **Funcionalidades**: 3 calculadoras para trading de futuros

---

## 1. Position Size Calculator

### Descripción
Calcula el tamaño óptimo de posición basado en:
- Capital disponible
- Porcentaje de riesgo por operación
- Precio de entrada
- Stop loss
- Apalancamiento

### Endpoint Propuesto
```
POST /api/mcp/calculate_position_size
```

### Request Body
```json
{
  "account_balance": 10000.00,
  "risk_percentage": 2.0,
  "entry_price": 50000.00,
  "stop_loss_price": 49000.00,
  "leverage": 10,
  "exchange": "kucoin",
  "pair": "BTC-USDT"
}
```

### Response
```json{
  "position_size": 2.0,
  "position_size_usd": 100000.00,
  "margin_required": 10000.00,
  "risk_amount": 200.00,
  "risk_per_unit": 1000.00,
  "max_loss_percentage": 2.0,
  "recommendations": {
    "conservative": {
      "position_size": 1.5,
      "risk_percentage": 1.5
    },
    "moderate": {
      "position_size": 2.0,
      "risk_percentage": 2.0
    },
    "aggressive": {
      "position_size": 3.0,
      "risk_percentage": 3.0
    }
  },
  "warnings": [
    "High leverage increases liquidation risk",
    "Consider reducing position size in volatile markets"
  ]
}
```

### Cálculos Necesarios
1. **Risk Amount** = Account Balance × (Risk Percentage / 100)
2. **Risk Per Unit** = |Entry Price - Stop Loss Price|
3. **Position Size** = Risk Amount / Risk Per Unit
4. **Position Size USD** = Position Size × Entry Price
5. **Margin Required** = Position Size USD / Leverage
6. **Validaciones**:
   - Margin Required ≤ Account Balance
   - Position Size > 0
   - Stop Loss ≠ Entry Price

---

## 2. Liquidation Price Calculator

### Descripción
Calcula el precio de liquidación para diferentes escenarios:
- Diferentes niveles de apalancamiento
- Posiciones LONG y SHORT
- Diferentes modos de margen (isolated/cross)
- Impacto de agregar/quitar margen

### Endpoint Propuesto
```
POST /api/mcp/calculate_liquidation_price
```

### Request Body
```json
{
  "entry_price": 50000.00,
  "position_size": 2.0,
  "leverage": 10,
  "side": "long",
  "margin_mode": "isolated",
  "initial_margin": 10000.00,
  "maintenance_margin_rate": 0.005,
  "exchange": "kucoin",
  "pair": "BTC-USDT"
}
```

### Response
```json
{
  "liquidation_price": 45500.00,
  "distance_to_liquidation": 4500.00,
  "distance_percentage": 9.0,
  "bankruptcy_price": 45000.00,
  "margin_ratio": 0.5,
  "scenarios": {
    "current": {
      "leverage": 10,
      "liquidation_price": 45500.00,
      "distance_percentage": 9.0
    },
    "leverage_5x": {
      "leverage": 5,
      "liquidation_price": 40000.00,
      "distance_percentage": 20.0
    },
    "leverage_20x": {
      "leverage": 20,
      "liquidation_price": 47750.00,
      "distance_percentage": 4.5
    }
  },
  "margin_adjustments": {
    "add_1000_usd": {
      "new_liquidation_price": 44500.00,
      "new_distance_percentage": 11.0
    },
    "add_5000_usd": {
      "new_liquidation_price": 42000.00,
      "new_distance_percentage": 16.0
    }
  },
  "risk_level": "moderate",
  "warnings": [
    "Liquidation price is within 10% of current price",
    "Consider adding margin or reducing leverage"
  ]
}
```

### Cálculos Necesarios

#### Para LONG Position:
```
Liquidation Price = Entry Price × (1 - (1/Leverage) + Maintenance Margin Rate)
```

#### Para SHORT Position:
```
Liquidation Price = Entry Price × (1 + (1/Leverage) - Maintenance Margin Rate)
```

#### Distance to Liquidation:
```
Distance % = |Current Price - Liquidation Price| / Current Price × 100
```

#### Risk Levels:
- **Critical**: Distance < 5%
- **High**: Distance 5-10%
- **Moderate**: Distance 10-20%
- **Low**: Distance > 20%

---

## 3. Funding Rate Calculator

### Descripción
Calcula los costos/ganancias de funding rate:
- Costo por período de funding
- Proyección de costos diarios/semanales/mensuales
- Comparación entre exchanges
- Análisis histórico de funding rates
- Estrategias de arbitraje de funding

### Endpoint Propuesto
```
POST /api/mcp/calculate_funding_costs
```

### Request Body
```json
{
  "exchange": "kucoin",
  "pair": "BTC-USDT",
  "position_size": 2.0,
  "position_value_usd": 100000.00,
  "side": "long",
  "holding_periods": {
    "hours": 24,
    "days": 7,
    "weeks": 4
  }
}
```

### Response
```json
{
  "current_funding_rate": 0.0001,
  "current_funding_rate_percentage": 0.01,
  "next_funding_time": "2026-01-25T08:00:00Z",
  "time_until_next_funding": "2h 30m",
  "single_period_cost": {
    "amount_usd": 10.00,
    "is_cost": true,
    "description": "You will PAY $10.00 in 2h 30m"
  },
  "projections": {
    "daily": {
      "periods": 3,
      "total_cost_usd": 30.00,
      "average_rate": 0.0001,
      "is_cost": true
    },
    "weekly": {
      "periods": 21,
      "total_cost_usd": 210.00,
      "average_rate": 0.0001,
      "is_cost": true
    },
    "monthly": {
      "periods": 90,
      "total_cost_usd": 900.00,
      "average_rate": 0.0001,
      "is_cost": true
    }
  },
  "historical_analysis": {
    "last_24h": {
      "average_rate": 0.00008,
      "min_rate": 0.00005,
      "max_rate": 0.00015,
      "volatility": "low"
    },
    "last_7d": {
      "average_rate": 0.0001,
      "min_rate": -0.00002,
      "max_rate": 0.0003,
      "volatility": "moderate"
    }
  },
  "comparison": {
    "kucoin": {
      "current_rate": 0.0001,
      "cost_per_day": 30.00
    },
    "binance": {
      "current_rate": 0.00012,
      "cost_per_day": 36.00
    },
    "bybit": {
      "current_rate": 0.00009,
      "cost_per_day": 27.00
    }
  },
  "arbitrage_opportunities": [
    {
      "strategy": "Long on Bybit, Short on Binance",
      "potential_profit_daily": 9.00,
      "risk_level": "low",
      "description": "Capture funding rate differential"
    }
  ],
  "recommendations": [
    "Current funding rate is positive - LONG positions pay funding",
    "Consider closing position before next funding if rate remains high",
    "Bybit has lower funding rate for this pair"
  ],
  "risk_level": "low",
  "warnings": []
}
```

### Cálculos Necesarios

#### Funding Cost per Period:
```
Funding Cost = Position Value × Funding Rate
```

#### Para LONG:
- Si Funding Rate > 0: PAGA funding (costo)
- Si Funding Rate < 0: RECIBE funding (ganancia)

#### Para SHORT:
- Si Funding Rate > 0: RECIBE funding (ganancia)
- Si Funding Rate < 0: PAGA funding (costo)

#### Proyecciones:
- **Daily**: Funding Rate × 3 períodos (cada 8 horas)
- **Weekly**: Funding Rate × 21 períodos
- **Monthly**: Funding Rate × 90 períodos (aproximado)

---

## Integración con MCP Tools

### Nombres de Herramientas MCP Sugeridos
```json
{
  "tools": [
    {
      "name": "calculate_position_size",
      "description": "Calculate optimal position size based on risk parameters",
      "inputSchema": {
        "type": "object",
        "properties": {
          "account_balance": {"type": "number"},
          "risk_percentage": {"type": "number"},
          "entry_price": {"type": "number"},
          "stop_loss_price": {"type": "number"},
          "leverage": {"type": "integer"},
          "exchange": {"type": "string"},
          "pair": {"type": "string"}
        },
        "required": ["account_balance", "risk_percentage", "entry_price", "stop_loss_price", "leverage"]
      }
    },
    {
      "name": "calculate_liquidation_price",
      "description": "Calculate liquidation price for futures positions",
      "inputSchema": {
        "type": "object",
        "properties": {
          "entry_price": {"type": "number"},
          "position_size": {"type": "number"},
          "leverage": {"type": "integer"},
          "side": {"type": "string", "enum": ["long", "short"]},
          "margin_mode": {"type": "string", "enum": ["isolated", "cross"]},
          "initial_margin": {"type": "number"},
          "maintenance_margin_rate": {"type": "number"},
          "exchange": {"type": "string"},
          "pair": {"type": "string"}
        },
        "required": ["entry_price", "position_size", "leverage", "side"]
      }
    },
    {
      "name": "calculate_funding_costs",
      "description": "Calculate funding rate costs and projections",
      "inputSchema": {
        "type": "object",
        "properties": {
          "exchange": {"type": "string"},
          "pair": {"type": "string"},
          "position_size": {"type": "number"},
          "position_value_usd": {"type": "number"},
          "side": {"type": "string", "enum": ["long", "short"]},
          "holding_periods": {
            "type": "object",
            "properties": {
              "hours": {"type": "integer"},
              "days": {"type": "integer"},
              "weeks": {"type": "integer"}
            }
          }
        },
        "required": ["exchange", "pair", "position_size", "position_value_usd", "side"]
      }
    }
  ]
}
```

---

## Implementación en Flutter

### Agregar Métodos al MCPService
```dart
// lib/services/mcp_service.dart

/// Calculate optimal position size
Future<Map<String, dynamic>> calculatePositionSize({
  required double accountBalance,
  required double riskPercentage,
  required double entryPrice,
  required double stopLossPrice,
  required int leverage,
  String exchange = 'kucoin',
  String? pair,
}) async {
  return callTool(
    toolName: 'calculate_position_size',
    arguments: {
      'account_balance': accountBalance,
      'risk_percentage': riskPercentage,
      'entry_price': entryPrice,
      'stop_loss_price': stopLossPrice,
      'leverage': leverage,
      'exchange': exchange,
      if (pair != null) 'pair': pair,
    },
  );
}

/// Calculate liquidation price
Future<Map<String, dynamic>> calculateLiquidationPrice({
  required double entryPrice,
  required double positionSize,
  required int leverage,
  required String side,
  String marginMode = 'isolated',
  double? initialMargin,
  double maintenanceMarginRate = 0.005,
  String exchange = 'kucoin',
  String? pair,
}) async {
  return callTool(
    toolName: 'calculate_liquidation_price',
    arguments: {
      'entry_price': entryPrice,
      'position_size': positionSize,
      'leverage': leverage,
      'side': side,
      'margin_mode': marginMode,
      if (initialMargin != null) 'initial_margin': initialMargin,
      'maintenance_margin_rate': maintenanceMarginRate,
      'exchange': exchange,
      if (pair != null) 'pair': pair,
    },
  );
}

/// Calculate funding costs
Future<Map<String, dynamic>> calculateFundingCosts({
  required String exchange,
  required String pair,
  required double positionSize,
  required double positionValueUsd,
  required String side,
  Map<String, int>? holdingPeriods,
}) async {
  return callTool(
    toolName: 'calculate_funding_costs',
    arguments: {
      'exchange': exchange,
      'pair': pair,
      'position_size': positionSize,
      'position_value_usd': positionValueUsd,
      'side': side,
      if (holdingPeriods != null) 'holding_periods': holdingPeriods,
    },
  );
}
```

---

## Prioridad de Desarrollo

### Alta Prioridad
1. **Position Size Calculator** - Fundamental para gestión de riesgo
2. **Liquidation Price Calculator** - Crítico para evitar liquidaciones

### Media Prioridad
3. **Funding Rate Calculator** - Útil para optimizar costos

---

## Casos de Uso

### Position Size Calculator
- Trader quiere arriesgar 2% de su capital en una operación
- Necesita saber cuántos contratos comprar
- Quiere ver diferentes escenarios de riesgo

### Liquidation Price Calculator
- Trader quiere saber a qué precio será liquidado
- Necesita comparar diferentes niveles de apalancamiento
- Quiere ver el impacto de agregar más margen

### Funding Rate Calculator
- Trader mantiene posición por varios días
- Necesita calcular costos de funding acumulados
- Quiere comparar costos entre exchanges
- Busca oportunidades de arbitraje de funding

---

## Validaciones Necesarias

### Position Size Calculator
- ✅ Account balance > 0
- ✅ Risk percentage entre 0.1% y 10%
- ✅ Entry price > 0
- ✅ Stop loss ≠ Entry price
- ✅ Leverage entre 1x y 125x
- ✅ Margin required ≤ Account balance

### Liquidation Price Calculator
- ✅ Entry price > 0
- ✅ Position size > 0
- ✅ Leverage entre 1x y 125x
- ✅ Side: 'long' o 'short'
- ✅ Margin mode: 'isolated' o 'cross'
- ✅ Maintenance margin rate > 0

### Funding Rate Calculator
- ✅ Position size > 0
- ✅ Position value > 0
- ✅ Side: 'long' o 'short'
- ✅ Holding periods > 0

---

## Testing

### Casos de Prueba Sugeridos

#### Position Size Calculator
```json
{
  "test_case": "Conservative trader",
  "input": {
    "account_balance": 10000,
    "risk_percentage": 1.0,
    "entry_price": 50000,
    "stop_loss_price": 49000,
    "leverage": 5
  },
  "expected": {
    "position_size": 1.0,
    "risk_amount": 100,
    "margin_required": 10000
  }
}
```

#### Liquidation Price Calculator
```json
{
  "test_case": "10x leverage LONG",
  "input": {
    "entry_price": 50000,
    "position_size": 2.0,
    "leverage": 10,
    "side": "long"
  },
  "expected": {
    "liquidation_price_approx": 45500,
    "distance_percentage_approx": 9.0
  }
}
```

---

## Notas Adicionales

1. **Precisión**: Usar al menos 8 decimales para cálculos de precios
2. **Fees**: Considerar fees de trading en los cálculos
3. **Slippage**: Opcionalmente incluir slippage en proyecciones
4. **Real-time**: Los cálculos deben ser instantáneos (< 100ms)
5. **Cache**: Funding rates pueden cachearse por 1 minuto
6. **Histórico**: Mantener histórico de funding rates para análisis

---

## Referencias

- [Binance Futures Liquidation](https://www.binance.com/en/support/faq/how-to-calculate-liquidation-price-of-usd%E2%93%A2-m-futures-contracts-b3c689c1f50a44cabb3a84e663b81d93)
- [KuCoin Funding Rate](https://www.kucoin.com/support/360015207073-Funding-Rate)
- [Position Sizing Guide](https://www.investopedia.com/articles/trading/09/determine-position-size.asp)

---

## Contacto
Para preguntas o aclaraciones sobre estos endpoints, contactar al equipo de desarrollo frontend.
