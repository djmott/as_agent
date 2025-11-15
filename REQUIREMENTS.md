# Application Requirements

This document describes the application requirements and behaviors for the project.

## Project Overview

- **Application Name**: as_agent (AngelScript agent)
- **Purpose**: LLM over an AngelScript engine that permits generation and execution of AngelScript code
- **Technology Stack**: CMake C++ application using vcpkg for dependency management
- **Project Name**: The project name is automatically derived from the folder name at build time

## Requirements

### Build System Requirements

- **CMake**: Compilation system for building the application and tests
- **vcpkg**: Dependency management system
- **GTest**: C++ unit testing framework

### CMake Architecture Requirements

- **CMake Modules Path**: The `/cmake_modules` folder must be appended to `CMAKE_MODULE_PATH` in `CMakeLists.txt`
- **Find Modules**: Find modules are provided for each analysis tool
  - Each find module maintains its own functionality specific to the tool
  - Find modules are reusable
  - Find modules create functions to register tests/instrumentation
  - Find modules create additional CMake targets as needed

### Analysis Tool Requirements

#### Static Analysis

- **cppcheck**: Static analysis tool for all C++ projects
- **clang-format**: Code formatter
- **clang-tidy**: Static analysis and linting tool
- **cpplint**: C++ style checker (if available as package)

#### Dynamic Analysis

- **valgrind**: Memory debugging and profiling tool
  - **memcheck**: Memory error detector
  - **callgrind**: Call-graph profiler
  - **cachegrind**: Cache profiler
- **Sanitizers**: ASAN (AddressSanitizer), TSAN (ThreadSanitizer), LSAN (LeakSanitizer), and other sanitizers

#### Coverage Analysis

- **gcov**: Coverage testing tool
- **lcov**: Coverage report generator

#### Performance Analysis

- **gprof**: Performance profiler
- **perf**: Linux performance analysis tool
- **valgrind profiling tools**: callgrind, cachegrind

### Build Target Requirements

- Build targets from CMake must create test and build targets for each analysis tool
- **Static Analysis Targets**: Targets for static analysis over all CMake binaries
- **Dynamic Analysis Targets**: Targets for dynamic analysis
- **Coverage Analysis Targets**: Targets for coverage analysis
- **Performance Analysis Targets**: Targets for performance analysis
- Each analysis tool must have corresponding build and test targets for all CMake binaries

---

*This document is maintained by the agent. New requirements will be added here as they are discovered or created.*

