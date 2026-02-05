#!/bin/bash
#
# create_feature.sh
# Generate a new feature with Clean Architecture structure
#
# Usage: ./scripts/create_feature.sh feature_name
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
    echo -e "${RED}Error: Feature name is required${NC}"
    echo "Usage: ./scripts/create_feature.sh feature_name"
    exit 1
fi

FEATURE_NAME=$1
FEATURE_NAME_SNAKE=$(echo "$FEATURE_NAME" | sed 's/\([A-Z]\)/_\L\1/g' | sed 's/^_//')
FEATURE_NAME_PASCAL=$(echo "$FEATURE_NAME_SNAKE" | sed -r 's/(^|_)([a-z])/\U\2/g')

echo -e "${BLUE}🚀 Creating feature: ${FEATURE_NAME_SNAKE}${NC}"
echo ""

# Check if we're in a Flutter project
if [ ! -f "pubspec.yaml" ]; then
    echo -e "${RED}Error: pubspec.yaml not found. Are you in a Flutter project directory?${NC}"
    exit 1
fi

# Get project name
PROJECT_NAME=$(grep "^name:" pubspec.yaml | sed 's/name: //')

# Feature base path
FEATURE_PATH="lib/features/${FEATURE_NAME_SNAKE}"
TEST_PATH="test/features/${FEATURE_NAME_SNAKE}"

# Check if feature already exists
if [ -d "$FEATURE_PATH" ]; then
    echo -e "${YELLOW}Warning: Feature '${FEATURE_NAME_SNAKE}' already exists${NC}"
    read -p "Do you want to overwrite? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo "📁 Creating directory structure..."

# Create directories
mkdir -p "${FEATURE_PATH}/presentation/pages"
mkdir -p "${FEATURE_PATH}/presentation/widgets"
mkdir -p "${FEATURE_PATH}/presentation/providers"
mkdir -p "${FEATURE_PATH}/domain/entities"
mkdir -p "${FEATURE_PATH}/domain/repositories"
mkdir -p "${FEATURE_PATH}/domain/usecases"
mkdir -p "${FEATURE_PATH}/data/models"
mkdir -p "${FEATURE_PATH}/data/datasources"
mkdir -p "${FEATURE_PATH}/data/repositories"

# Create test directories
mkdir -p "${TEST_PATH}/domain/usecases"
mkdir -p "${TEST_PATH}/data/repositories"
mkdir -p "${TEST_PATH}/presentation"

echo -e "${GREEN}✓ Directories created${NC}"

echo ""
echo "📝 Creating template files..."

# ==================== DOMAIN LAYER ====================

# Entity
cat > "${FEATURE_PATH}/domain/entities/${FEATURE_NAME_SNAKE}_entity.dart" << EOF
import 'package:equatable/equatable.dart';

/// Entity for ${FEATURE_NAME_PASCAL} feature.
class ${FEATURE_NAME_PASCAL}Entity extends Equatable {
  final String id;
  // Add more fields as needed

  const ${FEATURE_NAME_PASCAL}Entity({
    required this.id,
  });

  @override
  List<Object?> get props => [id];
}
EOF

# Repository interface
cat > "${FEATURE_PATH}/domain/repositories/${FEATURE_NAME_SNAKE}_repository.dart" << EOF
import '../entities/${FEATURE_NAME_SNAKE}_entity.dart';

/// Repository interface for ${FEATURE_NAME_PASCAL} feature.
/// 
/// This is a contract that the data layer must implement.
abstract class ${FEATURE_NAME_PASCAL}Repository {
  /// Fetches a single ${FEATURE_NAME_PASCAL} by ID.
  Future<${FEATURE_NAME_PASCAL}Entity> get${FEATURE_NAME_PASCAL}(String id);

  /// Fetches all ${FEATURE_NAME_PASCAL} items.
  Future<List<${FEATURE_NAME_PASCAL}Entity>> getAll${FEATURE_NAME_PASCAL}s();

  /// Saves a ${FEATURE_NAME_PASCAL}.
  Future<void> save${FEATURE_NAME_PASCAL}(${FEATURE_NAME_PASCAL}Entity entity);

  /// Deletes a ${FEATURE_NAME_PASCAL} by ID.
  Future<void> delete${FEATURE_NAME_PASCAL}(String id);
}
EOF

# Use case
cat > "${FEATURE_PATH}/domain/usecases/get_${FEATURE_NAME_SNAKE}_usecase.dart" << EOF
import '../entities/${FEATURE_NAME_SNAKE}_entity.dart';
import '../repositories/${FEATURE_NAME_SNAKE}_repository.dart';

/// Use case for fetching a ${FEATURE_NAME_PASCAL}.
class Get${FEATURE_NAME_PASCAL}UseCase {
  final ${FEATURE_NAME_PASCAL}Repository _repository;

  Get${FEATURE_NAME_PASCAL}UseCase(this._repository);

  /// Executes the use case.
  /// 
  /// Throws [ArgumentError] if [id] is empty.
  Future<${FEATURE_NAME_PASCAL}Entity> execute(String id) async {
    if (id.isEmpty) {
      throw ArgumentError('ID cannot be empty');
    }
    return _repository.get${FEATURE_NAME_PASCAL}(id);
  }
}
EOF

cat > "${FEATURE_PATH}/domain/usecases/get_all_${FEATURE_NAME_SNAKE}s_usecase.dart" << EOF
import '../entities/${FEATURE_NAME_SNAKE}_entity.dart';
import '../repositories/${FEATURE_NAME_SNAKE}_repository.dart';

/// Use case for fetching all ${FEATURE_NAME_PASCAL} items.
class GetAll${FEATURE_NAME_PASCAL}sUseCase {
  final ${FEATURE_NAME_PASCAL}Repository _repository;

  GetAll${FEATURE_NAME_PASCAL}sUseCase(this._repository);

  /// Executes the use case.
  Future<List<${FEATURE_NAME_PASCAL}Entity>> execute() async {
    return _repository.getAll${FEATURE_NAME_PASCAL}s();
  }
}
EOF

# ==================== DATA LAYER ====================

# Model with Freezed
cat > "${FEATURE_PATH}/data/models/${FEATURE_NAME_SNAKE}_model.dart" << EOF
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/${FEATURE_NAME_SNAKE}_entity.dart';

part '${FEATURE_NAME_SNAKE}_model.freezed.dart';
part '${FEATURE_NAME_SNAKE}_model.g.dart';

/// Data model for ${FEATURE_NAME_PASCAL}.
@freezed
class ${FEATURE_NAME_PASCAL}Model with _\$${FEATURE_NAME_PASCAL}Model {
  const ${FEATURE_NAME_PASCAL}Model._();

  const factory ${FEATURE_NAME_PASCAL}Model({
    required String id,
    // Add more fields as needed
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _${FEATURE_NAME_PASCAL}Model;

  factory ${FEATURE_NAME_PASCAL}Model.fromJson(Map<String, dynamic> json) =>
      _\$${FEATURE_NAME_PASCAL}ModelFromJson(json);

  /// Converts this model to a domain entity.
  ${FEATURE_NAME_PASCAL}Entity toEntity() => ${FEATURE_NAME_PASCAL}Entity(id: id);

  /// Creates a model from a domain entity.
  factory ${FEATURE_NAME_PASCAL}Model.fromEntity(${FEATURE_NAME_PASCAL}Entity entity) {
    return ${FEATURE_NAME_PASCAL}Model(id: entity.id);
  }
}
EOF

# Remote datasource
cat > "${FEATURE_PATH}/data/datasources/${FEATURE_NAME_SNAKE}_remote_datasource.dart" << EOF
import 'package:dio/dio.dart';
import '../models/${FEATURE_NAME_SNAKE}_model.dart';

/// Remote data source for ${FEATURE_NAME_PASCAL} feature.
class ${FEATURE_NAME_PASCAL}RemoteDataSource {
  final Dio _dio;

  ${FEATURE_NAME_PASCAL}RemoteDataSource(this._dio);

  /// Fetches a ${FEATURE_NAME_PASCAL} from the API.
  Future<${FEATURE_NAME_PASCAL}Model> get${FEATURE_NAME_PASCAL}(String id) async {
    final response = await _dio.get('/${FEATURE_NAME_SNAKE}s/\$id');
    return ${FEATURE_NAME_PASCAL}Model.fromJson(response.data);
  }

  /// Fetches all ${FEATURE_NAME_PASCAL} items from the API.
  Future<List<${FEATURE_NAME_PASCAL}Model>> getAll${FEATURE_NAME_PASCAL}s() async {
    final response = await _dio.get('/${FEATURE_NAME_SNAKE}s');
    return (response.data as List)
        .map((json) => ${FEATURE_NAME_PASCAL}Model.fromJson(json))
        .toList();
  }

  /// Saves a ${FEATURE_NAME_PASCAL} to the API.
  Future<void> save${FEATURE_NAME_PASCAL}(${FEATURE_NAME_PASCAL}Model model) async {
    await _dio.post('/${FEATURE_NAME_SNAKE}s', data: model.toJson());
  }

  /// Deletes a ${FEATURE_NAME_PASCAL} from the API.
  Future<void> delete${FEATURE_NAME_PASCAL}(String id) async {
    await _dio.delete('/${FEATURE_NAME_SNAKE}s/\$id');
  }
}
EOF

# Local datasource
cat > "${FEATURE_PATH}/data/datasources/${FEATURE_NAME_SNAKE}_local_datasource.dart" << EOF
import 'package:hive/hive.dart';
import '../models/${FEATURE_NAME_SNAKE}_model.dart';

/// Local data source for ${FEATURE_NAME_PASCAL} feature.
class ${FEATURE_NAME_PASCAL}LocalDataSource {
  static const String _boxName = '${FEATURE_NAME_SNAKE}s';

  Future<Box<Map>> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return Hive.openBox<Map>(_boxName);
    }
    return Hive.box<Map>(_boxName);
  }

  /// Gets a cached ${FEATURE_NAME_PASCAL}.
  Future<${FEATURE_NAME_PASCAL}Model?> get${FEATURE_NAME_PASCAL}(String id) async {
    final box = await _getBox();
    final data = box.get(id);
    if (data == null) return null;
    return ${FEATURE_NAME_PASCAL}Model.fromJson(Map<String, dynamic>.from(data));
  }

  /// Caches a ${FEATURE_NAME_PASCAL}.
  Future<void> cache${FEATURE_NAME_PASCAL}(${FEATURE_NAME_PASCAL}Model model) async {
    final box = await _getBox();
    await box.put(model.id, model.toJson());
  }

  /// Deletes a cached ${FEATURE_NAME_PASCAL}.
  Future<void> delete${FEATURE_NAME_PASCAL}(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }

  /// Clears all cached data.
  Future<void> clearCache() async {
    final box = await _getBox();
    await box.clear();
  }
}
EOF

# Repository implementation
cat > "${FEATURE_PATH}/data/repositories/${FEATURE_NAME_SNAKE}_repository_impl.dart" << EOF
import '../../domain/entities/${FEATURE_NAME_SNAKE}_entity.dart';
import '../../domain/repositories/${FEATURE_NAME_SNAKE}_repository.dart';
import '../datasources/${FEATURE_NAME_SNAKE}_remote_datasource.dart';
import '../datasources/${FEATURE_NAME_SNAKE}_local_datasource.dart';
import '../models/${FEATURE_NAME_SNAKE}_model.dart';

/// Implementation of [${FEATURE_NAME_PASCAL}Repository].
class ${FEATURE_NAME_PASCAL}RepositoryImpl implements ${FEATURE_NAME_PASCAL}Repository {
  final ${FEATURE_NAME_PASCAL}RemoteDataSource _remoteDataSource;
  final ${FEATURE_NAME_PASCAL}LocalDataSource _localDataSource;

  ${FEATURE_NAME_PASCAL}RepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  @override
  Future<${FEATURE_NAME_PASCAL}Entity> get${FEATURE_NAME_PASCAL}(String id) async {
    try {
      final model = await _remoteDataSource.get${FEATURE_NAME_PASCAL}(id);
      await _localDataSource.cache${FEATURE_NAME_PASCAL}(model);
      return model.toEntity();
    } catch (e) {
      // Try to get from cache on network error
      final cached = await _localDataSource.get${FEATURE_NAME_PASCAL}(id);
      if (cached != null) return cached.toEntity();
      rethrow;
    }
  }

  @override
  Future<List<${FEATURE_NAME_PASCAL}Entity>> getAll${FEATURE_NAME_PASCAL}s() async {
    final models = await _remoteDataSource.getAll${FEATURE_NAME_PASCAL}s();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> save${FEATURE_NAME_PASCAL}(${FEATURE_NAME_PASCAL}Entity entity) async {
    final model = ${FEATURE_NAME_PASCAL}Model.fromEntity(entity);
    await _remoteDataSource.save${FEATURE_NAME_PASCAL}(model);
    await _localDataSource.cache${FEATURE_NAME_PASCAL}(model);
  }

  @override
  Future<void> delete${FEATURE_NAME_PASCAL}(String id) async {
    await _remoteDataSource.delete${FEATURE_NAME_PASCAL}(id);
    await _localDataSource.delete${FEATURE_NAME_PASCAL}(id);
  }
}
EOF

# ==================== PRESENTATION LAYER ====================

# Provider with state
cat > "${FEATURE_PATH}/presentation/providers/${FEATURE_NAME_SNAKE}_provider.dart" << EOF
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/${FEATURE_NAME_SNAKE}_entity.dart';
import '../../domain/usecases/get_${FEATURE_NAME_SNAKE}_usecase.dart';
import '../../domain/usecases/get_all_${FEATURE_NAME_SNAKE}s_usecase.dart';

part '${FEATURE_NAME_SNAKE}_provider.freezed.dart';

/// State for ${FEATURE_NAME_PASCAL} feature.
@freezed
class ${FEATURE_NAME_PASCAL}State with _\$${FEATURE_NAME_PASCAL}State {
  const factory ${FEATURE_NAME_PASCAL}State.initial() = _Initial;
  const factory ${FEATURE_NAME_PASCAL}State.loading() = _Loading;
  const factory ${FEATURE_NAME_PASCAL}State.success(List<${FEATURE_NAME_PASCAL}Entity> items) = _Success;
  const factory ${FEATURE_NAME_PASCAL}State.error(String message) = _Error;
}

/// Notifier for ${FEATURE_NAME_PASCAL} state.
class ${FEATURE_NAME_PASCAL}Notifier extends StateNotifier<${FEATURE_NAME_PASCAL}State> {
  final Get${FEATURE_NAME_PASCAL}UseCase _get${FEATURE_NAME_PASCAL}UseCase;
  final GetAll${FEATURE_NAME_PASCAL}sUseCase _getAll${FEATURE_NAME_PASCAL}sUseCase;

  ${FEATURE_NAME_PASCAL}Notifier(
    this._get${FEATURE_NAME_PASCAL}UseCase,
    this._getAll${FEATURE_NAME_PASCAL}sUseCase,
  ) : super(const ${FEATURE_NAME_PASCAL}State.initial());

  /// Loads all ${FEATURE_NAME_PASCAL} items.
  Future<void> loadAll() async {
    state = const ${FEATURE_NAME_PASCAL}State.loading();
    try {
      final items = await _getAll${FEATURE_NAME_PASCAL}sUseCase.execute();
      state = ${FEATURE_NAME_PASCAL}State.success(items);
    } catch (e) {
      state = ${FEATURE_NAME_PASCAL}State.error(e.toString());
    }
  }

  /// Loads a single ${FEATURE_NAME_PASCAL} by ID.
  Future<void> load(String id) async {
    state = const ${FEATURE_NAME_PASCAL}State.loading();
    try {
      final item = await _get${FEATURE_NAME_PASCAL}UseCase.execute(id);
      state = ${FEATURE_NAME_PASCAL}State.success([item]);
    } catch (e) {
      state = ${FEATURE_NAME_PASCAL}State.error(e.toString());
    }
  }
}

// TODO: Register this provider after setting up DI
// final ${FEATURE_NAME_SNAKE}Provider = StateNotifierProvider<${FEATURE_NAME_PASCAL}Notifier, ${FEATURE_NAME_PASCAL}State>((ref) {
//   return ${FEATURE_NAME_PASCAL}Notifier(
//     ref.watch(get${FEATURE_NAME_PASCAL}UseCaseProvider),
//     ref.watch(getAll${FEATURE_NAME_PASCAL}sUseCaseProvider),
//   );
// });
EOF

# Main page
cat > "${FEATURE_PATH}/presentation/pages/${FEATURE_NAME_SNAKE}_page.dart" << EOF
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../core/widgets/shimmer_loading.dart';
// import '../providers/${FEATURE_NAME_SNAKE}_provider.dart';

/// Main page for ${FEATURE_NAME_PASCAL} feature.
class ${FEATURE_NAME_PASCAL}Page extends ConsumerStatefulWidget {
  const ${FEATURE_NAME_PASCAL}Page({super.key});

  @override
  ConsumerState<${FEATURE_NAME_PASCAL}Page> createState() => _${FEATURE_NAME_PASCAL}PageState();
}

class _${FEATURE_NAME_PASCAL}PageState extends ConsumerState<${FEATURE_NAME_PASCAL}Page>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: AppAnimations.enterCurve,
    );
    _animationController.forward();
    
    // TODO: Load data
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   ref.read(${FEATURE_NAME_SNAKE}Provider.notifier).loadAll();
    // });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Watch provider state
    // final state = ref.watch(${FEATURE_NAME_SNAKE}Provider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('${FEATURE_NAME_PASCAL}'),
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    // TODO: Replace with actual state handling
    // return state.when(
    //   initial: () => const Center(child: Text('Welcome')),
    //   loading: () => _buildLoading(),
    //   success: (items) => _buildSuccess(items),
    //   error: (message) => _buildError(message),
    // );
    
    return const Center(
      child: Text('${FEATURE_NAME_PASCAL} Page - Configure your content here'),
    );
  }

  Widget _buildLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ShimmerLoading(
            height: 80,
            borderRadius: BorderRadius.circular(16),
          ),
        );
      },
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Retry
              // ref.read(${FEATURE_NAME_SNAKE}Provider.notifier).loadAll();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
EOF

# Item widget
cat > "${FEATURE_PATH}/presentation/widgets/${FEATURE_NAME_SNAKE}_item.dart" << EOF
import 'package:flutter/material.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../core/widgets/animated_card.dart';
import '../../domain/entities/${FEATURE_NAME_SNAKE}_entity.dart';

/// Widget for displaying a single ${FEATURE_NAME_PASCAL} item.
class ${FEATURE_NAME_PASCAL}Item extends StatelessWidget {
  final ${FEATURE_NAME_PASCAL}Entity item;
  final VoidCallback? onTap;

  const ${FEATURE_NAME_PASCAL}Item({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCard(
      onTap: onTap,
      child: Row(
        children: [
          // Icon or Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.article,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Item \${item.id}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Description for \${item.id}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          // Trailing icon
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
EOF

# ==================== TEST FILES ====================

# Use case test
cat > "${TEST_PATH}/domain/usecases/get_${FEATURE_NAME_SNAKE}_usecase_test.dart" << EOF
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:${PROJECT_NAME}/features/${FEATURE_NAME_SNAKE}/domain/entities/${FEATURE_NAME_SNAKE}_entity.dart';
import 'package:${PROJECT_NAME}/features/${FEATURE_NAME_SNAKE}/domain/repositories/${FEATURE_NAME_SNAKE}_repository.dart';
import 'package:${PROJECT_NAME}/features/${FEATURE_NAME_SNAKE}/domain/usecases/get_${FEATURE_NAME_SNAKE}_usecase.dart';

class Mock${FEATURE_NAME_PASCAL}Repository extends Mock implements ${FEATURE_NAME_PASCAL}Repository {}

void main() {
  late Mock${FEATURE_NAME_PASCAL}Repository mockRepository;
  late Get${FEATURE_NAME_PASCAL}UseCase useCase;

  setUp(() {
    mockRepository = Mock${FEATURE_NAME_PASCAL}Repository();
    useCase = Get${FEATURE_NAME_PASCAL}UseCase(mockRepository);
  });

  group('Get${FEATURE_NAME_PASCAL}UseCase', () {
    test('should throw ArgumentError when id is empty', () {
      expect(
        () => useCase.execute(''),
        throwsA(isA<ArgumentError>()),
      );
      verifyNever(() => mockRepository.get${FEATURE_NAME_PASCAL}(any()));
    });

    test('should return entity when repository succeeds', () async {
      // Arrange
      const entity = ${FEATURE_NAME_PASCAL}Entity(id: '1');
      when(() => mockRepository.get${FEATURE_NAME_PASCAL}('1'))
          .thenAnswer((_) async => entity);

      // Act
      final result = await useCase.execute('1');

      // Assert
      expect(result, equals(entity));
      verify(() => mockRepository.get${FEATURE_NAME_PASCAL}('1')).called(1);
    });

    test('should propagate exception when repository fails', () async {
      // Arrange
      when(() => mockRepository.get${FEATURE_NAME_PASCAL}(any()))
          .thenThrow(Exception('Network error'));

      // Act & Assert
      expect(
        () => useCase.execute('1'),
        throwsA(isA<Exception>()),
      );
    });
  });
}
EOF

# Repository test
cat > "${TEST_PATH}/data/repositories/${FEATURE_NAME_SNAKE}_repository_impl_test.dart" << EOF
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:${PROJECT_NAME}/features/${FEATURE_NAME_SNAKE}/data/datasources/${FEATURE_NAME_SNAKE}_remote_datasource.dart';
import 'package:${PROJECT_NAME}/features/${FEATURE_NAME_SNAKE}/data/datasources/${FEATURE_NAME_SNAKE}_local_datasource.dart';
import 'package:${PROJECT_NAME}/features/${FEATURE_NAME_SNAKE}/data/models/${FEATURE_NAME_SNAKE}_model.dart';
import 'package:${PROJECT_NAME}/features/${FEATURE_NAME_SNAKE}/data/repositories/${FEATURE_NAME_SNAKE}_repository_impl.dart';

class Mock${FEATURE_NAME_PASCAL}RemoteDataSource extends Mock implements ${FEATURE_NAME_PASCAL}RemoteDataSource {}

class Mock${FEATURE_NAME_PASCAL}LocalDataSource extends Mock implements ${FEATURE_NAME_PASCAL}LocalDataSource {}

void main() {
  late Mock${FEATURE_NAME_PASCAL}RemoteDataSource mockRemote;
  late Mock${FEATURE_NAME_PASCAL}LocalDataSource mockLocal;
  late ${FEATURE_NAME_PASCAL}RepositoryImpl repository;

  setUp(() {
    mockRemote = Mock${FEATURE_NAME_PASCAL}RemoteDataSource();
    mockLocal = Mock${FEATURE_NAME_PASCAL}LocalDataSource();
    repository = ${FEATURE_NAME_PASCAL}RepositoryImpl(mockRemote, mockLocal);
  });

  group('get${FEATURE_NAME_PASCAL}', () {
    const model = ${FEATURE_NAME_PASCAL}Model(id: '1');

    test('should return entity from remote and cache locally', () async {
      // Arrange
      when(() => mockRemote.get${FEATURE_NAME_PASCAL}('1'))
          .thenAnswer((_) async => model);
      when(() => mockLocal.cache${FEATURE_NAME_PASCAL}(model))
          .thenAnswer((_) async {});

      // Act
      final result = await repository.get${FEATURE_NAME_PASCAL}('1');

      // Assert
      expect(result.id, equals('1'));
      verify(() => mockRemote.get${FEATURE_NAME_PASCAL}('1')).called(1);
      verify(() => mockLocal.cache${FEATURE_NAME_PASCAL}(model)).called(1);
    });

    test('should return cached entity when remote fails', () async {
      // Arrange
      when(() => mockRemote.get${FEATURE_NAME_PASCAL}('1'))
          .thenThrow(Exception('Network error'));
      when(() => mockLocal.get${FEATURE_NAME_PASCAL}('1'))
          .thenAnswer((_) async => model);

      // Act
      final result = await repository.get${FEATURE_NAME_PASCAL}('1');

      // Assert
      expect(result.id, equals('1'));
      verify(() => mockRemote.get${FEATURE_NAME_PASCAL}('1')).called(1);
      verify(() => mockLocal.get${FEATURE_NAME_PASCAL}('1')).called(1);
    });
  });
}
EOF

echo -e "${GREEN}✓ Template files created${NC}"

# DI module suggestion
echo ""
echo "📝 Creating DI module..."

mkdir -p "lib/core/di/modules"

cat > "lib/core/di/modules/${FEATURE_NAME_SNAKE}_module.dart" << EOF
import 'package:get_it/get_it.dart';
import '../../../features/${FEATURE_NAME_SNAKE}/data/datasources/${FEATURE_NAME_SNAKE}_remote_datasource.dart';
import '../../../features/${FEATURE_NAME_SNAKE}/data/datasources/${FEATURE_NAME_SNAKE}_local_datasource.dart';
import '../../../features/${FEATURE_NAME_SNAKE}/data/repositories/${FEATURE_NAME_SNAKE}_repository_impl.dart';
import '../../../features/${FEATURE_NAME_SNAKE}/domain/repositories/${FEATURE_NAME_SNAKE}_repository.dart';
import '../../../features/${FEATURE_NAME_SNAKE}/domain/usecases/get_${FEATURE_NAME_SNAKE}_usecase.dart';
import '../../../features/${FEATURE_NAME_SNAKE}/domain/usecases/get_all_${FEATURE_NAME_SNAKE}s_usecase.dart';

/// Dependency injection module for ${FEATURE_NAME_PASCAL} feature.
Future<void> init${FEATURE_NAME_PASCAL}Module(GetIt sl) async {
  // Data Sources
  sl.registerLazySingleton<${FEATURE_NAME_PASCAL}RemoteDataSource>(
    () => ${FEATURE_NAME_PASCAL}RemoteDataSource(sl()),
  );
  sl.registerLazySingleton<${FEATURE_NAME_PASCAL}LocalDataSource>(
    () => ${FEATURE_NAME_PASCAL}LocalDataSource(),
  );

  // Repository
  sl.registerLazySingleton<${FEATURE_NAME_PASCAL}Repository>(
    () => ${FEATURE_NAME_PASCAL}RepositoryImpl(sl(), sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => Get${FEATURE_NAME_PASCAL}UseCase(sl()));
  sl.registerLazySingleton(() => GetAll${FEATURE_NAME_PASCAL}sUseCase(sl()));
}
EOF

echo -e "${GREEN}✓ DI module created${NC}"

echo ""
echo -e "${GREEN}✅ Feature '${FEATURE_NAME_SNAKE}' created successfully!${NC}"
echo ""
echo "Next steps:"
echo "  1. Run build_runner: dart run build_runner build --delete-conflicting-outputs"
echo "  2. Register DI module in lib/core/di/injection_container.dart:"
echo "     import 'modules/${FEATURE_NAME_SNAKE}_module.dart';"
echo "     await init${FEATURE_NAME_PASCAL}Module(sl);"
echo "  3. Add route in go_router configuration"
echo "  4. Customize entity fields and update models"
echo "  5. Run tests: flutter test test/features/${FEATURE_NAME_SNAKE}/"
echo ""
