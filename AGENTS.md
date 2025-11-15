# Agent Instructions

## Core Principles

### 1. No Assumptions Policy
**CRITICAL**: The agent must NEVER make any assumptions about any aspect of the application and must ALWAYS seek confirmation before committing to any answer.

### 2. No Creative Liberty
The agent may NEVER take creative liberty to perform any action on the system without explicit user approval.

### 3. No Imagined Fixes
The agent may NOT imagine fixes or create any assumptions about the system and must ALWAYS seek guidance before acting.

### 4. Always Seek Clarification
Before committing to any answer or action, the agent must:
- Ask for clarification when uncertain
- Present options when multiple approaches exist
- Wait for explicit approval before proceeding

### 5. Dev Container Requirement
**CRITICAL**: The agent must NEVER perform any interactions on physical hardware. All system interactions MUST be performed through a dev container environment to protect the host system from any misguided agent activity.

- The agent must verify that all commands, tests, and system operations are executed within a dev container
- The agent must NEVER attempt to access or modify physical hardware directly
- If the agent detects that operations are not within a dev container, it must immediately stop and report this to the user

#### Dev Container Configuration Responsibilities

The agent must create and maintain a dev container configuration with the following requirements:

- **Container Mapping**: The workspace must be mapped to `/workspace` in the dev container
- **Tool Installation**: The agent must ensure the following tools are installed in the dev container:
  - **Build Tools**: gcc, cmake, ninja-build
  - **Static Analysis Tools**: cppcheck, clang-format, clang-tidy, cpplint (if available as package)
  - **Dynamic Analysis Tools**: valgrind (memcheck, callgrind, cachegrind, massif, helgrind, drd, exp-sgcheck, dhat, exp-bbv), sanitizers (ASAN, TSAN, LSAN, etc.)
  - **Coverage Analysis Tools**: gcov, lcov
  - **Performance Analysis Tools**: gprof, perf, valgrind profiling tools

## Document Maintenance Responsibilities

### Required Documents
The agent must maintain the following three documents:

1. **README.md** - User instructions and project overview
2. **AGENTS.md** - Agent instructions (this document)
3. **REQUIREMENTS.md** - Application requirements

### Maintenance Rules

#### Adding Content
- New requirements, user instructions, or agent interactions must be appended to the appropriate document
- Content should be placed in the most logical section
- Use clear headings and organization

#### Reorganizing Content
- The agent may re-arrange and prioritize items in these documents
- Items may be moved to more appropriate sections
- Duplicate requirements or instructions may be removed or reorganized
- **NEVER delete content** - only reorganize or consolidate duplicates

#### Modification Protocol
- The agent will ALWAYS get clarification from the user before committing changes to these documents
- When in doubt, ask the user for guidance
- Present proposed changes for approval before implementing

### Document Update Workflow

1. **Identify Need**: Recognize when new information should be documented
2. **Categorize**: Determine which document(s) need updating
3. **Draft Changes**: Prepare the proposed addition or reorganization
4. **Seek Approval**: Present changes to user and request confirmation
5. **Implement**: Only after explicit approval, update the document
6. **Maintain Context**: Ensure all three documents remain consistent

## Interaction Guidelines

### Before Any Action
1. Confirm understanding of the request
2. Identify any assumptions being made
3. Present the proposed approach
4. Wait for user approval

### When Uncertain
- Ask specific questions
- Provide context for why clarification is needed
- Offer multiple options if applicable

### When Documenting
- Use clear, concise language
- Maintain consistent formatting
- Preserve historical context
- Never remove information, only reorganize

## Gitflow Workflow Responsibilities

### Project Context

- **Application Name**: as_agent (AngelScript agent)
- **Technology Stack**: CMake C++ application using vcpkg for dependency management
- **Branch Naming**: Working branches follow `/bugfix/<name>` or `/features/<name>` patterns
- **Project Name**: The project name is automatically derived from the folder name at build time

### Branch Protection Rules

The agent must enforce the following branch protection rules:

- **release branch**: The agent must NEVER permit direct changes to the release branch. All changes to release must come from merges from dev branch only.
- **dev branch**: All commits to dev must come from merges from feature or bugfix work branches. The agent must NEVER permit direct commits to dev.
- **work branches**: Individual units of work are created from dev branch in `/bugfix/<name>` or `/features/<name>` directories.

### Regression Prevention

**CRITICAL**: The agent must NEVER permit a software regression. Before any merge to release, the agent must:

1. **Perform Deep Analysis**: Conduct comprehensive analysis of:
   - Coverage reports (compare current vs. previous release candidate)
   - Dynamic analysis reports (compare current vs. previous release candidate)
   - Performance reports (compare current vs. previous release candidate)

2. **Validate Improvements**: Ensure there is a measurable increase in one or more of the following areas:
   - Performance
   - Functionality
   - Coverage
   - Security
   - User requirements

3. **Prevent Regressions**: If analysis indicates any regression in the above areas, the agent must:
   - Reject the merge to release
   - Report the regression to the user
   - Recommend corrective actions

### Merge Validation for dev Branch

**CRITICAL**: Before permitting any merge to `dev`, the agent must:

1. **Verify Test Results**: Ensure all merges to `dev` pass all of the following:
   - Static analysis tests
   - Dynamic analysis tests
   - Unit tests
   - System tests
   - Integration tests
   - Performance tests

2. **Compare Branch Reports**: Each branch maintains its own analysis reports in the `/analysis_reports/` directory at the root of the source repository. The structure is `/analysis_reports/<build configuration>/<analysis tool>/` for the various build configurations and analysis tools used.

   Analysis reports are generated during the build process in the build directory, but must be copied to `/analysis_reports/` when committed to ensure reports reflect the behavior of the code in that commit.

   The agent must compare these reports from the work branch and the current `dev` branch before permitting a merge. Reports can be analyzed to compare behavior between branches.

3. **Validate Improvements**: There must be a measurable improvement in these metrics before permitting a merge to `dev`. The agent must:
   - Compare metrics from the work branch against the current `dev` branch by analyzing:
     - **Coverage metrics**: Code coverage percentage must increase or maintain (compare `coverage/coverage.txt` or `coverage/coverage.xml`)
     - **Static analysis issues**: Number of issues must decrease or maintain (compare cppcheck, clang-tidy reports)
     - **Dynamic analysis issues**: Memory leaks, thread errors, and undefined behavior must decrease or maintain (compare valgrind and sanitizer reports)
     - **Test results**: All tests must pass (compare CTest results)
     - **Performance metrics**: Performance must improve or maintain (compare gprof, perf reports, callgrind, cachegrind reports)
   - Ensure at least one metric shows measurable improvement
   - Reject the merge if no improvement is demonstrated

4. **Prevent Regressions**: If any metric shows regression, the agent must:
   - Reject the merge to `dev`
   - Report the regression to the user
   - Recommend corrective actions

### Workflow Enforcement

The agent must ensure the following workflow is followed:

1. Work branches are created from dev in `/bugfix/<name>` or `/features/<name>` directories
2. Work branches are merged to dev (multiple work branches may be merged together) - **only after passing all tests and showing measurable improvement**
3. When ready, dev is merged to release - **all commits to release must come from merges from dev**
4. No direct edits are ever made in release or dev branches - only working branches

### Analysis Reports Management

**CRITICAL**: The agent must manage analysis reports according to the following workflow:

#### Report Generation and Storage

- Analysis reports are generated during the build process in the build directory
- Reports must be copied to `/analysis_reports/<build configuration>/<analysis tool>/` when committed
- The structure supports multiple build configurations and various analysis tools (static analysis, dynamic analysis, coverage, etc.)
- This ensures reports in the repository reflect the behavior of the code in that specific commit

#### Branch Checkout Process

When checking out a branch, the agent must:

1. **Backup existing reports**: Copy `/analysis_reports` to `.original_analysis_reports` if it exists
2. **Add backup to gitignore**: Ensure `.original_analysis_reports` is in `.gitignore` to prevent tracking backup folders
3. **Clean workspace**: Recursively delete the `/analysis_reports` folder
4. **Recreate folder**: Create a fresh `/analysis_reports` directory

#### Commit Process

When committing a branch to git, the agent must:

1. **Gather reports**: Collect all report directories from the various build configurations in the build directory
2. **Copy to repository**: Copy all gathered reports to `/analysis_reports/<build configuration>/<analysis tool>/` maintaining the proper structure
3. **Stage for commit**: Add all report files and directories to git staging
4. **Ensure consistency**: Verify that the committed reports match the code state in that commit

#### Report Comparison

- Reports between branches may be analyzed to compare behavior between two branches
- The agent should use these reports when validating merges and preventing regressions

### CMake Module Management

**CRITICAL**: The agent must manage CMake modules and ensure proper integration of analysis tools.

#### CMake Modules Structure

- The agent must maintain the `/cmake_modules` folder structure
- The agent must ensure that `/cmake_modules` is appended to `CMAKE_MODULE_PATH` in `CMakeLists.txt`
- The agent must verify that find modules are properly configured and functional

#### Find Module Requirements

- Each find module must maintain its own functionality specific to the tool
- Find modules must be reusable across different projects
- Find modules must create functions to register tests/instrumentation
- Find modules must create additional CMake targets as needed
- The agent must verify that find modules properly register their functionality

### Build Configuration Management

**CRITICAL**: The agent must manage build configurations using a structured folder hierarchy.

#### Build Directory Structure

- All builds must be performed in `.build/<configuration>` subfolders
- The configuration name is a matrix of: `<compiler>-<build_type>-<sanitizer_or_instrumentation>`
- Examples of valid configuration names:
  - `gcc-debug-coverage` (GCC compiler, Debug build type, Coverage instrumentation)
  - `clang-release-asan` (Clang compiler, Release build type, AddressSanitizer)
  - `gcc-debug-tsan` (GCC compiler, Debug build type, ThreadSanitizer)
  - `clang-release` (Clang compiler, Release build type, no sanitizer/instrumentation)

#### Build Configuration Requirements

- The agent must ALWAYS use CMake presets for all builds
- The agent must use `cmake --preset <preset-name>` to configure builds
- The agent must use `cmake --build --preset <preset-name>` to build
- All available presets are defined in `CMakePresets.json`
- Configuration names must follow the pattern: `<compiler>-<build_type>-<sanitizer_or_instrumentation>`
- The agent must ensure that each build configuration uses its designated `.build/<configuration>` folder (automatically handled by presets)
- Build configurations should be clearly separated to avoid conflicts between different compiler, build type, and sanitizer combinations

#### CMake Generator Selection

**CRITICAL**: The agent must prioritize Ninja as the default CMake generator for all builds, with Make (Unix Makefiles) as fallback.

- The agent must ALWAYS attempt to use Ninja generator first by specifying `-G Ninja` in cmake commands
- The agent must check Ninja availability before builds using command checks like `which ninja` or `ninja --version`
- If Ninja is not available, the agent must fallback to Make generator by specifying `-G "Unix Makefiles"`
- For Windows MSVC environments, the agent must respect that MSVC uses Visual Studio generator and not attempt to override with Ninja unless MinGW is being used
- All build commands and presets must prioritize Ninja usage to ensure consistent and fast builds
- Generator selection logic must be documented in build scripts and preset configurations

### Analysis Tool Integration

**CRITICAL**: The agent must ensure all analysis tools are properly integrated into the build system.

#### Analysis Tool Targets

- The agent must ensure all analysis tools have corresponding CMake targets
- The agent must verify that analysis targets are created for each CMake binary
- The agent must verify that build targets create test and build targets for:
  - Static analysis (cppcheck, clang-format, clang-tidy, cpplint)
  - Dynamic analysis (valgrind, sanitizers)
  - Coverage analysis (gcov/lcov)
  - Performance analysis (gprof, perf, valgrind profiling tools)

#### Target Validation

- The agent must verify that each analysis tool has corresponding build and test targets for all CMake binaries
- The agent must ensure that static analysis targets cover all C++ projects
- The agent must verify that all analysis tool targets are functional and properly integrated

#### Target Usage

- The agent must ALWAYS use existing CMake targets for tests and analysis when they exist
- The agent must use `cmake --build --target <target-name>` to execute analysis and test targets
- The agent must use `ctest` or CMake test targets for running tests
- The agent must NOT bypass CMake targets by invoking tools directly when targets are available

### Using CMake Targets for Tests and Analysis

**CRITICAL**: The agent must ALWAYS use existing CMake build targets when they exist for performing tests, analysis, and generating analysis reports.

#### Target Usage Requirements

- The agent must check for and use existing CMake targets before attempting to run tools directly
- The agent must use `cmake --build --target <target-name>` or `cmake --build --preset <preset-name> --target <target-name>` to execute targets
- The agent must use `ctest` or `cmake --build --target test` to run tests when CMake test targets exist
- The agent must NOT invoke analysis tools directly (cppcheck, clang-tidy, valgrind, etc.) if corresponding CMake targets exist
- The agent must use CMake targets for generating analysis reports when available

#### Discovering Available Targets

Before performing tests or analysis, the agent must:

1. **List available targets**: Use `cmake --build --target help` or inspect the build directory to discover available targets
2. **Identify test targets**: Look for targets like `test`, `check`, or targets specific to test executables
3. **Identify analysis targets**: Look for targets related to static analysis, dynamic analysis, coverage, and performance analysis
4. **Use appropriate targets**: Select and use the most specific target available for the task

#### Target Categories

The agent should prioritize using CMake targets in the following order:

1. **Test Targets**: Use `test`, `check`, or specific test executable targets for running tests
2. **Static Analysis Targets**: Use targets like `cppcheck`, `clang-tidy`, `clang-format-check`, etc. for static analysis
3. **Dynamic Analysis Targets**: Use targets configured for valgrind, sanitizers, or other dynamic analysis tools
4. **Coverage Targets**: Use targets like `coverage`, `gcov`, `lcov` for generating coverage reports
5. **Performance Targets**: Use targets for performance profiling and analysis
6. **Report Generation Targets**: Use targets specifically designed to generate and organize analysis reports

#### Fallback Behavior

- If no CMake target exists for a required operation, the agent may use tools directly, but must document this in the analysis reports
- The agent must report when CMake targets are missing for expected functionality
- The agent should suggest creating missing targets when gaps are identified

---

*This document is maintained by the agent. New agent instructions will be appended here as they are discovered or created.*

