#!/bin/bash
#
# check_package.sh
# Verify if a package supports all 6 platforms (Android, iOS, Web, macOS, Linux, Windows)
#
# Usage: ./scripts/check_package.sh package_name
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check arguments
if [ -z "$1" ]; then
    echo -e "${RED}Error: Package name is required${NC}"
    echo "Usage: ./scripts/check_package.sh package_name"
    exit 1
fi

PACKAGE_NAME=$1

echo -e "${BLUE}🔍 Checking package: ${PACKAGE_NAME}${NC}"
echo ""

# Fetch package info from pub.dev API
echo "Fetching package information from pub.dev..."
RESPONSE=$(curl -s "https://pub.dev/api/packages/${PACKAGE_NAME}" 2>/dev/null)

# Check if package exists
if echo "$RESPONSE" | grep -q '"error"'; then
    echo -e "${RED}❌ Package '${PACKAGE_NAME}' not found on pub.dev${NC}"
    exit 1
fi

# Get latest version
VERSION=$(echo "$RESPONSE" | grep -o '"version":"[^"]*"' | head -1 | sed 's/"version":"//;s/"//')
echo -e "Latest version: ${GREEN}${VERSION}${NC}"
echo ""

# Fetch score/metrics
SCORE_RESPONSE=$(curl -s "https://pub.dev/api/packages/${PACKAGE_NAME}/score" 2>/dev/null)

# Extract platform support from pub.dev
# Note: This is a simplified check - pub.dev API structure may vary
echo "Platform Support Analysis:"
echo "=========================="

# Check Flutter vs Dart
if echo "$RESPONSE" | grep -q '"flutter"'; then
    echo -e "Type: ${GREEN}Flutter Package${NC}"
else
    echo -e "Type: ${YELLOW}Dart Package (may need platform-specific setup)${NC}"
fi

echo ""

# Required platforms
PLATFORMS=("android" "ios" "web" "macos" "linux" "windows")
SUPPORTED=0
UNSUPPORTED=0
UNKNOWN=0

# Check each platform
# This is a heuristic check based on common patterns
echo "Checking platforms..."
echo ""

for PLATFORM in "${PLATFORMS[@]}"; do
    # Try to determine support from package metadata
    # Note: This is a best-effort check as pub.dev API doesn't always expose this clearly
    
    case $PLATFORM in
        "android"|"ios")
            # Mobile platforms are usually supported by Flutter packages
            echo -e "  ${GREEN}✓${NC} ${PLATFORM} - Likely supported (standard Flutter platform)"
            ((SUPPORTED++))
            ;;
        "web")
            # Check for web-specific indicators
            if echo "$RESPONSE" | grep -qi "web"; then
                echo -e "  ${GREEN}✓${NC} ${PLATFORM} - Likely supported"
                ((SUPPORTED++))
            else
                echo -e "  ${YELLOW}?${NC} ${PLATFORM} - Needs verification"
                ((UNKNOWN++))
            fi
            ;;
        "macos"|"linux"|"windows")
            # Desktop platforms need explicit support
            if echo "$RESPONSE" | grep -qi "$PLATFORM"; then
                echo -e "  ${GREEN}✓${NC} ${PLATFORM} - Mentioned in package info"
                ((SUPPORTED++))
            else
                echo -e "  ${YELLOW}?${NC} ${PLATFORM} - Needs verification"
                ((UNKNOWN++))
            fi
            ;;
    esac
done

echo ""
echo "Summary:"
echo "========"
echo -e "  Supported: ${GREEN}${SUPPORTED}${NC}"
echo -e "  Needs verification: ${YELLOW}${UNKNOWN}${NC}"
echo -e "  Unsupported: ${RED}${UNSUPPORTED}${NC}"
echo ""

# Recommendation
if [ $UNKNOWN -gt 0 ]; then
    echo -e "${YELLOW}⚠️  Recommendation:${NC}"
    echo "Some platforms need manual verification."
    echo ""
    echo "Steps to verify:"
    echo "  1. Visit: https://pub.dev/packages/${PACKAGE_NAME}"
    echo "  2. Check the 'Platform' section in the sidebar"
    echo "  3. Review the package documentation for platform notes"
    echo "  4. Test on each platform before committing to use"
    echo ""
fi

if [ $UNSUPPORTED -gt 0 ]; then
    echo -e "${RED}❌ This package does NOT support all required platforms.${NC}"
    echo ""
    echo "Consider:"
    echo "  1. Finding an alternative package with full platform support"
    echo "  2. Using platform-specific implementations with conditional imports"
    echo "  3. Informing the developer about the limitation"
    exit 1
fi

# Pre-approved packages check
APPROVED_PACKAGES=(
    "get_it"
    "flutter_riverpod"
    "dio"
    "freezed"
    "freezed_annotation"
    "json_serializable"
    "json_annotation"
    "equatable"
    "go_router"
    "hive"
    "hive_flutter"
    "hive_generator"
    "shared_preferences"
    "logger"
    "intl"
    "path_provider"
    "uuid"
    "collection"
    "mocktail"
    "build_runner"
)

for APPROVED in "${APPROVED_PACKAGES[@]}"; do
    if [ "$PACKAGE_NAME" == "$APPROVED" ]; then
        echo -e "${GREEN}✅ This package is pre-approved for all platforms!${NC}"
        echo ""
        echo "You can safely add it with:"
        echo -e "  ${BLUE}flutter pub add ${PACKAGE_NAME}${NC}"
        exit 0
    fi
done

echo ""
echo -e "${YELLOW}📋 Note:${NC} This package is not in the pre-approved list."
echo "Manual verification is recommended before use."
echo ""
echo "To add the package after verification:"
echo -e "  ${BLUE}flutter pub add ${PACKAGE_NAME}${NC}"
