#!/bin/bash

echo "🔍 Google Sign-In Configuration Checker"
echo "======================================="
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Verificar google-services.json
echo -e "${BLUE}1. Checking google-services.json...${NC}"
if [ -f "android/app/google-services.json" ]; then
    echo -e "${GREEN}✅ google-services.json found${NC}"
    
    # Verificar client_type 1 (Android)
    if grep -q '"client_type": 1' android/app/google-services.json; then
        echo -e "${GREEN}✅ Android Client ID (client_type: 1) found${NC}"
    else
        echo -e "${RED}❌ Android Client ID (client_type: 1) MISSING${NC}"
        echo -e "${YELLOW}   This is likely the cause of ApiException: 10${NC}"
    fi
    
    # Verificar client_type 3 (Web)
    if grep -q '"client_type": 3' android/app/google-services.json; then
        echo -e "${GREEN}✅ Web Client ID (client_type: 3) found${NC}"
    else
        echo -e "${RED}❌ Web Client ID (client_type: 3) missing${NC}"
    fi
    
    # Verificar package name
    if grep -q '"package_name": "com.wankar.kuricrypto"' android/app/google-services.json; then
        echo -e "${GREEN}✅ Package name matches${NC}"
    else
        echo -e "${RED}❌ Package name mismatch${NC}"
    fi
    
else
    echo -e "${RED}❌ google-services.json not found${NC}"
fi

echo ""
echo -e "${BLUE}2. Checking SHA-1 fingerprint...${NC}"
if [ -f ~/.android/debug.keystore ]; then
    SHA1=$(keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android 2>/dev/null | grep "SHA1:" | sed 's/.*SHA1: //')
    echo -e "${GREEN}✅ Debug keystore found${NC}"
    echo -e "${YELLOW}   SHA-1: $SHA1${NC}"
    echo -e "${YELLOW}   Make sure this is added to Firebase Console${NC}"
else
    echo -e "${RED}❌ Debug keystore not found${NC}"
fi

echo ""
echo -e "${BLUE}3. Configuration Summary:${NC}"
echo ""

# Contar client types
ANDROID_CLIENTS=$(grep -c '"client_type": 1' android/app/google-services.json 2>/dev/null || echo "0")
WEB_CLIENTS=$(grep -c '"client_type": 3' android/app/google-services.json 2>/dev/null || echo "0")

# Asegurar que son números
ANDROID_CLIENTS=${ANDROID_CLIENTS//[^0-9]/}
WEB_CLIENTS=${WEB_CLIENTS//[^0-9]/}
ANDROID_CLIENTS=${ANDROID_CLIENTS:-0}
WEB_CLIENTS=${WEB_CLIENTS:-0}

echo "   Android Client IDs (client_type: 1): $ANDROID_CLIENTS"
echo "   Web Client IDs (client_type: 3): $WEB_CLIENTS"
echo ""

if [ "$ANDROID_CLIENTS" -eq "0" ]; then
    echo -e "${RED}🚨 CRITICAL: Missing Android Client ID${NC}"
    echo -e "${YELLOW}   This is the cause of ApiException: 10${NC}"
    echo ""
    echo -e "${BLUE}To fix:${NC}"
    echo "   1. Go to Firebase Console"
    echo "   2. Add SHA-1 fingerprint: $SHA1"
    echo "   3. Enable Google Sign-In for Android"
    echo "   4. Download new google-services.json"
    echo "   5. Replace android/app/google-services.json"
    echo ""
elif [ "$WEB_CLIENTS" -eq "0" ]; then
    echo -e "${RED}🚨 CRITICAL: Missing Web Client ID${NC}"
    echo -e "${YELLOW}   Backend authentication will fail${NC}"
else
    echo -e "${GREEN}✅ Configuration looks good!${NC}"
fi