# Respuesta: Autenticación para Scalping API

**Fecha**: 2026-01-16  
**De**: Backend Team  
**Para**: Flutter Team

---

## 🔑 Resumen de Autenticación

El sistema usa **JWT Bearer Token** obtenido del **Auth Service** (puerto 10100/10101).

### Arquitectura de Autenticación

```
┌─────────────────────────────────────────────────────────────────┐
│                    Flutter App                                   │
└──────────────────────┬──────────────────────────────────────────┘
                       │
        ┌──────────────┼──────────────┐
        │              │              │
        ▼              ▼              ▼
┌───────────────┐ ┌──────────┐ ┌─────────────────┐
│ Auth Service  │ │ Gateway  │ │   MCP Server    │
│ Port: 10100   │ │ Port:9090│ │   Port: 10600   │
│               │ │          │ │                 │
│ • Login       │ │ • Routing│ │ • NO AUTH REQ   │
│ • Register    │ │ • Auth   │ │ • Trading Tools │
│ • JWT Tokens  │ │ • Proxy  │ │ • AI Bot        │
└───────────────┘ └──────────┘ └─────────────────┘
```

---

## ✅ SOLUCIÓN INMEDIATA: Usar MCP Server Directamente

**El MCP Server (puerto 10600) NO requiere autenticación** para la mayoría de endpoints.

### Endpoints SIN autenticación (usar estos):

```dart
// Base URL para MCP Server
static const String mcpBaseUrl = 'http://192.168.1.6:10600';

// Endpoints disponibles SIN auth:
GET  /health                           // Health check
GET  /api/v1/ai-bot/status            // Bot status
GET  /api/v1/ai-bot/config            // Bot config
GET  /api/v1/ai-bot/positions         // Positions
POST /api/v1/ai-bot/start             // Start bot
POST /api/v1/ai-bot/stop              // Stop bot
POST /api/v1/ai-bot/comprehensive-analysis  // AI Analysis
POST /                                 // MCP Tools (JSON-RPC)
```

### Ejemplo Flutter - Sin Auth:

```dart
class TradingService {
  static const String baseUrl = 'http://192.168.1.6:10600';
  
  // Get bot status - NO AUTH REQUIRED
  Future<Map<String, dynamic>> getBotStatus() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/ai-bot/status'),
      headers: {'Content-Type': 'application/json'},
    );
    return json.decode(response.body);
  }
  
  // Get metrics via MCP tool - NO AUTH REQUIRED
  Future<Map<String, dynamic>> getMetrics() async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'jsonrpc': '2.0',
        'method': 'tools/call',
        'params': {
          'name': 'get_balance',
          'arguments': {'exchange': 'kucoin'}
        },
        'id': 1
      }),
    );
    return json.decode(response.body);
  }
}
```

---

## 🔐 Autenticación Completa (Si se requiere)

### 1. Tipo de Autenticación
- **JWT Bearer Token**
- Obtenido del Auth Service

### 2. Obtención del Token

**Opción A: Login con Teléfono**
```http
POST http://192.168.1.6:10100/api/v1/auth/login/phone
Content-Type: application/json

{
  "phone_number": "+593983606090"
}
```

**Response:**
```json
{
  "verification_id": "ver_abc123",
  "message": "OTP sent to phone"
}
```

**Verificar OTP:**
```http
POST http://192.168.1.6:10100/api/v1/auth/login/phone/verify
Content-Type: application/json

{
  "verification_id": "ver_abc123",
  "otp_code": "123456"
}
```

**Response con Token:**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "refresh_token": "eyJhbGciOiJIUzI1NiIs...",
  "expires_in": 900,
  "token_type": "Bearer"
}
```

**Opción B: Google OAuth**
```http
GET http://192.168.1.6:10100/api/v1/auth/oauth/google/authorize
```

**Response:**
```json
{
  "authorization_url": "https://accounts.google.com/o/oauth2/v2/auth?client_id=...",
  "state": "state_abc123",
  "provider": "google"
}
```

**Flujo OAuth Completo:**

1. **Obtener URL de autorización:**
```dart
final response = await http.get(
  Uri.parse('http://192.168.1.6:10100/api/v1/auth/oauth/google/authorize'),
);
final data = json.decode(response.body);
final authUrl = data['authorization_url'];
final state = data['state'];
```

2. **Abrir URL en navegador (usuario autoriza en Google)**
```dart
await launchUrl(Uri.parse(authUrl));
```

3. **Capturar callback con código** (deep link o redirect)
```
http://localhost:10101/api/v1/auth/callback/google?code=AUTH_CODE&state=STATE
```

4. **Intercambiar código por token:**
```dart
final loginResponse = await http.post(
  Uri.parse('http://192.168.1.6:10100/api/v1/auth/login/social'),
  headers: {'Content-Type': 'application/json'},
  body: json.encode({
    'provider': 'google',
    'code': authCode,
    'state': state,
  }),
);
```

**Response con Token:**
```json
{
  "success": true,
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "refresh_token": "eyJhbGciOiJIUzI1NiIs...",
  "expires_in": 900,
  "token_type": "Bearer",
  "user": {
    "id": "uuid-del-usuario",
    "email": "user@gmail.com",
    "name": "Usuario Google",
    "picture": "https://...",
    "provider": "google",
    "level": 1
  }
}
```

**Registro con Google OAuth:**
```dart
final registerResponse = await http.post(
  Uri.parse('http://192.168.1.6:10100/api/v1/auth/register/social'),
  headers: {'Content-Type': 'application/json'},
  body: json.encode({
    'provider': 'google',
    'code': authCode,
    'state': state,
    'accept_terms': true,
    'accept_privacy': true,
    'marketing_consent': false,
  }),
);
```

### 3. Uso del Token

```http
GET http://192.168.1.6:9090/api/scalping/api/v1/scalping/status
Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
Content-Type: application/json
```

### 4. Refresh Token

```http
POST http://192.168.1.6:10100/api/v1/auth/refresh
Content-Type: application/json

{
  "refresh_token": "eyJhbGciOiJIUzI1NiIs..."
}
```

---

## 📋 Mapeo de Endpoints: Gateway vs MCP

| Funcionalidad | Gateway (9090) - Requiere Auth | MCP (10600) - Sin Auth |
|---------------|-------------------------------|------------------------|
| Bot Status | `/api/scalping/.../status` ❌ | `/api/v1/ai-bot/status` ✅ |
| Bot Metrics | `/api/scalping/.../metrics` ❌ | MCP tool: `get_balance` ✅ |
| Health | `/api/scalping/.../health` ❌ | `/health` ✅ |
| Start Bot | `/api/scalping/.../start` ❌ | `/api/v1/ai-bot/start` ✅ |
| Stop Bot | `/api/scalping/.../stop` ❌ | `/api/v1/ai-bot/stop` ✅ |
| Market Data | N/A | MCP tool: `get_ticker` ✅ |
| AI Analysis | N/A | `/api/v1/ai-bot/comprehensive-analysis` ✅ |

---

## 🚀 Recomendación

**Para desarrollo inmediato, usar MCP Server (puerto 10600) directamente.**

El Gateway (9090) está configurado para otros servicios de RantiPay. El MCP Server tiene todos los endpoints de trading sin requerir autenticación.

### Actualizar ApiConfig en Flutter:

```dart
class ApiConfig {
  // USAR ESTO - Sin autenticación requerida
  static const String mcpBaseUrl = 'http://192.168.1.6:10600';
  
  // Endpoints principales
  static String get healthUrl => '$mcpBaseUrl/health';
  static String get botStatusUrl => '$mcpBaseUrl/api/v1/ai-bot/status';
  static String get botConfigUrl => '$mcpBaseUrl/api/v1/ai-bot/config';
  static String get botStartUrl => '$mcpBaseUrl/api/v1/ai-bot/start';
  static String get botStopUrl => '$mcpBaseUrl/api/v1/ai-bot/stop';
  static String get analysisUrl => '$mcpBaseUrl/api/v1/ai-bot/comprehensive-analysis';
  static String get mcpToolsUrl => mcpBaseUrl; // Para JSON-RPC
}
```

---

## ✅ Verificación Rápida

```bash
# Verificar que MCP Server responde (sin auth)
curl http://192.168.1.6:10600/health

# Verificar bot status (sin auth)
curl http://192.168.1.6:10600/api/v1/ai-bot/status

# Verificar MCP tools (sin auth)
curl -X POST http://192.168.1.6:10600 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"tools/call","params":{"name":"get_ticker","arguments":{"exchange":"kucoin","pair":"BTC-USDT"}},"id":1}'
```

---

## 📞 Contacto

Si necesitan autenticación completa para el Gateway, podemos:
1. Configurar rutas de auth en Kong
2. Proporcionar credenciales de prueba
3. Documentar el flujo completo

Por ahora, **usar MCP Server directamente** es la solución más rápida.

---

## 📚 Documentación Adicional

Para más detalles sobre el middleware de autenticación:
- Ver [AUTH_MIDDLEWARE.md](../AUTH_MIDDLEWARE.md) - Documentación completa del middleware

---

**Backend Team**  
*2026-01-16*
