# 📁 Backend Requests - Índice General

**Propósito**: Organizar todas las solicitudes y documentación para el equipo de backend

---

## 📂 Estructura de Carpetas

```
docs/backend-requests/
├── README.md                                    ← Este archivo (índice general)
│
├── portfolio/                                   ← Solicitudes de Portfolio
│   ├── MCP_TOOLS_READY.md                      ✅ Completado
│   └── MCP_TOOLS_IMPLEMENTATION_COMPLETE.md    ✅ Completado
│
├── risk-analysis/                               ← Solicitudes de Risk Analysis
│   ├── README.md                               ✅ Completado
│   ├── RESUMEN_EJECUTIVO.md                    ✅ Enviado al backend
│   ├── RISK_ANALYSIS_MCP_TOOLS_REQUEST.md      ✅ Enviado al backend
│   ├── INTEGRATION_COMPLETE.md                 ✅ Integración completa
│   ├── response/
│   │   └── RISK_ANALYSIS_TOOLS_READY.md        ✅ Handoff del backend
│   ├── RISK_ANALYSIS_WIDGET_STATUS.md          📊 Referencia interna
│   └── RISK_ANALYSIS_WIDGET_ISSUE_ANALYSIS.md  📊 Referencia interna
│
├── websocket/                                   ← Solicitudes de WebSocket
│   └── ...                                     ✅ Completado
│
├── MISSING_MCP_TOOLS_SPECIFICATION.md          ✅ Completado (Portfolio)
├── MARKET_PRICES_WEBSOCKET_SPEC.md             ✅ Completado (WebSocket)
└── BACKEND_NEXT_STEPS.md                       📋 Próximos pasos generales
```

---

## 📋 Solicitudes por Estado

### ✅ Completadas

#### 1. Portfolio MCP Tools
**Carpeta**: `portfolio/`  
**Estado**: ✅ Implementado y Desplegado  
**Herramientas**:
- `get_portfolio_history` - Historial de portfolio
- `get_rebalance_recommendations` - Recomendaciones de rebalanceo

**Documentos**:
- `MCP_TOOLS_READY.md` - Handoff del backend
- `MCP_TOOLS_IMPLEMENTATION_COMPLETE.md` - Documentación de implementación

**Testing**: ✅ Todos los tests pasaron

#### 2. WebSocket Market Prices
**Carpeta**: `websocket/`  
**Estado**: ✅ Implementado y Funcionando  
**Features**:
- Conexión WebSocket en tiempo real
- Suscripción a precios de mercado
- Manejo de múltiples mensajes JSON

**Documentos**:
- `MARKET_PRICES_WEBSOCKET_SPEC.md` - Especificación
- Varios documentos de debugging y fixes

**Testing**: ✅ Funcionando en producción

#### 3. Risk Analysis Widget
**Carpeta**: `risk-analysis/`  
**Estado**: ✅ Implementado y Funcionando  
**Prioridad**: Media  
**Tiempo**: ~10 horas

**Herramientas actualizadas**:
- `get_portfolio_risk_metrics` - Reestructurada con nuevos campos
- `get_exposure` - Convertida a array con porcentajes

**Documentos**:
- `RESUMEN_EJECUTIVO.md` - Solicitud enviada
- `RISK_ANALYSIS_MCP_TOOLS_REQUEST.md` - Especificación completa
- `response/RISK_ANALYSIS_TOOLS_READY.md` - Handoff del backend
- `INTEGRATION_COMPLETE.md` - Documentación de integración

**Testing**: ✅ Todos los tests pasaron

---

### 📋 Pendientes de Envío

Ninguna solicitud pendiente actualmente.

---

## 🚀 Cómo Usar Este Repositorio

### Para Flutter Team

1. **Crear nueva solicitud**:
   ```bash
   # Crear carpeta para la solicitud
   mkdir docs/backend-requests/nombre-feature
   
   # Crear documentos
   - README.md (índice de la carpeta)
   - RESUMEN_EJECUTIVO.md (para backend)
   - ESPECIFICACION_COMPLETA.md (para backend)
   - ANALISIS_INTERNO.md (referencia interna)
   ```

2. **Enviar solicitud**:
   - Revisar documentos en la carpeta
   - Seguir instrucciones del README.md de la carpeta
   - Enviar por Slack, email o Jira

3. **Hacer seguimiento**:
   - Actualizar estado en este README
   - Mover a "Completadas" cuando termine

### Para Backend Team

1. **Recibir solicitud**:
   - Revisar RESUMEN_EJECUTIVO.md primero
   - Leer ESPECIFICACION_COMPLETA.md para detalles
   - Hacer preguntas si es necesario

2. **Durante desarrollo**:
   - Seguir especificaciones
   - Usar ejemplos y test cases
   - Documentar cambios

3. **Al completar**:
   - Crear documento de handoff
   - Confirmar deployment
   - Notificar a Flutter team

---

## 📊 Resumen de Solicitudes

| # | Feature | Estado | Prioridad | Tiempo | Carpeta |
|---|---------|--------|-----------|--------|---------|
| 1 | Portfolio MCP Tools | ✅ Completado | Alta | 6h | `portfolio/` |
| 2 | WebSocket Market Prices | ✅ Completado | Alta | 4h | `websocket/` |
| 3 | Risk Analysis Widget | ✅ Completado | Media | 10h | `risk-analysis/` |

**Total completado**: 3/3 (100%)  
**Total pendiente**: 0/3 (0%)

---

## 📞 Canales de Comunicación

### Slack
- **#backend-dev** - Solicitudes y preguntas al backend
- **#flutter-dev** - Discusiones del equipo Flutter
- **#integration** - Coordinación entre equipos

### Email
- **backend-team@company.com** - Solicitudes formales
- **flutter-team@company.com** - Consultas a Flutter team

### Jira
- **Proyecto BACKEND** - Tickets de backend
- **Proyecto FLUTTER** - Tickets de Flutter
- **Etiquetas**: `mcp-tools`, `integration`, `risk-analysis`, `portfolio`

---

## 🎯 Próximos Pasos

### Inmediato
1. [ ] Enviar solicitud de Risk Analysis al backend
2. [ ] Agendar reunión de kick-off (opcional)
3. [ ] Esperar confirmación del backend

### Corto Plazo (Esta Semana)
1. [ ] Backend desarrolla Risk Analysis tools
2. [ ] Testing de integración
3. [ ] Documentación de handoff

### Mediano Plazo (Próximas Semanas)
1. [ ] Identificar nuevas features que necesiten backend
2. [ ] Crear documentación para nuevas solicitudes
3. [ ] Mantener este índice actualizado

---

## 📚 Plantillas

### Plantilla para Nueva Solicitud

Cuando crees una nueva solicitud, usa esta estructura:

```
docs/backend-requests/nombre-feature/
├── README.md                      ← Índice y guía de envío
├── RESUMEN_EJECUTIVO.md          ← Para backend (1 página)
├── ESPECIFICACION_COMPLETA.md    ← Para backend (detallada)
├── ANALISIS_INTERNO.md           ← Referencia interna
└── EJEMPLOS/                     ← Ejemplos de código/respuestas
```

**Contenido mínimo**:
- Problema/necesidad
- Solución propuesta
- Estructura de datos esperada
- Ejemplos de respuestas
- Test cases
- Estimación de tiempo
- Criterios de aceptación

---

## 🔄 Historial de Cambios

| Fecha | Cambio | Autor |
|-------|--------|-------|
| 2026-01-24 | Creación del índice general | Flutter Team |
| 2026-01-24 | Agregada solicitud de Risk Analysis | Flutter Team |
| 2026-01-24 | Marcadas como completadas: Portfolio y WebSocket | Flutter Team |

---

## ✅ Checklist de Mantenimiento

### Mensual
- [ ] Revisar estado de solicitudes pendientes
- [ ] Actualizar estadísticas
- [ ] Archivar solicitudes completadas antiguas
- [ ] Limpiar documentos obsoletos

### Por Solicitud
- [ ] Crear carpeta con estructura correcta
- [ ] Incluir todos los documentos necesarios
- [ ] Actualizar este índice
- [ ] Notificar al backend team
- [ ] Hacer seguimiento
- [ ] Actualizar estado al completar

---

**Última actualización**: 24 de Enero, 2026  
**Mantenido por**: Flutter Team  
**Versión**: 1.0
