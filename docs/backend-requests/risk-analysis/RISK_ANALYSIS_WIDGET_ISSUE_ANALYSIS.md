# 🔍 Risk Analysis Widget - Análisis del Problema

**Fecha**: 24 de Enero, 2026  
**Estado**: ⚠️ **PROBLEMA IDENTIFICADO**  
**Componente**: `lib/widgets/risk_analysis_widget.dart`

---

## 🎯 Problema Identificado

El widget de Risk Analysis **NO está mostrando datos reales** porque hay un **desajuste entre la estructura de datos** que devuelve el backend y lo que espera el widget de Flutter.

### ✅ Backend: Herramientas Existen
- ✅ `get_portfolio_risk_metrics` - Existe y responde
- ✅ `get_exposure` - Existe y responde

### ❌ Problema: Estructura de Datos Incorrecta

---

## 📊 Comparación de Estructuras

### 1. get_portfolio_risk_metrics

#### Lo que devuelve el Backend (ACTUAL):
```json
{
  "risk_metrics": {
    "concentration_risk": 0.9999582441852555,
    "max_asset_concentration": 99.9979121656723,
    "most_concentrated_asset": "SHIB",
    "risk_level": "high",
    "diversification": 4.1755814744526276e-05,
    "number_of_assets": 3,
    "total_value": 270699.61035939003
  },
  "stress_tests": null,
  "success": true
}
```

#### Lo que espera el Widget de Flutter:
```dart
// El widget busca estos campos en el nivel raíz:
riskState['risk_level']           // ❌ Está en risk_metrics.risk_level
riskState['risk_score']           // ❌ NO EXISTE
riskState['total_exposure']       // ❌ NO EXISTE (hay total_value)
riskState['max_drawdown']         // ❌ NO EXISTE
riskState['var_95']               // ❌ NO EXISTE (Value at Risk)
riskState['leverage_ratio']       // ❌ NO EXISTE
riskState['margin_utilization']   // ❌ NO EXISTE
```

**Campos que SÍ existen pero con nombres diferentes**:
- ✅ `risk_level` (dentro de risk_metrics)
- ✅ `total_value` (pero el widget busca total_exposure)
- ✅ `concentration_risk`
- ✅ `diversification`

**Campos que NO existen**:
- ❌ `risk_score` (0-100)
- ❌ `max_drawdown` (%)
- ❌ `var_95` (Value at Risk 95%)
- ❌ `leverage_ratio` (x)
- ❌ `margin_utilization` (%)

---

### 2. get_exposure

#### Lo que devuelve el Backend (ACTUAL):
```json
{
  "exposure_by_pair": {
    "BTC": 7.19e-06,
    "SHIB": 270693.9586,
    "USDT": 5.6517522
  },
  "timestamp": "2026-01-24T17:16:45.531739059-05:00",
  "total_exposure_usd": 270699.61035939
}
```

#### Lo que espera el Widget de Flutter:
```dart
// El widget busca:
exposureData['exposures']  // ❌ NO EXISTE
// Espera un array de objetos:
[
  {
    "asset": "BTC",
    "value": 7.19e-06,
    "percentage": 0.0
  },
  {
    "asset": "SHIB",
    "value": 270693.9586,
    "percentage": 99.99
  }
]
```

**Problema**: El backend devuelve un objeto `exposure_by_pair` con pares clave-valor, pero el widget espera un array `exposures` con objetos que incluyan `asset`, `value` y `percentage`.

---

## 🔧 Soluciones Posibles

### Opción 1: Modificar el Backend (RECOMENDADO)
Actualizar las herramientas MCP para que devuelvan la estructura esperada por Flutter.

### Opción 2: Modificar el Widget de Flutter
Adaptar el widget para trabajar con la estructura actual del backend.

### Opción 3: Crear un Adaptador
Crear una capa intermedia que transforme los datos del backend al formato esperado.

---

## 📝 Recomendación: Modificar el Backend

**Razón**: Es mejor que el backend devuelva datos completos y bien estructurados que todos los clientes puedan usar fácilmente.

---

## 📋 Especificación para el Backend Team

### Herramienta 1: get_portfolio_risk_metrics

**Cambios Requeridos**:

1. **Mover campos al nivel raíz** (sacar de risk_metrics)
2. **Agregar campos faltantes**
3. **Calcular métricas adicionales**

**Estructura Esperada**:
```json
{
  "risk_level": "high",              // ✅ Ya existe (mover de risk_metrics)
  "risk_score": 75.5,                // ❌ NUEVO: Calcular score 0-100
  "total_exposure": 270699.61,       // ✅ Renombrar total_value
  "max_drawdown": 15.3,              // ❌ NUEVO: Calcular max drawdown %
  "var_95": 5420.50,                 // ❌ NUEVO: Value at Risk 95%
  "leverage_ratio": 1.0,             // ❌ NUEVO: Leverage usado
  "margin_utilization": 0.0,         // ❌ NUEVO: % de margen usado
  
  // Campos adicionales (mantener)
  "concentration_risk": 0.9999582441852555,
  "max_asset_concentration": 99.9979121656723,
  "most_concentrated_asset": "SHIB",
  "diversification": 4.1755814744526276e-05,
  "number_of_assets": 3,
  
  "success": true
}
```

**Cálculos Requeridos**:

1. **risk_score** (0-100):
   ```python
   # Fórmula sugerida:
   risk_score = (
       concentration_risk * 40 +           # 40% peso
       (1 - diversification) * 30 +        # 30% peso
       (leverage_ratio / 10) * 20 +        # 20% peso
       (margin_utilization / 100) * 10     # 10% peso
   )
   ```

2. **max_drawdown** (%):
   ```python
   # Calcular el mayor descenso desde un pico
   # Usar historial de portfolio (últimos 30 días)
   max_drawdown = max(
       (peak_value - current_value) / peak_value * 100
       for peak_value in historical_peaks
   )
   ```

3. **var_95** (Value at Risk 95%):
   ```python
   # Calcular VaR al 95% de confianza
   # Usar distribución de retornos históricos
   import numpy as np
   returns = calculate_daily_returns(portfolio_history)
   var_95 = np.percentile(returns, 5) * portfolio_value
   ```

4. **leverage_ratio**:
   ```python
   # Si hay posiciones apalancadas
   leverage_ratio = total_position_value / account_equity
   # Si no hay apalancamiento: 1.0
   ```

5. **margin_utilization** (%):
   ```python
   # Si hay trading con margen
   margin_utilization = (used_margin / available_margin) * 100
   # Si no hay margen: 0.0
   ```

---

### Herramienta 2: get_exposure

**Cambios Requeridos**:

1. **Convertir objeto a array**
2. **Calcular porcentajes**
3. **Agregar estructura completa**

**Estructura Esperada**:
```json
{
  "exposures": [
    {
      "asset": "SHIB",
      "value": 270693.9586,
      "percentage": 99.99
    },
    {
      "asset": "USDT",
      "value": 5.6517522,
      "percentage": 0.002
    },
    {
      "asset": "BTC",
      "value": 7.19e-06,
      "percentage": 0.000003
    }
  ],
  "total_exposure": 270699.61035939,
  "timestamp": "2026-01-24T17:16:45.531739059-05:00",
  "success": true
}
```

**Transformación Requerida**:
```python
def transform_exposure_data(exposure_by_pair, total_exposure):
    exposures = []
    
    for asset, value in exposure_by_pair.items():
        percentage = (value / total_exposure) * 100 if total_exposure > 0 else 0
        exposures.append({
            "asset": asset,
            "value": value,
            "percentage": percentage
        })
    
    # Ordenar por valor descendente
    exposures.sort(key=lambda x: x['value'], reverse=True)
    
    return {
        "exposures": exposures,
        "total_exposure": total_exposure,
        "timestamp": datetime.now().isoformat(),
        "success": True
    }
```

---

## 📊 Ejemplos de Respuestas Esperadas

### Ejemplo 1: Portfolio Balanceado (Riesgo Bajo)
```json
{
  "risk_level": "low",
  "risk_score": 25.3,
  "total_exposure": 10000.00,
  "max_drawdown": 5.2,
  "var_95": 250.00,
  "leverage_ratio": 1.0,
  "margin_utilization": 0.0,
  "concentration_risk": 0.35,
  "max_asset_concentration": 35.0,
  "most_concentrated_asset": "BTC",
  "diversification": 0.65,
  "number_of_assets": 5,
  "success": true
}
```

### Ejemplo 2: Portfolio Concentrado (Riesgo Alto)
```json
{
  "risk_level": "high",
  "risk_score": 85.7,
  "total_exposure": 270699.61,
  "max_drawdown": 25.8,
  "var_95": 13534.98,
  "leverage_ratio": 1.0,
  "margin_utilization": 0.0,
  "concentration_risk": 0.9999,
  "max_asset_concentration": 99.99,
  "most_concentrated_asset": "SHIB",
  "diversification": 0.0001,
  "number_of_assets": 3,
  "success": true
}
```

### Ejemplo 3: Exposure Data
```json
{
  "exposures": [
    {
      "asset": "BTC",
      "value": 4500.00,
      "percentage": 45.0
    },
    {
      "asset": "ETH",
      "value": 3000.00,
      "percentage": 30.0
    },
    {
      "asset": "USDT",
      "value": 2500.00,
      "percentage": 25.0
    }
  ],
  "total_exposure": 10000.00,
  "timestamp": "2026-01-24T17:30:00Z",
  "success": true
}
```

---

## 🧪 Testing

### Test Cases para Backend

#### Test 1: get_portfolio_risk_metrics
```bash
curl -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "tools/call",
    "params": {
      "name": "get_portfolio_risk_metrics",
      "arguments": {"exchange": "kucoin"}
    },
    "id": 1
  }'
```

**Verificar**:
- ✅ Todos los campos requeridos están presentes
- ✅ risk_score está entre 0-100
- ✅ risk_level es "low", "medium" o "high"
- ✅ max_drawdown es un porcentaje válido
- ✅ var_95 es un valor en USD
- ✅ leverage_ratio >= 1.0
- ✅ margin_utilization está entre 0-100

#### Test 2: get_exposure
```bash
curl -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "tools/call",
    "params": {
      "name": "get_exposure",
      "arguments": {}
    },
    "id": 2
  }'
```

**Verificar**:
- ✅ Campo "exposures" es un array
- ✅ Cada exposure tiene "asset", "value", "percentage"
- ✅ Porcentajes suman aproximadamente 100%
- ✅ Exposures están ordenados por valor descendente
- ✅ total_exposure coincide con suma de values

---

## ⏱️ Estimación de Tiempo

### Desarrollo Backend

**Herramienta 1: get_portfolio_risk_metrics**
- Reestructurar respuesta: 30 min
- Implementar risk_score: 1 hora
- Implementar max_drawdown: 2 horas
- Implementar var_95: 2 horas
- Implementar leverage_ratio: 30 min
- Implementar margin_utilization: 30 min
- Testing: 1 hora
- **Total**: ~7.5 horas

**Herramienta 2: get_exposure**
- Transformar estructura: 30 min
- Calcular porcentajes: 30 min
- Ordenar por valor: 15 min
- Testing: 30 min
- **Total**: ~1.75 horas

**Total Estimado**: **9-10 horas**

---

## 📋 Checklist para Backend Team

### get_portfolio_risk_metrics
- [ ] Mover campos de risk_metrics al nivel raíz
- [ ] Implementar cálculo de risk_score (0-100)
- [ ] Implementar cálculo de max_drawdown (%)
- [ ] Implementar cálculo de var_95 (USD)
- [ ] Implementar leverage_ratio
- [ ] Implementar margin_utilization (%)
- [ ] Mantener campos existentes
- [ ] Agregar tests unitarios
- [ ] Documentar fórmulas de cálculo
- [ ] Crear documento de handoff

### get_exposure
- [ ] Convertir exposure_by_pair a array exposures
- [ ] Calcular percentage para cada asset
- [ ] Ordenar por value descendente
- [ ] Mantener total_exposure y timestamp
- [ ] Agregar tests unitarios
- [ ] Crear documento de handoff

---

## 📞 Contacto

**Para**: Backend Team  
**De**: Flutter Team  
**Prioridad**: Media  
**Fecha Límite Sugerida**: 1 semana

**Slack**: #backend-dev  
**Email**: backend-team@company.com

---

## 📚 Referencias

- [Widget Actual](lib/widgets/risk_analysis_widget.dart)
- [MCP Service](lib/services/mcp_service.dart)
- [Portfolio Screen](lib/screens/portfolio_overview_screen.dart)

---

**Estado**: ⚠️ Esperando desarrollo del backend  
**Última Actualización**: 24 de Enero, 2026
