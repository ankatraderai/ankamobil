# 🚀 Inicio Rápido por Tipo de Usuario

**Fecha**: 17 Enero 2025  
**Objetivo**: Eliminar pérdida de tiempo según tu rol

---

## 👤 **¿QUÉ TIPO DE USUARIO ERES?**

Selecciona tu perfil para obtener instrucciones específicas:

- [🔧 **Desarrollador Backend**](#-desarrollador-backend) - Modificas código del servidor
- [📱 **Desarrollador Flutter**](#-desarrollador-flutter) - Integras con la app móvil  
- [🚀 **DevOps/Producción**](#-devopsproducción) - Despliegas y mantienes el sistema
- [🧪 **QA/Testing**](#-qatesting) - Pruebas y validación
- [👨‍💼 **Project Manager**](#-project-manager) - Supervisas el proyecto
- [🆘 **Usuario con Problemas**](#-usuario-con-problemas) - El sistema no funciona

---

## 🔧 **Desarrollador Backend**

### **Tu Objetivo**: Modificar código y probar cambios

#### ✅ **Verificación Inicial (2 minutos)**
```bash
# 1. Verificar que el sistema base funciona
./verify-system.sh

# 2. Si hay problemas, leer la guía completa
# docs/DEPLOYMENT_COMPLETE_GUIDE.md
```

#### 🔄 **Flujo de Desarrollo Diario**
```bash
# 1. Parar servicio de producción para desarrollo
sudo systemctl stop trading-mcp-server.service

# 2. Hacer cambios en el código
# ... editar archivos ...

# 3. Compilar
go build -o trading-mcp-server cmd/trading-mcp-server/main.go

# 4. Probar manualmente
./trading-mcp-server
# Ctrl+C para parar

# 5. Probar con script
./test-complete-mcp-tools.sh

# 6. Volver a producción
sudo systemctl start trading-mcp-server.service
```

#### 🚨 **Problemas Comunes**
- **"Connection refused"**: Verificar que GCT esté corriendo (`sudo systemctl status gocryptotrader.service`)
- **"Invalid credentials"**: Verificar `.env` tiene credenciales reales
- **"Port already in use"**: Matar procesos manuales (`pkill -f trading-mcp-server`)

---

## 📱 **Desarrollador Flutter**

### **Tu Objetivo**: Integrar con la app móvil

#### ✅ **Verificación Inicial (1 minuto)**
```bash
# Verificar que el backend esté listo
curl -s -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"tools/list","id":1}' | jq '.result | length'
# Debe retornar: 96
```

#### 📚 **Documentación Esencial**
1. **[README.md](flutter/README.md)** - Navegación principal
2. **[REAL_DATA_VERIFICATION.md](flutter/REAL_DATA_VERIFICATION.md)** - Verificación con datos reales
3. **[IMPLEMENTATION_COMPLETE_SUMMARY.md](flutter/IMPLEMENTATION_COMPLETE_SUMMARY.md)** - Detalles técnicos

#### 🔌 **Endpoint Principal**
```dart
// Configuración base
const String baseUrl = 'http://localhost:10600/mcp';

// Ejemplo de llamada
final response = await dio.post(baseUrl, data: {
  'jsonrpc': '2.0',
  'method': 'tools/call',
  'params': {
    'name': 'get_balance',
    'arguments': {'exchange': 'kucoin', 'currency': 'USDT'}
  },
  'id': 1
});
```

#### 🧪 **Testing Rápido**
```bash
# Test balance real (debe retornar datos de cuenta real)
curl -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"tools/call","params":{"name":"get_balance","arguments":{"exchange":"kucoin","currency":"USDT"}},"id":1}'
```

#### 🚨 **Si No Funciona**
1. Ejecutar `../verify-system.sh` desde directorio raíz
2. Si falla, leer `../docs/DEPLOYMENT_COMPLETE_GUIDE.md`
3. Contactar Backend Team

---

## 🚀 **DevOps/Producción**

### **Tu Objetivo**: Sistema estable en producción

#### ✅ **Setup Inicial Completo**
```bash
# 1. Leer guía completa
cat docs/DEPLOYMENT_COMPLETE_GUIDE.md

# 2. Configurar servicios systemctl
sudo systemctl enable gocryptotrader.service trading-mcp-server.service

# 3. Iniciar servicios
sudo systemctl start gocryptotrader.service
sleep 10
sudo systemctl start trading-mcp-server.service

# 4. Verificar
./verify-system.sh
```

#### 📊 **Monitoreo Continuo**
```bash
# Logs en tiempo real
sudo journalctl -u trading-mcp-server.service -f

# Estado de servicios
sudo systemctl status gocryptotrader.service trading-mcp-server.service

# Uso de recursos
ps aux | grep -E "(gocryptotrader|trading-mcp-server)"
```

#### 🔄 **Procedimientos de Mantenimiento**
```bash
# Reinicio completo
sudo systemctl restart gocryptotrader.service
sleep 10
sudo systemctl restart trading-mcp-server.service

# Backup de configuración
cp .env .env.backup.$(date +%Y%m%d_%H%M%S)

# Limpieza de logs
sudo journalctl --vacuum-time=7d
```

---

## 🧪 **QA/Testing**

### **Tu Objetivo**: Validar que todo funciona correctamente

#### ✅ **Suite de Testing Completa**
```bash
# 1. Verificación del sistema
./verify-system.sh

# 2. Test de las 16 herramientas MCP avanzadas
./test-complete-mcp-tools.sh
# Debe mostrar: 16/16 SUCCESS

# 3. Test con datos reales
curl -X POST http://localhost:10600/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"tools/call","params":{"name":"get_positions","arguments":{"exchange":"kucoin"}},"id":1}' | jq '.result.count'
# Debe retornar número de posiciones reales
```

#### 📋 **Checklist de Validación**
- [ ] ✅ Servicios systemctl activos
- [ ] ✅ 96 MCP tools disponibles
- [ ] ✅ Datos reales de KuCoin detectados
- [ ] ✅ 16/16 herramientas avanzadas funcionando
- [ ] ✅ No procesos manuales conflictivos
- [ ] ✅ Logs sin errores críticos

#### 🐛 **Reporte de Bugs**
```bash
# Información para reportar problemas
echo "Sistema: $(uname -a)"
echo "Servicios: $(sudo systemctl is-active gocryptotrader.service trading-mcp-server.service)"
echo "Puertos: $(sudo netstat -tlnp | grep -E '(9052|10600)')"
echo "Logs recientes:"
sudo journalctl -u trading-mcp-server.service --since "1 hour ago" --no-pager
```

---

## 👨‍💼 **Project Manager**

### **Tu Objetivo**: Entender el estado del proyecto

#### 📊 **Estado Actual del Proyecto**
- ✅ **Backend**: 100% completo (16/16 herramientas MCP)
- ✅ **Verificación**: Datos reales de KuCoin confirmados
- ✅ **Documentación**: Completa y actualizada
- ✅ **Testing**: Automatizado y funcionando
- 🔄 **Flutter**: Listo para desarrollo (0% - pendiente)

#### ⏱️ **Estimaciones de Tiempo**
- **Flutter Development**: 5-7 días (solo UI/UX)
- **Testing Integration**: 2-3 días
- **Production Deploy**: 1 día
- **Total**: ~10 días para app completa

#### 🎯 **Próximos Hitos**
1. **Flutter Team**: Comenzar integración inmediata
2. **Backend**: Soporte y mantenimiento
3. **QA**: Validación continua
4. **Deploy**: Cuando Flutter complete UI

#### 📈 **Métricas de Éxito**
```bash
# Comando para verificar estado general
./verify-system.sh | grep -E "(✅|❌)" | wc -l
# Número alto = sistema saludable
```

---

## 🆘 **Usuario con Problemas**

### **Tu Situación**: Algo no funciona y necesitas ayuda rápida

#### 🚨 **Diagnóstico Rápido (30 segundos)**
```bash
# Ejecutar diagnóstico automático
./verify-system.sh
```

#### 🔧 **Soluciones por Síntoma**

**❌ "Connection refused en puerto 10600"**
```bash
sudo systemctl start trading-mcp-server.service
sudo systemctl status trading-mcp-server.service
```

**❌ "No trade history available" (datos simulados)**
```bash
# Parar procesos manuales
pkill -f trading-mcp-server
# Usar servicio systemctl
sudo systemctl start trading-mcp-server.service
```

**❌ "Invalid credentials"**
```bash
# Verificar archivo .env
cat .env | grep KUCOIN_SANDBOX
# Debe mostrar: KUCOIN_SANDBOX=false
```

**❌ "Multiple instances running"**
```bash
# Reset completo
sudo systemctl stop trading-mcp-server.service gocryptotrader.service
pkill -f gocryptotrader
pkill -f trading-mcp-server
sudo systemctl start gocryptotrader.service
sleep 10
sudo systemctl start trading-mcp-server.service
```

#### 📖 **Si Nada Funciona**
1. **Leer**: `docs/DEPLOYMENT_COMPLETE_GUIDE.md` (guía completa)
2. **Ejecutar**: Procedimiento de emergencia en la guía
3. **Contactar**: Backend Team con output de `./verify-system.sh`

---

## 🔗 **Enlaces Rápidos por Rol**

| Rol | Documentación Principal | Script de Verificación |
|-----|------------------------|------------------------|
| **Backend** | [DEPLOYMENT_COMPLETE_GUIDE.md](DEPLOYMENT_COMPLETE_GUIDE.md) | `./verify-system.sh` |
| **Flutter** | [flutter/README.md](flutter/README.md) | `curl localhost:10600/mcp` |
| **DevOps** | [DEPLOYMENT_COMPLETE_GUIDE.md](DEPLOYMENT_COMPLETE_GUIDE.md) | `sudo systemctl status` |
| **QA** | [test-complete-mcp-tools.sh](../test-complete-mcp-tools.sh) | `./test-complete-mcp-tools.sh` |
| **PM** | Este archivo | `./verify-system.sh` |

---

**🎯 OBJETIVO**: Que cada usuario pueda ser productivo en menos de 5 minutos  
**📞 SOPORTE**: Backend Team para problemas técnicos  
**📚 FUENTE DE VERDAD**: `docs/DEPLOYMENT_COMPLETE_GUIDE.md`