# llamarag

CMake C++ application using vcpkg for dependency management.

## Project Structure

This project follows a gitflow workflow with strict branch protection rules.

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

### Report Workflow

#### Generation

- Analysis reports are generated during the build process in the build directory
- Reports include static analysis, dynamic analysis, and coverage analysis results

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

*Setup instructions will be added here as the project structure is developed.*

---

*This document is maintained by the agent. New user documentation will be added here as it is clarified or created.*

