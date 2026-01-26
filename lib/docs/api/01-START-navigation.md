# 📍 Navegación Rápida - Trading MCP

**Todo lo que necesitas está aquí. Sistema de nomenclatura organizado.**

---

## 🚨 **EMPEZAR AQUÍ - OBLIGATORIO**

```bash
# 1. Verificar sistema
./verify-system.sh

# 2. Si hay problemas, leer:
cat 40-OPS-deployment-guide.md

# 3. Ver índice completo
cat 00-START-index.md
```

---

## 📚 **DOCUMENTOS POR NECESIDAD**

### 🔧 **Tengo Problemas Técnicos**
- **[40-OPS-deployment-guide.md](40-OPS-deployment-guide.md)** - Solución completa a todos los problemas
- **[verify-system.sh](verify-system.sh)** - Diagnóstico automático

### 👤 **Soy Nuevo en el Proyecto**
- **[00-START-readme.md](00-START-readme.md)** - Overview completo del proyecto
- **[00-START-index.md](00-START-index.md)** - Índice maestro de documentación
- **[10-GUIDE-quick-start.md](10-GUIDE-quick-start.md)** - Guía según tu rol
- **[20-ARCH-system-architecture.md](20-ARCH-system-architecture.md)** - Arquitectura completa del sistema

### 📱 **Desarrollo Flutter**
- **[31-API-flutter-integration.md](31-API-flutter-integration.md)** - Todo para Flutter
- **[30-API-endpoints-reference.md](30-API-endpoints-reference.md)** - Documentación completa de endpoints
- **[60-TEST-verification-report.md](60-TEST-verification-report.md)** - Datos reales verificados

### 🏗️ **Arquitectura y Diseño**
- **[20-ARCH-system-architecture.md](20-ARCH-system-architecture.md)** - Arquitectura completa con diagramas
- **[30-API-endpoints-reference.md](30-API-endpoints-reference.md)** - 96 herramientas MCP documentadas
- **[40-OPS-deployment-guide.md](40-OPS-deployment-guide.md)** - Componentes y deployment

### 🧪 **Testing y Validación**
- **[60-TEST-verification-report.md](60-TEST-verification-report.md)** - Reporte de verificación
- **[test-complete-mcp-tools.sh](test-complete-mcp-tools.sh)** - Test de 16 herramientas
- **[verify-system.sh](verify-system.sh)** - Verificación completa

---

## ⚡ **COMANDOS MÁS USADOS**

```bash
# Verificar todo
./verify-system.sh

# Test herramientas MCP
./test-complete-mcp-tools.sh

# Estado servicios
sudo systemctl status gocryptotrader.service trading-mcp-server.service

# Reiniciar sistema
sudo systemctl restart gocryptotrader.service
sleep 10
sudo systemctl restart trading-mcp-server.service

# Test rápido MCP
curl -X POST http://localhost:10600/mcp -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","method":"tools/list","id":1}' | jq '.result | length'
```

---

## 🎯 **POR TIPO DE USUARIO**

| Usuario | Documento Principal | Comando de Verificación |
|---------|-------------------|------------------------|
| **Backend** | [40-OPS-deployment-guide.md](40-OPS-deployment-guide.md) | `./verify-system.sh` |
| **Flutter** | [31-API-flutter-integration.md](31-API-flutter-integration.md) | `curl localhost:10600/mcp` |
| **DevOps** | [40-OPS-deployment-guide.md](40-OPS-deployment-guide.md) | `sudo systemctl status` |
| **QA** | [60-TEST-verification-report.md](60-TEST-verification-report.md) | `./test-complete-mcp-tools.sh` |
| **PM** | [00-START-readme.md](00-START-readme.md) | `./verify-system.sh` |
| **Arquitecto** | [20-ARCH-system-architecture.md](20-ARCH-system-architecture.md) | `cat 20-ARCH-system-architecture.md` |

---

## 🚫 **NO BUSQUES EN OTROS LUGARES**

**Todo lo esencial está en el directorio raíz con nomenclatura organizada.**

**Sistema de prefijos**:
- `00-09`: Inicio y overview
- `10-19`: Guías de usuario
- `20-29`: Arquitectura
- `30-39`: API y referencias
- `40-49`: Deployment y operaciones
- `60-69`: Testing y QA
- `70-79`: Seguridad
- `90-99`: Referencias y changelog

**Si no encuentras algo, consulta [00-START-index.md](00-START-index.md)**

---

**🎯 Objetivo**: Encontrar lo que necesitas en menos de 30 segundos  
**📋 Índice completo**: [00-START-index.md](00-START-index.md)