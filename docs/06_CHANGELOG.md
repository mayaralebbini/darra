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

### MOB-02 Login

- Implemented MOB-02 Login from the approved design.
- Applied the English-only UI rule.
- Added the approved DARRA icon.
- Added email/mobile and password validation.
- Added password visibility control.
- Added Remember me.
- Added Forgot Password and Create Account navigation.
- Added loading and duplicate-submission protection.
- Added temporary mock login navigation.
- Added widget tests.
- Verified flutter analyze with no issues.
- Verified all Flutter tests passed.
- Backend authentication integration remains pending.

### MOB-03 Create Account

- Implemented MOB-03 Create Account from the approved design.
- Applied the English-only UI rule.
- Replaced the design icon with the approved DARRA icon.
- Removed the misleading multi-step indicator.
- Added personal-information and credential validation.
- Added country-code and mobile-number input.
- Added password and confirm-password visibility controls.
- Added an automatically generated simulated payment card.
- Removed CVV/CVC collection completely.
- Added mock-data safety notice.
- Added Terms and Conditions and Privacy Policy navigation.
- Added unsaved-registration confirmation.
- Added temporary mock registration success navigation.
- Added widget tests.
- Verified flutter analyze with no issues.
- Verified 5 Flutter tests passed.
- Backend registration integration remains pending.

### MOB-06 Terms and Conditions

- Implemented the English-only Terms and Conditions screen.
- Added compact DARRA branding and back navigation.
- Added training-environment and simulated-financial-activity notices.
- Added Jam3ete, Rentals, mock wallet, payment-card, privacy, and account-access sections.
- Added source-aware behavior for Registration, Login, and Settings.
- Added Privacy Policy deep-link navigation.
- Registration now receives the terms-acceptance result and preserves entered data.
- Added loading, decline confirmation, and error states.
- Removed the external decorative image and unsupported production legal claims.
- Verified flutter analyze with no issues.
- Verified all 8 Flutter tests passed.
- Backend acceptance API integration remains pending.

### MOB-07 Main Module Selection

- Implemented the English-only Main Module Selection screen.
- Added the Jam3ete and Rentals module cards.
- Replaced Jam'iya and Associations with Jam3ete in user-facing UI.
- Added an API-ready home summary provider.
- Added loading, error, retry, refresh, and zero-summary states.
- Added the shared DARRA application header.
- Added Home, Wallet, Alerts, and Profile bottom navigation.
- Added unread-notification badges.
- Added StatefulShellRoute indexed-stack navigation.
- Added placeholder destinations for screens pending approved designs.
- Removed unsupported Darra Intelligence branding.
- Verified flutter analyze with no issues.
- Verified all 10 Flutter tests passed.
- Backend home-summary integration remains pending.

---

### ASC-01 Jam3ete Home

- Implemented the Jam3ete module home screen.
- Added Created, Joined, and Pending group tabs.
- Added group summary counts.
- Added Browse Public, Join by Code, Create Jam3ete, and Invitations quick actions.
- Added role-aware Jam3ete group cards.
- Added contribution, start-date, share-progress, status, and next-action information.
- Added invitation and owner join-request attention cards.
- Added loading, error, retry, empty, and pull-to-refresh states.
- Added temporary Riverpod simulated data provider.
- Added `/associations` route hierarchy and placeholder destinations.
- Preserved Jam3ete as the visible product label and Associations as the internal module name.
- Verified English-only Flutter content.
- Verified flutter analyze with no issues.
- Verified all 12 Flutter tests passed.
- Backend API integration remains pending.

---

### ASC-02 Public Jam3ete

- Implemented the Public Jam3ete browsing screen.
- Added group-name and owner-name search.
- Added All, Open, Starting Soon, and Few Shares Left quick filters.
- Added lifecycle, date-range, and available-share detailed filters.
- Added a reusable filter modal bottom sheet.
- Added public group cards with owner, status, contribution, start date, and share capacity.
- Added explicit filled-share and available-share information.
- Added loading skeletons, empty states, error handling, Retry, and pull-to-refresh.
- Added dynamic future training dates.
- Added navigation from public group cards to ASC-03 Jam3ete Details.
- Updated the shared application shell for route-aware titles and back behavior.
- Replaced the Public Jam3ete placeholder in the router.
- Preserved the rule that public join requests require owner approval.
- Verified flutter analyze with no issues.
- Verified ASC-02 with 3 passing widget tests.
- Verified the complete Flutter suite with 15 passing tests.
- Backend API integration remains pending.

---

### ASC-03 Jam3ete Details

- Implemented the shared Jam3ete Details screen.
- Added `/associations/:associationId` route integration.
- Connected ASC-02 public cards to the real details screen.
- Added visibility, lifecycle status, filling progress, contribution, receiving amount, duration, start date, capacity, and approved-member information.
- Added conditions and description display.
- Added Guest, Pending Requester, Owner, Member, and Invited relationship states.
- Added the share-selection bottom sheet.
- Enforced share selection between one and the available capacity.
- Preserved the rule that applicants cannot select receiving turns.
- Added simulated join-request submission and cancellation.
- Added simulated invitation acceptance and rejection.
- Added full-capacity and joining-disabled states.
- Added loading, Retry, pull-to-refresh, and not-found handling.
- Removed duplicate navigation, external member images, unapproved badges, fees, and real-wallet requirements from the designer reference.
- Added `AssociationMockCatalog` as the shared temporary data source for ASC-02 and ASC-03.
- Prepared providers for future Repository and NestJS API integration.
- Verified `flutter analyze` with no issues.
- Verified ASC-02 with 3 passing tests.
- Verified ASC-03 with 4 passing tests.
- Verified the complete Flutter suite with 19 passing tests.
- Backend API integration remains pending.
