# Clean Architecture + Feature-First Reference

## Directory Structure

```
lib/
 ├── core/
 │   ├── di/
 │   │   ├── injection_container.dart      # GetIt setup
 │   │   └── modules/                       # Feature-specific DI modules
 │   │
 │   ├── network/
 │   │   ├── dio_client.dart               # Configured Dio instance
 │   │   ├── interceptors/
 │   │   │   ├── auth_interceptor.dart
 │   │   │   ├── logging_interceptor.dart
 │   │   │   └── error_interceptor.dart
 │   │   └── api_endpoints.dart
 │   │
 │   ├── errors/
 │   │   ├── exceptions.dart               # Custom exceptions
 │   │   └── failures.dart                 # Failure classes for domain
 │   │
 │   ├── theme/
 │   │   ├── app_theme.dart                # Light/Dark ThemeData
 │   │   ├── app_colors.dart               # Color constants
 │   │   ├── app_shadows.dart              # Shadow definitions
 │   │   ├── app_animations.dart           # Animation curves/durations
 │   │   └── theme_extensions.dart         # Custom ThemeExtensions
 │   │
 │   ├── widgets/
 │   │   ├── animated_card.dart
 │   │   ├── shimmer_loading.dart
 │   │   ├── gradient_button.dart
 │   │   └── responsive_builder.dart
 │   │
 │   └── utils/
 │       ├── extensions/
 │       ├── constants.dart
 │       └── validators.dart
 │
 ├── features/
 │   └── [feature_name]/
 │       ├── presentation/
 │       │   ├── pages/
 │       │   │   └── feature_page.dart
 │       │   ├── widgets/
 │       │   │   └── feature_widget.dart
 │       │   └── providers/
 │       │       └── feature_provider.dart
 │       │
 │       ├── domain/
 │       │   ├── entities/
 │       │   │   └── entity.dart
 │       │   ├── repositories/
 │       │   │   └── repository.dart       # Interface only
 │       │   └── usecases/
 │       │       └── usecase.dart
 │       │
 │       └── data/
 │           ├── models/
 │           │   └── model.dart            # Freezed model
 │           ├── datasources/
 │           │   ├── remote_datasource.dart
 │           │   └── local_datasource.dart
 │           └── repositories/
 │               └── repository_impl.dart  # Implementation
 │
 └── main.dart
```

## Layer Responsibilities

### Presentation Layer

**Purpose**: UI rendering, state management, user interaction handling.

**Contains**:
- Pages (screens)
- Widgets (UI components)
- Providers (Riverpod state)

**Rules**:
- Never import from `data/`
- Only depends on `domain/` entities and use cases
- Handles UI logic only (loading states, navigation)

**Example Provider**:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  return UserNotifier(ref.watch(getUserUseCaseProvider));
});

class UserNotifier extends StateNotifier<UserState> {
  final GetUserUseCase _getUserUseCase;

  UserNotifier(this._getUserUseCase) : super(const UserState.initial());

  Future<void> loadUser(String id) async {
    state = const UserState.loading();
    try {
      final user = await _getUserUseCase.execute(id);
      state = UserState.success(user);
    } catch (e) {
      state = UserState.error(e.toString());
    }
  }
}

@freezed
class UserState with _$UserState {
  const factory UserState.initial() = _Initial;
  const factory UserState.loading() = _Loading;
  const factory UserState.success(User user) = _Success;
  const factory UserState.error(String message) = _Error;
}
```

### Domain Layer

**Purpose**: Business logic, entities, use case definitions.

**Contains**:
- Entities (pure Dart classes)
- Repository interfaces
- Use cases

**Rules**:
- **ZERO external dependencies** (no Flutter, no packages except `equatable`)
- Pure Dart only
- Defines contracts that Data layer implements

**Example Entity**:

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
}
```

**Example Repository Interface**:

```dart
abstract class UserRepository {
  Future<User> getUser(String id);
  Future<List<User>> getUsers();
  Future<void> saveUser(User user);
  Future<void> deleteUser(String id);
}
```

**Example Use Case**:

```dart
class GetUserUseCase {
  final UserRepository _repository;

  GetUserUseCase(this._repository);

  Future<User> execute(String id) async {
    if (id.isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }
    return _repository.getUser(id);
  }
}
```

### Data Layer

**Purpose**: External communication, data persistence, API integration.

**Contains**:
- Models (with JSON serialization)
- Data sources (remote/local)
- Repository implementations

**Rules**:
- Implements Domain interfaces
- Converts Models to Entities
- Handles caching strategies

**Example Model (Freezed)**:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String name,
    required String email,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}

extension UserModelX on UserModel {
  User toEntity() => User(id: id, name: name, email: email);
}
```

**Example Remote DataSource**:

```dart
class UserRemoteDataSource {
  final Dio _dio;

  UserRemoteDataSource(this._dio);

  Future<UserModel> getUser(String id) async {
    final response = await _dio.get('/users/$id');
    return UserModel.fromJson(response.data);
  }

  Future<List<UserModel>> getUsers() async {
    final response = await _dio.get('/users');
    return (response.data as List)
        .map((json) => UserModel.fromJson(json))
        .toList();
  }
}
```

**Example Repository Implementation**:

```dart
class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remoteDataSource;
  final UserLocalDataSource _localDataSource;

  UserRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<User> getUser(String id) async {
    try {
      final model = await _remoteDataSource.getUser(id);
      await _localDataSource.cacheUser(model);
      return model.toEntity();
    } catch (e) {
      final cachedModel = await _localDataSource.getUser(id);
      if (cachedModel != null) return cachedModel.toEntity();
      rethrow;
    }
  }

  @override
  Future<List<User>> getUsers() async {
    final models = await _remoteDataSource.getUsers();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveUser(User user) async {
    // Implementation
  }

  @override
  Future<void> deleteUser(String id) async {
    // Implementation
  }
}
```

## Dependency Injection Setup

**core/di/injection_container.dart**:

```dart
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // Core
  sl.registerLazySingleton<Dio>(() => _createDio());

  // Features
  await _initUserFeature();
  // await _initOtherFeature();
}

Dio _createDio() {
  return Dio(BaseOptions(
    baseUrl: 'https://api.example.com',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ))
    ..interceptors.addAll([
      LogInterceptor(requestBody: true, responseBody: true),
    ]);
}

Future<void> _initUserFeature() async {
  // Data Sources
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSource(),
  );

  // Repository
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(sl(), sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetUserUseCase(sl()));
  sl.registerLazySingleton(() => GetUsersUseCase(sl()));
}
```

## Complete Flow Example

```
User taps "Load Profile" button
         ↓
ProfilePage (Presentation)
         ↓
ref.read(userProvider.notifier).loadUser('123')
         ↓
UserNotifier calls GetUserUseCase.execute('123')
         ↓
GetUserUseCase validates input, calls UserRepository.getUser('123')
         ↓
UserRepositoryImpl calls UserRemoteDataSource.getUser('123')
         ↓
UserRemoteDataSource makes HTTP request via Dio
         ↓
Response returns → UserModel.fromJson()
         ↓
UserRepositoryImpl converts UserModel → User entity
         ↓
User entity returned to UseCase → to Provider → to UI
         ↓
UserNotifier updates state = UserState.success(user)
         ↓
ProfilePage rebuilds with user data
```

## Testing Strategy per Layer

### Domain Tests

```dart
// test/features/user/domain/usecases/get_user_usecase_test.dart
void main() {
  late MockUserRepository mockRepository;
  late GetUserUseCase useCase;

  setUp(() {
    mockRepository = MockUserRepository();
    useCase = GetUserUseCase(mockRepository);
  });

  group('GetUserUseCase', () {
    test('should throw ArgumentError when id is empty', () {
      expect(
        () => useCase.execute(''),
        throwsA(isA<ArgumentError>()),
      );
      verifyNever(() => mockRepository.getUser(any()));
    });

    test('should return User when repository succeeds', () async {
      const user = User(id: '1', name: 'Test', email: 'test@test.com');
      when(() => mockRepository.getUser('1')).thenAnswer((_) async => user);

      final result = await useCase.execute('1');

      expect(result, equals(user));
      verify(() => mockRepository.getUser('1')).called(1);
    });
  });
}
```

### Data Tests

```dart
// test/features/user/data/repositories/user_repository_impl_test.dart
void main() {
  late MockUserRemoteDataSource mockRemote;
  late MockUserLocalDataSource mockLocal;
  late UserRepositoryImpl repository;

  setUp(() {
    mockRemote = MockUserRemoteDataSource();
    mockLocal = MockUserLocalDataSource();
    repository = UserRepositoryImpl(mockRemote, mockLocal);
  });

  group('getUser', () {
    test('should return User from remote and cache locally', () async {
      const model = UserModel(id: '1', name: 'Test', email: 'test@test.com');
      when(() => mockRemote.getUser('1')).thenAnswer((_) async => model);
      when(() => mockLocal.cacheUser(model)).thenAnswer((_) async {});

      final result = await repository.getUser('1');

      expect(result.id, equals('1'));
      verify(() => mockRemote.getUser('1')).called(1);
      verify(() => mockLocal.cacheUser(model)).called(1);
    });
  });
}
```

### Presentation Tests

```dart
// test/features/user/presentation/pages/profile_page_test.dart
void main() {
  late MockGetUserUseCase mockUseCase;

  setUp(() {
    mockUseCase = MockGetUserUseCase();
  });

  testWidgets('should display user name when loaded', (tester) async {
    const user = User(id: '1', name: 'John Doe', email: 'john@test.com');
    when(() => mockUseCase.execute('1')).thenAnswer((_) async => user);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          getUserUseCaseProvider.overrideWithValue(mockUseCase),
        ],
        child: const MaterialApp(home: ProfilePage(userId: '1')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('John Doe'), findsOneWidget);
  });
}
```
