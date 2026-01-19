#!/bin/bash

# 📱 Setup International Phone Number Input
# Instala y configura el paquete intl_phone_number_input

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}📱 Setting up International Phone Number Input${NC}"
echo -e "${BLUE}===============================================${NC}"
echo ""

# Step 1: Install dependencies
echo -e "${YELLOW}1. Installing Flutter dependencies...${NC}"
flutter pub get

if [ $? -eq 0 ]; then
    echo -e "   ${GREEN}✅ Dependencies installed successfully${NC}"
else
    echo -e "   ${RED}❌ Failed to install dependencies${NC}"
    exit 1
fi

echo ""

# Step 2: Check if package is properly added
echo -e "${YELLOW}2. Verifying intl_phone_number_input package...${NC}"
if grep -q "intl_phone_number_input: \^0.7.5" pubspec.yaml; then
    echo -e "   ${GREEN}✅ Package found in pubspec.yaml${NC}"
else
    echo -e "   ${RED}❌ Package not found in pubspec.yaml${NC}"
    echo -e "   ${YELLOW}💡 Adding package to pubspec.yaml...${NC}"
    
    # Add the package if not present
    sed -i '/google_sign_in:/a\  \n  # Phone number input\n  intl_phone_number_input: ^0.7.5' pubspec.yaml
    
    echo -e "   ${GREEN}✅ Package added to pubspec.yaml${NC}"
    
    # Run pub get again
    flutter pub get
fi

echo ""

# Step 3: Check compilation
echo -e "${YELLOW}3. Checking compilation...${NC}"
flutter analyze lib/screens/auth/phone_login_screen.dart lib/screens/auth/phone_register_screen.dart

if [ $? -eq 0 ]; then
    echo -e "   ${GREEN}✅ Phone auth screens compile successfully${NC}"
else
    echo -e "   ${RED}❌ Compilation errors found${NC}"
    echo -e "   ${YELLOW}💡 Please check the error messages above${NC}"
fi

echo ""

# Step 4: Show package features
echo -e "${YELLOW}4. Package Features:${NC}"
echo -e "   ${BLUE}📱 International phone number input with country selection${NC}"
echo -e "   ${BLUE}🇪🇨 Ecuador (EC) set as default country${NC}"
echo -e "   ${BLUE}🎨 Bottom sheet country selector${NC}"
echo -e "   ${BLUE}✅ Automatic phone number formatting${NC}"
echo -e "   ${BLUE}🔍 Built-in validation${NC}"

echo ""

# Step 5: Usage example
echo -e "${YELLOW}5. Usage in Screens:${NC}"
echo -e "   ${BLUE}• PhoneLoginScreen: Updated with international input${NC}"
echo -e "   ${BLUE}• PhoneRegisterScreen: Updated with international input${NC}"
echo -e "   ${BLUE}• Default Country: Ecuador (+593)${NC}"
echo -e "   ${BLUE}• Format Example: +593 99 123 4567${NC}"

echo ""

# Step 6: Testing instructions
echo -e "${YELLOW}6. Testing Instructions:${NC}"
echo -e "   ${BLUE}1. Run: flutter run${NC}"
echo -e "   ${BLUE}2. Navigate to phone authentication${NC}"
echo -e "   ${BLUE}3. Tap the country selector (flag icon)${NC}"
echo -e "   ${BLUE}4. Verify Ecuador is selected by default${NC}"
echo -e "   ${BLUE}5. Enter a phone number (e.g., 999123456)${NC}"
echo -e "   ${BLUE}6. Verify automatic formatting (+593 99 912 3456)${NC}"

echo ""

# Step 7: Troubleshooting
echo -e "${YELLOW}7. Troubleshooting:${NC}"
echo -e "   ${BLUE}• If country selector doesn't work: Check internet connection${NC}"
echo -e "   ${BLUE}• If formatting is wrong: Verify country code is correct${NC}"
echo -e "   ${BLUE}• If validation fails: Check phone number length${NC}"
echo -e "   ${BLUE}• For custom countries: Modify initialValue in screens${NC}"

echo ""

# Summary
echo -e "${GREEN}✅ International Phone Number Input Setup Complete!${NC}"
echo ""
echo -e "${BLUE}📋 Summary:${NC}"
echo -e "• Package: intl_phone_number_input ^0.7.5"
echo -e "• Default Country: Ecuador (EC)"
echo -e "• Updated Screens: PhoneLoginScreen, PhoneRegisterScreen"
echo -e "• Features: Country selection, auto-formatting, validation"
echo ""
echo -e "${YELLOW}🚀 Ready to test phone authentication with international support!${NC}"