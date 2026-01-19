#!/bin/bash

echo "📱 Testing Phone Authentication Scenarios"
echo "========================================"
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

BACKEND_URL="http://localhost:10101"

echo -e "${BLUE}🔍 Testing Backend Endpoints...${NC}"
echo ""

# Test health endpoint
echo -e "${YELLOW}1. Testing Health Endpoint:${NC}"
if curl -s --connect-timeout 5 "$BACKEND_URL/health" > /dev/null; then
    echo -e "${GREEN}✅ Backend is reachable${NC}"
else
    echo -e "${RED}❌ Backend not reachable${NC}"
    echo -e "${YELLOW}   Make sure the auth service is running on port 10101${NC}"
    exit 1
fi

echo ""

# Test registration endpoint
echo -e "${YELLOW}2. Testing Registration Endpoint:${NC}"
REGISTER_RESPONSE=$(curl -s -w "%{http_code}" -X POST "$BACKEND_URL/api/v1/auth/register/phone" \
  -H "Content-Type: application/json" \
  -d '{
    "phone_number": "+57123456789",
    "accept_terms": true,
    "accept_privacy": true,
    "marketing_consent": false
  }')

HTTP_CODE="${REGISTER_RESPONSE: -3}"
RESPONSE_BODY="${REGISTER_RESPONSE%???}"

echo "   HTTP Status: $HTTP_CODE"

case $HTTP_CODE in
    200)
        echo -e "${GREEN}✅ Registration successful - OTP sent${NC}"
        ;;
    409)
        echo -e "${YELLOW}⚠️ Phone number already registered (409 Conflict)${NC}"
        echo -e "${CYAN}   This is expected for existing numbers${NC}"
        ;;
    422)
        echo -e "${RED}❌ Validation error (422)${NC}"
        echo "   Response: $RESPONSE_BODY"
        ;;
    *)
        echo -e "${RED}❌ Unexpected status code: $HTTP_CODE${NC}"
        echo "   Response: $RESPONSE_BODY"
        ;;
esac

echo ""

# Test login endpoint
echo -e "${YELLOW}3. Testing Login Endpoint:${NC}"
LOGIN_RESPONSE=$(curl -s -w "%{http_code}" -X POST "$BACKEND_URL/api/v1/auth/login/phone" \
  -H "Content-Type: application/json" \
  -d '{
    "phone_number": "+57123456789"
  }')

HTTP_CODE="${LOGIN_RESPONSE: -3}"
RESPONSE_BODY="${LOGIN_RESPONSE%???}"

echo "   HTTP Status: $HTTP_CODE"

case $HTTP_CODE in
    200)
        echo -e "${GREEN}✅ Login successful - OTP sent${NC}"
        ;;
    404)
        echo -e "${YELLOW}⚠️ Phone number not found (404)${NC}"
        echo -e "${CYAN}   User needs to register first${NC}"
        ;;
    422)
        echo -e "${RED}❌ Validation error (422)${NC}"
        echo "   Response: $RESPONSE_BODY"
        ;;
    *)
        echo -e "${RED}❌ Unexpected status code: $HTTP_CODE${NC}"
        echo "   Response: $RESPONSE_BODY"
        ;;
esac

echo ""
echo -e "${BLUE}📋 Common HTTP Status Codes:${NC}"
echo -e "${GREEN}   200${NC} - Success (OTP sent)"
echo -e "${YELLOW}   404${NC} - Phone number not registered (for login)"
echo -e "${YELLOW}   409${NC} - Phone number already registered (for registration)"
echo -e "${RED}   422${NC} - Validation error (invalid phone format, missing fields)"
echo -e "${RED}   500${NC} - Server error"
echo ""

echo -e "${BLUE}🎯 How to Handle in Flutter:${NC}"
echo -e "${GREEN}Registration 409:${NC} Show 'Already registered, try login instead'"
echo -e "${GREEN}Login 404:${NC} Show 'Number not registered, try registration'"
echo -e "${GREEN}422:${NC} Show validation error message from response"
echo -e "${GREEN}200:${NC} Navigate to OTP verification screen"
echo ""

echo -e "${YELLOW}💡 Testing Tips:${NC}"
echo "   • Use different phone numbers for testing"
echo "   • Check backend logs for detailed error info"
echo "   • 409 on registration is normal for existing users"
echo "   • 404 on login is normal for new users"