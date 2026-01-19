#!/bin/bash

echo "📱 Agregar Nueva App Android a Firebase"
echo "======================================"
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

echo -e "${BLUE}📋 INFORMACIÓN PARA FIREBASE:${NC}"
echo -e "   Proyecto: ${CYAN}kuri-crypto${NC}"
echo -e "   Nuevo Package: ${CYAN}com.wankar.kuricrypto${NC}"
echo -e "   SHA-1: ${CYAN}$SHA1${NC}"
echo ""

echo -e "${GREEN}✅ PASOS EN FIREBASE CONSOLE:${NC}"
echo ""

echo -e "${YELLOW}1. Ve a Firebase Console:${NC}"
echo -e "   ${CYAN}https://console.firebase.google.com/project/kuri-crypto${NC}"
echo ""

echo -e "${YELLOW}2. Agregar Nueva App Android:${NC}"
echo -e "   • Click en 'Add app' o el ícono Android"
echo -e "   • Package name: ${CYAN}com.wankar.kuricrypto${NC}"
echo -e "   • App nickname: ${CYAN}Kuri Crypto${NC}"
echo -e "   • SHA-1: ${CYAN}$SHA1${NC}"
echo -e "   • Click 'Register app'"
echo ""

echo -e "${YELLOW}3. Descargar google-services.json:${NC}"
echo -e "   • Descarga el archivo generado"
echo -e "   • REEMPLAZA android/app/google-services.json"
echo ""

echo -e "${YELLOW}4. Habilitar Google Sign-In:${NC}"
echo -e "   • Ve a Authentication > Sign-in method"
echo -e "   • Habilita 'Google' si no está habilitado"
echo -e "   • Asegúrate de que reconozca la nueva app Android"
echo ""

echo -e "${YELLOW}5. Verificar en Google Cloud Console:${NC}"
echo -e "   ${CYAN}https://console.cloud.google.com/apis/credentials?project=kuri-crypto${NC}"
echo -e "   • Deberías ver un nuevo 'Android client' para com.wankar.kuricrypto"
echo ""

echo -e "${GREEN}🔍 VERIFICACIÓN:${NC}"
echo -e "   Después de completar estos pasos:"
echo -e "   ${CYAN}./scripts/validate_new_config.sh${NC}"
echo ""

echo -e "${RED}⚠️ IMPORTANTE:${NC}"
echo -e "   El nuevo google-services.json debe tener:"
echo -e "   • package_name: com.wankar.kuricrypto"
echo -e "   • Android Client ID (client_type: 1)"
echo -e "   • Web Client ID (client_type: 3)"