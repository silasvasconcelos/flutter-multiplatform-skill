#!/bin/bash
#
# setup_dependencies.sh
# Add all approved multiplatform packages to a Flutter project
#

set -e

echo "📦 Adding approved packages..."
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if we're in a Flutter project
if [ ! -f "pubspec.yaml" ]; then
    echo "Error: pubspec.yaml not found. Are you in a Flutter project directory?"
    exit 1
fi

echo "Adding runtime dependencies..."

# Core dependencies (one by one for better error handling)
flutter pub add get_it
flutter pub add flutter_riverpod
flutter pub add dio
flutter pub add freezed_annotation
flutter pub add json_annotation
flutter pub add equatable
flutter pub add go_router
flutter pub add hive
flutter pub add hive_flutter
flutter pub add shared_preferences
flutter pub add logger
flutter pub add intl
flutter pub add path_provider
flutter pub add uuid
flutter pub add collection

echo ""
echo "Adding dev dependencies..."

flutter pub add dev:freezed
flutter pub add dev:json_serializable
flutter pub add dev:build_runner
flutter pub add dev:hive_generator
flutter pub add dev:mocktail
flutter pub add dev:flutter_lints

echo ""
echo -e "${GREEN}✅ All packages added successfully!${NC}"
echo ""
echo -e "${YELLOW}Note: Run 'flutter pub get' if needed.${NC}"
