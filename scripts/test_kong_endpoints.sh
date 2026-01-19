#!/bin/bash

# 🧪 Test Kong Gateway Phone Auth Endpoints
# Tests the updated phone authentication endpoints

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
KONG_URL="http://localhost:10000/api/v1"
TEST_PHONE="+593999123456"

echo -e "${BLUE}🧪 Testing Kong Gateway Phone Auth Endpoints${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Test 1: Health check
echo -e "${YELLOW}1. Testing Kong Gateway Health:${NC}"
if curl -s -f "$KONG_URL/auth/register/phone" > /dev/null 2>&1; then
    echo -e "   ${GREEN}✅ Kong Gateway is reachable${NC}"
else
    echo -e "   ${RED}❌ Kong Gateway is not reachable at $KONG_URL${NC}"
    echo -e "   ${YELLOW}💡 Make sure Kong Gateway is running on port 10000${NC}"
fi

echo ""

# Test 2: Phone Registration Endpoint
echo -e "${YELLOW}2. Testing Phone Registration Endpoint:${NC}"
echo -e "   ${BLUE}POST $KONG_URL/auth/register/phone${NC}"

REGISTER_RESPONSE=$(curl -s -w "%{http_code}" -X POST "$KONG_URL/auth/register/phone" \
  -H "Content-Type: application/json" \
  -d "{
    \"phone_number\": \"$TEST_PHONE\",
    \"accept_terms\": true,
    \"accept_privacy\": true
  }" 2>/dev/null)

HTTP_CODE="${REGISTER_RESPONSE: -3}"
RESPONSE_BODY="${REGISTER_RESPONSE%???}"

echo -e "   Status Code: $HTTP_CODE"

if [[ "$HTTP_CODE" == "200" ]]; then
    echo -e "   ${GREEN}✅ Registration endpoint is working${NC}"
    echo -e "   Response: $RESPONSE_BODY"
elif [[ "$HTTP_CODE" == "404" ]]; then
    echo -e "   ${RED}❌ Endpoint not found (404)${NC}"
    echo -e "   ${YELLOW}💡 Check if the auth service is properly configured behind Kong${NC}"
elif [[ "$HTTP_CODE" == "000" ]]; then
    echo -e "   ${RED}❌ Connection failed${NC}"
    echo -e "   ${YELLOW}💡 Kong Gateway might not be running${NC}"
else
    echo -e "   ${YELLOW}⚠️ Unexpected status code: $HTTP_CODE${NC}"
    echo -e "   Response: $RESPONSE_BODY"
fi

echo ""

# Test 3: Phone Login Endpoint
echo -e "${YELLOW}3. Testing Phone Login Endpoint:${NC}"
echo -e "   ${BLUE}POST $KONG_URL/auth/login/phone${NC}"

LOGIN_RESPONSE=$(curl -s -w "%{http_code}" -X POST "$KONG_URL/auth/login/phone" \
  -H "Content-Type: application/json" \
  -d "{
    \"phone_number\": \"$TEST_PHONE\"
  }" 2>/dev/null)

HTTP_CODE="${LOGIN_RESPONSE: -3}"
RESPONSE_BODY="${LOGIN_RESPONSE%???}"

echo -e "   Status Code: $HTTP_CODE"

if [[ "$HTTP_CODE" == "200" ]]; then
    echo -e "   ${GREEN}✅ Login endpoint is working${NC}"
    echo -e "   Response: $RESPONSE_BODY"
elif [[ "$HTTP_CODE" == "404" ]]; then
    echo -e "   ${RED}❌ Endpoint not found (404) or user not registered${NC}"
    echo -e "   ${YELLOW}💡 This is expected if the user doesn't exist${NC}"
else
    echo -e "   ${YELLOW}⚠️ Status code: $HTTP_CODE${NC}"
    echo -e "   Response: $RESPONSE_BODY"
fi

echo ""

# Test 4: Google OAuth Endpoint
echo -e "${YELLOW}4. Testing Google OAuth Endpoint:${NC}"
echo -e "   ${BLUE}POST $KONG_URL/auth/login/social${NC}"

OAUTH_RESPONSE=$(curl -s -w "%{http_code}" -X POST "$KONG_URL/auth/login/social" \
  -H "Content-Type: application/json" \
  -d "{
    \"provider\": \"google\",
    \"id_token\": \"test-token\"
  }" 2>/dev/null)

HTTP_CODE="${OAUTH_RESPONSE: -3}"
RESPONSE_BODY="${OAUTH_RESPONSE%???}"

echo -e "   Status Code: $HTTP_CODE"

if [[ "$HTTP_CODE" == "200" ]] || [[ "$HTTP_CODE" == "401" ]] || [[ "$HTTP_CODE" == "400" ]]; then
    echo -e "   ${GREEN}✅ OAuth endpoint is reachable${NC}"
    echo -e "   ${YELLOW}💡 401/400 is expected with invalid token${NC}"
elif [[ "$HTTP_CODE" == "404" ]]; then
    echo -e "   ${RED}❌ OAuth endpoint not found (404)${NC}"
else
    echo -e "   ${YELLOW}⚠️ Status code: $HTTP_CODE${NC}"
fi

echo ""

# Summary
echo -e "${BLUE}📋 Summary:${NC}"
echo -e "${BLUE}===========${NC}"
echo -e "• Kong Gateway URL: $KONG_URL"
echo -e "• Phone Registration: POST /auth/register/phone"
echo -e "• Phone Login: POST /auth/login/phone"
echo -e "• Google OAuth: POST /auth/login/social"
echo -e "• Token Refresh: POST /auth/refresh"
echo ""
echo -e "${YELLOW}💡 Next Steps:${NC}"
echo -e "1. Make sure Kong Gateway is running on port 10000"
echo -e "2. Verify auth service is properly configured behind Kong"
echo -e "3. Test the Flutter app with these endpoints"
echo -e "4. Check Kong Gateway logs if endpoints return 404"
echo ""
echo -e "${GREEN}✅ Endpoint testing completed!${NC}"