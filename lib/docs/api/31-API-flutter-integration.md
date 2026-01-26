# Flutter Integration Documentation - Trading MCP

**Last Updated**: 17 Enero 2025
**Version**: 5.0.0 - IMPLEMENTACIÓN COMPLETA Y VERIFICADA CON DATOS REALES
**Status**: ✅ **100% LISTO PARA DESARROLLO - VERIFICADO CON CUENTA REAL KUCOIN**

## 🚨 **ANTES DE EMPEZAR - DEPLOYMENT CRÍTICO**

**⚠️ PROBLEMA COMÚN**: Servicios no funcionan, datos simulados, múltiples instancias

**✅ SOLUCIÓN OBLIGATORIA**: 
1. **Leer**: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)
2. **Ejecutar**: `./verify-system.sh` (en directorio raíz)
3. **Verificar**: Servicios systemctl activos con datos reales

**🎯 RESULTADO**: Sistema funcionando con datos reales de KuCoin

---

## 🎯 Documentación Consolidada

| Document | Status | Purpose | Start Here? |
|----------|--------|---------|-------------|
| **[FLUTTER_INTEGRATION.md](FLUTTER_INTEGRATION.md)** | ✅ **PRINCIPAL** | **Guía completa de implementación con todos los MCP tools** | **✅ SÍ - EMPEZAR AQUÍ** |
| **[VERIFICATION_REPORT.md](VERIFICATION_REPORT.md)** | ✅ **NUEVO** | **Verificación completa con datos reales de KuCoin** | **🔍 PARA VALIDACIÓN** |
| **[../api/openapi.yaml](../api/openapi.yaml)** | ✅ Referencia | OpenAPI 3.0 spec para REST APIs | Para contratos API |
| **[test-new-mcp-tools.sh](../../test-new-mcp-tools.sh)** | ✅ Testing | Script de prueba de todos los MCP tools | Para validación |

---

## 🚀 RESUMEN EJECUTIVO

**¡IMPLEMENTACIÓN 100% COMPLETA Y VERIFICADA CON DATOS REALES!** Todas las funcionalidades solicitadas han sido implementadas como MCP tools y verificadas con cuenta real de KuCoin. El equipo Flutter puede comenzar desarrollo completo inmediatamente.

### ✅ Funcionalidades Implementadas y Verificadas
- **Advanced Stop-Loss & Trailing Stops** (5 MCP tools) ✅ VERIFICADO
- **Advanced Portfolio Analysis** (2 MCP tools) ✅ VERIFICADO
- **Advanced Notifications** (5 MCP tools) ✅ VERIFICADO
- **WebSocket Subscription Management** (4 MCP tools) ✅ VERIFICADO
- **Funding Rate Information** (ya disponible + alertas) ✅ VERIFICADO
- **Todas las funcionalidades básicas** (80+ MCP tools existentes) ✅ VERIFICADO

### 📊 Estado del Backend - VERIFICADO CON DATOS REALES
- **MCP Tools Totales**: 96 herramientas
- **Funcionalidades Listas**: 100%
- **Verificación Real**: Cuenta KuCoin con balance $0.0008588 USDT y posición DOGE
- **Bloqueos para Flutter**: Ninguno
- **Tiempo de Desarrollo**: Solo UI/UX (5-7 días)

---

## 🏗️ Arquitectura del Sistema

El backend proporciona una API unificada a través de MCP (Model Context Protocol):

### MCP Server (Puerto 10600) - PRINCIPAL PARA FLUTTER
**Protocolo**: JSON-RPC 2.0 para MCP tools + REST para AI Bot
**Estado**: ✅ **ACTIVO - Esto es lo que Flutter debe usar**

**Endpoints Principales**:
```
POST http://localhost:10600          # MCP JSON-RPC tools (90+ herramientas)
POST http://localhost:10600/api/v1/ai-bot/*  # AI Bot REST endpoints
ws://localhost:10600/ws              # WebSocket real-time
```

### Arquitectura Simplificada
```
┌─────────────────────────────────────┐
│           Flutter App               │
│     MCPService + Dio Client         │
└──────────────┬──────────────────────┘
               │
               ▼
┌──────────────────────────────────────┐
│         MCP Server (10600)           │
│                                      │
│  • 90+ MCP Tools (JSON-RPC)         │
│  • AI Bot Management (REST)         │
│  • WebSocket Real-time              │
│  • Advanced Trading Features        │
└──────────────────────────────────────┘
```

---

## 🛠️ Integración Flutter - Inicio Rápido

### Paso 1: Configurar MCPService
```dart
class MCPService {
  static const String baseUrl = 'http://localhost:10600';
  final Dio _dio = Dio();
  
  Future<Map<String, dynamic>> callTool(String toolName, Map<String, dynamic> params) async {
    final response = await _dio.post(baseUrl, data: {
      'jsonrpc': '2.0',
      'method': 'tools/call',
      'params': {
        'name': toolName,
        'arguments': params
      },
      'id': 1
    });
    
    return response.data['result'];
  }
}
```

### Paso 2: Ejemplos de Uso Inmediato

#### Crear Trailing Stop
```dart
final result = await mcpService.callTool('create_trailing_stop', {
  'exchange': 'kucoin',
  'pair': 'BTC-USDT',
  'trail_amount': 0.5,  // 0.5%
  'trail_type': 'percentage',
  'side': 'sell',
  'amount': 0.001
});
```

#### Obtener Métricas Avanzadas de Portfolio
```dart
final metrics = await mcpService.callTool('get_advanced_portfolio_metrics', {
  'exchange': 'kucoin',
  'period_days': 30,
  'include_rebalancing': true
});

print('Sharpe Ratio: ${metrics['sharpe_ratio']}');
print('Max Drawdown: ${metrics['max_drawdown_percent']}%');
```

#### Configurar Notificaciones Push
```dart
await mcpService.callTool('configure_notifications', {
  'fcm_server_key': 'your_fcm_key',
  'enabled': true
});

await mcpService.callTool('set_notification_preferences', {
  'user_id': 'user123',
  'device_tokens': ['token1', 'token2'],
  'trading_alerts': true,
  'price_alerts': true
});
```

#### Suscribirse a Datos en Tiempo Real
```dart
await mcpService.callTool('subscribe_market_data', {
  'action': 'subscribe',
  'channel': 'price',
  'symbol': 'BTC-USDT',
  'exchange': 'kucoin'
});
```

---

## 📚 MCP Tools Disponibles (90+)

### 🔄 Nuevos Tools Implementados (16 tools)

#### Advanced Stop-Loss & Trailing Stops
- `create_trailing_stop` - Crear trailing stops
- `modify_trailing_stop` - Modificar trailing stops
- `get_trailing_stop_status` - Estado de trailing stops
- `create_stop_loss_template` - Templates reutilizables
- `get_stop_loss_templates` - Obtener templates

#### Advanced Portfolio Analysis  
- `get_advanced_portfolio_metrics` - Sharpe ratio, VaR, drawdown
- `get_portfolio_risk_metrics` - Análisis de riesgo y concentración

#### Advanced Notifications
- `configure_notifications` - Configurar FCM/APNS
- `set_notification_preferences` - Preferencias de usuario
- `get_notification_preferences` - Obtener preferencias
- `test_notification` - Enviar notificación de prueba
- `create_funding_rate_alert` - Alertas de funding rate

#### WebSocket Management
- `subscribe_market_data` - Suscripciones dinámicas
- `get_active_subscriptions` - Ver suscripciones activas
- `manage_user_subscriptions` - Gestión por usuario
- `get_websocket_status` - Estado de conexiones

### 📊 Tools Existentes (80+ tools)
- **Market Data**: `get_ohlcv_data`, `get_ticker`, `get_orderbook`
- **Technical Indicators**: `calculate_rsi`, `calculate_macd`, `calculate_bollinger_bands`
- **Portfolio**: `get_balance`, `get_portfolio`, `get_positions`
- **Trading**: `submit_order`, `cancel_order`, `get_order_status`
- **AI Bot**: `start_ai_bot`, `stop_ai_bot`, `get_ai_bot_status`
- **Risk Management**: `calculate_position_size`, `assess_risk`
- **Y muchos más...**

---

## 🧪 Testing y Validación

### Script de Prueba Automático
```bash
# Ejecutar todas las pruebas de MCP tools
./test-new-mcp-tools.sh
```

### Pruebas Manuales
```bash
# Test básico de MCP
curl -X POST http://localhost:10600 \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "tools/list",
    "id": 1
  }'

# Test AI Bot
curl http://localhost:10600/api/v1/ai-bot/status

# Test WebSocket
wscat -c ws://localhost:10600/ws
```

---

## 🔐 Autenticación

### JWT Token Required
```dart
final dio = Dio();
dio.options.headers['Authorization'] = 'Bearer $token';
dio.options.headers['Content-Type'] = 'application/json';

// Obtener token del Auth Service
final authResponse = await dio.post(
  'http://localhost:10000/auth/login/phone',
  data: {
    'phone': '+593983606090',
    'password': 'password'
  }
);

final token = authResponse.data['token'];
```

---

## 📈 Plan de Desarrollo Flutter

### Semana 1: Core Integration (5-7 días)
1. **Setup MCPService** (1 día)
2. **Implementar servicios básicos** (2 días)
   - Market data
   - Portfolio management
   - AI Bot control
3. **UI básico** (2-3 días)
   - Dashboard
   - Trading screens
   - Bot control

### Semana 2: Advanced Features (3-5 días)
1. **Advanced trading** (2-3 días)
   - Trailing stops UI
   - Advanced portfolio metrics
2. **Notifications** (1-2 días)
   - Push notifications setup
   - Preferences UI

### Semana 3: Polish & Testing (2-3 días)
1. **Testing completo**
2. **UI/UX refinement**
3. **Performance optimization**

---

## 🎯 Resultado Final

### ✅ Para el Equipo Flutter
- **Funcionalidades Disponibles**: 100% (90+ MCP tools)
- **Bloqueos**: Ninguno
- **Documentación**: Completa y consolidada
- **Testing**: Scripts automáticos disponibles
- **Soporte**: Backend team disponible

### 🚀 Próximos Pasos Inmediatos
1. **Leer**: [IMPLEMENTATION_COMPLETE_SUMMARY.md](./IMPLEMENTATION_COMPLETE_SUMMARY.md)
2. **Probar**: Ejecutar `./test-new-mcp-tools.sh`
3. **Desarrollar**: Comenzar con MCPService
4. **Integrar**: Usar ejemplos de código proporcionados

**¡El equipo Flutter puede comenzar desarrollo completo AHORA!**

---

## 📞 Soporte

- **Documentación Principal**: [IMPLEMENTATION_COMPLETE_SUMMARY.md](./IMPLEMENTATION_COMPLETE_SUMMARY.md)
- **Testing**: `./test-new-mcp-tools.sh`
- **Backend Team**: Disponible para soporte inmediato
- **Estado del Sistema**: ✅ 100% Operativo

**Última Actualización**: 17 Enero 2025 - Implementación Completa y Verificada con Datos Reales

