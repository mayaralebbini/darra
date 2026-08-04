# DARRA Changelog

This document records the major approved changes and completed development milestones in the DARRA project.

---

## [Unreleased]

### Added

- Created the official DARRA project directory.
- Created the project documentation directory.
- Added the DARRA Master Reference.
- Added the Decision Log.
- Added the Project Status document.
- Added the Screen Tracker containing 46 core screens.
- Added the initial API Contracts document.

### Changed

- Renamed the project from JAMEYTE to DARRA.
- Confirmed that DARRA will start from a completely new codebase.
- Confirmed the approved technology stack:
  - Flutter
  - Riverpod
  - go_router
  - Dio
  - NestJS
  - Prisma
  - PostgreSQL
  - Next.js

### Excluded

- The previous associations-platform mobile codebase will not be continued.
- Supabase and Firebase are not part of the approved architecture.
- Optional rental administration screens are not approved.

---

## Versioning Rules

The project uses semantic versioning:

- Major: Breaking architecture or scope change.
- Minor: New completed module or significant feature group.
- Patch: Bug fix, small improvement, or documentation correction.

Example versions:

- 0.1.0 - Project foundation completed.
- 0.2.0 - Authentication module completed.
- 0.3.0 - Associations core module completed.
- 1.0.0 - Approved training project release.

---

## Change Entry Template

## [Version] - YYYY-MM-DD

### Added

- New features, screens, endpoints, database entities, or documentation.

### Changed

- Updated behavior, design, architecture, validation, or workflow.

### Fixed

- Corrected errors or implementation issues.

### Removed

- Removed approved scope, files, or obsolete behavior.

### Verified

- Tests, analysis results, emulator checks, API checks, or database checks.

### Flutter Foundation

- Created the new DARRA Flutter project from scratch.
- Configured the Dart package name as darra_app.
- Configured the Android application ID as com.darra.darra_app.
- Verified the clean Flutter project with flutter analyze.
- Initialized Git at the DARRA project root.
- Changed the primary branch to main.
- Added the root .gitignore file.
- Approved and stored the DARRA logo asset system.

### Verified

- Flutter dependencies resolved successfully.
- flutter analyze completed with no issues.
- All Flutter foundation tests passed.
- DARRA mobile foundation is ready for the first approved screen design.
