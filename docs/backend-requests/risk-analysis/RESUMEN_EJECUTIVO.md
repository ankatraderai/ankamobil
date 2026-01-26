# 📋 Resumen Ejecutivo: Risk Analysis Widget

**Para**: Backend Team  
**De**: Flutter Team  
**Fecha**: 24 de Enero, 2026  
**Prioridad**: Media  
**Tiempo Estimado**: 10 horas

---

## 🎯 Problema

El widget de **Risk Analysis** en Flutter no puede mostrar datos reales porque las herramientas MCP actuales devuelven una estructura diferente a la esperada.

---

## 🔧 Solución Requerida

Actualizar 2 herramientas MCP existentes:

### 1. `get_portfolio_risk_metrics`

**Cambios**:
- ✅ Mover campos de `risk_metrics` al nivel raíz
- ✅ Renombrar `total_value` → `total_exposure`
- ❌ Agregar: `risk_score` (0-100)
- ❌ Agregar: `max_drawdown` (%)
- ❌ Agregar: `var_95` (Value at Risk)
- ❌ Agregar: `leverage_ratio` (default 1.0)
- ❌ Agregar: `margin_utilization` (default 0.0)

**Antes**:
```json
{
  "risk_metrics": {
    "risk_level": "high",
    "total_value": 270699.61,
    ...
  }
}
```

**Después**:
```json
{
  "risk_level": "high",
  "risk_score": 85.7,
  "total_exposure": 270699.61,
  "max_drawdown": 25.8,
  "var_95": 13534.98,
  "leverage_ratio": 1.0,
  "margin_utilization": 0.0,
  ...
}
```

### 2. `get_exposure`

**Cambios**:
- ✅ Convertir objeto → array
- ✅ Agregar porcentajes
- ✅ Ordenar por valor descendente

**Antes**:
```json
{
  "exposure_by_pair": {
    "BTC": 7.19e-06,
    "SHIB": 270693.96
  }
}
```

**Después**:
```json
{
  "exposures": [
    {
      "asset": "SHIB",
      "value": 270693.96,
      "percentage": 99.99
    },
    {
      "asset": "BTC",
      "value": 7.19e-06,
      "percentage": 0.000003
    }
  ]
}
```

---

## ⏱️ Estimación

| Tarea | Tiempo |
|-------|--------|
| get_portfolio_risk_metrics | 7.5 horas |
| get_exposure | 1.75 horas |
| Documentación | 45 min |
| **TOTAL** | **~10 horas** |

---

## 📄 Documentación Completa

Ver documento detallado con fórmulas, ejemplos y tests:
👉 [RISK_ANALYSIS_MCP_TOOLS_REQUEST.md](RISK_ANALYSIS_MCP_TOOLS_REQUEST.md)

---

## 📞 Contacto

**Slack**: #flutter-dev  
**Disponible para**: Aclaraciones, reunión de kick-off

---

## 🎯 Entregables

1. Herramientas MCP actualizadas
2. Tests unitarios
3. Documento de handoff
4. Deployment confirmado

---

**¿Preguntas?** Contáctanos en Slack 👋
