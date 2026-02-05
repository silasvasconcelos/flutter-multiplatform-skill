#!/bin/bash
#
# setup_project.sh
# Initialize a Flutter project with Clean Architecture structure and dependencies
#

set -e

echo "🚀 Setting up Flutter Multiplatform Project..."
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if we're in a Flutter project
if [ ! -f "pubspec.yaml" ]; then
    echo -e "${RED}Error: pubspec.yaml not found. Are you in a Flutter project directory?${NC}"
    exit 1
fi

# Get project name from pubspec
PROJECT_NAME=$(grep "^name:" pubspec.yaml | sed 's/name: //')
echo -e "${GREEN}Project: ${PROJECT_NAME}${NC}"
echo ""

# Step 1: Add dependencies
echo "📦 Adding dependencies..."
./scripts/setup_dependencies.sh

# Step 2: Create directory structure
echo ""
echo "📁 Creating directory structure..."

# Core directories
mkdir -p lib/core/di/modules
mkdir -p lib/core/network/interceptors
mkdir -p lib/core/errors
mkdir -p lib/core/theme
mkdir -p lib/core/widgets
mkdir -p lib/core/utils/extensions

# Test directories
mkdir -p test/core
mkdir -p test/features
mkdir -p integration_test

echo -e "${GREEN}✓ Directory structure created${NC}"

# Step 3: Create core files
echo ""
echo "📝 Creating core files..."

# Injection container
cat > lib/core/di/injection_container.dart << 'EOF'
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import '../network/dio_client.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // Core
  sl.registerLazySingleton<Dio>(() => createDio());
  
  // Features - Add feature modules here
  // await _initAuthFeature();
  // await _initHomeFeature();
}
EOF

# Dio client
cat > lib/core/network/dio_client.dart << 'EOF'
import 'package:dio/dio.dart';
import 'interceptors/logging_interceptor.dart';

const String baseUrl = 'https://api.example.com';

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.addAll([
    LoggingInterceptor(),
    // Add more interceptors as needed
  ]);

  return dio;
}
EOF

# Logging interceptor
cat > lib/core/network/interceptors/logging_interceptor.dart << 'EOF'
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class LoggingInterceptor extends Interceptor {
  final _logger = Logger(
    printer: PrettyPrinter(methodCount: 0),
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.i('REQUEST[${options.method}] => PATH: ${options.path}');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.i('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e('ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}');
    super.onError(err, handler);
  }
}
EOF

# Custom exceptions
cat > lib/core/errors/exceptions.dart << 'EOF'
/// Base exception for the application.
abstract class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message (code: $code)';
}

/// Exception thrown when a network request fails.
class NetworkException extends AppException {
  final int? statusCode;

  const NetworkException(
    super.message, {
    this.statusCode,
    super.code,
  });
}

/// Exception thrown when a cache operation fails.
class CacheException extends AppException {
  const CacheException(super.message, {super.code});
}

/// Exception thrown when authentication fails.
class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

/// Exception thrown when validation fails.
class ValidationException extends AppException {
  const ValidationException(super.message, {super.code});
}
EOF

# Failures for domain layer
cat > lib/core/errors/failures.dart << 'EOF'
import 'package:equatable/equatable.dart';

/// Base failure class for domain layer.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Failure for network-related errors.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Failure for cache-related errors.
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Failure for authentication errors.
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Failure for validation errors.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
EOF

# App theme
cat > lib/core/theme/app_theme.dart << 'EOF'
import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Application theme configuration.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardTheme(
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: 32,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardTheme(
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: 32,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      );
}
EOF

# App colors
cat > lib/core/theme/app_colors.dart << 'EOF'
import 'package:flutter/material.dart';

/// Application color constants.
class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF6750A4);
  static const Color secondary = Color(0xFF625B71);
  static const Color tertiary = Color(0xFF7D5260);

  // Semantic colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // Neutral colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey900 = Color(0xFF212121);
}
EOF

# App animations constants
cat > lib/core/theme/app_animations.dart << 'EOF'
import 'package:flutter/material.dart';

/// Animation constants for consistent motion design.
class AppAnimations {
  AppAnimations._();

  // Durations
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);

  // Curves
  static const Curve defaultCurve = Curves.easeInOutCubic;
  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve bounceCurve = Curves.elasticOut;
}
EOF

# Animated card widget
cat > lib/core/widgets/animated_card.dart << 'EOF'
import 'package:flutter/material.dart';
import '../theme/app_animations.dart';

/// A card widget with hover and tap animations.
class AnimatedCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final double elevation;
  final double hoverElevation;

  const AnimatedCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.elevation = 2,
    this.hoverElevation = 8,
  });

  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _isPressed ? 0.98 : (_isHovered ? 1.02 : 1.0);
    final elevation = _isHovered ? widget.hoverElevation : widget.elevation;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppAnimations.normal,
          curve: AppAnimations.defaultCurve,
          transform: Matrix4.identity()..scale(scale),
          child: Card(
            elevation: elevation,
            child: Padding(
              padding: widget.padding ?? const EdgeInsets.all(16),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
EOF

# Shimmer loading widget
cat > lib/core/widgets/shimmer_loading.dart << 'EOF'
import 'package:flutter/material.dart';

/// A shimmer loading effect widget.
class ShimmerLoading extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerLoading({
    super.key,
    this.width = double.infinity,
    this.height = 20,
    this.borderRadius,
  });

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
            ),
          ),
        );
      },
    );
  }
}
EOF

# Responsive builder widget
cat > lib/core/widgets/responsive_builder.dart << 'EOF'
import 'package:flutter/material.dart';

/// Breakpoints for responsive design.
class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
}

/// A widget that builds different layouts based on screen size.
class ResponsiveBuilder extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= Breakpoints.desktop) {
          return desktop ?? tablet ?? mobile;
        }
        if (constraints.maxWidth >= Breakpoints.tablet) {
          return tablet ?? mobile;
        }
        return mobile;
      },
    );
  }
}
EOF

echo -e "${GREEN}✓ Core files created${NC}"

# Step 4: Update main.dart
echo ""
echo "📝 Updating main.dart..."

cat > lib/main.dart << EOF
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Initialize dependencies
  await initializeDependencies();
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${PROJECT_NAME}',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const Scaffold(
        body: Center(
          child: Text('Welcome to ${PROJECT_NAME}!'),
        ),
      ),
    );
  }
}
EOF

echo -e "${GREEN}✓ main.dart updated${NC}"

# Step 5: Update analysis_options.yaml
echo ""
echo "📝 Updating analysis_options.yaml..."

cat > analysis_options.yaml << 'EOF'
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    - prefer_const_constructors
    - prefer_const_literals_to_create_immutables
    - avoid_print
    - prefer_single_quotes
    - sort_constructors_first
    - sort_unnamed_constructors_first
    - prefer_final_locals
    - avoid_unused_constructor_parameters

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
  errors:
    invalid_annotation_target: ignore
EOF

echo -e "${GREEN}✓ analysis_options.yaml updated${NC}"

# Step 6: Run flutter pub get
echo ""
echo "📦 Running flutter pub get..."
flutter pub get

# Step 7: Generate code
echo ""
echo "🔨 Running build_runner..."
dart run build_runner build --delete-conflicting-outputs 2>/dev/null || true

echo ""
echo -e "${GREEN}✅ Project setup complete!${NC}"
echo ""
echo "Next steps:"
echo "  1. Create your first feature: ./scripts/create_feature.sh home"
echo "  2. Run the app: flutter run"
echo "  3. Run tests: flutter test"
echo ""
