# Flutter Multiplatform Skill

An AI agent skill for building Flutter applications with full multiplatform support (Android, iOS, Web, macOS, Linux, Windows).

## Overview

This skill provides expert guidance for AI coding assistants to develop Flutter applications following **Clean Architecture + Feature-First** patterns. It emphasizes:

- **Multiplatform compatibility** across all 6 platforms
- **Vibrant, animated UIs** with modern design patterns
- **Comprehensive testing** (unit, widget, integration)
- **CLI-first approach** using Flutter/package commands over manual code

## Compatibility

This skill is designed to be **tool-agnostic** and can be used with any AI coding assistant that supports agent skills or custom instructions, including:

- Cursor
- Windsurf
- Cline
- Aider
- Continue
- Other AI-powered IDEs

## Project Structure

```
flutter-multiplatform/
├── SKILL.md              # Main skill instructions (for AI agents)
├── architecture.md       # Detailed Clean Architecture reference
├── packages.md           # Package usage guide
└── scripts/
    ├── README.md
    ├── setup_project.sh
    ├── setup_dependencies.sh
    ├── create_feature.sh
    ├── check_package.sh
    ├── generate_code.sh
    └── run_tests.sh
```

## Features

| Feature | Description |
|---------|-------------|
| Clean Architecture | Strict separation into Presentation, Domain, and Data layers |
| Feature-First | Code organized by business feature, not technical type |
| Pre-approved Packages | 15+ packages verified for all platforms |
| Utility Scripts | Automate project setup, feature creation, and testing |
| Vibrant UI Default | Animations, shadows, and effects unless specified otherwise |
| Platform Verification | Script to check package compatibility before adding |

## Installation

### For AI Coding Assistants

Copy the `flutter-multiplatform/` folder to your AI tool's skills/rules directory:

```bash
# Example locations (varies by tool)
cp -r flutter-multiplatform ~/.cursor/skills/
cp -r flutter-multiplatform ~/.windsurf/skills/
cp -r flutter-multiplatform ~/.config/aider/skills/
```

Or reference the `SKILL.md` file directly in your AI tool's configuration.

### For Direct Use (Scripts Only)

Copy the scripts to your Flutter project:

```bash
cp -r flutter-multiplatform/scripts /path/to/your/flutter/project/
chmod +x /path/to/your/flutter/project/scripts/*.sh
```

## Quick Start

### 1. Create a New Project

```bash
flutter create --platforms=android,ios,web,macos,linux,windows my_app
cd my_app
```

### 2. Copy Scripts to Project

```bash
cp -r /path/to/flutter-multiplatform/scripts .
chmod +x scripts/*.sh
```

### 3. Run Setup

```bash
./scripts/setup_project.sh
```

This will:
- Add all approved dependencies
- Create the Clean Architecture folder structure
- Generate core files (theme, DI, network, widgets)
- Update `main.dart` with proper initialization

### 4. Create Your First Feature

```bash
./scripts/create_feature.sh authentication
```

This generates a complete feature structure:

```
lib/features/authentication/
├── presentation/
│   ├── pages/
│   ├── widgets/
│   └── providers/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── data/
    ├── models/
    ├── datasources/
    └── repositories/
```

Plus test files and a DI module.

## Flutter Project Structure

```
lib/
├── core/
│   ├── di/              # Dependency injection (GetIt)
│   ├── network/         # Dio client and interceptors
│   ├── errors/          # Custom exceptions and failures
│   ├── theme/           # App theme, colors, animations
│   ├── widgets/         # Shared animated widgets
│   └── utils/           # Extensions and helpers
│
├── features/
│   └── [feature_name]/
│       ├── presentation/ # UI, providers, pages
│       ├── domain/       # Business logic, entities
│       └── data/         # API, DB, repositories
│
└── main.dart
```

## Approved Packages

All packages below are verified to work on all 6 platforms:

| Package | Purpose |
|---------|---------|
| `get_it` | Dependency injection |
| `flutter_riverpod` | State management |
| `dio` | HTTP client |
| `freezed` | Immutable classes and states |
| `json_serializable` | JSON serialization |
| `equatable` | Value equality |
| `go_router` | Navigation and routing |
| `hive` | Local database |
| `shared_preferences` | Key-value storage |
| `logger` | Logging |
| `intl` | Internationalization |
| `path_provider` | System directories |
| `uuid` | Unique ID generation |
| `collection` | Collection utilities |
| `mocktail` | Testing mocks |

### Adding New Packages

Before adding any package not listed above:

```bash
./scripts/check_package.sh package_name
```

This verifies platform support and provides recommendations.

## Available Scripts

| Script | Purpose | Usage |
|--------|---------|-------|
| `setup_project.sh` | Initialize project with dependencies and structure | `./scripts/setup_project.sh` |
| `setup_dependencies.sh` | Add all approved packages | `./scripts/setup_dependencies.sh` |
| `create_feature.sh` | Generate feature with Clean Architecture | `./scripts/create_feature.sh feature_name` |
| `check_package.sh` | Verify package platform support | `./scripts/check_package.sh package_name` |
| `generate_code.sh` | Run build_runner for code generation | `./scripts/generate_code.sh [--watch]` |
| `run_tests.sh` | Execute tests with options | `./scripts/run_tests.sh [--coverage]` |

### Script Examples

```bash
# Generate code (one-time)
./scripts/generate_code.sh

# Generate code (watch mode)
./scripts/generate_code.sh --watch

# Run all tests
./scripts/run_tests.sh

# Run tests with coverage
./scripts/run_tests.sh --coverage

# Run specific feature tests
./scripts/run_tests.sh --feature=authentication

# Run integration tests on macOS
./scripts/run_tests.sh --integration --platform=macos
```

## Architecture Rules

### Dependency Flow

```
Presentation → Domain → Data
```

- **Domain** has ZERO external dependencies (pure Dart only)
- **Data** implements Domain interfaces
- **Presentation** uses Domain via GetIt/Riverpod

### Layer Responsibilities

| Layer | Contains | Can Use |
|-------|----------|---------|
| **Presentation** | Pages, Widgets, Providers | Flutter, Domain entities/usecases |
| **Domain** | Entities, UseCases, Repository interfaces | Only Dart, Equatable |
| **Data** | Models, DataSources, Repository implementations | Dio, Hive, JSON |

## UI Guidelines

By default, this skill creates **vibrant, animated UIs**:

- Multi-layered shadows on cards
- Subtle gradients for depth
- Page transitions and micro-interactions
- Hover/press visual feedback
- Light/Dark theme support

To disable effects, explicitly request simpler UI when working with the AI assistant.

## Testing Requirements

Every feature must include:

| Test Type | Location | Coverage |
|-----------|----------|----------|
| Unit | `test/features/[name]/domain/` | UseCases, Entities |
| Unit | `test/features/[name]/data/` | Repositories, Models |
| Widget | `test/features/[name]/presentation/` | Pages, Widgets |
| Integration | `integration_test/` | User flows |

## Documentation

- [SKILL.md](flutter-multiplatform/SKILL.md) - Main skill instructions
- [architecture.md](flutter-multiplatform/architecture.md) - Detailed architecture reference
- [packages.md](flutter-multiplatform/packages.md) - Package usage guide
- [scripts/README.md](flutter-multiplatform/scripts/README.md) - Scripts documentation

## Common Commands

```bash
# Run on specific platform
flutter run -d macos
flutter run -d chrome
flutter run -d linux
flutter run -d windows

# Build for release
flutter build web
flutter build macos
flutter build apk
flutter build ios

# Run tests
flutter test
flutter test --coverage

# Generate code
dart run build_runner build --delete-conflicting-outputs
```

## Contributing

Feel free to submit issues or pull requests to improve this skill.

## License

MIT License - Feel free to use and modify as needed.
