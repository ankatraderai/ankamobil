#!/bin/bash

echo "🔍 Validating New google-services.json"
echo "======================================"
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

CONFIG_FILE="android/app/google-services.json"

if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}❌ google-services.json not found at $CONFIG_FILE${NC}"
    exit 1
fi

echo -e "${BLUE}Checking configuration...${NC}"
echo ""

# Verificar client_type 1 (Android)
ANDROID_CLIENTS=$(grep -c '"client_type": 1' "$CONFIG_FILE" 2>/dev/null || echo "0")
ANDROID_CLIENTS=${ANDROID_CLIENTS//[^0-9]/}
ANDROID_CLIENTS=${ANDROID_CLIENTS:-0}

# Verificar client_type 3 (Web)
WEB_CLIENTS=$(grep -c '"client_type": 3' "$CONFIG_FILE" 2>/dev/null || echo "0")
WEB_CLIENTS=${WEB_CLIENTS//[^0-9]/}
WEB_CLIENTS=${WEB_CLIENTS:-0}

# Verificar package name
PACKAGE_OK=$(grep -c '"package_name": "com.wankar.kuricrypto"' "$CONFIG_FILE" 2>/dev/null || echo "0")

# Verificar project_id
PROJECT_OK=$(grep -c '"project_id": "kuri-crypto"' "$CONFIG_FILE" 2>/dev/null || echo "0")

echo "📊 Configuration Summary:"
echo "   Android Client IDs (client_type: 1): $ANDROID_CLIENTS"
echo "   Web Client IDs (client_type: 3): $WEB_CLIENTS"
echo "   Package Name Match: $PACKAGE_OK"
echo "   Project ID Match: $PROJECT_OK"
echo ""

# Validación
ALL_GOOD=true

if [ "$ANDROID_CLIENTS" -eq "0" ]; then
    echo -e "${RED}❌ MISSING: Android Client ID (client_type: 1)${NC}"
    echo -e "${YELLOW}   This will cause ApiException: 10${NC}"
    ALL_GOOD=false
else
    echo -e "${GREEN}✅ Android Client ID found${NC}"
fi

if [ "$WEB_CLIENTS" -eq "0" ]; then
    echo -e "${RED}❌ MISSING: Web Client ID (client_type: 3)${NC}"
    echo -e "${YELLOW}   Backend authentication will fail${NC}"
    ALL_GOOD=false
else
    echo -e "${GREEN}✅ Web Client ID found${NC}"
fi

if [ "$PACKAGE_OK" -eq "0" ]; then
    echo -e "${RED}❌ WRONG: Package name mismatch${NC}"
    echo -e "${YELLOW}   Expected: com.wankar.kuricrypto${NC}"
    ALL_GOOD=false
else
    echo -e "${GREEN}✅ Package name correct${NC}"
fi

if [ "$PROJECT_OK" -eq "0" ]; then
    echo -e "${RED}❌ WRONG: Project ID mismatch${NC}"
    echo -e "${YELLOW}   Expected: kuri-crypto${NC}"
    ALL_GOOD=false
else
    echo -e "${GREEN}✅ Project ID correct${NC}"
fi

echo ""

if [ "$ALL_GOOD" = true ]; then
    echo -e "${GREEN}🎉 CONFIGURATION IS CORRECT!${NC}"
    echo -e "${GREEN}   Google Sign-In should work now${NC}"
    echo ""
    echo -e "${BLUE}Next steps:${NC}"
    echo -e "   1. flutter clean"
    echo -e "   2. flutter pub get"
    echo -e "   3. flutter run"
    echo -e "   4. Test Google Sign-In"
else
    echo -e "${RED}🚨 CONFIGURATION ISSUES FOUND${NC}"
    echo -e "${YELLOW}   Please download the correct google-services.json from Firebase Console${NC}"
    echo -e "${YELLOW}   Make sure you added the SHA-1 fingerprint first${NC}"
fi

echo ""
echo -e "${BLUE}If you still have issues:${NC}"
echo -e "   Run: ./scripts/check_google_config.sh"
echo -e "   Or: ./scripts/setup_google_auth.sh"