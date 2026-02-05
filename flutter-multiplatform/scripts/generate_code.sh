#!/bin/bash
#
# generate_code.sh
# Run build_runner for code generation (freezed, json_serializable, hive_generator)
#
# Usage: 
#   ./scripts/generate_code.sh           # One-time build
#   ./scripts/generate_code.sh --watch   # Watch mode
#   ./scripts/generate_code.sh --clean   # Clean and rebuild
#

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check if we're in a Flutter project
if [ ! -f "pubspec.yaml" ]; then
    echo "Error: pubspec.yaml not found. Are you in a Flutter project directory?"
    exit 1
fi

# Parse arguments
WATCH_MODE=false
CLEAN_MODE=false

for arg in "$@"; do
    case $arg in
        --watch|-w)
            WATCH_MODE=true
            shift
            ;;
        --clean|-c)
            CLEAN_MODE=true
            shift
            ;;
        --help|-h)
            echo "Usage: ./scripts/generate_code.sh [options]"
            echo ""
            echo "Options:"
            echo "  --watch, -w    Run in watch mode (continuous generation)"
            echo "  --clean, -c    Clean generated files before building"
            echo "  --help, -h     Show this help message"
            exit 0
            ;;
    esac
done

echo -e "${BLUE}🔨 Running code generation...${NC}"
echo ""

# Clean mode
if [ "$CLEAN_MODE" = true ]; then
    echo -e "${YELLOW}Cleaning generated files...${NC}"
    
    # Find and remove generated files
    find lib -name "*.g.dart" -type f -delete 2>/dev/null || true
    find lib -name "*.freezed.dart" -type f -delete 2>/dev/null || true
    find test -name "*.g.dart" -type f -delete 2>/dev/null || true
    find test -name "*.freezed.dart" -type f -delete 2>/dev/null || true
    
    # Clean build_runner cache
    dart run build_runner clean 2>/dev/null || true
    
    echo -e "${GREEN}✓ Clean complete${NC}"
    echo ""
fi

# Run build_runner
if [ "$WATCH_MODE" = true ]; then
    echo -e "${YELLOW}Starting watch mode... (Press Ctrl+C to stop)${NC}"
    echo ""
    dart run build_runner watch --delete-conflicting-outputs
else
    dart run build_runner build --delete-conflicting-outputs
    
    echo ""
    echo -e "${GREEN}✅ Code generation complete!${NC}"
    echo ""
    
    # Count generated files
    G_FILES=$(find lib -name "*.g.dart" 2>/dev/null | wc -l | tr -d ' ')
    F_FILES=$(find lib -name "*.freezed.dart" 2>/dev/null | wc -l | tr -d ' ')
    
    echo "Generated files:"
    echo "  - JSON serialization (*.g.dart): ${G_FILES}"
    echo "  - Freezed (*.freezed.dart): ${F_FILES}"
fi
