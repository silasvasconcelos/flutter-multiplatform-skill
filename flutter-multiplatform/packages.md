# Approved Packages Reference

All packages listed here have been verified to work on **all 6 platforms**: Android, iOS, Web, macOS, Linux, and Windows.

## Quick Install All Core Dependencies

```bash
# Run the setup script or manually add:
./scripts/setup_dependencies.sh

# Or manually:
flutter pub add \
  get_it \
  flutter_riverpod \
  dio \
  freezed_annotation \
  json_annotation \
  equatable \
  go_router \
  hive \
  hive_flutter \
  shared_preferences \
  logger \
  intl \
  path_provider \
  uuid \
  collection

flutter pub add dev:freezed dev:json_serializable dev:build_runner dev:hive_generator dev:mocktail
```

---

## Dependency Injection

### get_it

Lightweight service locator for dependency injection.

```dart
// Setup (core/di/injection_container.dart)
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

void setupDependencies() {
  // Register singleton
  sl.registerLazySingleton<ApiClient>(() => ApiClient());
  
  // Register factory (new instance each time)
  sl.registerFactory<HomeViewModel>(() => HomeViewModel(sl()));
}

// Usage anywhere in the app
final apiClient = sl<ApiClient>();
```

---

## State Management

### flutter_riverpod

Type-safe, compile-time verified state management.

```dart
// Define a provider
final counterProvider = StateNotifierProvider<CounterNotifier, int>((ref) {
  return CounterNotifier();
});

class CounterNotifier extends StateNotifier<int> {
  CounterNotifier() : super(0);
  
  void increment() => state++;
  void decrement() => state--;
}

// Use in widgets
class CounterPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);
    
    return Text('Count: $count');
  }
}

// Async data provider
final usersProvider = FutureProvider<List<User>>((ref) async {
  final repository = ref.watch(userRepositoryProvider);
  return repository.getUsers();
});
```

---

## Networking

### dio

Powerful HTTP client with interceptors.

```dart
// Setup (core/network/dio_client.dart)
import 'package:dio/dio.dart';

Dio createDio() {
  return Dio(BaseOptions(
    baseUrl: 'https://api.example.com',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json'},
  ))
    ..interceptors.addAll([
      LogInterceptor(
        requestBody: true,
        responseBody: true,
      ),
      // Custom auth interceptor
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            // Handle token refresh
          }
          handler.next(error);
        },
      ),
    ]);
}

// Usage
final response = await dio.get('/users');
final response = await dio.post('/users', data: {'name': 'John'});
```

---

## Code Generation

### freezed + json_serializable

Immutable classes with JSON serialization.

```dart
// user_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String name,
    @JsonKey(name: 'email_address') required String email,
    @Default(false) bool isActive,
    DateTime? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}

// State with freezed (loading/success/error pattern)
@freezed
class UserState with _$UserState {
  const factory UserState.initial() = _Initial;
  const factory UserState.loading() = _Loading;
  const factory UserState.success(UserModel user) = _Success;
  const factory UserState.error(String message) = _Error;
}

// Usage with pattern matching
state.when(
  initial: () => const SizedBox(),
  loading: () => const CircularProgressIndicator(),
  success: (user) => Text(user.name),
  error: (msg) => Text('Error: $msg'),
);
```

**Generate code:**
```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Value Equality

### equatable

Simplify value equality for entities.

```dart
import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;

  const User({
    required this.id,
    required this.name,
    required this.email,
  });

  @override
  List<Object?> get props => [id, name, email];

  // Optional: for debugging
  @override
  bool? get stringify => true;
}

// Now these are equal:
const user1 = User(id: '1', name: 'John', email: 'john@test.com');
const user2 = User(id: '1', name: 'John', email: 'john@test.com');
print(user1 == user2); // true
```

---

## Navigation

### go_router

Declarative routing with deep linking support.

```dart
import 'package:go_router/go_router.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomePage(),
      routes: [
        GoRoute(
          path: 'users/:id',
          name: 'user-detail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return UserDetailPage(userId: id);
          },
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],
  redirect: (context, state) {
    final isLoggedIn = /* check auth state */;
    if (!isLoggedIn && state.matchedLocation != '/login') {
      return '/login';
    }
    return null;
  },
);

// Usage
context.go('/users/123');
context.goNamed('user-detail', pathParameters: {'id': '123'});
context.push('/settings');
context.pop();

// In MaterialApp
MaterialApp.router(
  routerConfig: router,
);
```

---

## Local Storage

### hive

Fast, lightweight NoSQL database.

```dart
// Initialize (in main.dart)
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  
  // Register adapters (generated by hive_generator)
  Hive.registerAdapter(UserModelAdapter());
  
  // Open boxes
  await Hive.openBox<UserModel>('users');
  
  runApp(const MyApp());
}

// Model with Hive annotations
@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  UserModel({required this.id, required this.name});
}

// Usage
final box = Hive.box<UserModel>('users');
await box.put('user_1', UserModel(id: '1', name: 'John'));
final user = box.get('user_1');
await box.delete('user_1');
```

### shared_preferences

Simple key-value storage.

```dart
import 'package:shared_preferences/shared_preferences.dart';

// Save
final prefs = await SharedPreferences.getInstance();
await prefs.setString('auth_token', 'abc123');
await prefs.setBool('dark_mode', true);
await prefs.setInt('counter', 42);

// Read
final token = prefs.getString('auth_token');
final darkMode = prefs.getBool('dark_mode') ?? false;

// Remove
await prefs.remove('auth_token');
```

---

## Logging

### logger

Pretty console logging.

```dart
import 'package:logger/logger.dart';

final logger = Logger(
  printer: PrettyPrinter(
    methodCount: 2,
    errorMethodCount: 8,
    lineLength: 120,
    colors: true,
    printEmojis: true,
  ),
);

// Usage
logger.d('Debug message');
logger.i('Info message');
logger.w('Warning message');
logger.e('Error message', error: exception, stackTrace: stackTrace);
```

---

## Internationalization

### intl

Date formatting, number formatting, and i18n.

```dart
import 'package:intl/intl.dart';

// Date formatting
final date = DateTime.now();
print(DateFormat.yMMMd().format(date)); // "Jan 15, 2024"
print(DateFormat('yyyy-MM-dd').format(date)); // "2024-01-15"

// Number formatting
print(NumberFormat.currency(symbol: '\$').format(1234.56)); // "\$1,234.56"
print(NumberFormat.compact().format(1234567)); // "1.2M"

// For full i18n, use flutter_localizations and gen-l10n
```

---

## Utilities

### path_provider

Access system directories.

```dart
import 'package:path_provider/path_provider.dart';

// App documents directory (persistent)
final docsDir = await getApplicationDocumentsDirectory();

// Temporary directory (may be cleared)
final tempDir = await getTemporaryDirectory();

// App support directory
final supportDir = await getApplicationSupportDirectory();
```

### uuid

Generate unique identifiers.

```dart
import 'package:uuid/uuid.dart';

const uuid = Uuid();
final id = uuid.v4(); // "110ec58a-a0f2-4ac4-8393-c866d813b8d1"
```

### collection

Extended collection utilities.

```dart
import 'package:collection/collection.dart';

final list = [1, 2, 3, 4, 5];

// First where or null (no exception)
final found = list.firstWhereOrNull((e) => e > 10); // null

// Group by
final users = [User('Alice', 25), User('Bob', 25), User('Charlie', 30)];
final grouped = groupBy(users, (u) => u.age);
// {25: [Alice, Bob], 30: [Charlie]}

// Sorted
final sorted = list.sorted((a, b) => b.compareTo(a)); // [5, 4, 3, 2, 1]
```

---

## Testing

### mocktail

Create mocks without code generation.

```dart
import 'package:mocktail/mocktail.dart';
import 'package:flutter_test/flutter_test.dart';

// Create mock class
class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockRepository;

  setUp(() {
    mockRepository = MockUserRepository();
  });

  test('should fetch user', () async {
    // Arrange
    const user = User(id: '1', name: 'Test');
    when(() => mockRepository.getUser('1'))
        .thenAnswer((_) async => user);

    // Act
    final result = await mockRepository.getUser('1');

    // Assert
    expect(result, equals(user));
    verify(() => mockRepository.getUser('1')).called(1);
  });

  test('should throw on error', () async {
    when(() => mockRepository.getUser(any()))
        .thenThrow(Exception('Not found'));

    expect(
      () => mockRepository.getUser('999'),
      throwsA(isA<Exception>()),
    );
  });
}
```

---

## Adding Unlisted Packages

Before using any package not listed above:

1. **Check platform support** on pub.dev
2. **Verify all 6 platforms**: Android, iOS, Web, macOS, Linux, Windows
3. **If unsupported**, inform the developer with alternatives
4. **Document** any platform-specific workarounds needed

```bash
# Use the verification script
./scripts/check_package.sh package_name
```
