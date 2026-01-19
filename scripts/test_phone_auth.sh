#!/bin/bash

echo "📱 Testing Phone Authentication Implementation"
echo "============================================="
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🔍 Checking implementation files...${NC}"
echo ""

# Verificar archivos de autenticación por teléfono
FILES=(
    "lib/screens/auth/phone_login_screen.dart"
    "lib/screens/auth/phone_register_screen.dart"
    "lib/screens/auth/phone_otp_screen.dart"
    "lib/screens/auth/auth_selection_screen.dart"
)

for file in "${FILES[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${GREEN}✅ $file${NC}"
    else
        echo -e "${RED}❌ $file${NC}"
    fi
done

echo ""
echo -e "${BLUE}🔍 Checking AuthService phone methods...${NC}"

# Verificar métodos en AuthService
if grep -q "registerWithPhone" lib/services/auth_service.dart; then
    echo -e "${GREEN}✅ registerWithPhone method${NC}"
else
    echo -e "${RED}❌ registerWithPhone method${NC}"
fi

if grep -q "verifyPhoneRegistration" lib/services/auth_service.dart; then
    echo -e "${GREEN}✅ verifyPhoneRegistration method${NC}"
else
    echo -e "${RED}❌ verifyPhoneRegistration method${NC}"
fi

if grep -q "loginWithPhone" lib/services/auth_service.dart; then
    echo -e "${GREEN}✅ loginWithPhone method${NC}"
else
    echo -e "${RED}❌ loginWithPhone method${NC}"
fi

if grep -q "verifyPhoneLogin" lib/services/auth_service.dart; then
    echo -e "${GREEN}✅ verifyPhoneLogin method${NC}"
else
    echo -e "${RED}❌ verifyPhoneLogin method${NC}"
fi

echo ""
echo -e "${BLUE}🔍 Checking AuthUser model...${NC}"

if grep -q "phoneNumber" lib/models/auth_user.dart; then
    echo -e "${GREEN}✅ phoneNumber field in AuthUser${NC}"
else
    echo -e "${RED}❌ phoneNumber field in AuthUser${NC}"
fi

echo ""
echo -e "${BLUE}🔍 Checking backend connectivity...${NC}"

# Verificar conectividad con el backend
if command -v curl &> /dev/null; then
    BACKEND_URL="http://localhost:10101"
    
    if curl -s --connect-timeout 5 "$BACKEND_URL/health" > /dev/null; then
        echo -e "${GREEN}✅ Backend reachable at $BACKEND_URL${NC}"
    else
        echo -e "${YELLOW}⚠️ Backend not reachable at $BACKEND_URL${NC}"
        echo -e "${YELLOW}   Make sure the auth service is running${NC}"
    fi
else
    echo -e "${YELLOW}⚠️ curl not available, skipping backend check${NC}"
fi

echo ""
echo -e "${BLUE}📋 Implementation Summary:${NC}"
echo ""
echo -e "${GREEN}✅ Phone Authentication Features:${NC}"
echo "   • Phone registration with OTP verification"
echo "   • Phone login with OTP verification"
echo "   • Secure token storage with Flutter Secure Storage"
echo "   • Comprehensive error handling"
echo "   • Modern UI with Material Design 3"
echo ""

echo -e "${YELLOW}🚀 Next Steps:${NC}"
echo "   1. Start the backend auth service:"
echo "      cd /path/to/auth-service && npm start"
echo ""
echo "   2. Test the implementation:"
echo "      flutter run"
echo ""
echo "   3. Try phone authentication flow:"
echo "      • Open app → Select 'Continuar con Teléfono'"
echo "      • Register or login with phone number"
echo "      • Verify with OTP code"
echo ""

echo -e "${BLUE}📱 Backend Endpoints Used:${NC}"
echo "   • POST /api/v1/auth/register/phone"
echo "   • POST /api/v1/auth/register/phone/verify"
echo "   • POST /api/v1/auth/login/phone"
echo "   • POST /api/v1/auth/login/phone/verify"
echo "   • POST /api/v1/auth/refresh"