---
name: flutter-multiplatform
description: Develop Flutter applications with full multiplatform support (Android, iOS, Web, macOS, Linux, Windows). Uses Clean Architecture + Feature-First pattern with approved packages. Creates vibrant UIs with animations and effects. Use when creating Flutter projects, adding features, implementing architecture, or working with multiplatform Flutter apps.
---

# Flutter Multiplatform Development

Expert guidance for building Flutter applications targeting **all platforms**: Android, iOS, Web, macOS, Linux, and Windows.

## Core Principles

1. **Multiplatform First**: Every feature must work on all 6 platforms
2. **Vibrant UI by Default**: Rich animations, effects, shadows, and micro-interactions
3. **Test Everything**: Unit, widget, and integration tests are mandatory
4. **Use Commands**: Prefer Flutter/package CLI commands over manual code generation
5. **Clean Architecture**: Feature-First with Presentation/Domain/Data layers

## Quick Start

### Create New Project

```bash
# Always enable all platforms
flutter create --platforms=android,ios,web,macos,linux,windows --org com.example my_app

# Navigate and setup
cd my_app
./scripts/setup_project.sh  # Run the setup script from this skill
```

### Add a New Feature

```bash
# Use the feature generator script
./scripts/create_feature.sh feature_name

# This creates:
# lib/features/feature_name/
#   ├── presentation/
#   │   ├── pages/
#   │   ├── widgets/
#   │   └── providers/
#   ├── domain/
#   │   ├── entities/
#   │   ├── repositories/
#   │   └── usecases/
#   └── data/
#       ├── models/
#       ├── datasources/
#       └── repositories/
```

## Approved Packages (Pre-verified for all platforms)

| Package | Purpose | Command |
|---------|---------|---------|
| `get_it` | Dependency injection | `flutter pub add get_it` |
| `flutter_riverpod` | State management | `flutter pub add flutter_riverpod` |
| `dio` | HTTP client | `flutter pub add dio` |
| `freezed` | Immutable classes | `flutter pub add freezed_annotation && flutter pub add dev:freezed dev:build_runner` |
| `json_serializable` | JSON serialization | `flutter pub add json_annotation && flutter pub add dev:json_serializable` |
| `equatable` | Value equality | `flutter pub add equatable` |
| `go_router` | Navigation | `flutter pub add go_router` |
| `hive` | Local database | `flutter pub add hive hive_flutter && flutter pub add dev:hive_generator` |
| `shared_preferences` | Key-value storage | `flutter pub add shared_preferences` |
| `logger` | Logging | `flutter pub add logger` |
| `intl` | Internationalization | `flutter pub add intl` |
| `path_provider` | System directories | `flutter pub add path_provider` |
| `uuid` | Unique IDs | `flutter pub add uuid` |
| `collection` | Collection utilities | `flutter pub add collection` |
| `mocktail` | Testing mocks | `flutter pub add dev:mocktail` |

**CRITICAL**: Any package not listed above requires platform verification before use.

### Verify Package Platform Support

```bash
# Before adding any unlisted package, verify support:
./scripts/check_package.sh package_name

# If unsupported on any platform, inform the developer with alternatives
```

## Code Generation Commands

**Always use commands instead of writing generated code manually:**

```bash
# Generate freezed/json_serializable code
dart run build_runner build --delete-conflicting-outputs

# Watch mode for continuous generation
dart run build_runner watch --delete-conflicting-outputs

# Generate Hive adapters (after annotating models)
dart run build_runner build

# Generate localization files
flutter gen-l10n
```

## Architecture Overview

```
lib/
 ├── core/
 │   ├── di/                 # Dependency injection setup
 │   ├── network/            # Dio client, interceptors
 │   ├── errors/             # Custom exceptions, failures
 │   ├── theme/              # App theme, colors, effects
 │   ├── widgets/            # Shared animated widgets
 │   └── utils/              # Extensions, helpers
 │
 ├── features/
 │   └── [feature_name]/
 │       ├── presentation/   # UI, providers, pages
 │       ├── domain/         # Business logic, entities
 │       └── data/           # API, DB, repositories impl
 │
 └── main.dart
```

## Dependency Flow (Strict Rule)

```
Presentation → Domain → Data
     ↓            ↓        ↓
  Widgets     UseCases   DataSources
  Providers   Entities   Models
  Pages       Repos(I)   Repos(Impl)
```

- **Domain** has ZERO external dependencies (pure Dart only)
- **Data** implements Domain interfaces
- **Presentation** uses Domain via GetIt/Riverpod

## UI Requirements (Default Behavior)

Unless the developer specifies otherwise, create **vibrant, animated UIs**:

### Mandatory Visual Effects

1. **Shadows**: Multi-layered, soft shadows on cards and containers
2. **Gradients**: Subtle gradients for depth
3. **Animations**: Page transitions, micro-interactions, loading states
4. **Hover/Press States**: Visual feedback on all interactive elements
5. **Theme**: Light/Dark mode with `ColorScheme.fromSeed()`

### Animation Patterns

```dart
// Use implicit animations for simple cases
AnimatedContainer(
  duration: const Duration(milliseconds: 300),
  curve: Curves.easeInOutCubic,
  // ...
)

// Use explicit animations for complex sequences
AnimationController + AnimatedBuilder

// Page transitions via go_router
GoRouter(
  routes: [...],
  observers: [HeroController()],
)
```

### Responsive Design

```dart
// Always use LayoutBuilder for responsive layouts
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 1200) return DesktopLayout();
    if (constraints.maxWidth > 600) return TabletLayout();
    return MobileLayout();
  },
)
```

## Testing Requirements

Every feature must include:

| Test Type | Location | Coverage |
|-----------|----------|----------|
| Unit | `test/features/[name]/domain/` | UseCases, Entities |
| Unit | `test/features/[name]/data/` | Repositories, Models |
| Widget | `test/features/[name]/presentation/` | Pages, Widgets |
| Integration | `integration_test/` | User flows |

### Test Commands

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run integration tests (specific platform)
flutter test integration_test --device-id=macos
flutter test integration_test --device-id=chrome
flutter test integration_test --device-id=linux
```

### Mock Pattern with Mocktail

```dart
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockRepo;
  late GetUserUseCase useCase;

  setUp(() {
    mockRepo = MockUserRepository();
    useCase = GetUserUseCase(mockRepo);
  });

  test('should return user when repository succeeds', () async {
    when(() => mockRepo.getUser(any())).thenAnswer(
      (_) async => const User(id: '1', name: 'Test'),
    );
    
    final result = await useCase.execute('1');
    
    expect(result, isA<User>());
    verify(() => mockRepo.getUser('1')).called(1);
  });
}
```

## Platform-Specific Considerations

### Web

- Use `kIsWeb` for web-specific code
- Lazy load heavy assets
- Consider CORS for API calls

### Desktop (macOS/Linux/Windows)

- Handle window management with `window_manager` if needed
- File system access via `path_provider`
- Keyboard shortcuts for power users

### Mobile (Android/iOS)

- Handle permissions appropriately
- Deep linking via go_router
- Push notifications setup per platform

## Workflow Checklist

Copy and track progress:

```
New Feature Progress:
- [ ] Create feature structure (./scripts/create_feature.sh)
- [ ] Define entities in domain/
- [ ] Create repository interface in domain/
- [ ] Implement use cases in domain/
- [ ] Create models in data/ (with freezed)
- [ ] Implement repository in data/
- [ ] Register dependencies in core/di/
- [ ] Build UI in presentation/
- [ ] Add animations and effects
- [ ] Write unit tests
- [ ] Write widget tests
- [ ] Test on all platforms
- [ ] Run build_runner for code gen
```

## Additional Resources

- [Architecture Details](architecture.md)
- [Package Usage Guide](packages.md)
- [Scripts Reference](scripts/README.md)

## Quick Commands Reference

```bash
# Project setup
flutter create --platforms=android,ios,web,macos,linux,windows my_app
flutter pub get

# Add all core dependencies
./scripts/setup_dependencies.sh

# Generate code
dart run build_runner build --delete-conflicting-outputs

# Run tests
flutter test
flutter test --coverage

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
```
