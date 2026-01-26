# 🔍 Risk Analysis Widget - Estado y Solución

**Fecha**: 24 de Enero, 2026  
**Estado**: ⚠️ **REQUIERE DESARROLLO DEL BACKEND**  
**Componente**: `lib/widgets/risk_analysis_widget.dart`

---

## 📋 Resumen Ejecutivo

El widget de **Risk Analysis** está implementado en Flutter pero **no puede mostrar datos reales** porque:

1. ✅ Las herramientas MCP existen en el backend
2. ❌ La estructura de datos NO coincide con lo esperado
3. ❌ Faltan campos importantes (risk_score, max_drawdown, var_95, etc.)

**Solución**: El backend necesita actualizar 2 herramientas MCP.

---

## 🔍 Análisis del Problema

### Widget de Flutter

**Ubicación**: `lib/widgets/risk_analysis_widget.dart`

**Herramientas MCP que usa**:
1. `get_portfolio_risk_metrics` - Métricas de riesgo del portfolio
2. `get_exposure` - Exposición por asset

**Estado**: ✅ Implementado correctamente en Flutter

### Backend

**Estado de las herramientas**:
- ✅ `get_portfolio_risk_metrics` - Existe pero estructura incorrecta
- ✅ `get_exposure` - Existe pero formato incorrecto

---

## ❌ Problemas Identificados

### Problema 1: get_portfolio_risk_metrics

**Lo que devuelve el backend**:
```json
{
  "risk_metrics": {
    "risk_level": "high",
    "total_value": 270699.61,
    "concentration_risk": 0.9999,
    ...
  }
}
```

**Lo que espera Flutter**:
```dart
riskState['risk_level']           // ❌ Está en risk_metrics.risk_level
riskState['risk_score']           // ❌ NO EXISTE
riskState['total_exposure']       // ❌ NO EXISTE (hay total_value)
riskState['max_drawdown']         // ❌ NO EXISTE
riskState['var_95']               // ❌ NO EXISTE
riskState['leverage_ratio']       // ❌ NO EXISTE
riskState['margin_utilization']   // ❌ NO EXISTE
```

**Campos faltantes**:
- `risk_score` (0-100) - Score general de riesgo
- `max_drawdown` (%) - Mayor caída desde pico
- `var_95` (USD) - Value at Risk al 95%
- `leverage_ratio` (x) - Ratio de apalancamiento
- `margin_utilization` (%) - Porcentaje de margen usado

### Problema 2: get_exposure

**Lo que devuelve el backend**:
```json
{
  "exposure_by_pair": {
    "BTC": 7.19e-06,
    "SHIB": 270693.96,
    "USDT": 5.65
  }
}
```

**Lo que espera Flutter**:
```dart
exposureData['exposures']  // Array de objetos
[
  {
    "asset": "SHIB",
    "value": 270693.96,
    "percentage": 99.99
  },
  ...
]
```

**Problemas**:
- Formato objeto en lugar de array
- Faltan porcentajes
- No está ordenado por valor

---

## ✅ Solución

### Opción Recomendada: Actualizar Backend

**Razón**: Es mejor que el backend devuelva datos completos y bien estructurados.

**Documentos creados para el backend**:

1. **Documento Completo** (con fórmulas y ejemplos):
   📄 `docs/backend-requests/risk-analysis/RISK_ANALYSIS_MCP_TOOLS_REQUEST.md`

2. **Resumen Ejecutivo** (versión corta):
   📄 `docs/backend-requests/risk-analysis/RESUMEN_EJECUTIVO.md`

3. **Análisis Detallado**:
   📄 `RISK_ANALYSIS_WIDGET_ISSUE_ANALYSIS.md`

---

## 📊 Estructura Esperada

### get_portfolio_risk_metrics (Actualizada)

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

### get_exposure (Actualizada)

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
      "value": 7.19e-06,
      "percentage": 0.000003
    }
  ],
  "total_exposure": 270699.61,
  "timestamp": "2026-01-24T17:30:00Z",
  "success": true
}
```

---

## ⏱️ Estimación de Tiempo

| Tarea | Tiempo |
|-------|--------|
| Actualizar get_portfolio_risk_metrics | 7.5 horas |
| Actualizar get_exposure | 1.75 horas |
| Documentación y handoff | 45 min |
| **TOTAL** | **~10 horas** |

---

## 📋 Próximos Pasos

### 1. Enviar Solicitud al Backend

**Documentos a enviar**:
- ✅ `docs/backend-requests/risk-analysis/RESUMEN_EJECUTIVO.md` (versión corta)
- ✅ `docs/backend-requests/risk-analysis/RISK_ANALYSIS_MCP_TOOLS_REQUEST.md` (versión completa)

**Canal**: Slack #backend-dev

**Mensaje sugerido**:
```
Hola equipo de backend! 👋

Necesitamos actualizar 2 herramientas MCP para el widget de Risk Analysis.

📄 Resumen ejecutivo: docs/backend-requests/risk-analysis/RESUMEN_EJECUTIVO.md
📄 Especificación completa: docs/backend-requests/risk-analysis/RISK_ANALYSIS_MCP_TOOLS_REQUEST.md

⏱️ Estimación: ~10 horas
🎯 Prioridad: Media

Las herramientas ya existen, solo necesitan ajustes en la estructura de respuesta y algunos campos adicionales.

¿Podemos agendar una reunión de 30 min para revisar los detalles?

Gracias! 🚀
```

### 2. Reunión de Kick-off (Opcional)

**Duración**: 30 minutos

**Agenda**:
- Revisar especificaciones
- Aclarar dudas sobre cálculos
- Acordar timeline
- Definir proceso de handoff

### 3. Desarrollo del Backend

**Timeline sugerido**:
- Día 1-2: Desarrollo
- Día 3: Testing
- Día 4: Documentación
- Día 5: Integración con Flutter

### 4. Testing en Flutter

Una vez que el backend esté listo:
- [ ] Verificar que widget recibe datos correctos
- [ ] Verificar que UI muestra métricas correctamente
- [ ] Testing end-to-end
- [ ] Actualizar documentación

---

## 🧪 Cómo Verificar el Problema

### Test Actual (Muestra el problema)

```bash
# Test 1: get_portfolio_risk_metrics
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
  }' | python3 -m json.tool

# Verás que faltan campos: risk_score, max_drawdown, var_95, etc.
```

```bash
# Test 2: get_exposure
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
  }' | python3 -m json.tool

# Verás que devuelve objeto en lugar de array
```

### Test Después de la Actualización

Después de que el backend actualice las herramientas, los mismos comandos deberían devolver la estructura correcta.

---

## 📚 Documentación Relacionada

### Documentos Creados
1. ✅ `RISK_ANALYSIS_WIDGET_ISSUE_ANALYSIS.md` - Análisis detallado del problema
2. ✅ `docs/backend-requests/risk-analysis/RISK_ANALYSIS_MCP_TOOLS_REQUEST.md` - Especificación completa
3. ✅ `docs/backend-requests/risk-analysis/RESUMEN_EJECUTIVO.md` - Resumen ejecutivo
4. ✅ `RISK_ANALYSIS_WIDGET_STATUS.md` - Este documento

### Código Relacionado
- `lib/widgets/risk_analysis_widget.dart` - Widget de Flutter
- `lib/screens/portfolio_overview_screen.dart` - Pantalla que usa el widget
- `lib/services/mcp_service.dart` - Servicio MCP

---

## 📞 Contacto

### Para Preguntas sobre Flutter
- **Slack**: #flutter-dev
- **Email**: flutter-team@company.com

### Para Preguntas sobre Backend
- **Slack**: #backend-dev
- **Email**: backend-team@company.com

---

## ✅ Checklist

### Flutter Team (Completado)
- [x] Analizar el widget
- [x] Identificar el problema
- [x] Documentar estructura esperada
- [x] Crear especificación para backend
- [x] Crear resumen ejecutivo
- [x] Preparar mensaje para backend team

### Backend Team (Pendiente)
- [ ] Revisar especificación
- [ ] Aclarar dudas (reunión opcional)
- [ ] Actualizar get_portfolio_risk_metrics
- [ ] Actualizar get_exposure
- [ ] Crear tests unitarios
- [ ] Documentar cambios
- [ ] Desplegar a servidor
- [ ] Crear documento de handoff

### Flutter Team (Después de Backend)
- [ ] Verificar integración
- [ ] Testing end-to-end
- [ ] Actualizar documentación
- [ ] Marcar como completado

---

## 🎯 Criterios de Éxito

### Funcionales
- ✅ Widget muestra nivel de riesgo (low/medium/high)
- ✅ Widget muestra risk score (0-100)
- ✅ Widget muestra todas las métricas de riesgo
- ✅ Widget muestra exposición por asset
- ✅ Porcentajes de exposición suman ~100%
- ✅ No hay errores en consola

### No Funcionales
- ✅ Tiempo de respuesta < 500ms
- ✅ UI es responsive
- ✅ Datos se actualizan correctamente
- ✅ Manejo correcto de errores

---

**Estado Actual**: ⚠️ Esperando desarrollo del backend  
**Próximo Paso**: Enviar solicitud al backend team  
**Última Actualización**: 24 de Enero, 2026
