# as_agent

**as_agent** is an LLM over an AngelScript engine that permits generation and execution of AngelScript code.

CMake C++ application using vcpkg for dependency management.

> **⚠️ Dev Container Required**: This is **strictly a dev container project**. The application **MUST** be opened and developed within a dev container. Development outside the container is not supported. See [Development Containers](https://containers.dev/) for more information.

## Project Structure

This project follows a gitflow workflow with strict branch protection rules.

### Build System

- **CMake**: Build system for compiling the application and tests
- **vcpkg**: Dependency management
- **GTest**: C++ unit testing framework
- **CMake Modules**: The `/cmake_modules` folder is appended to `CMAKE_MODULE_PATH` in `CMakeLists.txt`
  - Find modules locate static, dynamic, performance, and coverage analysis tools
  - Each find module maintains its own functionality specific to the tool
  - Find modules are reusable and create functions to register tests/instrumentation
  - Find modules create additional CMake targets as needed

## Gitflow Workflow

### Branch Structure

- **release**: The active release branch. Receives updates only through merges from `dev`. No direct edits are permitted.
- **dev**: The active development branch. Receives updates only through merges from feature or bugfix working branches. No direct edits are permitted.
- **Working branches**: Individual units of work maintained in:
  - `/bugfix/<name>` - Bug fix branches
  - `/features/<name>` - Feature branches

### Workflow Rules

1. Work branches are created from `dev` in `/bugfix/<name>` or `/features/<name>` directories
2. Work branches are merged to `dev` (multiple work branches may be merged together) - only after passing all tests and showing measurable improvement
3. When ready, `dev` is merged to `release` - all commits to `release` must come from merges from `dev`
4. No direct edits are ever made in `release` or `dev` branches - only working branches

## Analysis Reports

### Report Structure

Analysis reports are stored in `/analysis_reports/` at the root of the source repository. The structure follows:

```
 /analysis_reports/
   <build configuration>/
     [report files]
```

Where `<build configuration>` dynamically resolves to the active CMake build type (e.g., Debug, Release, gcc-debug-coverage), and report files are named after the analysis tool (e.g., `memcheck.txt`, `callgrind.txt`, etc.).

### Analysis Tool Categories

The build system provides analysis targets for the following categories:

- **Static Analysis**: cppcheck, clang-format, clang-tidy, cpplint
- **Dynamic Analysis**: valgrind (memcheck, callgrind, cachegrind, massif, helgrind, drd, exp-sgcheck, dhat, exp-bbv), sanitizers (ASAN, TSAN, LSAN, etc.)
- **Coverage Analysis**: gcov/lcov
- **Performance Analysis**: gprof, perf, valgrind profiling tools (callgrind, cachegrind, massif, dhat, exp-bbv)

### Report Workflow

#### Generation

- Analysis reports are generated during the build process in the build directory
- Reports include static analysis, dynamic analysis, coverage analysis, and performance analysis results

#### Branch Checkout

When checking out a branch:

1. Existing `/analysis_reports` folder is backed up to `.original_analysis_reports`
2. The `/analysis_reports` folder is recursively deleted
3. A fresh `/analysis_reports` directory is created
4. `.original_analysis_reports` is ignored by git (added to `.gitignore`)

#### Commit Process

When committing a branch to git:

1. All report directories from various build configurations are gathered from the build directory
2. Reports are copied to `/analysis_reports/<build configuration>/<analysis tool>/` maintaining the proper structure
3. All report files and directories are added to git staging
4. This ensures the committed reports reflect the behavior of the code in that specific commit

#### Report Comparison

Reports between branches may be analyzed to compare behavior between two branches. This is used for:
- Validating merges
- Preventing regressions
- Comparing metrics across branches

## Setup Instructions

This project **MUST** be opened and developed within a dev container. See [Development Containers](https://containers.dev/) for information about dev containers.

### Opening the Project

1. Open this project in a dev container-compatible editor (VS Code, GitHub Codespaces, etc.)
2. The dev container will automatically configure the environment with all required tools
3. The workspace is mapped to `/workspace` in the container

### Dev Container Configuration

The dev container includes the following pre-configured tools:

**Build Tools:**
- `gcc` - GNU Compiler Collection
- `cmake` - Build system generator
- `ninja-build` - Build system

**Static Analysis Tools:**
- `cppcheck` - Static analysis for C/C++ code
- `clang-format` - Code formatter
- `clang-tidy` - Static analysis and linting
- `cpplint` - C++ style checker (if available as package)

**Dynamic Analysis Tools:**
- `valgrind` - Memory debugging and profiling
  - `memcheck` - Memory error detector
  - `callgrind` - Call-graph profiler
  - `cachegrind` - Cache profiler
  - `massif` - Heap profiler
  - `helgrind` - Thread error detector
  - `drd` - Data race detector
  - `exp-sgcheck` - Stack and global array overrun detector
  - `dhat` - Dynamic heap analysis
  - `exp-bbv` - Basic block vector analysis
- Sanitizers: ASAN (AddressSanitizer), TSAN (ThreadSanitizer), LSAN (LeakSanitizer), and other sanitizers

**Coverage Analysis Tools:**
- `gcov` - Coverage testing tool
- `lcov` - Coverage report generator
- `gcovr` - Coverage report generator (alternative to lcov)

**Performance Analysis Tools:**
- `gprof` - Performance profiler
- `perf` - Linux performance analysis tool
- `valgrind` profiling tools (callgrind, cachegrind)

## Building and Running

All building and running must occur within the dev container.

### Building

This project uses CMake presets defined in `CMakePresets.json`. All builds must use these presets.

### CMake Generator Selection

This project prioritizes the Ninja build system for all builds to ensure consistent and fast compilation. Presets default to using Ninja generator (-G Ninja) for GCC, Clang, and MinGW environments. If Ninja is not available, builds automatically fall back to Make generator (-G "Unix Makefiles").

**Generator Priority:**
1. Ninja (preferred for performance)
2. Make (fallback)

For Windows MSVC environments, Visual Studio generator is used appropriately. Ninja is not attempted for MSVC unless MinGW is being used.

**Checking Ninja Availability:**
Before building, you can verify Ninja installation:

```bash
which ninja
# or
ninja --version
```

If Ninja is not found, the build system will automatically use Make as fallback.

**Configure and build using presets:**

```bash
# Configure the build
cmake --preset <preset-name>

# Build the project
cmake --build --preset <preset-name>
```

**Available presets:**

The project provides presets for various compiler, build type, and sanitizer combinations. Preset names follow the pattern: `<compiler>-<build_type>-<sanitizer_or_instrumentation>`

Example presets:
- `gcc-debug-coverage` - GCC compiler, Debug build type, Coverage instrumentation
- `clang-release-asan` - Clang compiler, Release build type, AddressSanitizer
- `gcc-debug-tsan` - GCC compiler, Debug build type, ThreadSanitizer
- `clang-release` - Clang compiler, Release build type, no sanitizer/instrumentation

**List all available presets:**

```bash
cmake --list-presets=configure
cmake --list-presets=build
```

**Using CMake targets for tests and analysis:**

The project provides CMake targets for running tests and generating analysis reports. Always use these targets when available:

```bash
# List available targets
cmake --build --target help

# Run tests
ctest --preset <preset-name>
# or
cmake --build --preset <preset-name> --target test

# Run analysis targets (examples)
cmake --build --preset <preset-name> --target cppcheck
cmake --build --preset <preset-name> --target clang-tidy
cmake --build --preset <preset-name> --target coverage

# Valgrind analysis targets
cmake --build --preset <preset-name> --target valgrind_memcheck    # Memory error detection
cmake --build --preset <preset-name> --target valgrind_callgrind   # Call-graph profiling
cmake --build --preset <preset-name> --target valgrind_cachegrind  # Cache profiling
cmake --build --preset <preset-name> --target valgrind_massif      # Heap profiling
cmake --build --preset <preset-name> --target valgrind_helgrind    # Thread error detection
cmake --build --preset <preset-name> --target valgrind_drd         # Data race detection
cmake --build --preset <preset-name> --target valgrind_sgcheck     # Stack/global array overrun detection
cmake --build --preset <preset-name> --target valgrind_dhat        # Dynamic heap analysis
cmake --build --preset <preset-name> --target valgrind_bbv         # Basic block vector analysis

# Generate coverage reports (after running tests with coverage build)
# Using lcov:
lcov --capture --directory . --output-file coverage.info
lcov --remove coverage.info '/usr/*' '*/test*' --output-file coverage.filtered.info
genhtml coverage.filtered.info --output-directory html-coverage-report

# Using gcovr (alternative):
gcovr --html --html-details --output coverage-report.html
# Or for XML output:
gcovr --xml --output coverage.xml
```

Builds are automatically placed in `.build/<configuration>` subfolders as specified by each preset.

### Running

Run the application from within the dev container after building.

---

*This document is maintained by the agent. New user documentation will be added here as it is clarified or created.*

