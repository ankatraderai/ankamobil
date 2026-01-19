#!/bin/bash

echo "🔥 Google Auth Setup Helper"
echo "============================"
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

echo -e "${RED}🚨 PROBLEMA IDENTIFICADO:${NC}"
echo -e "   Tu google-services.json SOLO tiene Web Client ID"
echo -e "   FALTA el Android Client ID (client_type: 1)"
echo -e "   Esto causa el error ApiException: 10"
echo ""

echo -e "${BLUE}📋 INFORMACIÓN NECESARIA:${NC}"
echo -e "   Proyecto Firebase: ${CYAN}kuri-crypto${NC}"
echo -e "   Package Name: ${CYAN}com.wankar.kuricrypto${NC}"
echo -e "   SHA-1 Fingerprint: ${CYAN}$SHA1${NC}"
echo ""

echo -e "${GREEN}✅ PASOS PARA SOLUCIONAR:${NC}"
echo ""

echo -e "${YELLOW}1. Ve a Firebase Console:${NC}"
echo -e "   ${CYAN}https://console.firebase.google.com/project/kuri-crypto${NC}"
echo ""

echo -e "${YELLOW}2. Configura la App Android:${NC}"
echo -e "   • Ve a Project Settings (⚙️)"
echo -e "   • En 'Your apps', selecciona la app Android"
echo -e "   • En 'SHA certificate fingerprints', agrega:"
echo -e "     ${CYAN}$SHA1${NC}"
echo -e "   • Guarda los cambios"
echo ""

echo -e "${YELLOW}3. Habilita Google Sign-In:${NC}"
echo -e "   • Ve a Authentication > Sign-in method"
echo -e "   • Habilita 'Google' como proveedor"
echo -e "   • Asegúrate de que esté configurado para Android"
echo ""

echo -e "${YELLOW}4. Verifica en Google Cloud Console:${NC}"
echo -e "   ${CYAN}https://console.cloud.google.com/apis/credentials?project=kuri-crypto${NC}"
echo -e "   • Deberías ver un 'Android client' para com.wankar.kuricrypto"
echo -e "   • Y un 'Web client' (que ya tienes)"
echo ""

echo -e "${YELLOW}5. Descarga nuevo google-services.json:${NC}"
echo -e "   • Regresa a Firebase Console"
echo -e "   • Project Settings > Your apps > Android app"
echo -e "   • Descarga el nuevo google-services.json"
echo -e "   • REEMPLAZA android/app/google-services.json"
echo ""

echo -e "${YELLOW}6. Verifica el nuevo archivo:${NC}"
echo -e "   • Debe tener DOS oauth_client entries:"
echo -e "     - client_type: 1 (Android) - ${RED}FALTABA ESTO${NC}"
echo -e "     - client_type: 3 (Web) - Ya lo tienes"
echo ""

echo -e "${YELLOW}7. Limpia y reconstruye:${NC}"
echo -e "   ${CYAN}flutter clean && flutter pub get && flutter run${NC}"
echo ""

echo -e "${GREEN}🔍 VERIFICACIÓN:${NC}"
echo -e "   Después de seguir estos pasos, ejecuta:"
echo -e "   ${CYAN}./scripts/check_google_config.sh${NC}"
echo ""

echo -e "${RED}⚠️ IMPORTANTE:${NC}"
echo -e "   El error ApiException: 10 se debe a que Firebase no reconoce"
echo -e "   tu app Android porque faltan:"
echo -e "   1. Android Client ID en google-services.json"
echo -e "   2. SHA-1 fingerprint en Firebase Console"
echo ""
echo -e "   Ambos son NECESARIOS para Google Sign-In en Android."