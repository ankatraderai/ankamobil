# 🚀 Guía Completa de Deployment - Fuente Única de Verdad

**Fecha**: 17 Enero 2025  
**Versión**: 1.0.0  
**Estado**: ✅ **FUENTE ÚNICA DE VERDAD PARA DEPLOYMENT**

---

## ⚠️ **PROBLEMA CRÍTICO IDENTIFICADO**

**El problema más común que causa pérdida de tiempo:**
- ❌ Múltiples instancias corriendo (manual + systemctl)
- ❌ Servicios usando configuraciones diferentes
- ❌ Credenciales no cargadas correctamente
- ❌ Puertos conflictivos
- ❌ Datos simulados vs datos reales

**Esta guía resuelve TODOS estos problemas de forma definitiva.**

---

## 🎯 **ARQUITECTURA DEL SISTEMA**

### **Servicios Requeridos**
```
┌─────────────────────────────────────────────────────────────┐
│                    SISTEMA COMPLETO                         │
├─────────────────────────────────────────────────────────────┤
│  1. GoCryptoTrader (GCT)           │ Puerto: 9052           │
│     - Core trading engine           │ Servicio: systemctl    │
│     - Conexión con exchanges        │ Estado: REQUERIDO      │
├─────────────────────────────────────┼────────────────────────┤
│  2. Trading MCP Server              │ Puerto: 10600          │
│     - 96 MCP tools                  │ Servicio: systemctl    │
│     - API REST + WebSocket          │ Estado: REQUERIDO      │
├─────────────────────────────────────┼────────────────────────┤
│  3. Auth Service (opcional)         │ Puerto: 10000          │
│     - JWT authentication            │ Servicio: manual       │
│     - User management               │ Estado: OPCIONAL       │
└─────────────────────────────────────┴────────────────────────┘
```

---

## 📋 **CHECKLIST PRE-DEPLOYMENT**

### ✅ **1. Verificar Dependencias**
```bash
# Verificar Go instalado
go version
# Debe mostrar: go version go1.21+ linux/amd64

# Verificar Git
git --version

# Verificar systemctl disponible
systemctl --version
```

### ✅ **2. Verificar Estructura de Directorios**
```bash
# Directorio principal del proyecto
cd /home/wsi/developer/project/rantipay/services/trading-mcp

# Verificar archivos críticos
ls -la | grep -E "(\.env|gocryptotrader|trading-mcp-server)"
# Debe mostrar:
# - .env (archivo de configuración)
# - gocryptotrader/ (directorio)
# - trading-mcp-server (binario compilado)
```

### ✅ **3. Verificar Credenciales**
```bash
# Verificar archivo .env existe y tiene credenciales
cat .env | grep -E "(KUCOIN_API_KEY|KUCOIN_SANDBOX)"
# Debe mostrar credenciales reales y KUCOIN_SANDBOX=false
```

---

## 🔧 **INSTALACIÓN PASO A PASO**

### **PASO 1: Preparar el Entorno**

#### 1.1 Clonar y Posicionarse
```bash
cd /home/wsi/developer/project/rantipay/services/
git clone <repository-url> trading-mcp
cd trading-mcp
```

#### 1.2 Configurar Variables de Entorno
```bash
# Copiar archivo de ejemplo
cp .env.example .env

# Editar con credenciales reales
nano .env
```

**Configuración Crítica en .env:**
```bash
# CRÍTICO: Usar credenciales reales
KUCOIN_API_KEY=tu_api_key_real
KUCOIN_API_SECRET=tu_api_secret_real
KUCOIN_API_PASSPHRASE=tu_passphrase_real
KUCOIN_SANDBOX=false  # IMPORTANTE: false para producción

# CRÍTICO: Configuración del servidor
SERVER_MODE=production
SERVER_PORT=10600
GCT_ADDRESS=localhost:9052
```

### **PASO 2: Compilar Binarios**

#### 2.1 Compilar Trading MCP Server
```bash
# Compilar el servidor principal
go build -o trading-mcp-server cmd/trading-mcp-server/main.go

# Verificar compilación exitosa
ls -la trading-mcp-server
# Debe mostrar archivo ejecutable
```

#### 2.2 Preparar GoCryptoTrader
```bash
# Si no existe, descargar GCT
if [ ! -d "gocryptotrader" ]; then
    git clone https://github.com/thrasher-corp/gocryptotrader.git
    cd gocryptotrader
    go build
    cd ..
fi
```

### **PASO 3: Configurar Servicios Systemctl**

#### 3.1 Crear Servicio GoCryptoTrader
```bash
sudo tee /etc/systemd/system/gocryptotrader.service > /dev/null <<EOF
[Unit]
Description=GoCryptoTrader with Authentication
After=network.target

[Service]
Type=simple
User=wsi
WorkingDirectory=/home/wsi/developer/project/rantipay/services/trading-mcp/gocryptotrader
ExecStart=/home/wsi/developer/project/rantipay/services/trading-mcp/gocryptotrader/gocryptotrader -config /home/wsi/.gocryptotrader/config.json
Restart=always
RestartSec=10
Environment=PATH=/usr/local/go/bin:/usr/bin:/bin
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF
```

#### 3.2 Crear Servicio Trading MCP Server
```bash
sudo tee /etc/systemd/system/trading-mcp-server.service > /dev/null <<EOF
[Unit]
Description=Trading MCP Server with AI
After=network.target gocryptotrader.service
Requires=gocryptotrader.service

[Service]
Type=simple
User=wsi
WorkingDirectory=/home/wsi/developer/project/rantipay/services/trading-mcp
ExecStart=/home/wsi/developer/project/rantipay/services/trading-mcp/trading-mcp-server
Restart=always
RestartSec=10
Environment=PATH=/usr/local/go/bin:/usr/bin:/bin
EnvironmentFile=/home/wsi/developer/project/rantipay/services/trading-mcp/.env
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF
```

#### 3.3 Habilitar y Recargar Servicios
```bash
# Recargar configuración systemd
sudo systemctl daemon-reload

# Habilitar servicios para inicio automático
sudo systemctl enable gocryptotrader.service
sudo systemctl enable trading-mcp-server.service
```

---

## 🚀 **PROCEDIMIENTOS DE OPERACIÓN**

### **INICIO COMPLETO DEL SISTEMA**

#### Opción A: Inicio Automático (RECOMENDADO)
```bash
# Iniciar todos los servicios en orden correcto
sudo systemctl start gocryptotrader.service
sleep 10  # Esperar que GCT inicie completamente
sudo systemctl start trading-mcp-server.service

# Verificar estado
sudo systemctl status gocryptotrader.service
sudo systemctl status trading-mcp-server.service
```

#### Opción B: Inicio Manual (SOLO PARA DESARROLLO)
```bash
# IMPORTANTE: Parar servicios systemctl primero
sudo systemctl stop trading-mcp-server.service
sudo systemctl stop gocryptotrader.service

# Iniciar manualmente (solo para debugging)
cd gocryptotrader
./gocryptotrader -config ~/.gocryptotrader/config.json &
cd ..
./trading-mcp-server
```

### **PARADA COMPLETA DEL SISTEMA**
```bash
# Parar todos los servicios
sudo systemctl stop trading-mcp-server.service
sudo systemctl stop gocryptotrader.service

# Verificar que no hay procesos residuales
ps aux | grep -E "(gocryptotrader|trading-mcp-server)"
# No debe mostrar procesos activos
```

### **REINICIO COMPLETO**
```bash
# Reiniciar servicios en orden
sudo systemctl restart gocryptotrader.service
sleep 10
sudo systemctl restart trading-mcp-server.service
```

---

## 🔍 **VERIFICACIÓN Y TROUBLESHOOTING**

### **Verificación de Estado**
```bash
# 1. Verificar servicios systemctl
sudo systemctl status gocryptotrader.service
sudo systemctl status trading-mcp-server.service

# 2. Verificar puertos ocupados
sudo netstat -tlnp | grep -E "(9052|10600)"
# Debe mostrar:
# tcp 127.0.0.1:9052 ... LISTEN <pid>/gocryptotrader
# tcp :::10600 ... LISTEN <pid>/trading-mcp-server

# 3. Verificar logs en tiempo real
sudo journalctl -u trading-mcp-server.service -f
sudo journalctl -u gocryptotrader.service -f
```

### **Verificación de Conectividad**
```bash
# 1. Test básico de GCT
curl -s http://localhost:9052/api/v1/config/exchanges | jq '.'

# 2. Test básico de MCP Server
curl -s -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' | jq '.result | length'
# Debe retornar: 96 (número de tools)

# 3. Test con datos reales de KuCoin
curl -s -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"get_balance","arguments":{"exchange":"kucoin","currency":"USDT"}}}' | jq '.result'
# Debe retornar balance real de la cuenta
```

### **Problemas Comunes y Soluciones**

#### ❌ **Problema: "Connection refused" en puerto 10600**
```bash
# Causa: Servicio no está corriendo
# Solución:
sudo systemctl start trading-mcp-server.service
sudo systemctl status trading-mcp-server.service
```

#### ❌ **Problema: "No trade history available" con datos simulados**
```bash
# Causa: Usando servidor manual sin credenciales reales
# Solución:
# 1. Parar proceso manual
pkill -f trading-mcp-server
# 2. Usar servicio systemctl
sudo systemctl start trading-mcp-server.service
```

#### ❌ **Problema: Múltiples instancias corriendo**
```bash
# Identificar procesos
ps aux | grep -E "(gocryptotrader|trading-mcp-server)"
# Matar procesos manuales
pkill -f gocryptotrader
pkill -f trading-mcp-server
# Usar solo systemctl
sudo systemctl start gocryptotrader.service
sudo systemctl start trading-mcp-server.service
```

#### ❌ **Problema: "Invalid credentials" en KuCoin**
```bash
# Verificar archivo .env
cat .env | grep KUCOIN
# Verificar que el servicio carga el .env
sudo systemctl show trading-mcp-server.service -p Environment
```

---

## 👥 **GUÍAS POR TIPO DE USUARIO**

### **🔧 DESARROLLADOR BACKEND**
```bash
# Desarrollo diario
sudo systemctl stop trading-mcp-server.service  # Parar producción
./trading-mcp-server  # Correr en modo desarrollo
# Hacer cambios, compilar, probar
go build -o trading-mcp-server cmd/trading-mcp-server/main.go
sudo systemctl start trading-mcp-server.service  # Volver a producción
```

### **📱 DESARROLLADOR FLUTTER**
```bash
# Solo necesitas verificar que los servicios estén corriendo
sudo systemctl status gocryptotrader.service trading-mcp-server.service
# Endpoint para Flutter: http://localhost:10600/mcp
curl -s http://localhost:10600/mcp -d '{"jsonrpc":"2.0","method":"tools/list","id":1}' | jq '.result | length'
```

### **🚀 DEVOPS/PRODUCCIÓN**
```bash
# Setup inicial completo
sudo systemctl enable gocryptotrader.service trading-mcp-server.service
sudo systemctl start gocryptotrader.service trading-mcp-server.service
# Monitoreo
sudo journalctl -u trading-mcp-server.service -f
```

### **🧪 QA/TESTING**
```bash
# Verificar sistema completo
./test-complete-mcp-tools.sh
# Debe mostrar: 16/16 tools working with real data
```

---

## 📊 **MONITOREO Y LOGS**

### **Logs en Tiempo Real**
```bash
# Logs del MCP Server
sudo journalctl -u trading-mcp-server.service -f --no-pager

# Logs de GoCryptoTrader
sudo journalctl -u gocryptotrader.service -f --no-pager

# Logs combinados
sudo journalctl -u gocryptotrader.service -u trading-mcp-server.service -f --no-pager
```

### **Métricas de Sistema**
```bash
# Uso de CPU y memoria
ps aux | grep -E "(gocryptotrader|trading-mcp-server)" | awk '{print $3, $4, $11}'

# Conexiones de red
sudo netstat -tlnp | grep -E "(9052|10600)"

# Espacio en disco (logs)
sudo journalctl --disk-usage
```

---

## ✅ **CHECKLIST DE VERIFICACIÓN FINAL**

### **Antes de Entregar a Flutter Team:**
- [ ] ✅ `sudo systemctl status gocryptotrader.service` → Active (running)
- [ ] ✅ `sudo systemctl status trading-mcp-server.service` → Active (running)
- [ ] ✅ `curl localhost:9052/api/v1/config/exchanges` → Respuesta JSON
- [ ] ✅ `curl -X POST localhost:10600/mcp -d '{"jsonrpc":"2.0","method":"tools/list","id":1}'` → 96 tools
- [ ] ✅ Test con datos reales: Balance KuCoin detectado
- [ ] ✅ `./test-complete-mcp-tools.sh` → 16/16 SUCCESS
- [ ] ✅ No procesos manuales corriendo: `ps aux | grep trading-mcp-server`
- [ ] ✅ Logs sin errores: `sudo journalctl -u trading-mcp-server.service --since "1 hour ago"`

### **Comando de Verificación Rápida:**
```bash
# Ejecutar este comando para verificación completa
echo "🔍 VERIFICACIÓN COMPLETA DEL SISTEMA"
echo "=================================="
echo "1. Servicios systemctl:"
sudo systemctl is-active gocryptotrader.service trading-mcp-server.service
echo "2. Puertos ocupados:"
sudo netstat -tlnp | grep -E "(9052|10600)" | awk '{print $4, $7}'
echo "3. Test MCP tools:"
curl -s -X POST localhost:10600/mcp -d '{"jsonrpc":"2.0","method":"tools/list","id":1}' | jq -r '.result | length'
echo "4. Test datos reales KuCoin:"
curl -s -X POST localhost:10600/mcp -d '{"jsonrpc":"2.0","method":"tools/call","params":{"name":"get_balance","arguments":{"exchange":"kucoin","currency":"USDT"}},"id":1}' | jq -r '.result.total // "ERROR"'
echo "✅ Si todo muestra valores correctos, el sistema está listo"
```

---

## 🚨 **PROCEDIMIENTO DE EMERGENCIA**

### **Si Todo Falla - Reset Completo:**
```bash
# 1. Parar todo
sudo systemctl stop trading-mcp-server.service gocryptotrader.service
pkill -f gocryptotrader
pkill -f trading-mcp-server

# 2. Limpiar logs
sudo journalctl --vacuum-time=1d

# 3. Recompilar
go build -o trading-mcp-server cmd/trading-mcp-server/main.go

# 4. Reiniciar servicios
sudo systemctl daemon-reload
sudo systemctl start gocryptotrader.service
sleep 10
sudo systemctl start trading-mcp-server.service

# 5. Verificar
sudo systemctl status gocryptotrader.service trading-mcp-server.service
```

---

**📞 CONTACTO DE SOPORTE**
- **Backend Team**: Para problemas con servicios y configuración
- **DevOps**: Para problemas con systemctl y deployment
- **Documentación**: Este archivo es la fuente única de verdad

**🔄 ÚLTIMA ACTUALIZACIÓN**: 17 Enero 2025  
**✅ ESTADO**: Verificado con datos reales de KuCoin  
**🎯 OBJETIVO**: Eliminar pérdida de tiempo en configuración