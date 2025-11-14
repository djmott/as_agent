# as_agent

**as_agent** is an LLM over an AngelScript engine that permits generation and execution of AngelScript code.

CMake C++ application using vcpkg for dependency management.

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
    <analysis tool>/
      [report files]
```

### Analysis Tool Categories

The build system provides analysis targets for the following categories:

- **Static Analysis**: cppcheck, clang-format, clang-tidy, cpplint
- **Dynamic Analysis**: valgrind (memcheck, callgrind, cachegrind), sanitizers (ASAN, TSAN, LSAN, etc.)
- **Coverage Analysis**: gcov/lcov
- **Performance Analysis**: gperf, perf, valgrind profiling tools (callgrind, cachegrind)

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

### Dev Container Setup

The application runs in a dev container environment. The agent must create a dev container configuration with the following requirements:

#### Container Configuration

- Workspace must be mapped to `/workspace`

#### Required Tools

The dev container must include the following tools:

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
- Sanitizers: ASAN (AddressSanitizer), TSAN (ThreadSanitizer), LSAN (LeakSanitizer), and other sanitizers

**Coverage Analysis Tools:**
- `gcov` - Coverage testing tool
- `lcov` - Coverage report generator

**Performance Analysis Tools:**
- `gperf` - Performance profiler
- `perf` - Linux performance analysis tool
- `valgrind` profiling tools (callgrind, cachegrind)

#### Build Targets

The CMake build system creates test and build targets for each analysis tool:
- Targets for static analysis over all CMake binaries
- Targets for dynamic analysis
- Targets for coverage analysis
- Targets for performance analysis

Each analysis tool has corresponding build and test targets for all CMake binaries.

---

*This document is maintained by the agent. New user documentation will be added here as it is clarified or created.*

