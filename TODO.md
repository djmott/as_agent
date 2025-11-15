# Build/Config Analysis TODO

## Current Build Snapshot

### Dev Container Configuration
- **Status**: ✅ Configured and working
- Location: `.devcontainer/devcontainer.json`
- Workspace mounted at `/workspace` ✓
- All required tools provisioned via `post-create.sh`:
  - Build Tools: gcc, cmake, ninja-build ✓
  - Static Analysis: cppcheck, clang-format, clang-tidy, cpplint ✓
  - Dynamic Analysis: valgrind, sanitizers (ASAN, TSAN, LSAN, UBSAN) ✓
  - Coverage: gcov, lcov ✓
  - Performance: gprof, perf, gperftools ✓
  - vcpkg installed at `/opt/vcpkg` ✓

### CMakeLists.txt (Root)
- Defines project `as_agent` with CMake minimum version 3.20
- Only adds `src` subdirectory
- **Missing**: vcpkg toolchain integration, CMAKE_MODULE_PATH configuration, analysis tool setup

### src/CMakeLists.txt
- Creates single executable `as_agent` from `main.cpp`
- **Missing**: Library linking (angelscript, gtest), test targets, analysis tool integration

### src/main.cpp
- Minimal stub implementation (returns 0)
- **Missing**: AngelScript engine initialization, GTest usage, actual application logic

### vcpkg.json
- Declares dependencies: `angelscript` and `gtest`
- **Missing**: CMake integration to actually use these dependencies

## Requirement Compliance Gaps

### 1. vcpkg Integration
**Status**: Not configured
- vcpkg toolchain file not referenced in CMake
- `find_package()` calls missing for angelscript and gtest
- Dependencies declared but unused in build

### 2. CMake Modules Structure
**Status**: Missing
- `/cmake_modules` directory does not exist
- No find modules for analysis tools
- `CMAKE_MODULE_PATH` not configured to include `/cmake_modules`
- No reusable find modules for registering analysis targets

### 3. Analysis Tool Targets
**Status**: Not implemented
- No static analysis targets (cppcheck, clang-format, clang-tidy, cpplint)
- No dynamic analysis targets (valgrind, sanitizers)
- No coverage analysis targets (gcov/lcov)
- No performance analysis targets (gprof, perf, valgrind profiling)
- No CMake targets created for any analysis tool category

### 4. Testing Infrastructure
**Status**: Missing
- No GTest targets defined
- No unit tests implemented
- No CTest integration
- No test registration with build system
- Cannot validate merges or prevent regressions without tests

### 5. Analysis Reports Workflow
**Status**: Not implemented
- `/analysis_reports` directory structure not created
- No report generation during build process
- No branch checkout process (backup/cleanup workflow)
- No commit process for copying reports from build directory
- Cannot compare metrics between branches

## Recommended Follow-Up Actions

### Priority 1: vcpkg Integration
1. Update root `CMakeLists.txt` to:
   - Set vcpkg toolchain file path (likely `/opt/vcpkg/scripts/buildsystems/vcpkg.cmake` or use `VCPKG_ROOT` environment variable)
   - Add `find_package(AngelScript REQUIRED)`
   - Add `find_package(GTest REQUIRED)`
2. Update `src/CMakeLists.txt` to:
   - Link `as_agent` with AngelScript library
   - Create test executable linking GTest

### Priority 2: CMake Modules Infrastructure
1. Create `/cmake_modules` directory
2. Implement find modules for each analysis tool category:
   - `FindCppcheck.cmake`
   - `FindClangFormat.cmake`
   - `FindClangTidy.cmake`
   - `FindValgrind.cmake`
   - `FindGcov.cmake`
   - `FindGperf.cmake`
   - etc.
3. Update root `CMakeLists.txt` to append `/cmake_modules` to `CMAKE_MODULE_PATH`
4. Each find module should:
   - Locate the tool
   - Create functions to register analysis targets
   - Create CMake targets for build and test operations

### Priority 3: Analysis Targets Implementation
1. Create analysis targets for each tool:
   - Static analysis targets for all CMake binaries
   - Dynamic analysis targets (valgrind, sanitizers)
   - Coverage targets (gcov/lcov)
   - Performance targets (gprof, perf, valgrind profiling)
2. Ensure targets are created for each binary (as_agent executable and test executables)
3. Integrate with CTest for automated execution

### Priority 4: Testing Framework
1. Create test directory structure (e.g., `/src/tests`)
2. Implement unit tests using GTest
3. Register tests with CTest
4. Ensure tests can run under analysis configurations

### Priority 5: Analysis Reports Workflow
1. Create `/analysis_reports` directory structure
2. Implement CMake custom targets to:
   - Generate reports during build
   - Copy reports to `/analysis_reports/<build configuration>/<analysis tool>/`
3. Create scripts/workflow for:
   - Branch checkout: backup existing reports, clean, recreate
   - Commit process: gather and stage reports
4. Add `.original_analysis_reports` to `.gitignore`

## Summary

The project has a fully configured dev container with all required build and analysis tools. However, the CMake build system is in an initial state with minimal configuration. While the basic CMake structure exists and dependencies are declared, the required infrastructure for vcpkg integration, analysis tooling, testing, and the gitflow workflow is not yet implemented. The project requires setup work to meet the documented requirements in `README.md`, `AGENTS.md`, and `REQUIREMENTS.md`.
