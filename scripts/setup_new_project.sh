#!/bin/bash

echo "🔥 Configurar Nuevo Proyecto Firebase: kuricrypto-19c8e"
echo "===================================================="
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Obtener SHA-1
SHA1=$(keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android 2>/dev/null | grep "SHA1:" | sed 's/.*SHA1: //')

echo -e "${BLUE}📋 INFORMACIÓN DEL NUEVO PROYECTO:${NC}"
echo -e "   Proyecto: ${CYAN}kuricrypto-19c8e${NC}"
echo -e "   Package: ${CYAN}com.wankar.kuricrypto${NC}"
echo -e "   SHA-1: ${CYAN}$SHA1${NC}"
echo ""

echo -e "${RED}❌ PROBLEMA ACTUAL:${NC}"
echo -e "   El google-services.json NO tiene configuración OAuth"
echo -e "   oauth_client está vacío: []"
echo ""

echo -e "${GREEN}✅ PASOS PARA SOLUCIONAR:${NC}"
echo ""

echo -e "${YELLOW}1. Ve a Firebase Console del NUEVO proyecto:${NC}"
echo -e "   ${CYAN}https://console.firebase.google.com/project/kuricrypto-19c8e${NC}"
echo ""

echo -e "${YELLOW}2. Habilitar Authentication:${NC}"
echo -e "   • Ve a Authentication en el menú lateral"
echo -e "   • Click 'Get started' si es la primera vez"
echo -e "   • Ve a 'Sign-in method'"
echo -e "   • Habilita 'Google' como proveedor"
echo ""

echo -e "${YELLOW}3. Configurar la App Android:${NC}"
echo -e "   • Ve a Project Settings (⚙️)"
echo -e "   • En 'Your apps', selecciona la app Android"
echo -e "   • En 'SHA certificate fingerprints', agrega:"
echo -e "     ${CYAN}$SHA1${NC}"
echo -e "   • Guarda los cambios"
echo ""

echo -e "${YELLOW}4. Descargar NUEVO google-services.json:${NC}"
echo -e "   • Descarga el archivo actualizado"
echo -e "   • REEMPLAZA android/app/google-services.json"
echo -e "   • El nuevo archivo debe tener oauth_client con datos"
echo ""

echo -e "${YELLOW}5. Verificar en Google Cloud Console:${NC}"
echo -e "   ${CYAN}https://console.cloud.google.com/apis/credentials?project=kuricrypto-19c8e${NC}"
echo -e "   • Deberías ver un 'Android client' para com.wankar.kuricrypto"
echo ""

echo -e "${GREEN}🔍 VERIFICACIÓN:${NC}"
echo -e "   Después de completar estos pasos:"
echo -e "   ${CYAN}./scripts/validate_new_config.sh${NC}"
echo ""

echo -e "${RED}⚠️ IMPORTANTE:${NC}"
echo -e "   También necesitarás actualizar firebase_options.dart"
echo -e "   con los datos del nuevo proyecto kuricrypto-19c8e"