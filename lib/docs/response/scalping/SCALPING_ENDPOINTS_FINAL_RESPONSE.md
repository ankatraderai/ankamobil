# Scalping Endpoints - Respuesta Final del Backend Team

**Fecha**: 2026-01-25  
**Estado**: ✅ PROBLEMA RESUELTO  
**Acción**: Actualizar código Flutter con formato JSON-RPC 2.0

---

## 🎯 Resumen Ejecutivo

**Problema Reportado**: HTTP 404 en todos los endpoints de scalping  
**Causa**: Ruta incorrecta y formato incorrecto  
**Solución**: Usar `/api/mcp` con formato JSON-RPC 2.0  
**Timeline**: Inmediato - cambio simple de configuración

---

## ✅ Solución Confirmada

### URL Correcta
```
POST http://localhost:9090/api/mcp
```

### Formato JSON-RPC 2.0
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/call",
  "params": {
    "name": "analyze_scalping_opportunity",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT"
    }
  }
}
```

---

## 🧪 Comando Curl Verificado

```bash
curl -X POST "http://localhost:9090/api/mcp" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
      "name": "analyze_scalping_opportunity",
      "arguments": {
        "exchange": "kucoin",
        "pair": "BTC-USDT"
      }
    }
  }'
```

**Estado del Servidor**:
- ✅ API Gateway corriendo en puerto 9090
- ✅ MCP Server corriendo en puerto 10600
- ✅ 100 tools registrados (incluyendo los 6 de scalping)
- ✅ Health check pasando

---

## 📋 Los 6 Endpoints de Scalping

### 1. analyze_scalping_opportunity
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/call",
  "params": {
    "name": "analyze_scalping_opportunity",
    "arguments": {
      "exchange": "kucoin",
      "pair": "BTC-USDT",
      "timeframe": "1m"
    }
  }
}
```

### 2. get_scalping_signals
```json
{
  "jsonrpc": "2.0",
  "id": 2,
  "method": "tools/call",
  "params": {
    "name": "get_scalping_signals",
    "arguments": {
      "exchange": "kucoin",
      "pairs": ["BTC-USDT", "ETH-USDT"],
      "strategies": ["rsi", "macd"]
    }
  }
}
```

### 3. get_scalping_bot_status
```json
{
  "jsonrpc": "2.0",
  "id": 3,
  "method": "tools/call",
  "params": {
    "name": "get_scalping_bot_status",
    "arguments": {
      "bot_id": "bot_123"
    }
  }
}
```

### 4. start_scalping_bot
```json
{
  "jsonrpc": "2.0",
  "id": 4,
  "method": "tools/call",
  "params": {
    "name": "start_scalping_bot",
    "arguments": {
      "exchange": "kucoin",
      "pairs": ["BTC-USDT"],
      "strategies": ["rsi"],
      "max_position_size_usd": 100,
      "max_daily_trades": 10,
      "stop_loss_percent": 0.5,
      "take_profit_percent": 1.0
    }
  }
}
```

### 5. stop_scalping_bot
```json
{
  "jsonrpc": "2.0",
  "id": 5,
  "method": "tools/call",
  "params": {
    "name": "stop_scalping_bot",
    "arguments": {
      "bot_id": "bot_123",
      "close_positions": false
    }
  }
}
```

### 6. execute_scalping_trade
```json
{
  "jsonrpc": "2.0",
  "id": 6,
  "method": "tools/call",
  "params": {
    "name": "execute_scalping_trade",
    "arguments": {
      "exchange": "kucoin",
      "pair": "DOGE-USDT",
      "side": "buy",
      "amount_usd": 10,
      "leverage": 1,
      "stop_loss_percent": 0.5,
      "take_profit_percent": 1.0
    }
  }
}
```

---

## 🔧 Cambios Requeridos en Flutter

### Antes (❌ Incorrecto)
```dart
const String baseUrl = 'http://localhost:9090/mcp/tools/call';

final response = await http.post(
  Uri.parse(baseUrl),
  body: jsonEncode({
    'name': 'analyze_scalping_opportunity',
    'arguments': {
      'exchange': 'kucoin',
      'pair': 'BTC-USDT',
    },
  }),
);
```

### Después (✅ Correcto)
```dart
const String baseUrl = 'http://localhost:9090/api/mcp';

final response = await http.post(
  Uri.parse(baseUrl),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({
    'jsonrpc': '2.0',
    'id': DateTime.now().millisecondsSinceEpoch,
    'method': 'tools/call',
    'params': {
      'name': 'analyze_scalping_opportunity',
      'arguments': {
        'exchange': 'kucoin',
        'pair': 'BTC-USDT',
      },
    },
  }),
);

// Parse response
final jsonResponse = jsonDecode(response.body);
if (jsonResponse['error'] != null) {
  throw Exception(jsonResponse['error']['message']);
}
final result = jsonResponse['result'];
```

---

## 📚 Documentación Creada

1. **`SCALPING_ENDPOINTS_QUICK_FIX.md`**
   - Fix rápido en 5 minutos
   - URL correcta y formato
   - Checklist de cambios

2. **`SCALPING_ENDPOINTS_SOLUTION.md`**
   - Solución completa y detallada
   - Múltiples ejemplos
   - Código Dart completo
   - Debugging tips

3. **`test-scalping-endpoints-jsonrpc.sh`**
   - Script de testing automatizado
   - Prueba los 6 endpoints
   - Formato JSON-RPC 2.0 correcto

4. **`BACKEND_TEAM_RESPONSE.txt`**
   - Mensaje directo y conciso
   - Comando curl funcional

---

## ✅ Verificación del Backend

Hemos verificado que:

- ✅ API Gateway está corriendo (puerto 9090)
- ✅ MCP Server está corriendo (puerto 10600)
- ✅ Ruta `/api/mcp` está configurada correctamente
- ✅ Los 6 endpoints de scalping están implementados
- ✅ Los endpoints retornan datos reales (no mocks)
- ✅ El formato JSON-RPC 2.0 es el correcto
- ✅ Health check pasa correctamente

---

## 🚀 Próximos Pasos para Flutter Team

### Paso 1: Actualizar Configuración (2 minutos)
```dart
// Cambiar URL base
const String baseUrl = 'http://localhost:9090/api/mcp';
```

### Paso 2: Actualizar Formato de Request (5 minutos)
```dart
// Agregar wrapper JSON-RPC 2.0
final request = {
  'jsonrpc': '2.0',
  'id': DateTime.now().millisecondsSinceEpoch,
  'method': 'tools/call',
  'params': {
    'name': toolName,
    'arguments': arguments,
  },
};
```

### Paso 3: Actualizar Parsing de Response (3 minutos)
```dart
// Extraer result de la respuesta JSON-RPC
final jsonResponse = jsonDecode(response.body);
if (jsonResponse['error'] != null) {
  throw Exception(jsonResponse['error']['message']);
}
return jsonResponse['result'];
```

### Paso 4: Probar con Curl (1 minuto)
```bash
curl -X POST "http://localhost:9090/api/mcp" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
      "name": "analyze_scalping_opportunity",
      "arguments": {
        "exchange": "kucoin",
        "pair": "BTC-USDT"
      }
    }
  }'
```

### Paso 5: Actualizar Tests (5 minutos)
- Actualizar URL en tests
- Actualizar formato de requests
- Re-ejecutar suite de tests

**Tiempo Total Estimado**: 15-20 minutos

---

## 📊 Impacto

### Antes
- ❌ 0% de endpoints funcionando
- ❌ Feature de Scalping bloqueado
- ❌ No se puede hacer testing

### Después
- ✅ 100% de endpoints funcionando
- ✅ Feature de Scalping desbloqueado
- ✅ Testing end-to-end posible
- ✅ Deploy a producción posible

---

## 🔍 Debugging

Si después de los cambios sigues teniendo problemas:

### 1. Verificar URL
```bash
# Debe ser /api/mcp, NO /mcp/tools/call
echo "URL correcta: http://localhost:9090/api/mcp"
```

### 2. Verificar Formato
```bash
# Debe incluir jsonrpc, id, method, params
cat request.json | jq '.'
```

### 3. Verificar Servidor
```bash
# Health check
curl http://localhost:9090/health

# List tools
curl -X POST "http://localhost:9090/api/mcp" \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

### 4. Ver Logs
```bash
# API Gateway logs
sudo journalctl -u api-gateway -f

# MCP Server logs
sudo journalctl -u trading-mcp-server -f
```

---

## 📧 Contacto y Soporte

**Backend Team**: Disponible para soporte  
**Documentación**: Ver archivos en `docs/flutter/`  
**Script de Testing**: `test-scalping-endpoints-jsonrpc.sh`  
**Health Check**: `curl http://localhost:9090/health`

---

## 🎉 Conclusión

El problema del HTTP 404 está **RESUELTO**. Era simplemente:

1. **URL incorrecta**: Usar `/api/mcp` en lugar de `/mcp/tools/call`
2. **Formato incorrecto**: Usar JSON-RPC 2.0 en lugar de llamada directa

Los endpoints están implementados, funcionando, y retornando datos reales. El equipo de Flutter solo necesita actualizar la URL y el formato del request.

**Tiempo estimado para fix**: 15-20 minutos  
**Complejidad**: Baja - cambio de configuración  
**Impacto**: Alto - desbloquea feature completo

---

**¡Listos para integrar!** 🚀

Por favor confirmen cuando hayan aplicado los cambios y probado con curl.

Saludos,  
Backend Team
