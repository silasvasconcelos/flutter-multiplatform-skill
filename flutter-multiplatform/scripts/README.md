# Flutter Multiplatform Scripts

Utility scripts to streamline Flutter multiplatform development.

## Available Scripts

| Script | Purpose |
|--------|---------|
| `setup_project.sh` | Initialize a new project with all dependencies and structure |
| `setup_dependencies.sh` | Add all approved packages to an existing project |
| `create_feature.sh` | Generate a new feature with Clean Architecture structure |
| `check_package.sh` | Verify if a package supports all platforms |
| `generate_code.sh` | Run build_runner with proper flags |
| `run_tests.sh` | Execute all tests with coverage report |

## Usage

### Setup New Project

After creating a Flutter project:

```bash
flutter create --platforms=android,ios,web,macos,linux,windows my_app
cd my_app

# Copy scripts to project
cp -r ~/.cursor/skills/flutter-multiplatform/scripts .

# Run setup
chmod +x scripts/*.sh
./scripts/setup_project.sh
```

### Create Feature

```bash
./scripts/create_feature.sh authentication
./scripts/create_feature.sh products
./scripts/create_feature.sh settings
```

### Generate Code

After modifying freezed/json_serializable models:

```bash
./scripts/generate_code.sh

# Or watch mode
./scripts/generate_code.sh --watch
```

### Check Package Compatibility

Before adding a new package:

```bash
./scripts/check_package.sh some_package

# Output will show platform support status
```

### Run Tests

```bash
# All tests
./scripts/run_tests.sh

# With coverage
./scripts/run_tests.sh --coverage

# Specific feature
./scripts/run_tests.sh --feature=authentication
```

## Making Scripts Executable

```bash
chmod +x scripts/*.sh
```

## Platform Requirements

These scripts require:
- Bash shell (macOS/Linux) or Git Bash (Windows)
- Flutter SDK installed and in PATH
- `curl` for package verification
