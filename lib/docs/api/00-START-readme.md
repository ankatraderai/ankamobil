# 🚀 Trading MCP Server

**Estado**: ✅ **100% OPERATIVO** - 96 MCP Tools + Datos Reales KuCoin  
**Versión**: 5.0.0 | **Actualizado**: 17 Enero 2025

---

## 🚨 **INICIO RÁPIDO**

```bash
# 1. Verificar sistema (OBLIGATORIO)
./verify-system.sh

# 2. Si hay problemas
cat 40-OPS-deployment-guide.md

# 3. Ver índice completo
cat 00-START-index.md

# 4. Navegación rápida
cat 01-START-navigation.md
```

---

## 📊 **ESTADO ACTUAL**

- ✅ **96 MCP Tools**: Funcionando con datos reales
- ✅ **KuCoin Real**: Balance $0.0008588 USDT, 1 posición DOGE
- ✅ **Servicios**: systemctl activos y estables
- ✅ **Testing**: Automatizado y validado
- 🔄 **Flutter**: Backend listo, UI pendiente

---

## 🎯 **DOCUMENTOS ESENCIALES**

| Necesidad | Documento |
|-----------|-----------|
| 📋 **Índice completo** | [00-START-index.md](00-START-index.md) |
| 🗺️ **Navegación rápida** | [01-START-navigation.md](01-START-navigation.md) |
| 🚨 **Problemas técnicos** | [40-OPS-deployment-guide.md](40-OPS-deployment-guide.md) |
| 👤 **Soy nuevo** | [10-GUIDE-quick-start.md](10-GUIDE-quick-start.md) |
| 🏗️ **Arquitectura** | [20-ARCH-system-architecture.md](20-ARCH-system-architecture.md) |
| 📱 **Desarrollo Flutter** | [31-API-flutter-integration.md](31-API-flutter-integration.md) |
| 📡 **Endpoints y API** | [30-API-endpoints-reference.md](30-API-endpoints-reference.md) |
| 🧪 **Testing** | [60-TEST-verification-report.md](60-TEST-verification-report.md) |

---

## ⚡ **ENDPOINTS**

### 🔌 **Principales**
```
MCP Server:     http://localhost:10600/mcp      (96 herramientas)
REST API:       http://localhost:10600/api/v1   (Portfolio, Orders)
WebSocket:      ws://localhost:10600/ws         (Tiempo real)
Health Check:   http://localhost:10600/health   (Estado)
```

### 📊 **96 Herramientas MCP Disponibles**
- **16 Avanzadas (2025)**: Portfolio metrics, Trailing stops, Notifications, WebSocket
- **80 Básicas**: Market data, Technical analysis, Orders, Risk management

**📖 Documentación completa**: [30-API-endpoints-reference.md](30-API-endpoints-reference.md)

---

## 🔧 **COMANDOS CRÍTICOS**

```bash
# Verificación completa
./verify-system.sh

# Test herramientas MCP
./test-complete-mcp-tools.sh

# Estado servicios
sudo systemctl status gocryptotrader.service trading-mcp-server.service
```

---

**🎯 TODO LO QUE NECESITAS ESTÁ EN EL DIRECTORIO RAÍZ**  
**📋 Índice completo**: [00-START-index.md](00-START-index.md)  
**📍 Si te pierdes**: `cat 01-START-navigation.md`