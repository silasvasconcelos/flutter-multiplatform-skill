#!/bin/bash
#
# run_tests.sh
# Execute tests with various options
#
# Usage:
#   ./scripts/run_tests.sh                     # Run all tests
#   ./scripts/run_tests.sh --coverage          # Run with coverage
#   ./scripts/run_tests.sh --feature=auth      # Run specific feature tests
#   ./scripts/run_tests.sh --integration       # Run integration tests
#   ./scripts/run_tests.sh --platform=macos    # Run integration tests on platform
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check if we're in a Flutter project
if [ ! -f "pubspec.yaml" ]; then
    echo "Error: pubspec.yaml not found. Are you in a Flutter project directory?"
    exit 1
fi

# Default values
COVERAGE=false
FEATURE=""
INTEGRATION=false
PLATFORM=""
VERBOSE=false

# Parse arguments
for arg in "$@"; do
    case $arg in
        --coverage|-c)
            COVERAGE=true
            shift
            ;;
        --feature=*)
            FEATURE="${arg#*=}"
            shift
            ;;
        --integration|-i)
            INTEGRATION=true
            shift
            ;;
        --platform=*)
            PLATFORM="${arg#*=}"
            shift
            ;;
        --verbose|-v)
            VERBOSE=true
            shift
            ;;
        --help|-h)
            echo "Usage: ./scripts/run_tests.sh [options]"
            echo ""
            echo "Options:"
            echo "  --coverage, -c          Run with coverage report"
            echo "  --feature=NAME          Run tests for specific feature"
            echo "  --integration, -i       Run integration tests"
            echo "  --platform=PLATFORM     Target platform for integration tests"
            echo "                          (android, ios, web, macos, linux, windows)"
            echo "  --verbose, -v           Show verbose output"
            echo "  --help, -h              Show this help message"
            echo ""
            echo "Examples:"
            echo "  ./scripts/run_tests.sh --coverage"
            echo "  ./scripts/run_tests.sh --feature=auth"
            echo "  ./scripts/run_tests.sh --integration --platform=macos"
            exit 0
            ;;
    esac
done

echo -e "${BLUE}🧪 Running tests...${NC}"
echo ""

# Build test command
if [ "$INTEGRATION" = true ]; then
    # Integration tests
    echo -e "${YELLOW}Running integration tests...${NC}"
    
    if [ -z "$PLATFORM" ]; then
        echo "Available platforms: android, ios, web, macos, linux, windows"
        echo -e "${YELLOW}Tip: Use --platform=PLATFORM to specify a target${NC}"
        
        # Try to detect available platform
        if [[ "$OSTYPE" == "darwin"* ]]; then
            PLATFORM="macos"
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            PLATFORM="linux"
        else
            PLATFORM="windows"
        fi
        echo -e "Using default platform: ${GREEN}${PLATFORM}${NC}"
    fi
    
    DEVICE_FLAG=""
    case $PLATFORM in
        web)
            DEVICE_FLAG="-d chrome"
            ;;
        macos|linux|windows)
            DEVICE_FLAG="-d ${PLATFORM}"
            ;;
        android)
            DEVICE_FLAG="-d android"
            ;;
        ios)
            DEVICE_FLAG="-d ios"
            ;;
    esac
    
    echo ""
    flutter test integration_test $DEVICE_FLAG
    
else
    # Unit and widget tests
    CMD="flutter test"
    
    if [ -n "$FEATURE" ]; then
        TEST_PATH="test/features/${FEATURE}/"
        if [ ! -d "$TEST_PATH" ]; then
            echo -e "${RED}Error: Test directory not found: ${TEST_PATH}${NC}"
            exit 1
        fi
        CMD="$CMD $TEST_PATH"
        echo -e "Testing feature: ${GREEN}${FEATURE}${NC}"
    fi
    
    if [ "$COVERAGE" = true ]; then
        CMD="$CMD --coverage"
        echo -e "Coverage: ${GREEN}enabled${NC}"
    fi
    
    if [ "$VERBOSE" = true ]; then
        CMD="$CMD --reporter expanded"
    fi
    
    echo ""
    echo -e "${YELLOW}Command: ${CMD}${NC}"
    echo ""
    
    # Run tests
    eval $CMD
    TEST_RESULT=$?
    
    # Generate coverage report if enabled
    if [ "$COVERAGE" = true ] && [ $TEST_RESULT -eq 0 ]; then
        echo ""
        echo -e "${BLUE}📊 Generating coverage report...${NC}"
        
        # Check if lcov is installed
        if command -v lcov &> /dev/null; then
            lcov --remove coverage/lcov.info \
                '*.g.dart' \
                '*.freezed.dart' \
                '**/generated/**' \
                -o coverage/lcov_cleaned.info 2>/dev/null || true
            
            # Generate HTML report if genhtml is available
            if command -v genhtml &> /dev/null; then
                genhtml coverage/lcov_cleaned.info -o coverage/html 2>/dev/null || true
                echo -e "${GREEN}✓ HTML report generated at: coverage/html/index.html${NC}"
            fi
        fi
        
        # Show summary
        if [ -f "coverage/lcov.info" ]; then
            echo ""
            echo "Coverage file: coverage/lcov.info"
            
            # Calculate coverage percentage (basic)
            LINES=$(grep -c "^DA:" coverage/lcov.info 2>/dev/null || echo "0")
            COVERED=$(grep "^DA:" coverage/lcov.info 2>/dev/null | grep -v ",0$" | wc -l | tr -d ' ')
            
            if [ "$LINES" -gt 0 ]; then
                PERCENTAGE=$((COVERED * 100 / LINES))
                echo -e "Line coverage: ${GREEN}${PERCENTAGE}%${NC} (${COVERED}/${LINES} lines)"
            fi
        fi
    fi
fi

echo ""
echo -e "${GREEN}✅ Tests complete!${NC}"
