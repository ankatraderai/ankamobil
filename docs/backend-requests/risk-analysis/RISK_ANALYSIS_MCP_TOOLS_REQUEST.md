# 📋 Solicitud: Actualización de Herramientas MCP de Análisis de Riesgo

**Para**: Equipo de Backend  
**De**: Equipo de Flutter  
**Fecha**: 24 de Enero, 2026  
**Prioridad**: Media  
**Estimación**: 9-10 horas

---

## 🎯 Resumen Ejecutivo

El widget de **Risk Analysis** en Flutter está implementado pero **no puede mostrar datos reales** porque la estructura de respuesta de las herramientas MCP actuales no coincide con lo que espera el widget.

**Herramientas Afectadas**:
1. `get_portfolio_risk_metrics` - Necesita campos adicionales y reestructuración
2. `get_exposure` - Necesita cambio de formato (objeto → array)

**Impacto**: El widget actualmente muestra errores o datos incompletos a los usuarios.

---

## 🔍 Problema Actual

### Estado Actual de las Herramientas

#### 1. get_portfolio_risk_metrics

**Respuesta Actual**:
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

**Problemas**:
- ❌ Campos anidados en `risk_metrics` (dificulta acceso)
- ❌ Faltan métricas clave: `risk_score`, `max_drawdown`, `var_95`, `leverage_ratio`, `margin_utilization`
- ❌ Campo `total_value` debería llamarse `total_exposure`

#### 2. get_exposure

**Respuesta Actual**:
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

**Problemas**:
- ❌ Formato de objeto en lugar de array (dificulta iteración)
- ❌ Faltan porcentajes de exposición
- ❌ No está ordenado por valor

---

## ✅ Solución Propuesta

### Herramienta 1: get_portfolio_risk_metrics

#### Estructura de Respuesta Requerida

```json
{
  "risk_level": "high",
  "risk_score": 85.7,
  "total_exposure": 270699.61,
  "max_drawdown": 25.8,
  "var_95": 13534.98,
  "leverage_ratio": 1.0,
  "margin_utilization": 0.0,
  
  "concentration_risk": 0.9999582441852555,
  "max_asset_concentration": 99.9979121656723,
  "most_concentrated_asset": "SHIB",
  "diversification": 4.1755814744526276e-05,
  "number_of_assets": 3,
  
  "success": true
}
```

#### Campos Requeridos

| Campo | Tipo | Descripción | Cálculo |
|-------|------|-------------|---------|
| `risk_level` | string | "low", "medium", "high" | Ya existe ✅ |
| `risk_score` | float | Score 0-100 | **NUEVO** - Ver fórmula abajo |
| `total_exposure` | float | Exposición total en USD | Renombrar `total_value` |
| `max_drawdown` | float | Mayor caída desde pico (%) | **NUEVO** - Ver fórmula abajo |
| `var_95` | float | Value at Risk 95% (USD) | **NUEVO** - Ver fórmula abajo |
| `leverage_ratio` | float | Ratio de apalancamiento | **NUEVO** - Ver fórmula abajo |
| `margin_utilization` | float | % de margen utilizado | **NUEVO** - Ver fórmula abajo |

#### Fórmulas de Cálculo

##### 1. risk_score (0-100)

```python
def calculate_risk_score(metrics):
    """
    Calcula un score de riesgo de 0-100
    0 = Sin riesgo, 100 = Riesgo máximo
    """
    # Componentes del score
    concentration_component = metrics['concentration_risk'] * 40  # 40% peso
    diversification_component = (1 - metrics['diversification']) * 30  # 30% peso
    leverage_component = min(metrics['leverage_ratio'] / 10, 1.0) * 20  # 20% peso
    margin_component = (metrics['margin_utilization'] / 100) * 10  # 10% peso
    
    risk_score = (
        concentration_component +
        diversification_component +
        leverage_component +
        margin_component
    )
    
    return round(risk_score, 2)
```

**Ejemplo**:
- Portfolio concentrado (99% en un asset): score ~85-95
- Portfolio balanceado (33% cada uno): score ~20-30
- Portfolio diversificado (10+ assets): score ~10-20

##### 2. max_drawdown (%)

```python
def calculate_max_drawdown(portfolio_history):
    """
    Calcula el mayor descenso desde un pico
    Usa historial de los últimos 30-90 días
    """
    if not portfolio_history:
        return 0.0
    
    peak = portfolio_history[0]['total_value']
    max_drawdown = 0.0
    
    for point in portfolio_history:
        value = point['total_value']
        
        # Actualizar pico
        if value > peak:
            peak = value
        
        # Calcular drawdown desde el pico
        drawdown = ((peak - value) / peak) * 100
        
        # Actualizar max drawdown
        if drawdown > max_drawdown:
            max_drawdown = drawdown
    
    return round(max_drawdown, 2)
```

**Ejemplo**:
- Portfolio subió de $10k a $12k, luego bajó a $10k: drawdown = 16.67%
- Portfolio estable: drawdown = 0-5%
- Portfolio volátil: drawdown = 15-30%

##### 3. var_95 (Value at Risk 95%)

```python
import numpy as np

def calculate_var_95(portfolio_history, current_value):
    """
    Calcula Value at Risk al 95% de confianza
    Representa la pérdida máxima esperada en el 5% peor de los casos
    """
    if len(portfolio_history) < 30:
        # No hay suficiente historial, usar estimación conservadora
        return current_value * 0.05  # 5% del portfolio
    
    # Calcular retornos diarios
    returns = []
    for i in range(1, len(portfolio_history)):
        prev_value = portfolio_history[i-1]['total_value']
        curr_value = portfolio_history[i]['total_value']
        
        if prev_value > 0:
            daily_return = (curr_value - prev_value) / prev_value
            returns.append(daily_return)
    
    # Calcular VaR al 95% (percentil 5)
    var_percentile = np.percentile(returns, 5)
    var_95 = abs(var_percentile * current_value)
    
    return round(var_95, 2)
```

**Ejemplo**:
- Portfolio de $10k con VaR 95% = $500: En el 5% peor de los casos, puedes perder hasta $500
- Portfolio estable: VaR ~2-5% del valor
- Portfolio volátil: VaR ~10-20% del valor

##### 4. leverage_ratio

```python
def calculate_leverage_ratio(account_data):
    """
    Calcula el ratio de apalancamiento
    leverage_ratio = total_position_value / account_equity
    """
    # Si la exchange no soporta apalancamiento
    if not account_data.get('supports_leverage', False):
        return 1.0
    
    total_position_value = account_data.get('total_position_value', 0)
    account_equity = account_data.get('account_equity', 0)
    
    if account_equity == 0:
        return 1.0
    
    leverage = total_position_value / account_equity
    
    return round(leverage, 2)
```

**Ejemplo**:
- Sin apalancamiento: 1.0x
- Con apalancamiento 2x: 2.0x
- Con apalancamiento 10x: 10.0x

##### 5. margin_utilization (%)

```python
def calculate_margin_utilization(account_data):
    """
    Calcula el porcentaje de margen utilizado
    margin_utilization = (used_margin / available_margin) * 100
    """
    # Si la exchange no soporta trading con margen
    if not account_data.get('supports_margin', False):
        return 0.0
    
    used_margin = account_data.get('used_margin', 0)
    available_margin = account_data.get('available_margin', 0)
    
    if available_margin == 0:
        return 0.0
    
    utilization = (used_margin / available_margin) * 100
    
    return round(utilization, 2)
```

**Ejemplo**:
- Sin margen usado: 0%
- Margen bajo: 10-30%
- Margen alto: 50-80%
- Margen crítico: >90%

---

### Herramienta 2: get_exposure

#### Estructura de Respuesta Requerida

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

#### Transformación Requerida

```python
def transform_exposure_data(exposure_by_pair, total_exposure):
    """
    Transforma el formato actual a array con porcentajes
    """
    exposures = []
    
    # Convertir objeto a array
    for asset, value in exposure_by_pair.items():
        # Calcular porcentaje
        percentage = (value / total_exposure) * 100 if total_exposure > 0 else 0
        
        exposures.append({
            "asset": asset,
            "value": float(value),
            "percentage": round(percentage, 2)
        })
    
    # Ordenar por valor descendente (mayor exposición primero)
    exposures.sort(key=lambda x: x['value'], reverse=True)
    
    return {
        "exposures": exposures,
        "total_exposure": total_exposure,
        "timestamp": datetime.now().isoformat(),
        "success": True
    }
```

---

## 📊 Ejemplos de Respuestas

### Ejemplo 1: Portfolio Balanceado (Riesgo Bajo)

#### get_portfolio_risk_metrics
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

#### get_exposure
```json
{
  "exposures": [
    {
      "asset": "BTC",
      "value": 3500.00,
      "percentage": 35.0
    },
    {
      "asset": "ETH",
      "value": 3000.00,
      "percentage": 30.0
    },
    {
      "asset": "USDT",
      "value": 2000.00,
      "percentage": 20.0
    },
    {
      "asset": "SOL",
      "value": 1000.00,
      "percentage": 10.0
    },
    {
      "asset": "MATIC",
      "value": 500.00,
      "percentage": 5.0
    }
  ],
  "total_exposure": 10000.00,
  "timestamp": "2026-01-24T17:30:00Z",
  "success": true
}
```

### Ejemplo 2: Portfolio Concentrado (Riesgo Alto)

#### get_portfolio_risk_metrics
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

#### get_exposure
```json
{
  "exposures": [
    {
      "asset": "SHIB",
      "value": 270693.96,
      "percentage": 99.99
    },
    {
      "asset": "USDT",
      "value": 5.65,
      "percentage": 0.002
    },
    {
      "asset": "BTC",
      "value": 0.0000072,
      "percentage": 0.000003
    }
  ],
  "total_exposure": 270699.61,
  "timestamp": "2026-01-24T17:30:00Z",
  "success": true
}
```

### Ejemplo 3: Portfolio con Apalancamiento (Riesgo Muy Alto)

#### get_portfolio_risk_metrics
```json
{
  "risk_level": "high",
  "risk_score": 92.5,
  "total_exposure": 50000.00,
  "max_drawdown": 35.2,
  "var_95": 7500.00,
  "leverage_ratio": 5.0,
  "margin_utilization": 75.5,
  "concentration_risk": 0.60,
  "max_asset_concentration": 60.0,
  "most_concentrated_asset": "BTC",
  "diversification": 0.40,
  "number_of_assets": 3,
  "success": true
}
```

---

## 🧪 Testing y Validación

### Test Cases

#### Test 1: Portfolio Balanceado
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

**Validaciones**:
- ✅ `risk_level` es "low", "medium" o "high"
- ✅ `risk_score` está entre 0-100
- ✅ `total_exposure` > 0
- ✅ `max_drawdown` >= 0
- ✅ `var_95` >= 0
- ✅ `leverage_ratio` >= 1.0
- ✅ `margin_utilization` está entre 0-100
- ✅ Todos los campos numéricos son válidos (no NaN, no Infinity)

#### Test 2: Exposure Data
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

**Validaciones**:
- ✅ `exposures` es un array
- ✅ Cada exposure tiene `asset`, `value`, `percentage`
- ✅ Suma de porcentajes ≈ 100% (±0.1%)
- ✅ Exposures ordenados por `value` descendente
- ✅ `total_exposure` = suma de todos los `value`

#### Test 3: Portfolio Vacío
```bash
# Simular portfolio sin assets
```

**Validaciones**:
- ✅ No genera error
- ✅ `risk_score` = 0
- ✅ `total_exposure` = 0
- ✅ `exposures` = []

---

## ⏱️ Estimación de Tiempo

### Desarrollo

| Tarea | Tiempo Estimado |
|-------|-----------------|
| **get_portfolio_risk_metrics** | |
| - Reestructurar respuesta | 30 min |
| - Implementar risk_score | 1 hora |
| - Implementar max_drawdown | 2 horas |
| - Implementar var_95 | 2 horas |
| - Implementar leverage_ratio | 30 min |
| - Implementar margin_utilization | 30 min |
| - Testing y validación | 1 hora |
| **Subtotal** | **7.5 horas** |
| | |
| **get_exposure** | |
| - Transformar estructura | 30 min |
| - Calcular porcentajes | 30 min |
| - Ordenar por valor | 15 min |
| - Testing y validación | 30 min |
| **Subtotal** | **1.75 horas** |
| | |
| **Documentación** | |
| - Documento de handoff | 30 min |
| - Ejemplos y casos de uso | 15 min |
| **Subtotal** | **45 min** |
| | |
| **TOTAL** | **~10 horas** |

### Priorización

**Fase 1 (Crítico)**: 4 horas
- Reestructurar get_portfolio_risk_metrics
- Implementar risk_score básico
- Transformar get_exposure a array

**Fase 2 (Importante)**: 4 horas
- Implementar max_drawdown
- Implementar var_95
- Testing completo

**Fase 3 (Opcional)**: 2 horas
- Implementar leverage_ratio
- Implementar margin_utilization
- Documentación detallada

---

## 📋 Checklist de Implementación

### Backend Team

#### get_portfolio_risk_metrics
- [ ] Mover campos de `risk_metrics` al nivel raíz
- [ ] Renombrar `total_value` a `total_exposure`
- [ ] Implementar cálculo de `risk_score` (0-100)
- [ ] Implementar cálculo de `max_drawdown` (%)
- [ ] Implementar cálculo de `var_95` (USD)
- [ ] Implementar `leverage_ratio` (default 1.0)
- [ ] Implementar `margin_utilization` (default 0.0)
- [ ] Mantener campos existentes (concentration_risk, etc.)
- [ ] Agregar tests unitarios
- [ ] Validar que todos los campos son números válidos
- [ ] Documentar fórmulas de cálculo

#### get_exposure
- [ ] Convertir `exposure_by_pair` objeto a `exposures` array
- [ ] Calcular `percentage` para cada asset
- [ ] Ordenar array por `value` descendente
- [ ] Mantener `total_exposure` y `timestamp`
- [ ] Agregar tests unitarios
- [ ] Validar que porcentajes suman ~100%

#### Documentación
- [ ] Crear documento de handoff
- [ ] Incluir ejemplos de respuestas
- [ ] Documentar casos edge (portfolio vacío, etc.)
- [ ] Incluir guía de testing

### Flutter Team (Después de Backend)
- [ ] Verificar que widget recibe datos correctos
- [ ] Actualizar tests si es necesario
- [ ] Verificar UI muestra métricas correctamente
- [ ] Testing end-to-end

---

## 📞 Contacto y Soporte

### Equipo de Backend
- **Slack**: #backend-dev
- **Email**: backend-team@company.com
- **Jira**: Crear ticket en proyecto BACKEND

### Equipo de Flutter
- **Slack**: #flutter-dev
- **Email**: flutter-team@company.com
- **Contacto**: Disponible para aclaraciones

### Reunión de Kick-off
Sugerimos una reunión de 30 minutos para:
- Revisar especificaciones
- Aclarar dudas sobre cálculos
- Acordar timeline
- Definir proceso de handoff

---

## 📚 Referencias

### Documentación Relacionada
- [Widget de Risk Analysis](../../lib/widgets/risk_analysis_widget.dart)
- [Análisis del Problema](../../RISK_ANALYSIS_WIDGET_ISSUE_ANALYSIS.md)
- [MCP Service](../../lib/services/mcp_service.dart)

### Recursos Externos
- [Value at Risk (VaR) - Investopedia](https://www.investopedia.com/terms/v/var.asp)
- [Maximum Drawdown - Investopedia](https://www.investopedia.com/terms/m/maximum-drawdown-mdd.asp)
- [Portfolio Risk Metrics](https://www.investopedia.com/terms/r/riskmeasures.asp)

---

## 🎯 Entregables Esperados

### Del Backend Team

1. **Código Actualizado**:
   - Herramientas MCP modificadas
   - Tests unitarios
   - Validaciones

2. **Documento de Handoff**:
   - Estructura de respuestas actualizada
   - Ejemplos de uso
   - Casos edge documentados
   - Guía de testing

3. **Deployment**:
   - Herramientas desplegadas en servidor
   - Confirmación de que están funcionando
   - Logs de prueba

### Timeline Sugerido

- **Día 1-2**: Desarrollo de cambios
- **Día 3**: Testing y validación
- **Día 4**: Documentación y handoff
- **Día 5**: Integración con Flutter y testing end-to-end

---

## ✅ Criterios de Aceptación

### Funcionales
- ✅ Ambas herramientas devuelven estructura correcta
- ✅ Todos los campos requeridos están presentes
- ✅ Cálculos son precisos y consistentes
- ✅ Manejo correcto de casos edge (portfolio vacío, etc.)

### No Funcionales
- ✅ Tiempo de respuesta < 500ms
- ✅ No hay errores en logs
- ✅ Código está documentado
- ✅ Tests tienen >80% cobertura

### Integración
- ✅ Widget de Flutter muestra datos correctamente
- ✅ No hay errores de parsing
- ✅ UI es responsive y clara
- ✅ Datos se actualizan en tiempo real

---

**¿Preguntas? ¿Necesitan más información?**

Estamos disponibles en Slack (#flutter-dev) para cualquier aclaración.

¡Gracias por su colaboración! 🚀

---

**Última Actualización**: 24 de Enero, 2026  
**Versión**: 1.0  
**Estado**: 📋 Pendiente de Desarrollo
