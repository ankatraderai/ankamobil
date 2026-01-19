# Authentication Middleware - Trading MCP

**Fecha**: 2026-01-16  
**Versión**: 1.0.0  
**Estado**: Production Ready

---

## Resumen

El middleware de autenticación unificado proporciona validación JWT para todos los servicios del Trading MCP:
- MCP Server (puerto 10600)
- API Gateway (puerto 9090)
- REST API v1 (puerto 8081)

## Arquitectura

```
┌─────────────────────────────────────────────────────────────────┐
│                    Flutter App / Cliente                         │
└──────────────────────┬──────────────────────────────────────────┘
                       │ Authorization: Bearer <JWT>
                       │ X-Tenant-ID: <tenant_id>
                       │ X-Company-ID: <company_id>
                       ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Auth Middleware                               │
│  • Valida JWT (Kong Gateway secret)                             │
│  • Extrae claims (user_id, tenant_id, level)                    │
│  • Verifica nivel de autorización                               │
│  • Permite bypass para rutas públicas                           │
└──────────────────────┬──────────────────────────────────────────┘
                       │
        ┌──────────────┼──────────────┐
        │              │              │
        ▼              ▼              ▼
┌───────────────┐ ┌──────────┐ ┌─────────────────┐
│ MCP Server    │ │ Gateway  │ │   REST API      │
│ Port: 10600   │ │ Port:9090│ │   Port: 8081    │
└───────────────┘ └──────────┘ └─────────────────┘
```

## Uso

### Configuración Básica

```go
import "github.com/rantipay/trading-mcp/internal/middleware"

// Crear configuración
config := &middleware.AuthConfig{
    JWTSecret:            os.Getenv("KONG_JWT_SECRET"),
    Enabled:              true,
    SkipPaths:            []string{"/health", "/metrics", "/ready"},
    RequireLevel:         0, // 0 = no verificar nivel
    AllowInternalGateway: true,
    InternalGatewayToken: "internal-gateway-token",
    Logger:               logger,
}

// Crear middleware
authMiddleware := middleware.NewAuthMiddleware(config)

// Usar en router Gin
router := gin.Default()
router.Use(authMiddleware.Handler())
```

### Autenticación Opcional

Para endpoints que funcionan con o sin autenticación:

```go
router.Use(authMiddleware.OptionalHandler())

router.GET("/api/data", func(c *gin.Context) {
    if middleware.IsAuthenticated(c) {
        userID, _ := middleware.GetUserIDFromContext(c)
        // Usuario autenticado
    } else {
        // Usuario anónimo
    }
})
```

### Requerir Nivel Específico

```go
// Nivel 3 requerido para trading real
router.POST("/api/orders", 
    authMiddleware.RequireLevel(3),
    handleCreateOrder,
)

// Nivel 4 requerido para admin
router.GET("/api/admin/users",
    authMiddleware.RequireLevel(4),
    handleListUsers,
)
```

### Requerir Feature Específico

```go
router.POST("/api/backtest",
    authMiddleware.RequireFeature("backtesting"),
    handleBacktest,
)
```

## Niveles de Usuario (Kong Gateway)

| Nivel | Nombre     | Descripción                    | Features                           |
|-------|------------|--------------------------------|------------------------------------|
| 1     | Basic      | Usuario básico                 | Market data, portfolio view        |
| 2     | Standard   | Usuario verificado             | Signals, backtesting               |
| 3     | Premium    | Usuario premium                | Real trading, AI analysis          |
| 4     | Enterprise | Administrador                  | Admin APIs, bulk operations        |

## JWT Claims

El middleware espera tokens JWT con la siguiente estructura:

```json
{
  "user_id": "uuid-del-usuario",
  "tenant_id": "uuid-del-tenant",
  "company_id": "uuid-de-la-empresa",
  "level": 3,
  "email": "user@example.com",
  "phone": "+593983606090",
  "exp": 1737043200,
  "iat": 1737039600
}
```

## Headers Soportados

### Request Headers

| Header          | Requerido | Descripción                              |
|-----------------|-----------|------------------------------------------|
| Authorization   | Sí*       | `Bearer <JWT_TOKEN>`                     |
| X-Tenant-ID     | No        | Override del tenant_id del JWT           |
| X-Company-ID    | No        | Override del company_id del JWT          |
| X-Internal-Gateway | No     | `true` para bypass interno               |
| X-Gateway-Token | No        | Token para validar gateway interno       |

*No requerido si la ruta está en `SkipPaths` o si `Enabled: false`

### Response Headers (en caso de error)

```http
HTTP/1.1 401 Unauthorized
Content-Type: application/json

{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "missing Authorization header"
  },
  "meta": {
    "timestamp": "2026-01-16T10:30:00Z"
  }
}
```

## Rutas Públicas (Sin Auth)

Por defecto, las siguientes rutas no requieren autenticación:

- `/health` - Health check
- `/metrics` - Prometheus metrics
- `/ready` - Readiness check
- `/info` - Service info

Configurar rutas adicionales:

```go
config := &middleware.AuthConfig{
    SkipPaths: []string{
        "/health",
        "/metrics",
        "/ready",
        "/info",
        "/api/v1/public/",  // Todas las rutas públicas
    },
}
```

## Bypass para Gateway Interno

El Gateway puede hacer bypass de autenticación para requests internos:

```go
// En el Gateway
req.Header.Set("X-Internal-Gateway", "true")
req.Header.Set("X-Gateway-Token", "internal-gateway-token")
```

Esto permite que el Gateway maneje la autenticación una vez y luego pase requests a servicios internos sin re-autenticar.

## Helpers de Contexto

```go
// Obtener user_id
userID, exists := middleware.GetUserIDFromContext(c)

// Obtener nivel
level, exists := middleware.GetUserLevelFromContext(c)

// Obtener tenant_id
tenantID, exists := middleware.GetTenantIDFromContext(c)

// Verificar si está autenticado
if middleware.IsAuthenticated(c) {
    // ...
}

// Verificar nivel mínimo
if middleware.HasMinimumLevel(c, 3) {
    // Usuario tiene nivel 3 o superior
}
```

## Integración con MCP Server

El MCP Server actualmente NO requiere autenticación por defecto para mantener compatibilidad con clientes existentes. Para habilitar:

```go
// En cmd/trading-mcp-server/main.go
authConfig := &middleware.AuthConfig{
    JWTSecret: os.Getenv("KONG_JWT_SECRET"),
    Enabled:   os.Getenv("ENABLE_MCP_AUTH") == "true",
    SkipPaths: []string{"/health", "/metrics"},
    Logger:    log,
}

authMiddleware := middleware.NewAuthMiddleware(authConfig)
router.Use(authMiddleware.Handler())
```

## Variables de Entorno

| Variable           | Descripción                          | Default                    |
|--------------------|--------------------------------------|----------------------------|
| KONG_JWT_SECRET    | Secret para validar JWT              | (requerido si auth enabled)|
| ENABLE_JWT_AUTH    | Habilitar auth en Gateway            | `true`                     |
| ENABLE_MCP_AUTH    | Habilitar auth en MCP Server         | `false`                    |

## Testing

```bash
# Ejecutar tests del middleware
go test -v ./internal/middleware/...

# Test con coverage
go test -cover ./internal/middleware/...
```

## Ejemplo Completo

```go
package main

import (
    "os"
    
    "github.com/gin-gonic/gin"
    "github.com/sirupsen/logrus"
    "github.com/rantipay/trading-mcp/internal/middleware"
)

func main() {
    logger := logrus.New()
    
    // Configurar auth middleware
    authConfig := &middleware.AuthConfig{
        JWTSecret:            os.Getenv("KONG_JWT_SECRET"),
        Enabled:              true,
        SkipPaths:            []string{"/health", "/metrics"},
        AllowInternalGateway: true,
        InternalGatewayToken: "internal-gateway-token",
        Logger:               logger,
    }
    
    authMiddleware := middleware.NewAuthMiddleware(authConfig)
    
    // Crear router
    router := gin.Default()
    
    // Rutas públicas (sin auth)
    router.GET("/health", handleHealth)
    router.GET("/metrics", handleMetrics)
    
    // Rutas protegidas
    protected := router.Group("/api/v1")
    protected.Use(authMiddleware.Handler())
    {
        // Nivel 1 - Básico
        protected.GET("/market/ticker", handleTicker)
        protected.GET("/portfolio", handlePortfolio)
        
        // Nivel 2 - Standard
        protected.POST("/backtest", 
            authMiddleware.RequireLevel(2),
            handleBacktest,
        )
        
        // Nivel 3 - Premium
        protected.POST("/orders",
            authMiddleware.RequireLevel(3),
            handleCreateOrder,
        )
        
        // Nivel 4 - Enterprise
        protected.GET("/admin/users",
            authMiddleware.RequireLevel(4),
            handleAdminUsers,
        )
    }
    
    router.Run(":8080")
}
```

## Migración desde Middleware Anterior

Si estás usando `KongJWTMiddleware` del paquete `internal/trading/middleware`:

```go
// Antes
import tradingMiddleware "github.com/rantipay/trading-mcp/internal/trading/middleware"
router.Use(tradingMiddleware.KongJWTMiddleware(secret, logger))

// Después
import "github.com/rantipay/trading-mcp/internal/middleware"
authMiddleware := middleware.NewAuthMiddleware(&middleware.AuthConfig{
    JWTSecret: secret,
    Enabled:   true,
    Logger:    logger,
})
router.Use(authMiddleware.Handler())
```

El nuevo middleware es compatible con el anterior pero ofrece más flexibilidad.

---

## OAuth / Autenticación con Redes Sociales

El middleware incluye soporte para autenticación OAuth con redes sociales.

### Proveedores Soportados

| Proveedor | ID       | Estado    |
|-----------|----------|-----------|
| Google    | `google` | ✅ Activo |
| TikTok    | `tiktok` | 🔜 Próximo|
| Apple     | `apple`  | 🔜 Próximo|

### Configuración OAuth

```go
import "github.com/rantipay/trading-mcp/internal/middleware"

// Configurar servicio OAuth
oauthConfig := &middleware.OAuthConfig{
    AuthServiceURL:     "http://localhost:10101", // Auth Service
    SupportedProviders: []middleware.OAuthProvider{
        middleware.OAuthProviderGoogle,
    },
    Logger: logger,
}

oauthService := middleware.NewOAuthService(oauthConfig)
oauthHandlers := middleware.NewOAuthHandlers(oauthService)

// Registrar rutas OAuth
oauthHandlers.RegisterOAuthRoutes(router.Group("/api/v1"))
```

### Endpoints OAuth

| Endpoint | Método | Descripción |
|----------|--------|-------------|
| `/api/v1/auth/oauth/:provider/authorize` | GET | Obtener URL de autorización |
| `/api/v1/auth/login/social` | POST | Login con código OAuth |
| `/api/v1/auth/register/social` | POST | Registro con código OAuth |
| `/api/v1/auth/providers` | GET | Lista de proveedores disponibles |

### Flujo OAuth para Flutter

```dart
// 1. Obtener URL de autorización
final response = await http.get(
  Uri.parse('http://192.168.1.6:10600/api/v1/auth/oauth/google/authorize'),
);
final data = json.decode(response.body);
final authUrl = data['authorization_url'];
final state = data['state'];

// 2. Abrir URL en navegador (usuario autoriza)
await launchUrl(Uri.parse(authUrl));

// 3. Capturar callback con código
// El callback redirige a tu app con ?code=XXX&state=YYY

// 4. Intercambiar código por token
final loginResponse = await http.post(
  Uri.parse('http://192.168.1.6:10600/api/v1/auth/login/social'),
  headers: {'Content-Type': 'application/json'},
  body: json.encode({
    'provider': 'google',
    'code': authCode,
    'state': state,
  }),
);

// 5. Guardar token JWT
final tokens = json.decode(loginResponse.body);
await secureStorage.write(key: 'access_token', value: tokens['access_token']);
```

### Registro con OAuth

```dart
final registerResponse = await http.post(
  Uri.parse('http://192.168.1.6:10600/api/v1/auth/register/social'),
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

### Respuesta de Autenticación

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
    "tenant_id": "uuid-del-tenant",
    "level": 1
  }
}
```

---

## Contacto

Para preguntas sobre autenticación:
- Backend Team: #trading-mcp-backend
- Auth Service: #auth-service

---

**Backend Team**  
*2026-01-16*
