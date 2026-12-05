# DARRA Changelog

This document records the major approved changes and completed development milestones in the DARRA project.

---

## [Unreleased]

### Added - Rental Categories (December 2026)

- Rental categories: Residential, Commercial, Vehicles, Machinery & equipment, each with subtypes and category-specific attributes validated by a backend registry.
- DAY / WEEK / MONTH pricing units with a unit-aware schedule calculator (DAY 1-90 days, WEEK 7-366 days, half-up rounding with the remainder on the last installment). Annual billing for commercial contracts.
- Informational security deposit on every contract.
- `GET /rentals/categories` endpoint.
- Vehicle approval requires the tenant's driving-license confirmation (stored as a timestamp, no license number).
- Mobile: "What are you renting?" bottom sheet, category-aware form sections, pricing-unit selector, Rental terms section for vehicles and machinery, category chips, Rentals Home category filter chips, category-specific metric boxes and unit-aware schedule labels. English and Arabic strings.
- Admin portal: Category filter and column on Rental Contracts Management; category, pricing and attribute details on Rental Contract Details.
- Demo seed: eight category demo contracts (DEMO-RNT-003 to DEMO-RNT-010).
- Migrations `20261205143300_rental_categories` and `20261205160000_rental_categories_constraints` (additive; existing contracts become Residential / Monthly with unchanged schedules).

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

### ASC-04 Join by Code

- Implemented the Join by Code screen for accessing private Jam3ete groups.
- Added `/associations/join-code` route integration.
- Added a six-character code input that accepts English letters and numbers only.
- Added automatic uppercase normalization and input-length validation.
- Added loading and duplicate-request prevention during validation.
- Added Valid, Invalid, Expired, Already Used, and API Error states.
- Added a limited verified private Jam3ete preview.
- Added owner, monthly contribution, capacity, available shares, and expected start-date information.
- Connected the valid mock code `JAM123` to `private-code-association-001`.
- Added the private Jam3ete record to the shared `AssociationMockCatalog`.
- Prevented the private record from appearing in ASC-02 Public Jam3ete.
- Connected the View Jam3ete Details action to ASC-03.
- Preserved the rule that validation does not create membership or submit a join request.
- Preserved the rule that validation does not consume the single-use code.
- Documented that code consumption must occur with successful join-request creation in one backend transaction.
- Added the draft `POST /api/associations/join-codes/validate` API contract.
- Added 5 widget tests covering all validation outcomes.
- Verified `flutter analyze` with no issues.
- Verified ASC-04 with 5 passing tests.
- Verified the complete Flutter suite with 24 passing tests.
- Backend API integration remains pending.


### ASC-05 Create Jam3ete

- Implemented the Create Jam3ete screen.
- Added `/associations/create` route integration.
- Added the temporary `/associations/create/review` route for ASC-06.
- Replaced the previous Create Jam3ete placeholder with the implemented screen.
- Added a shared Riverpod creation-draft provider.
- Added draft preservation when navigating to ASC-06 and returning for editing.
- Added discard confirmation when leaving an edited creation draft.
- Added Jam3ete Name validation.
- Added Public and Private visibility selection with contextual descriptions.
- Added Monthly Receiving Amount input with monetary validation.
- Added Total Shares controls with a supported range from 2 to 50.
- Added read-only Monthly Cycles calculated from Total Shares.
- Added automatic Monthly Contribution per Share calculation.
- Added a future-only Start Date picker.
- Added dynamic Owner Receiving Turn selection based on Total Shares.
- Preserved the rule that applicants do not select their own receiving turns.
- Separated Description and Conditions into independent fields.
- Added client-side validation messages for all required fields.
- Added a training-mode notice for simulated financial activity.
- Added reusable Jam3ete Type, Share Count, and Contribution Summary components.
- Ensured Review Jam3ete validates and preserves the draft without creating a database record.
- Documented that final creation must occur from ASC-06 only.
- Added the draft `POST /api/associations` contract.
- Documented the required backend creation transaction.
- Added 5 widget tests for initial values, calculations, visibility selection, validation, and draft preservation.
- Verified ASC-05 with 5 passing tests.
- Verified the complete Flutter suite with 29 passing tests.
- Verified `flutter analyze` with no issues.
- Backend API integration remains pending.


### ASC-06 Review Jam3ete

- Implemented the Review Jam3ete screen.
- Replaced the temporary `/associations/create/review` placeholder with the completed ASC-06 screen.
- Added the temporary `/associations/create/success` route for ASC-07.
- Added complete review of the draft created in ASC-05.
- Displayed Jam3ete name, visibility, receiving amount, total shares, monthly cycles, start date, owner receiving turn, description, and conditions.
- Added the Monthly Contribution per Share calculation summary.
- Added Public and Private visibility badges and descriptions.
- Added the `READY FOR REVIEW` state.
- Confirmed that no Jam3ete is created before final submission.
- Added Edit behavior that returns to ASC-05 while preserving the complete creation draft.
- Added dedicated missing-draft and invalid-draft recovery states.
- Added the `Jam3eteCreationResult` domain model.
- Added creation lifecycle and private-access result models.
- Added the `jam3eteCreationProvider` submission-state provider.
- Added the `jam3eteCreationExecutorProvider` abstraction.
- Added Idle, Creating, Success, and Failure submission states.
- Added prevention of duplicate mobile submissions while creation is in progress.
- Disabled Edit, Confirm, and normal back navigation during submission.
- Added loading feedback with `Creating Jam3ete...`.
- Added retryable Network, Server, and Unexpected failure states.
- Added non-retryable Invalid Draft and Conflict failure states.
- Preserved the complete creation draft after all creation failures.
- Added a reusable creation-error card with Edit Draft and Try Again actions.
- Added a temporary mock creation executor.
- Added navigation to ASC-07 after successful creation.
- Passed the complete `Jam3eteCreationResult` to the success route.
- Removed the design's embedded success overlay.
- Removed unsupported Smart Contract wording.
- Added a training-mode notice for simulated financial activity.
- Updated the `POST /api/associations` contract.
- Added request-header documentation for JWT authentication and idempotency.
- Added successful response, private-access, failure-mapping, and transaction details.
- Documented backend responsibility for financial calculations, identifiers, capacity, lifecycle status, and duplicate-submission protection.
- Added 6 ASC-06 widget tests.
- Verified ASC-06 with 6 passing tests.
- Verified the complete Flutter suite with 35 passing tests.
- Verified `flutter analyze` with no issues.
- Backend API integration remains pending.
---

### ASC-07 Jam3ete Created and Share

- Implemented the Jam3ete Created and Share screen.
- Replaced the temporary `/associations/create/success` placeholder with the completed ASC-07 screen.
- Connected ASC-07 to the successful `Jam3eteCreationResult` returned from ASC-06.
- Added a dedicated missing-result recovery state for direct or invalid route access.
- Added the successful creation header and `OPEN_FOR_JOINING` lifecycle status.
- Added a creation summary containing monthly contribution, available shares, and planned start date.
- Added Private Jam3ete sharing behavior with a backend-provided six-character Join Code.
- Added Public Jam3ete sharing behavior without exposing a Join Code.
- Added Join Code copying through the device clipboard.
- Added temporary `Copied` feedback and copy-error handling.
- Added native Android and iOS sharing through `share_plus`.
- Added replaceable clipboard and native-share executors for automated testing.
- Added loading and error states for copying and sharing.
- Disabled Private invitation actions when the Join Code or invitations are unavailable.
- Added invitation text explaining that every join request requires owner approval.
- Removed the proposed Early Bird badge because badges are outside the approved project scope.
- Added controlled system-back navigation that returns to Jam3ete Home.
- Prevented navigation back to ASC-06 after successful creation.
- Connected Go to Management to `/associations/{associationId}/manage`.
- Connected Back to Jam3ete Home to `/associations`.
- Updated `Jam3etePrivateAccess` to include the backend-generated `joinCode`.
- Updated the temporary creation executor to return `DRX9B2` for Private Jam3ete.
- Updated the `POST /api/associations` success contract for Private and Public results.
- Documented that Flutter must never generate or fabricate a Join Code.
- Added `share_plus` to the Flutter project dependencies.
- Added 7 ASC-07 widget tests.
- Verified ASC-07 with 7 passing tests.
- Verified the complete Flutter suite with 42 passing tests.
- Verified `flutter analyze` with no issues.
- Verified `git diff --check` with no whitespace errors.
- Backend API integration remains pending.

---

### ASC-08 Jam3ete Management

- Implemented the Jam3ete Management screen.
- Replaced the temporary `/associations/{associationId}/manage` placeholder with the completed ASC-08 screen.
- Added the dedicated `AssociationManagementData` domain model.
- Added the `AssociationManagementPermissions` model.
- Added the `AssociationManagementPrivateAccess` model.
- Added the `AssociationManagementInsight` model.
- Added typed management loading failures for not-found, permission-denied, management-disabled, temporary-unavailable, and unknown-error states.
- Added the `associationManagementProvider` using a replaceable backend-ready loader.
- Connected ASC-08 to the successful `Jam3eteCreationResult` returned after creation.
- Added `displayId` to `Jam3eteCreationResult`.
- Updated the mock creation executor and related tests to return a backend-style display identifier.
- Implemented the Jam3ete management summary with:
  - Jam3ete display ID.
  - Jam3ete name.
  - Lifecycle status.
  - Filled and total shares.
  - Available shares.
  - Active-member count.
  - Planned start date.
  - Monthly receiving day.
- Added the owner-only Management Hub.
- Added the Members & Shares navigation entry for ASC-09.
- Added the Receiving Schedule navigation entry for ASC-10.
- Added the Join Requests navigation entry for ASC-11.
- Added the Invite Members navigation entry for ASC-12.
- Added temporary nested placeholder routes for ASC-09 through ASC-12.
- Added pending join-request badges that appear only when the pending count is greater than zero.
- Added Private Jam3ete invitation-availability handling.
- Added Public Jam3ete sharing behavior without requiring a Private Join Code.
- Enforced `canManage` as the primary permission gate.
- Prevented child management actions from opening when `canManage` is false.
- Restricted ASC-08 to the Jam3ete owner.
- Removed the Open Management action from approved members in ASC-03.
- Added an informational Active Member state for approved members.
- Added a backend-provided prioritized management insight.
- Added pull-to-refresh behavior.
- Added manual retry for temporary loading failures.
- Disabled automatic Riverpod retry for the management provider.
- Added loading, not-found, permission-denied, management-disabled, temporary-unavailable, and unknown-error states.
- Reused ASC-03 for View Jam3ete Details instead of creating a duplicate details screen.
- Added reusable management summary, tile, insight, details-action, loading, and state widgets.
- Added the approved `GET /api/associations/:associationId/management` contract.
- Documented owner authorization and management permission rules.
- Documented Private and Public management-response behavior.
- Documented lifecycle, insight, refresh, retry, and error-response rules.
- Added 7 ASC-08 widget tests.
- Updated ASC-03 tests to verify that members cannot access owner-management tools.
- Verified ASC-03 with 4 passing tests.
- Verified ASC-08 with 7 passing tests.
- Verified the complete Flutter suite with 49 passing tests.
- Verified `flutter analyze lib test` with no issues.
- Backend API integration remains pending.

---

### ASC-09 Members & Shares

- Implemented the Members & Shares management screen.
- Replaced the temporary `/associations/{associationId}/manage/members` placeholder with the completed ASC-09 screen.
- Connected ASC-09 to ASC-08 Jam3ete Management.
- Added the dedicated `AssociationMembersData` domain model and member-management supporting models.
- Added typed member roles for Owner and Member.
- Added typed contribution statuses:
  - Not Started.
  - Due.
  - Paid.
  - Overdue.
  - Completed.
- Added member-level permissions for share adjustment, receiving-turn assignment, and member removal.
- Enforced both `canManage` and `canManageMembers` for member-management access.
- Preserved `canManage` as the primary management permission gate.
- Added a shared `AssociationManagementMockCatalog` used by ASC-08 and ASC-09.
- Removed duplicate management seed logic that could cause member and share totals to diverge between screens.
- Added the `associationMembersProvider` with replaceable backend-ready loading behavior.
- Added the `associationMembersStoreProvider` to keep simulated member mutations synchronized during the current training implementation.
- Added the `associationMemberActionProvider` for member-management operations.
- Added the approved-member directory.
- Kept pending join requests outside ASC-09 for future ASC-11 handling.
- Added total approved members, filled shares, total shares, and available-share statistics.
- Included the Jam3ete owner in the approved-member directory.
- Added support for members owning one or multiple shares.
- Added receiving-turn display for every member.
- Preserved the rule that every share requires exactly one receiving turn.
- Added Complete receiving-turn assignment state.
- Added Partial receiving-turn assignment state.
- Added Unassigned receiving-turn state.
- Added sorting by Receiving Turn.
- Added sorting by Member Name.
- Added sorting by Share Count.
- Kept members without assigned receiving turns last when sorting by receiving turn.
- Added optional avatar support with initials as the fallback.
- Excluded fake online-presence indicators.
- Added member-details and member-actions bottom sheets.
- Added share-adjustment dialog behavior.
- Added simulated share-capacity validation.
- Prevented member share increases from exceeding total Jam3ete capacity.
- Enforced a minimum of one share for the Jam3ete owner.
- Added non-owner member removal with explicit confirmation.
- Prevented removal of the Jam3ete owner.
- Released removed members' shares back to the available-share count.
- Updated filled-share and available-share totals after member share changes.
- Updated member and share totals after member removal.
- Added receiving-turn assignment navigation to ASC-10.
- Added the selected `memberId` as a query parameter when navigating from ASC-09 to ASC-10.
- Connected Invite Members navigation to ASC-12.
- Added loading state.
- Added permission-denied state.
- Added retryable temporary-unavailable state.
- Added inconsistent-data state.
- Added unknown-error state.
- Added manual retry behavior.
- Disabled automatic Riverpod retry where controlled retry behavior is required.
- Added lifecycle-based read-only behavior for:
  - Active.
  - Suspended.
  - Cancelled.
  - Completed.
- Kept member-management actions simulated until NestJS integration is completed.
- Added the approved `GET /api/associations/:associationId/management/members` contract.
- Added the approved `PATCH /api/associations/:associationId/members/:memberId/shares` contract.
- Added the approved `DELETE /api/associations/:associationId/members/:memberId` contract.
- Documented backend authority for membership, roles, permissions, share capacity, receiving turns, contribution status, lifecycle restrictions, owner protection, and transaction consistency.
- Documented the contract boundary between ASC-09 Members & Shares and ASC-10 Receiving Schedule.
- Added 12 ASC-09 tests covering loading, member display, roles, shares, receiving-turn states, sorting, permissions, retry, share adjustment, member removal, owner protection, read-only lifecycle behavior, ASC-10 navigation, and ASC-12 navigation.
- Fixed a Riverpod lifecycle issue discovered during widget testing by removing provider mutation during widget-tree initialization.
- Fixed member-statistics layout behavior discovered during widget testing.
- Verified `flutter analyze lib test` with no issues.
- Verified ASC-09 with 12 passing tests.
- Verified the complete Flutter suite with 61 passing tests.
- Backend API integration remains pending.

---

### ASC-10 Receiving Schedule

- Implemented the Receiving Schedule management screen.
- Replaced the temporary `/associations/{associationId}/manage/schedule` placeholder with the completed ASC-10 screen.
- Connected ASC-10 to ASC-08 Jam3ete Management and ASC-09 Members & Shares.
- Added optional `memberId` query focus when opening ASC-10 from a selected ASC-09 member.
- Added the dedicated receiving-schedule domain models for permissions, turns, member options, assignment states, timeline states, save requests, failures, and action state.
- Added the `associationScheduleProvider` with replaceable backend-ready loading behavior.
- Added local draft state for schedule editing.
- Added schedule version state for optimistic-concurrency preparation.
- Added whole-schedule save behavior.
- Added synchronization from saved schedule assignments back into ASC-09 simulated member receiving-turn summaries.
- Added assigned-turn and remaining-turn summary cards.
- Added one receiving-turn row for every Jam3ete share.
- Added Owner Reserved, Assigned, and Unassigned assignment states.
- Added Upcoming, Current, and Completed timeline states.
- Preserved the owner receiving turn selected during creation as fixed and non-editable.
- Added Assign Member for unassigned editable turns.
- Added Change and Clear actions for editable assigned turns.
- Limited assignment options to approved members who still require receiving turns for owned shares.
- Supported members with multiple shares receiving multiple distinct turns.
- Added schedule-completeness validation.
- Added structural validation for duplicate, missing, out-of-range, unknown-member, over-assigned-member, and owner-reservation inconsistencies.
- Allowed partial schedule saves before activation.
- Added dirty-state tracking and disabled Save Schedule when no valid change exists.
- Added unsaved-change confirmation before leaving edited schedule data.
- Added focused-member guidance when ASC-10 is opened from ASC-09.
- Added loading, not-found, permission-denied, management-disabled, temporary-unavailable, inconsistent-data, and unknown-error handling.
- Added retry behavior for temporary failures.
- Added save failure handling for validation, conflict, temporary-unavailable, and unknown failures.
- Added lifecycle-based read-only behavior for Active, Suspended, Cancelled, and Completed Jam3ete states.
- Removed payout/payment timeline behavior from ASC-10.
- Kept all financial activity simulated and excluded real payment controls.
- Added the approved `GET /api/associations/:associationId/management/schedule` contract.
- Added the approved `PUT /api/associations/:associationId/management/schedule` contract.
- Documented whole-schedule atomic saving, version conflicts, owner reserved-turn protection, member/share reconciliation, backend date authority, lifecycle authority, and transaction integrity.
- Added 11 ASC-10 widget tests.
- Fixed receiving-turn timeline layout sizing discovered during widget testing.
- Verified ASC-10 with 11 passing tests.
- Verified the complete Flutter suite with 72 passing tests.
- Verified `flutter analyze` with no issues.
- Backend API integration remains pending.

---

### ASC-11 Join Requests

- Implemented the Join Requests management screen.
- Added the technical route `/associations/{associationId}/manage/join-requests`.
- Connected ASC-11 to ASC-08 Jam3ete Management.
- Added dedicated join-request domain models and typed request sources.
- Added Public Listing and Private Code request-source handling.
- Added the `associationJoinRequestsProvider` with replaceable backend-ready loading behavior.
- Added simulated join-request state storage for the current training implementation.
- Added join-request action handling for Approve and Reject.
- Enforced both `canManage` and `canReviewJoinRequests`.
- Preserved `canManage` as the primary management permission gate.
- Added pending-request count and current available-share summary.
- Added applicant identity, initials fallback, requested shares, request source, and request date information.
- Added Approve confirmation.
- Added Reject confirmation.
- Added duplicate-action prevention while a request action is processing.
- Added approval-time share-capacity validation.
- Added simulated approved-member creation after successful approval.
- Added requested-share assignment to the newly approved member.
- Preserved the rule that approval does not automatically assign receiving turns.
- Added optional Assign Turn navigation to ASC-10 using the newly approved member ID.
- Synchronized approved-member state with ASC-09 Members & Shares.
- Synchronized pending-request count with ASC-08 Jam3ete Management.
- Preserved share capacity when a request is rejected.
- Added loading state.
- Added empty state.
- Added permission-denied state.
- Added lifecycle read-only state.
- Added action-submitting state.
- Added capacity-conflict handling.
- Added temporary-unavailable handling.
- Added inconsistent-data handling.
- Added unknown-error handling.
- Added the approved `GET /api/associations/:associationId/management/join-requests` contract.
- Added the approved `PATCH /api/association-join-requests/:requestId/approve` contract.
- Added the approved `PATCH /api/association-join-requests/:requestId/reject` contract.
- Documented atomic approval behavior, capacity revalidation, membership creation, share updates, pending-count updates, audit expectations, and receiving-turn separation.
- Added 9 ASC-11 widget tests.
- Verified ASC-11 with 9 / 9 passing tests.
- Backend API integration remains pending.

---

### ASC-12 Invite Members

- Implemented the Invite Members owner-management screen.
- Added the technical route `/associations/{associationId}/manage/invite`.
- Connected ASC-12 to ASC-08 Jam3ete Management and ASC-09 Members & Shares.
- Added dedicated invitation domain models.
- Added typed invitation statuses:
  - Pending.
  - Accepted.
  - Declined.
  - Cancelled.
- Added the `associationInvitationsProvider` with replaceable backend-ready loading behavior.
- Added simulated invitation storage for cross-screen consistency during the training implementation.
- Added the invitation action provider.
- Enforced both `canManage` and `canInviteMembers`.
- Preserved `canManage` as the primary management permission gate.
- Added Invite by Username.
- Added requested-share selection.
- Added username normalization and validation.
- Added existing-member validation.
- Added duplicate pending invitation validation.
- Added current share-capacity validation.
- Preserved the rule that sending an invitation does not reserve shares.
- Preserved the rule that invitation acceptance must revalidate capacity later.
- Added invitation history containing Pending, Accepted, Declined, and Cancelled states.
- Added Pending-only invitation cancellation.
- Preserved available-share capacity when cancelling a pending invitation.
- Added Private Jam3ete Join Code display.
- Added Copy Join Code through the device clipboard.
- Added lightweight invitation-message preview without adding a new native sharing dependency.
- Excluded live user search, contacts integration, QR-code generation, SMS invitations, and email invitations from the current ASC-12 scope.
- Added loading state.
- Added empty sent-invitations state.
- Added permission-denied state.
- Added validation feedback.
- Added duplicate invitation feedback.
- Added existing-member feedback.
- Added capacity feedback.
- Added lifecycle read-only behavior.
- Added cancellation confirmation.
- Added conflict and failure handling.
- Added the approved `GET /api/associations/:associationId/management/invitations` contract.
- Added the approved `POST /api/associations/:associationId/management/invitations` contract.
- Added the approved `PATCH /api/association-invitations/:invitationId/cancel` contract.
- Documented that invitation creation and cancellation do not change approved membership, filled shares, available shares, or receiving-turn assignments.
- Left ASC-13 member-side Accept and Decline API paths intentionally pending until ASC-13 product review.
- Added 9 ASC-12 widget tests.
- Fixed the ASC-12 cancellation widget-test timing so the simulated delayed cancellation finishes before persisted store assertions are evaluated.
- Verified ASC-12 with 9 / 9 passing tests.
- Backend API integration remains pending.

---

### Documentation and Regression Checkpoint - ASC-11 / ASC-12

- Added DEC-029 for Jam3ete Join Requests Management.
- Added DEC-030 for Jam3ete Member Invitations Management.
- Updated `03_PROJECT_STATUS.md` through the ASC-12 implementation checkpoint.
- Updated `04_SCREEN_TRACKER.md` through ASC-12.
- Updated `05_API_CONTRACTS.md` with approved ASC-11 and ASC-12 contracts.
- Preserved ASC-13 Association Invitations as the remaining Jam3ete screen pending review.
- Corrected Jam3ete progress to 12 of 13 implemented screens.
- Recorded 17 of 39 mobile screens currently implemented.
- Recorded 17 of 46 total core screens currently implemented.
- Verified ASC-11 tests: 9 / 9 passed.
- Verified ASC-12 tests: 9 / 9 passed.
- Verified ASC-11 and ASC-12 focused tests: 18 / 18 passed.
- Verified the complete Flutter regression suite: 90 / 90 passed.
- Verified current Flutter static analysis with no reported implementation issues.
- Android Emulator verification remains deferred until the complete Jam3ete screen group is implemented.
- Next implementation target: ASC-13 Association Invitations.
---

### ASC-13 Association Invitations

- Implemented the member-side Association Invitations screen.
- Added the technical route `/associations/invitations`.
- Replaced the previous Association Invitations placeholder with the completed ASC-13 screen.
- Added dedicated received-invitation domain models.
- Added typed received-invitation statuses:
  - Pending.
  - Accepted.
  - Declined.
  - Cancelled.
  - Expired.
- Added Pending and History invitation views.
- Added invitation summary information containing Jam3ete display ID, name, inviter, requested shares, monthly contribution, planned start date, sent date, and expiration information.
- Added the `receivedAssociationInvitationsProvider` with a replaceable backend-ready loader.
- Added simulated received-invitation storage for cross-screen state consistency.
- Added the invitation-response action provider.
- Added Accept confirmation.
- Added Decline confirmation.
- Added duplicate-action prevention while an invitation response is processing.
- Added expiration normalization and read-only expired-invitation behavior.
- Added defensive Already Member behavior for stale invitations.
- Added acceptance-time share-capacity validation.
- Added the `INSUFFICIENT_SHARE_CAPACITY` conflict behavior.
- Added simulated membership creation after successful invitation acceptance.
- Assigned the invitation's requested share count to the accepted simulated membership.
- Updated simulated filled-share and available-share capacity after successful acceptance.
- Preserved the rule that successful acceptance does not automatically assign receiving turns.
- Preserved the rule that receiving turns remain owner-managed through ASC-10 Receiving Schedule.
- Preserved share capacity when an invitation is declined.
- Added Pending-to-History transition after Accept and Decline.
- Added loading state.
- Added empty Pending state.
- Added temporary-unavailable state.
- Added action-failure and capacity-conflict handling.
- Added View Details navigation that reuses ASC-03 instead of creating a duplicate Jam3ete details screen.
- Synchronized ASC-13 invitation state with Jam3ete Home.
- Synchronized accepted / declined invitation relationship state with ASC-03.
- Updated ASC-01 home-provider behavior to consume the received-invitation state.
- Updated ASC-01 widget tests with deterministic received-invitation provider isolation.
- Added the approved `GET /api/users/me/association-invitations` contract.
- Added the approved `PATCH /api/association-invitations/:invitationId/accept` contract.
- Added the approved `PATCH /api/association-invitations/:invitationId/decline` contract.
- Documented authenticated invitation ownership, Pending-only response rules, expiration handling, capacity revalidation, atomic membership creation, share updates, receiving-turn separation, audit expectations, and cross-screen synchronization.
- Added 11 ASC-13 widget tests.
- Fixed ASC-13 widget-test hit-testing by scrolling action buttons into the test viewport before tapping.
- Verified ASC-13 with 11 / 11 passing tests.
- Verified ASC-01 focused regression tests with 2 / 2 passing tests.
- Verified the complete Flutter regression suite with 101 / 101 passing tests.
- Verified `flutter analyze` with no issues.
- Backend API integration remains pending.
- Final release APK / physical Android device runtime verification for the complete Jam3ete module remains pending.

---

### Documentation and Regression Checkpoint - ASC-13 / Complete Jam3ete Screen Group

- Added DEC-031 for Jam3ete Received Association Invitations.
- Finalized the ASC-13 member-side API methods and paths.
- Updated `03_PROJECT_STATUS.md` through the ASC-13 implementation checkpoint.
- Updated `04_SCREEN_TRACKER.md` through ASC-13.
- Updated `05_API_CONTRACTS.md` with approved ASC-13 received-invitation, Accept, and Decline contracts.
- Updated `06_CHANGELOG.md` with the ASC-13 implementation milestone.
- Recorded Jam3ete screen implementation as 13 of 13 screens.
- Recorded Jam3ete screen implementation progress as 100%.
- Recorded 18 of 39 mobile screens currently implemented.
- Recorded mobile implementation progress as 46.2%.
- Recorded 18 of 46 total core screens currently implemented.
- Recorded overall core implementation progress as 39.1%.
- Preserved `API Pending` status for mock-backed Jam3ete screens until NestJS integration.
- Verified ASC-13 tests: 11 / 11 passed.
- Verified ASC-01 focused regression tests: 2 / 2 passed.
- Verified the complete Flutter regression suite: 101 / 101 passed.
- Verified `flutter analyze`: No issues found.
- Final release APK / physical Android device runtime verification remains pending for the complete Jam3ete group.
- ASC-13 focused Git commit is complete (`a1bee7e feat: complete ASC-13 association invitations`).
- Next checkpoint: finalize the DARRA mobile branding source-control checkpoint, then begin the Rentals mobile module.
- Jam3ete final visual runtime QA remains deferred to a release APK on a physical Android device.

---

### DARRA Mobile Branding Foundation - 2026-08-10

#### Added

- Added `flutter_launcher_icons` as a development dependency.
- Added `flutter_native_splash` as a development dependency.
- Added `flutter_launcher_icons.yaml`.
- Added `flutter_native_splash.yaml`.
- Generated the Android launcher icon from the official `DARRA_Icon_Transparent.png` asset.
- Generated Android adaptive launcher-icon resources.
- Generated Android native splash resources for standard Android versions.
- Generated Android 12+ native splash resources.
- Added the generated Android color, drawable, mipmap, and Android 12 style resources required by the launcher icon and native splash.

#### Changed

- Upgraded MOB-01 Splash Screen from the initial static placeholder into the animated DARRA Flutter splash experience.
- Added animated logo entrance using fade, scale, and slide transitions.
- Added a subtle animated pulse ring around the DARRA icon.
- Added animated DARRA branding presentation.
- Added a lightweight three-dot loading animation during temporary session resolution.
- Added a smooth splash exit before navigation.
- Preserved the current temporary session behavior that routes to Login until secure JWT session handling is connected.
- Kept the native splash intentionally lightweight so Android can hand off quickly to the animated Flutter splash.
- Configured the Android launcher icon with the official DARRA icon and the approved DARRA background color.
- Updated the MOB-01 widget test to support the animated splash lifecycle.

#### Branding Configuration

- DARRA primary color: `#000666`.
- DARRA application background: `#F8F9FB`.
- Android launcher icon source: `assets/brand/DARRA_Icon_Transparent.png`.
- Android native splash image source: `assets/brand/DARRA_Icon_Transparent.png`.
- Animated Flutter splash uses the official DARRA icon and horizontal logo assets.
- iOS launcher-icon generation is intentionally disabled in the current Windows development checkpoint because the current Flutter workspace does not contain the required iOS Runner asset structure.

#### Verified

- `dart format` completed successfully for the updated splash screen.
- `flutter analyze` completed with no issues after the animated splash implementation.
- Android launcher icon generation completed successfully.
- Android native splash generation completed successfully.
- Focused MOB-01 test passed: 1 / 1.
- Complete Flutter regression suite passed: 101 / 101.
- `git diff --check` reported no whitespace errors; only Windows LF-to-CRLF warnings were reported.
- Existing Jam3ete automated regression coverage remains green after the shared branding changes.

#### Pending Runtime QA

- Final launcher-icon visual verification on a physical Android device.
- Final Android native splash visual verification using a release APK.
- Final animated Flutter splash visual verification on a physical Android device.
- Final complete Jam3ete runtime QA using a release APK.
- Real secure-session / JWT resolution for MOB-01 remains pending backend integration.

#### Next Development Phase

- The Jam3ete Flutter screen implementation remains complete at 13 / 13 screens.
- Deferred APK / physical-device runtime QA does not block continued development.
- The next active mobile development module is Rentals.
- Shared router, shell, theme, navigation, and common-widget changes made during Rentals development must continue to be followed by Flutter analysis and the full regression suite.

---

### Rentals Routing and API Foundation - 2026-08-10

#### Added

- Added the approved Rentals route family under `/rentals`.
- Added route helpers for:
  - `/rentals`
  - `/rentals/create`
  - `/rentals/create/review`
  - `/rentals/create/success`
  - `/rentals/verification-requests/:requestId`
  - `/rentals/:contractId`
  - `/rentals/:contractId/tenant-review`
  - `/rentals/:contractId/termination/request`
  - `/rentals/:contractId/termination/:requestId/review`
- Kept Rentals inside the existing Home shell branch instead of creating a new bottom-navigation destination.
- Updated the shared DARRA application shell with Rentals-aware titles and fallback navigation.
- Added the first approved Rentals API contract family to `05_API_CONTRACTS.md`.
- Added backend-ready Rentals lifecycle statuses, contextual Landlord / Tenant roles, permissions, duplicate-protection rules, privacy rules, and transaction boundaries.
- Added the approved Rentals API paths for RNT-01 through RNT-09.
- Preserved unresolved business decisions as unresolved instead of inventing client behavior.

#### Changed

- Replaced the previous `/home/rentals` direction with the approved top-level `/rentals` route inside the existing Home branch.
- Confirmed that the bottom-navigation Home destination remains Home and must not be renamed to Rentals.
- Confirmed that Contract Code submission must not expose protected rental information before landlord verification.
- Confirmed that the backend remains authoritative for rental status transitions, permissions, calculations, validation, concurrency, and persistence.

#### Verified

- `flutter analyze` completed with no issues.
- Complete Flutter regression suite remained green at 101 / 101 tests.
- Rentals routing and API foundation was committed in:
  - `a765f91 feat: establish Rentals routing and API foundation`

---

### RNT-01 Rentals Home - 2026-08-10

#### Added

- Implemented RNT-01 Rentals Home at `/rentals`.
- Replaced the previous Rentals placeholder with the real `RentalsHomeScreen`.
- Added Rentals domain models for:
  - Rental Home summary.
  - Rental Home permissions.
  - Rental Contract permissions.
  - Rental Contract summary.
  - Rental Contract role.
  - Rental Contract lifecycle status.
  - Needs Attention types and items.
  - All / Landlord / Tenant home filters.
- Added Contract Code domain models for:
  - Submission request.
  - Submission result.
  - Pending / Approved / Rejected request status.
  - Submission state.
  - Typed failure states.
  - Retryability rules.
  - Idempotency-key reuse rules.
- Added the temporary `RentalMockCatalog`.
- Added backend-ready simulated rental records for Landlord and Tenant roles.
- Added the `rentalHomeProvider` with:
  - Replaceable loader abstraction.
  - Shared in-memory store.
  - Defensive response consistency validation.
  - Typed Home failures.
  - Summary count support.
- Added the `rentalContractCodeProvider` with:
  - Replaceable executor abstraction.
  - Contract Code normalization.
  - Empty-submission prevention.
  - Duplicate-submit prevention while a request is processing.
  - Retryable failure handling.
  - Reuse of the same `Idempotency-Key` for the same unresolved retryable submission.
  - Safe success state without contract preview data.
- Added the `RentalContractCodeCard`.
- Added the `RentalAttentionCard`.
- Added the `RentalContractCard`.
- Added the Rentals Home hero.
- Added the Add New Contract action.
- Added Contract Code entry and Continue action.
- Added total-contract and Needs Attention summary cards.
- Added the Needs Attention section.
- Added the My Rentals section.
- Added All, Landlord, and Tenant filtering.
- Added role, status, property, other-party, monthly-rent, payment-cycle, start-date, and end-date presentation.
- Added the safe `Not linked yet` state before tenant verification.
- Added loading placeholders.
- Added empty-state handling.
- Added retryable Home error handling.
- Added Contract Code success and failure feedback.
- Added English-only training-mode messaging.
- Added RNT-01 automated test coverage.

#### Navigation

- Connected Add New Contract to RNT-02.
- Connected Tenant Verification actions to RNT-05.
- Connected Tenant Contract Review actions to RNT-06.
- Connected permitted Rental Contract cards to RNT-07.
- Connected Termination Review actions to RNT-09.
- Registered placeholder destinations for the approved RNT-02 through RNT-09 routes so current navigation does not fall through to Page Not Found.
- Intentionally did not fabricate a Returned With Notes edit route before that route is formally approved.
- Intentionally did not fabricate a Payment Issue route before the shared Wallet / Payments navigation is approved.

#### Privacy and Business Rules

- Contract Code submission creates a tenant-link verification request only.
- Flutter does not submit a tenant user ID; the authenticated backend session identifies the tenant candidate.
- Contract Code success does not reveal:
  - Contract terms.
  - Monthly rent.
  - Property details.
  - Payment schedule.
  - Landlord private details.
- The landlord must verify the tenant account before the tenant can review protected contract details.
- Flutter does not invent the final Contract Code format.
- Flutter only normalizes casing and prevents empty submission.
- Payment frequency remains limited to the approved 1, 3, or 6 month values.
- No partial payment, overpayment, payment splitting, interest, penalties, or late fees were introduced.
- Backend-calculated permissions and lifecycle state remain authoritative.
- Significant mutations remain subject to backend duplicate protection, idempotency, transaction integrity, and concurrency validation.

#### API Boundaries

- RNT-01 Home:
  - `GET /api/rentals/contracts/me`
- Contract Code link request:
  - `POST /api/rentals/contracts/link-requests/by-code`
- Contract Code submission uses:
  - `Authorization: Bearer <token>`
  - `Idempotency-Key: <unique-request-identifier>`
- Real Dio / NestJS integration remains pending.

#### Fixed During Verification

- Replaced an unsupported Flutter icon used by the Termination Request attention card with a supported icon.
- Corrected the RNT-01 widget-test override list to match the Riverpod version used by the project.
- Corrected RNT-01 test expectations for the two intentional `Needs Attention` labels.
- Corrected the Contract Code success-message test expectation.

#### Verified

- `dart format` completed successfully for all new Rentals source and test files.
- `flutter analyze` completed with no issues.
- RNT-01 focused tests passed: 11 / 11.
- Complete Flutter regression suite passed: 112 / 112.
- Existing Jam3ete, authentication, legal, and shared-navigation automated tests remained green.
- No known automated-test regression remains after the RNT-01 implementation.

#### Pending

- Real NestJS API integration.
- Real Dio repository implementation.
- Release APK / physical Android device visual and runtime verification.
- RNT-02 through RNT-09 implementation.
- Final Returned With Notes edit-route decision.
- Shared Wallet / Payment Issue navigation decision.

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 1 / 9 (11.1%).
- Mobile implemented screens: 19 / 39 (48.7%).
- Total core implemented screens: 19 / 46 (41.3%).
- Next active screen: RNT-02 Create / Edit Contract Profile.

---

### RNT-02 Create / Edit Contract Profile - 2026-08-11

#### Added

- Implemented RNT-02 Create / Edit Contract Profile.
- Added Create mode at `/rentals/create`.
- Added Edit mode at `/rentals/:contractId/edit`.
- Added Create Review route at `/rentals/create/review`.
- Added Edit Review route at `/rentals/:contractId/edit/review`.
- Added the shared `RentalContractFormScreen` for both Create and Edit workflows.
- Added backend-ready rental contract draft models.
- Added Riverpod draft-state management.
- Added create-draft preservation across RNT-02 → RNT-03 navigation.
- Added unsaved-change detection and discard confirmation.
- Added contract fields for:
  - Contract name.
  - Start date.
  - End date.
  - Monthly rent.
  - Payment frequency.
  - Contract description.
  - Terms.
  - Landlord notes.
- Added property fields for:
  - Property name.
  - Property type.
  - Governorate.
  - City / Area.
  - Detailed address.
  - Building number.
  - Floor number.
  - Unit number.
  - Rooms.
  - Bathrooms.
  - Approximate area.
  - Furnished state.
  - Property description.
- Added the approved payment-frequency values:
  - 1 month.
  - 3 months.
  - 6 months.
- Added simulated upfront-payment capture.
- Added scheduled-payment preview.
- Added full-month upfront coverage calculation.
- Added upfront-payment remainder detection.
- Preserved unresolved remainder-allocation behavior instead of fabricating client-side business rules.
- Added required-field validation before RNT-03.
- Added backend-authoritative Returned With Notes edit loading.
- Added read-only Tenant Return Notes.
- Added backend revision-number preservation for later resubmission.
- Added inconsistent/stale edit-data protection.
- Added authentication, authorization, not-found, state-conflict, unavailable, network, server, and inconsistent-data handling.
- Added explicit Retry behavior for retryable edit-load failures.
- Added RNT-01 Returned With Notes navigation to RNT-02 Edit.
- Added dedicated automated coverage for RNT-02.
- Added dedicated automated coverage for RNT-01 → RNT-02 Returned With Notes navigation.

#### API Contract

- Added the RNT-02 edit-load contract:
  - `GET /api/rentals/contracts/:contractId/edit`
- The edit-load endpoint is landlord-only.
- The editable workflow state is currently `RETURNED_WITH_NOTES`.
- The response includes the latest persisted contract revision.
- Tenant Return Notes remain read-only.
- Landlord and tenant identities are not editable in RNT-02.
- Backend permissions and revision validation remain authoritative.
- Flutter may calculate payment previews for immediate display only.
- Final calculations remain backend-authoritative.
- Real NestJS / Dio integration remains pending.

#### Changed

- Replaced the RNT-02 create placeholder with the real contract form.
- Added the formally approved Returned With Notes edit route:
  - `/rentals/:contractId/edit`
- Added the edit-review route:
  - `/rentals/:contractId/edit/review`
- Connected `RentalNeedsAttentionType.returnedWithNotes` to RNT-02 Edit.
- Updated Rentals routing helpers for create and edit review flows.
- Updated RNT-02 initialization to avoid modifying Riverpod state during the widget build lifecycle.
- Simplified Edit-mode provider consumption to avoid duplicate provider subscriptions.
- Disabled Riverpod automatic retry for RNT-02 edit loading because retry is explicitly controlled by the UI.
- Kept the existing shared DARRA shell and bottom navigation unchanged.
- Kept Rentals inside the Home shell branch.

#### Business Rules Preserved

- Landlord identity comes from the authenticated session.
- Tenant selection does not occur in RNT-02.
- Tenant Return Notes cannot be edited.
- No partial payment is supported.
- No overpayment is supported.
- No payment splitting is supported.
- No interest is supported.
- No penalties or late fees are supported.
- Upfront remainder allocation remains intentionally unresolved.
- Contract lifecycle transitions remain backend-authoritative.
- Permissions remain backend-authoritative.
- Final validation remains backend-authoritative.
- Persistence remains backend-authoritative.
- Revision/concurrency checks remain backend-authoritative.
- All rental and payment data remains simulated training data.

#### Fixed During Verification

- Fixed Riverpod provider mutation during `initState`.
- Moved Create-mode draft initialization to a post-frame lifecycle-safe operation.
- Removed duplicate Edit-provider watch/listen behavior.
- Disabled unintended Riverpod automatic retries for edit-load failures.
- Corrected the Returned With Notes navigation test to use the actual `CHANGES REQUESTED` attention label.
- Removed a brittle test assertion against `GoRouter.routeInformationProvider`.
- Preserved route verification through the resolved RNT-02 destination and contract ID instead.

#### Verified

- RNT-02 focused automated tests: 13 / 13 passed.
- RNT-01 Returned With Notes → RNT-02 Edit navigation test: Passed.
- Rentals regression suite: 25 / 25 passed.
- Complete Flutter regression suite: 126 / 126 passed.
- `flutter analyze`: No issues found.
- No known automated regression remains after RNT-02 implementation.

Latest verification:

~~~text
flutter test
00:49 +126: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 19.1s)
~~~

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 2 / 9 (22.2%).
- Mobile implemented screens: 20 / 39 (51.3%).
- Total core implemented screens: 20 / 46 (43.5%).

#### Pending

- RNT-03 Review Contract.
- RNT-04 Contract Saved and Share.
- RNT-05 Tenant Verification Request.
- RNT-06 Tenant Contract Review.
- RNT-07 Contract Details.
- RNT-08 Request Contract Termination.
- RNT-09 Review Contract Termination.
- Real NestJS API integration.
- Real Dio repository implementation.
- Shared Wallet / Payment Issue navigation decision.
- Release APK / physical Android device runtime verification.

#### Next Development Checkpoint

**RNT-03 Review Contract**

RNT-03 must consume the validated RNT-02 draft and act as the review boundary before the final create or resubmit mutation.

For Returned With Notes, the authoritative revision loaded by RNT-02 must remain attached to the draft and be used for concurrency-safe resubmission.

---

### RNT-03 Review Contract - 2026-08-11

#### Added

- Implemented RNT-03 Review Contract.
- Replaced the Create Review placeholder at `/rentals/create/review` with the real `RentalContractReviewScreen`.
- Replaced the Edit Review placeholder at `/rentals/:contractId/edit/review` with the same review screen in Returned With Notes mode.
- Added dedicated rental contract submission domain models for:
  - Initial contract creation requests.
  - Returned With Notes resubmission requests.
  - Successful creation results.
  - Successful resubmission results.
  - Typed submission failures.
  - Stable backend failure-code mapping.
- Added dedicated rental contract review models for:
  - Immutable review snapshots.
  - Contract and property review data.
  - Payment preview values.
  - Local schedule-preview rows.
  - Create and edit-review context validation.
- Added the `rentalContractSubmissionProvider`.
- Added replaceable create and resubmit executor boundaries.
- Added temporary simulated backend responses for the current training implementation.
- Added explicit submission states for idle, submitting, success, and failure behavior.
- Added duplicate-submit protection while a mutation is in progress.
- Added `Idempotency-Key` handling for Create and Resubmit mutations.
- Added reuse of the same idempotency key when retrying the same unresolved retryable submission.
- Fixed the feedback-clearing edge case so the same unresolved retryable payload continues to reuse its original idempotency key after `clearFeedback()`.
- Added generation of a new idempotency key when the submitted payload changes.
- Added preservation of the validated RNT-02 draft while RNT-03 is reviewing or handling a failed submission.
- Added safe missing-draft handling.
- Added safe review-context mismatch handling.
- Added read-only review presentation for:
  - Contract information.
  - Contract description.
  - Terms.
  - Landlord notes.
  - Property information.
  - Payment configuration.
  - Upfront-payment information.
  - Local payment schedule preview.
- Added read-only Tenant Return Notes during the Returned With Notes workflow.
- Added backend revision-number preservation for concurrency-safe resubmission.
- Added a local schedule preview marked as `PREVIEW` so client-side rows are not represented as persisted backend schedule records.
- Added month-end calendar-boundary protection so Flutter does not continue a clamped date into a potentially drifting local schedule.
- Added matching temporary-mock protection that refuses to fabricate an authoritative schedule when month-end semantics are ambiguous.
- Added an initially compact schedule preview with support for expanding the full local preview.
- Added explicit remainder-warning behavior when an upfront amount does not map to exact whole-month coverage.
- Added create submission through the approved boundary:
  - `POST /api/rentals/contracts`
- Added Returned With Notes resubmission through the approved boundary:
  - `PATCH /api/rentals/contracts/:contractId/resubmit`
- Added successful initial-creation navigation to RNT-04 Contract Saved and Share.
- Added successful Returned With Notes resubmission navigation to RNT-07 Contract Details.
- Added revision-conflict recovery that requires authoritative reload instead of silently overwriting newer backend state.
- Added authentication, authorization, not-found, validation, unavailable, network, server, revision-conflict, state-conflict, and inconsistent-response handling.
- Added navigation protection while a Create or Resubmit mutation is processing.
- Added dedicated RNT-03 automated coverage.

#### Changed

- RNT-03 is now the explicit final review and submission boundary for both initial rental contract creation and Returned With Notes resubmission.
- RNT-02 remains the editable draft screen and no longer owns final Create / Resubmit mutation behavior.
- Initial contract creation is not sent before the landlord confirms the reviewed RNT-03 draft.
- Edit Details returns to RNT-02 while preserving the current draft.
- The Create call-to-action is `SAVE & GENERATE CODE`.
- The Returned With Notes call-to-action is `RESUBMIT TO TENANT`.
- Successful initial creation clears the editable draft only after a confirmed successful mutation.
- Successful resubmission clears the editable draft only after a confirmed successful mutation.
- Successful resubmission expects the backend-authoritative status `WAITING_FOR_TENANT_REVIEW`.
- Client-side payment and schedule calculations remain preview-only.
- Final schedule calculation, persistence, permissions, lifecycle transitions, revision validation, and business validation remain backend-authoritative.

#### Business Rules Preserved

- Landlord identity remains session-derived.
- Tenant identity is not selected or exposed during initial contract creation.
- Contract Code generation remains backend-authoritative.
- Share-link generation remains backend-authoritative.
- Flutter does not generate the authoritative persisted rental schedule.
- Payment frequency remains limited to 1, 3, or 6 months.
- Partial payment is not supported.
- Overpayment is not supported.
- Payment splitting is not supported.
- Interest is not supported.
- Penalties and late fees are not supported.
- Security Deposit was not introduced.
- Upfront-payment remainder allocation remains intentionally unresolved.
- Contract Code expiry remains unresolved.
- Contract Code regeneration remains unresolved.
- Contract Code attempt limits remain unresolved.
- Different-user concurrent Contract Code request behavior remains unresolved.
- Automatic activation / renewal behavior remains unresolved.
- Open business decisions were not converted into permanent Flutter rules.
- All rental, payment, Contract Code, and share data remains simulated training data until real backend integration.

#### API Contract Alignment

- Confirmed RNT-03 initial creation uses:
  - `POST /api/rentals/contracts`
- Confirmed RNT-03 Returned With Notes resubmission uses:
  - `PATCH /api/rentals/contracts/:contractId/resubmit`
- Confirmed both significant mutations require:
  - `Authorization: Bearer <token>`
  - `Idempotency-Key: <unique-request-identifier>`
- Confirmed `expectedRevisionNumber` is preserved from the authoritative RNT-02 edit load and sent during resubmission.
- Confirmed the backend remains authoritative for:
  - Contract identifiers.
  - Display identifiers.
  - Revision numbers.
  - Contract lifecycle status.
  - Contract Code generation.
  - Share availability.
  - Share links.
  - Payment calculations.
  - Authoritative schedule generation.
  - Permissions.
  - Validation.
  - Persistence.
  - Concurrency.
  - Transaction integrity.
- Removed the duplicate `RNT-02 / RNT-03 Create Contract` row from the Rentals API summary.
- Updated the current backend implementation-status section to reflect that Flutter Rentals implementation is complete through RNT-03 while real NestJS / Dio integration remains pending.

#### Documentation

- Updated `03_PROJECT_STATUS.md` to the RNT-03 implementation checkpoint.
- Updated `04_SCREEN_TRACKER.md` to mark RNT-03 as implemented and API Pending.
- Updated `05_API_CONTRACTS.md` to synchronize RNT-03 implementation status and remove the duplicated Create Contract summary row.
- Recorded RNT-04 Contract Saved and Share as the next active Rentals screen.
- Preserved historical RNT-01 and RNT-02 changelog entries without rewriting previous checkpoint history.

#### Fixed During Verification

- Corrected RNT-03 automated-test expectations to match the final approved screen labels.
- Updated widget-test navigation and scrolling so lower review sections are exercised reliably.
- Confirmed the RNT-03 router integration for both Create Review and Edit Review routes.
- Confirmed the Rentals regression suite remains green after introducing RNT-03.
- Fixed the unresolved retry edge case where clearing visible feedback could otherwise lead to a new Idempotency-Key for the same request.
- Fixed the month-end preview edge case where repeated calendar-month addition could drift after clamping a missing day in a shorter month.
- Added focused regression coverage for both fixes and for mock-backend month-end refusal.

#### Verified

- RNT-03 focused automated tests: 19 / 19 passed.
- Rentals regression suite: 43 / 43 passed.
- Complete Flutter regression suite: 145 / 145 passed.
- `flutter analyze`: No issues found.
- `git diff --check` completed successfully for the updated Screen Tracker.
- `git diff --check` completed successfully for the updated API Contracts file; only the expected Windows LF-to-CRLF warning was reported.
- No known automated regression remains after the RNT-03 implementation.

Latest verification:

~~~text
flutter analyze
Analyzing mobile_app...
No issues found! (ran in 27.9s)

flutter test .\test\rental_contract_review_screen_test.dart
00:17 +19: All tests passed!

flutter test .\test\rentals_home_screen_test.dart .\test\rental_contract_form_screen_test.dart .\test\rental_contract_review_screen_test.dart
00:30 +43: All tests passed!

flutter test
00:38 +145: All tests passed!
~~~

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 3 / 9 (33.3%).
- Mobile implemented screens: 21 / 39 (53.8%).
- Total core implemented screens: 21 / 46 (45.7%).

#### Pending

- RNT-04 Contract Saved and Share.
- RNT-05 Tenant Verification Request.
- RNT-06 Tenant Contract Review.
- RNT-07 Contract Details.
- RNT-08 Request Contract Termination.
- RNT-09 Review Contract Termination.
- Real NestJS API integration.
- Real Dio repository implementation.
- Shared Wallet / Payment Issue navigation decision.
- Release APK / physical Android device runtime verification.
- Final RNT-03 Git source-control checkpoint.

#### Next Development Checkpoint

**RNT-04 Contract Saved and Share**

RNT-04 must consume the successful initial-creation result already retained by the RNT-03 submission flow.

RNT-04 must not submit a second `POST /api/rentals/contracts` request, generate a new Contract Code locally, fabricate a share link, or replace backend-authoritative creation values.

Returned With Notes resubmission success does not use RNT-04; that workflow continues to RNT-07 Contract Details.

---

### RNT-04 Contract Saved and Share - 2026-08-11

#### Added

- Implemented RNT-04 Contract Saved and Share.
- Replaced the previous `/rentals/create/success` placeholder with the real `RentalContractSavedScreen`.
- Added the `rentalContractShareProvider`.
- Added replaceable clipboard and native-share executor boundaries for deterministic testing.
- Added Contract Code copy support.
- Added application-link copy support.
- Added native platform sharing through `share_plus`.
- Added successful copy feedback:
  - `Contract Code copied.`
  - `Application link copied.`
- Added a contract summary containing the backend-returned:
  - Contract name.
  - Display ID.
  - Lifecycle status.
- Added the backend-returned Contract Code display.
- Added the backend-returned application-link display.
- Added the Contract Code unavailable state.
- Added safe direct-entry recovery when no successful RNT-03 Create result is available locally.
- Added controlled system-back behavior that returns to Rentals Home instead of reopening the successful Create / Review flow.
- Added View Contract navigation using the authoritative `contractId`.
- Added Go to Rentals Home navigation.
- Added dedicated RNT-04 automated test coverage.

#### Changed

- RNT-04 now consumes the successful `RentalContractCreateResult` retained by the RNT-03 submission flow.
- RNT-04 does not issue a second `POST /api/rentals/contracts` request.
- RNT-04 does not recreate the RNT-02 contract draft.
- RNT-04 does not generate a Contract Code in Flutter.
- RNT-04 does not fabricate or replace the backend-returned application link.
- RNT-04 does not recalculate or replace backend-authoritative creation values.
- Successful initial contract creation remains a single mutation performed from RNT-03.
- RNT-04 clears consumed transient creation/share state only when deliberately leaving the success screen.
- RNT-04 keeps the shared DARRA application shell instead of recreating application-level navigation.
- RNT-04 does not directly create or open RNT-05 Tenant Verification Request.
- RNT-05 remains dependent on a tenant submitting the Contract Code and the backend creating a tenant-link verification request.
- Updated the Rentals router to use the real RNT-04 implementation.
- Updated the current Rentals implementation checkpoint from RNT-01 through RNT-03 to RNT-01 through RNT-04.

#### Business Rules Preserved

- Contract Code generation remains backend-authoritative.
- Application-link generation remains backend-authoritative.
- `contractId`, `displayId`, lifecycle status, revision number, Contract Code, Contract Code availability, upfront result, and authoritative schedule remain backend-authoritative.
- Contract Code knowledge alone does not expose protected rental contract details.
- The tenant must not see protected contract details until the landlord approves the username associated with the Contract Code request.
- Sharing the Contract Code or application link does not mean the tenant has approved the contract.
- RNT-04 does not introduce legal or digital-signature behavior.
- Contract Code expiry remains unresolved.
- Contract Code maximum attempts remain unresolved.
- Contract Code cancellation remains unresolved.
- Contract Code regeneration remains unresolved.
- Different-user concurrent pending Contract Code request behavior remains unresolved.
- Flutter must not convert these open decisions into permanent client-side rules.
- All contract, payment, Contract Code, and sharing data remains simulated training data until real NestJS integration.

#### API Contract Alignment

- Confirmed RNT-04 consumes the successful response from:
  - `POST /api/rentals/contracts`
- Confirmed RNT-04 introduces no additional backend mutation for Contract Code copy, application-link copy, or native sharing.
- Confirmed the successful Create response remains authoritative for:
  - `contractId`
  - `displayId`
  - `contractName`
  - `status`
  - `revisionNumber`
  - `monthlyRent`
  - `paymentFrequencyMonths`
  - `scheduledPaymentAmount`
  - `startDate`
  - `endDate`
  - `upfront`
  - `schedule`
  - `share.appLink`
  - `share.contractCode`
  - `share.codeAvailable`
  - `createdAt`
- Confirmed RNT-04 does not retry contract creation when its retained success result is unavailable.
- Confirmed Contract Code and application-link copy/share actions remain local device actions.
- Confirmed RNT-05 begins later only after `POST /api/rentals/contracts/link-requests/by-code` successfully creates the backend tenant-link verification request.
- Real NestJS / Dio integration remains pending.

#### Idempotency Hardening

- Fixed the new-request Idempotency-Key generation edge case discovered during full regression testing.
- Added an in-memory sequence component to newly generated Rental Create / Resubmit idempotency keys.
- Ensured two distinct intentional submissions receive distinct new keys even when the test clock produces the same microsecond timestamp.
- Preserved the existing rule that retrying the same unresolved intentional request reuses its original pending Idempotency-Key.
- Kept this change as a Flutter client implementation detail; the API header name, request schema, response schema, and backend idempotency responsibilities remain unchanged.

#### Fixed During Verification

- Fixed the RNT-04 test override declaration to match the Riverpod version used by the project.
- Fixed off-screen widget-test taps for Copy Link and Share by scrolling the target actions into the test viewport before interaction.
- Fixed the RNT-03 changed-payload Idempotency-Key regression that could produce the same generated key under the Flutter test clock.
- Preserved unresolved retry behavior so the same pending request continues to reuse its original key.

#### Verified

- RNT-04 focused automated tests: 6 / 6 passed.
- RNT-03 focused regression tests after Idempotency-Key hardening: 19 / 19 passed.
- Complete Flutter regression suite: 151 / 151 passed.
- `flutter analyze`: No issues found.
- `git diff --check` reported no whitespace errors; only the expected Windows LF-to-CRLF warning was reported for `app_router.dart`.
- No known automated regression remains after the RNT-04 implementation.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android device runtime verification remains pending.

Latest verification:

~~~text
flutter analyze
Analyzing mobile_app...
No issues found! (ran in 8.0s)

flutter test test\rental_contract_saved_screen_test.dart
00:07 +6: All tests passed!

flutter test test\rental_contract_review_screen_test.dart
00:07 +19: All tests passed!

flutter test
01:02 +151: All tests passed!
~~~

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 4 / 9 (44.4%).
- Mobile implemented screens: 22 / 39 (56.4%).
- Total core implemented screens: 22 / 46 (47.8%).

#### Documentation

- Updated `03_PROJECT_STATUS.md` to the RNT-04 implementation checkpoint.
- Updated `04_SCREEN_TRACKER.md` to mark RNT-04 as implemented and API Pending.
- Updated `05_API_CONTRACTS.md` to reflect Flutter implementation through RNT-04 while preserving the existing approved Rentals API contracts.
- Added this RNT-04 changelog milestone without rewriting historical RNT-01, RNT-02, or RNT-03 checkpoint entries.
- Preserved historical test counts and historical “Next Screen” statements inside older changelog entries as point-in-time project history.

#### Pending

- RNT-05 Tenant Verification Request.
- RNT-06 Tenant Contract Review.
- RNT-07 Contract Details.
- RNT-08 Request Contract Termination.
- RNT-09 Review Contract Termination.
- Real NestJS API integration.
- Real Dio repository implementation.
- Shared Wallet / Payment Issue navigation decision.
- Release APK / physical Android device runtime verification.
- Final focused RNT-04 Git source-control checkpoint.

#### Next Development Checkpoint

**RNT-05 Tenant Verification Request**

RNT-05 is the landlord-side first-stage tenant verification screen.

It must operate only on a backend-created tenant-link verification request produced after a tenant submits the Contract Code.

RNT-05 must not expose protected contract details to the tenant before landlord approval, and it must not introduce OTP, SMS, email, national-number, or government-identity verification outside the approved training scope.

---

### RNT-05 Tenant Verification Request - 2026-08-12

#### Added

- Implemented RNT-05 Tenant Verification Request.
- Replaced the previous `/rentals/verification-requests/:requestId` placeholder with the real `RentalTenantVerificationScreen`.
- Added the dedicated `rental_tenant_verification_models.dart` domain model file.
- Added typed tenant-verification request statuses:
  - `PENDING`
  - `APPROVED`
  - `REJECTED`
- Added requester display models containing:
  - User ID.
  - Username.
  - Full name.
  - Initials.
- Added backend-ready permission models for:
  - Approve.
  - Reject.
- Added typed approve and reject result models.
- Added typed RNT-05 failure handling for:
  - Authentication required.
  - Permission denied.
  - Not found.
  - Already processed.
  - State conflict.
  - Inconsistent response.
  - Temporary unavailable.
  - Unknown failure.
- Added the `rentalTenantVerificationProvider`.
- Added replaceable loader, approve, and reject executor boundaries.
- Added a temporary in-memory tenant-verification mock store for the current training implementation.
- Added backend-style mock verification request `rental-link-request-001`.
- Added request loading using the authoritative `requestId` passed through the route.
- Added explicit Retry behavior for retryable loading failures.
- Added duplicate-action protection while Approve or Reject is in progress.
- Added authoritative reload behavior after already-processed or state-conflict mutation failures.
- Added validation that loaded responses match the requested verification record.
- Added validation that Approve / Reject responses match the current `requestId` and `contractId`.
- Added validation of the expected backend result statuses after successful decisions.
- Added privacy-safe protected-data removal for authentication, authorization, and not-found failures.
- Added the full RNT-05 user interface.
- Added requester initials avatar without requiring a real profile photo.
- Added requester full name.
- Added requester username as the primary account identifier being verified.
- Added request status.
- Added request timestamp.
- Added a safe landlord-side contract summary containing:
  - Contract name.
  - Contract display ID.
  - Property name.
- Added `OPEN CONTRACT` navigation using the authoritative `contractId`.
- Added `APPROVE USERNAME`.
- Added explicit approval confirmation:
  - `Confirm that @username is the intended tenant?`
- Added `REJECT USERNAME`.
- Added explicit rejection confirmation.
- Added an optional rejection-reason field.
- Added rejection-reason whitespace normalization before mutation submission.
- Added processed Approved and Rejected read-only states.
- Added loading placeholders.
- Added inline mutation/load failure feedback.
- Added full-screen authentication, authorization, not-found, and unavailable recovery states.
- Added training-mode simulated-data notice.
- Added system-back behavior that returns to Rentals Home.
- Added dedicated provider tests for RNT-05.
- Added dedicated widget tests for RNT-05.

#### Changed

- RNT-05 now verifies the requester username/account rather than claiming to verify a person's legal identity.
- Replaced the designer wording that could imply full tenant approval with explicit username-verification wording.
- Removed the designer's `Verified ID` concept from the approved implementation.
- Removed dependency on a real user profile photo.
- Removed Contract Code display from RNT-05 because the approved RNT-05 GET response does not require that field.
- Kept RNT-05 limited to the safe contract context required for the landlord decision.
- RNT-05 Approve does not represent tenant acceptance of the rental contract.
- RNT-05 Approve does not navigate the landlord to RNT-06.
- Successful username approval only makes the linked tenant eligible for the later tenant-review workflow.
- RNT-05 remains separate from RNT-04; sharing a Contract Code or application link does not locally create or open RNT-05.
- RNT-05 is reached only after a tenant submits the Contract Code and the backend creates a verification request.
- Updated the Rentals router to pass the route `requestId` into the real RNT-05 screen.
- Preserved the existing RNT-01 Tenant Verification Needs Attention navigation.
- Preserved RNT-07 as the landlord-side Contract Details destination for `OPEN CONTRACT`.
- Updated the current Rentals implementation checkpoint from RNT-01 through RNT-04 to RNT-01 through RNT-05.

#### Business Rules Preserved

- Only the contract landlord may review and decide the tenant-verification request.
- The requesting tenant candidate does not gain protected contract visibility before landlord approval.
- The authenticated backend session remains authoritative for request ownership and object-level authorization.
- Flutter does not submit a replacement tenant ID or username during approval.
- Flutter does not link the tenant independently.
- A successful approval expects:
  - Verification request status `APPROVED`.
  - Contract status `WAITING_FOR_TENANT_REVIEW`.
- A successful rejection expects:
  - Verification request status `REJECTED`.
  - Contract status `TENANT_VERIFICATION_REJECTED`.
- Rejection reason remains optional.
- No RNT-05-specific rejection-reason maximum length was invented in Flutter.
- Processed requests cannot be decided again from the screen.
- Flutter does not introduce OTP verification.
- Flutter does not introduce SMS verification.
- Flutter does not introduce email verification.
- Flutter does not introduce national-number verification.
- Flutter does not introduce government-identity verification.
- Flutter does not introduce legal or digital-signature behavior.
- Contract Code expiry remains unresolved.
- Contract Code maximum attempts remain unresolved.
- Contract Code cancellation remains unresolved.
- Contract Code regeneration remains unresolved.
- Different-user concurrent pending Contract Code request behavior remains unresolved.
- Open Contract Code lifecycle decisions remain backend/business-decision pending.
- All rental, tenant-linking, Contract Code, and financial data remains simulated training data until real backend integration.

#### API Contract Alignment

- Confirmed RNT-05 read uses:
  - `GET /api/rentals/link-requests/:requestId`
- Confirmed RNT-05 approval uses:
  - `PATCH /api/rentals/link-requests/:requestId/approve`
- Confirmed RNT-05 rejection uses:
  - `PATCH /api/rentals/link-requests/:requestId/reject`
- Confirmed Approve requires no request body in the current approved contract.
- Confirmed Reject may send an optional `reason`.
- Confirmed Flutter does not add undocumented RNT-05 request or response fields.
- Confirmed Flutter does not introduce a new RNT-05-specific `Idempotency-Key` contract.
- Confirmed local duplicate-action prevention does not replace backend latest-state validation.
- Confirmed `RENTAL_LINK_REQUEST_ALREADY_PROCESSED` requires authoritative request reload.
- Confirmed `RENTAL_LINK_REQUEST_STATE_CONFLICT` requires authoritative request reload.
- Confirmed processed request state remains backend-authoritative.
- Confirmed tenant linking remains backend-authoritative.
- Confirmed transition to `WAITING_FOR_TENANT_REVIEW` remains backend-authoritative.
- Confirmed the tenant reaches RNT-06 later from the tenant-side workflow rather than by redirecting the landlord after RNT-05 approval.
- Real NestJS / Dio integration remains pending.

#### Navigation and Cross-Screen Integration

- Preserved RNT-01 Rentals Home as the landlord entry point for a Tenant Verification Needs Attention item.
- Confirmed the RNT-01 action passes `rental-link-request-001` through the approved RNT-05 route in the current training mock.
- RNT-05 Back returns to RNT-01 Rentals Home.
- RNT-05 `OPEN CONTRACT` routes to the existing RNT-07 route using the authoritative `contractId`.
- RNT-05 Approve remains on RNT-05 and renders an Approved read-only state.
- RNT-05 Reject remains on RNT-05 and renders a Rejected read-only state.
- RNT-05 does not directly navigate the landlord to RNT-06.
- RNT-06 remains the tenant-side full contract review screen after successful landlord username approval.

#### Conflict and Privacy Hardening

- Added reload of the authoritative verification request after already-processed decision conflicts.
- Added reload of the authoritative verification request after lifecycle-state conflicts.
- Prevented Flutter from guessing whether Approve or Reject won a stale concurrent decision.
- Removed protected requester and contract data from authorization, authentication, and not-found failure states.
- Kept temporary unavailable failures retryable through explicit user action.
- Prevented duplicate Approve / Reject actions while one decision mutation is active.
- Kept processed requests read-only.
- Kept RNT-05 response handling limited to the approved privacy-safe fields.

#### Verified

- RNT-05 provider tests: 5 / 5 passed.
- RNT-05 screen widget tests: 8 / 8 passed.
- RNT-05 focused automated tests: 13 / 13 passed.
- RNT-01 Rentals Home integration tests: 11 / 11 passed.
- RNT-01 -> RNT-05 request-ID navigation remains covered by automated tests.
- Complete Flutter regression suite: 164 / 164 passed.
- `flutter analyze`: No issues found.
- No known automated regression remains after the RNT-05 implementation.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android device runtime verification remains pending.

Latest verification:

~~~text
flutter test test\rental_tenant_verification_provider_test.dart test\rental_tenant_verification_screen_test.dart
00:03 +13: All tests passed!

flutter test test\rentals_home_screen_test.dart
00:04 +11: All tests passed!

flutter test
00:29 +164: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 12.7s)
~~~

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 5 / 9 (55.6%).
- Mobile implemented screens: 23 / 39 (59.0%).
- Total core implemented screens: 23 / 46 (50.0%).

#### Documentation

- Updated `03_PROJECT_STATUS.md` to the RNT-05 implementation checkpoint.
- Updated `04_SCREEN_TRACKER.md` to mark RNT-05 as implemented and API Pending.
- Updated `05_API_CONTRACTS.md` to synchronize the approved RNT-05 contract with the implemented Flutter boundary.
- Added this RNT-05 changelog milestone without rewriting historical RNT-01 through RNT-04 checkpoint entries.
- Preserved historical test counts and historical Next Screen statements inside older changelog entries as point-in-time project history.

#### Pending

- RNT-06 Tenant Contract Review.
- RNT-07 Contract Details.
- RNT-08 Request Contract Termination.
- RNT-09 Review Contract Termination.
- Real NestJS API integration.
- Real Dio repository implementation.
- Shared Wallet / Payment Issue navigation decision.
- Release APK / physical Android device runtime verification.
- Final focused RNT-05 Git source-control checkpoint.

#### Next Development Checkpoint

**RNT-06 Tenant Contract Review**

RNT-06 is the tenant-side full contract review screen that becomes available only after successful landlord username approval in RNT-05.

RNT-06 must preserve the backend-authoritative tenant link, contract revision, lifecycle status, permissions, and review decision boundaries.

The tenant must independently approve the latest reviewable contract revision or return it with notes.

Landlord approval in RNT-05 must not be treated as tenant contract approval, and RNT-06 must not introduce legal or digital-signature behavior unless separately approved.

---

### RNT-05 Cross-Screen State Synchronization Hardening - 2026-08-12

#### Changed

- Added temporary training-state synchronization between RNT-05 Tenant Verification Request and RNT-01 Rentals Home.
- Added `synchronizeTenantVerificationDecision(...)` to the temporary Rental Home store.
- Successful RNT-05 username approval now updates the temporary RNT-01 contract summary to:
  - `WAITING_FOR_TENANT_REVIEW`.
  - Linked tenant display name from the approved requester.
  - `canReviewTenantVerification: false`.
- Successful RNT-05 username rejection now updates the temporary RNT-01 contract summary to:
  - `TENANT_VERIFICATION_REJECTED`.
  - No linked tenant display name.
  - `canReviewTenantVerification: false`.
- Processed tenant-verification attention items are removed from RNT-01 after Approve or Reject.
- RNT-01 `needsAttentionCount` is recalculated after the processed verification item is removed.
- Authoritative RNT-05 reload after an already-processed or lifecycle-state conflict now synchronizes the processed result back into the temporary RNT-01 state.
- Pending RNT-05 loads do not mutate RNT-01.
- The synchronization remains temporary Flutter training-state behavior only; NestJS remains authoritative after real API integration.
- No Rental API endpoint, request body, response schema, status value, or Idempotency-Key contract changed.

#### Fixed

- Fixed the temporary mock-state inconsistency where a landlord could approve or reject RNT-05 successfully, return to RNT-01, and still see the same Tenant Verification Needs Attention item.
- Fixed the corresponding temporary contract-summary mismatch after a processed RNT-05 decision.
- Preserved safe behavior for tests or requests whose contract is not present in the temporary Rental Home catalog; synchronization safely returns without fabricating a contract.

#### Test Hardening

- Extended the existing RNT-05 provider tests without increasing the test count.
- The existing Approve test now verifies:
  - Tenant Verification attention removal.
  - `WAITING_FOR_TENANT_REVIEW`.
  - Linked tenant display name.
  - Disabled tenant-verification review permission.
  - Correct Needs Attention count.
- The existing Reject test now verifies:
  - Tenant Verification attention removal.
  - `TENANT_VERIFICATION_REJECTED`.
  - No linked tenant.
  - Disabled tenant-verification review permission.
  - Correct Needs Attention count.
- The existing already-processed conflict test now verifies that authoritative reload also synchronizes the processed Approved state into RNT-01.
- RNT-05 provider test count remains 5 / 5.
- RNT-05 screen test count remains 8 / 8.
- RNT-01 Rentals Home test count remains 11 / 11.
- Combined RNT-05 / RNT-01 focused integration verification: 24 / 24 passed.
- Complete Flutter regression suite remains 164 / 164 passed.
- `flutter analyze` remains clean with no issues.

Latest hardening verification:

~~~text
flutter test test\rental_tenant_verification_provider_test.dart
00:08 +5: All tests passed!

flutter test test\rental_tenant_verification_provider_test.dart test\rental_tenant_verification_screen_test.dart test\rentals_home_screen_test.dart
00:06 +24: All tests passed!

flutter test
00:40 +164: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 7.2s)
~~~

#### Architecture Note

The current RNT-05 and RNT-01 synchronization exists only to keep simulated Flutter training state coherent before NestJS integration.

After real backend integration:

- RNT-05 mutations must return backend-authoritative results.
- RNT-01 must refresh from `GET /api/rentals/contracts/me`.
- Flutter must not become the permanent source of truth for cross-screen rental lifecycle state.

---

### RNT-06 Tenant Contract Review - 2026-08-12

#### Added

- Implemented RNT-06 Tenant Contract Review.
- Replaced the previous `/rentals/:contractId/tenant-review` placeholder with the real `RentalTenantContractReviewScreen`.
- Added the shared `rental_contract_types.dart` domain file.
- Extracted shared `RentalPropertyType` and `RentalPaymentFrequency` types for reuse outside the editable RNT-02 draft.
- Kept `rental_contract_draft.dart` compatibility by re-exporting the shared rental types.
- Added backend-ready mapping helpers for shared rental property and payment-frequency values.
- Added the dedicated `rental_tenant_contract_review_models.dart` domain model file.
- Added tenant-review domain models for:
  - Landlord identity.
  - Complete property snapshot.
  - Upfront-payment result.
  - Authoritative payment-schedule rows.
  - Prior revision-history items.
  - Review permissions.
  - Approve result.
  - Return With Notes result.
  - Typed failure states.
- Added typed RNT-06 failure handling for:
  - Invalid decision.
  - Authentication required.
  - Permission denied.
  - Not found.
  - Network failure.
  - Temporary unavailable.
  - Already processed.
  - Revision conflict.
  - Contract state conflict.
  - Inconsistent response.
  - Server failure.
  - Unexpected failure.
- Added explicit `AUTHENTICATION_REQUIRED` handling with the message:
  - `Your session has expired. Please sign in again.`
- Added protected-data hiding for authentication, authorization, and not-found failures.
- Added the `rentalTenantContractReviewProvider`.
- Added replaceable tenant-review loader, Approve executor, and Return With Notes executor boundaries.
- Added a temporary in-memory tenant-review mock store for the current training implementation.
- Added backend-style mock tenant-review data for `rental-contract-002`.
- Added latest-review loading using the authoritative route `contractId`.
- Added validation that the loaded review matches the requested contract.
- Added validation for:
  - Positive revision numbers.
  - Supported review lifecycle states.
  - Landlord identity.
  - Contract dates.
  - Monthly rent and scheduled-payment values.
  - Property data.
  - Upfront-payment data.
  - Authoritative schedule structure.
  - Revision-history structure.
  - Processed-state permissions.
- Added the full RNT-06 tenant-review interface.
- Added `Pending Tenant Review` presentation for actionable reviews.
- Added the current authoritative revision display.
- Added landlord identity presentation.
- Added complete contract information presentation.
- Added complete property snapshot presentation.
- Added simulated payment configuration.
- Added upfront-payment result presentation.
- Added backend-authoritative payment-schedule presentation.
- Added first-three schedule-row presentation with `VIEW FULL SCHEDULE`.
- Added Terms & Notes.
- Added prior revision history.
- Added the `APPROVE CONTRACT` action.
- Added the exact approval confirmation:
  - `Approve this contract and its simulated payment schedule?`
- Added the `RETURN WITH NOTES` action.
- Added required non-whitespace Return With Notes input.
- Added Return With Notes whitespace normalization before mutation submission.
- Added Approved processed read-only state.
- Added Returned With Notes processed read-only state.
- Added `OPEN CONTRACT` behavior for the Approved read-only state.
- Added duplicate-decision protection while an Approve or Return mutation is in progress.
- Added authoritative reload behavior after:
  - Already-processed review responses.
  - Revision conflicts.
  - Contract lifecycle/state conflicts.
- Added the exact revision-conflict feedback:
  - `A newer contract revision is available. Review the latest version.`
- Added full-screen authentication, authorization, not-found, and unavailable/error states.
- Added `Session Required` presentation for expired authentication.
- Added Retry only for retryable failures where appropriate.
- Added training-mode simulated-data notice.
- Added dedicated RNT-06 provider tests.
- Added dedicated RNT-06 widget tests.

#### Changed

- RNT-06 now consumes a dedicated backend-authoritative tenant-review model instead of reusing the editable landlord draft.
- RNT-06 does not treat the RNT-03 local schedule preview as persisted schedule truth.
- The RNT-06 schedule is now represented as backend-authoritative returned data.
- RNT-06 uses the exact displayed `revisionNumber` for tenant Approve and Return With Notes decisions.
- Successful Approve changes the local displayed review to `APPROVED` and read-only.
- Successful Approve navigates to RNT-07 Contract Details using the authoritative `contractId`.
- Successful Return With Notes changes the local displayed review to `RETURNED_WITH_NOTES` and read-only.
- Successful Return With Notes returns the tenant to RNT-01 Rentals Home.
- A tenant cannot decide the same displayed review again after it becomes processed.
- A later landlord resubmission must produce a newer authoritative revision before the tenant can review and decide again.
- RNT-01 Contract Review navigation now opens the real RNT-06 screen.
- Updated the current Rentals implementation checkpoint from RNT-01 through RNT-05 to RNT-01 through RNT-06.
- RNT-07 Contract Details is now the next active Rentals screen.

#### Designer-Screen Corrections Preserved

- Kept the approved screen title `Contract Review`.
- Kept RNT-06 inside the shared DARRA application shell.
- Removed the unapproved property-photo dependency.
- Removed the unapproved `PREMIUM UNIT` field.
- Removed the unapproved Security Deposit field.
- Removed the unapproved Grace Period field.
- Preserved Upfront Payment as simulated review information.
- Preserved full-month coverage, remainder, and first-deduction information from the authoritative response.
- Preserved Terms & Notes.
- Preserved Revision History.
- Preserved landlord identity.
- Preserved English-only UI.
- Preserved the training-mode notice.
- Did not introduce legal-signature or digital-signature framing.

#### Business Rules Preserved

- RNT-06 is tenant-side and requires the authenticated tenant account linked through the authoritative RNT-05 approval workflow.
- Contract Code knowledge alone does not grant access to protected contract review data.
- RNT-05 username approval does not approve the rental contract on the tenant's behalf.
- The tenant independently decides the latest reviewable contract revision in RNT-06.
- Approve applies only to the exact latest revision being reviewed.
- Return With Notes applies only to the exact latest revision being reviewed.
- Return With Notes text is required and must contain non-whitespace content.
- No Flutter-only maximum note length was invented.
- Flutter does not independently change persisted contract lifecycle state.
- Flutter does not locally promote `APPROVED` to `READY_TO_START` or `ACTIVE`.
- Automatic activation behavior remains unresolved.
- Upfront-payment remainder allocation remains unresolved.
- Contract Code expiry remains unresolved.
- Contract Code maximum attempts remain unresolved.
- Contract Code cancellation remains unresolved.
- Contract Code regeneration remains unresolved.
- Different-user concurrent pending Contract Code request behavior remains unresolved.
- Partial payment remains unsupported.
- Overpayment remains unsupported.
- Payment splitting remains unsupported.
- Interest remains unsupported.
- Penalties and late fees remain unsupported.
- All rental, tenant-linking, schedule, payment, and financial data remains simulated training data until real backend integration.

#### API Contract Alignment

- Confirmed RNT-06 read uses:
  - `GET /api/rentals/contracts/:contractId/review`
- Confirmed RNT-06 approval uses:
  - `PATCH /api/rentals/contracts/:contractId/approve`
- Confirmed RNT-06 return uses:
  - `PATCH /api/rentals/contracts/:contractId/return`
- Confirmed Approve submits:
  - `revisionNumber`
- Confirmed Return With Notes submits:
  - `revisionNumber`
  - `notes`
- Confirmed the backend-authoritative RNT-06 read surface includes:
  - Contract identifier.
  - Display identifier.
  - Contract name.
  - Lifecycle status.
  - Revision number.
  - Landlord identity.
  - Contract description.
  - Start and end dates.
  - Monthly rent.
  - Payment frequency.
  - Scheduled-payment amount.
  - Upfront-payment result.
  - Terms.
  - Landlord notes.
  - Complete property snapshot.
  - Authoritative payment schedule.
  - Prior revision history.
  - Current tenant decision permissions.
- Confirmed `RENTAL_REVIEW_ALREADY_PROCESSED` requires authoritative reload.
- Confirmed `RENTAL_REVISION_CONFLICT` requires authoritative reload.
- Confirmed `RENTAL_CONTRACT_STATE_CONFLICT` requires authoritative reload.
- Confirmed `AUTHENTICATION_REQUIRED` hides protected review data.
- Confirmed Flutter does not add a new RNT-06-specific `Idempotency-Key` contract where the approved API contract does not define one.
- Confirmed local duplicate-decision prevention does not replace backend revision, latest-state, transaction, authorization, persistence, or audit validation.
- Real NestJS / Dio integration remains pending.

#### Navigation and Cross-Screen Integration

- Preserved RNT-01 Rentals Home as the tenant-side entry point for a Tenant Contract Review Needs Attention item.
- Confirmed the temporary RNT-01 mock opens RNT-06 for `rental-contract-002`.
- RNT-06 Back behavior returns through the existing Rentals navigation context.
- Successful Approve opens RNT-07 Contract Details using the authoritative `contractId`.
- Successful Return With Notes navigates to RNT-01 Rentals Home.
- Preserved the landlord revision workflow:
  - RNT-02 Edit.
  - RNT-03 Review / Resubmit.
  - Backend creates a newer reviewable revision.
  - Tenant later reviews the newest revision again through RNT-06.
- RNT-06 does not route a Returned With Notes tenant directly into the landlord edit flow.

#### RNT-01 Temporary State Synchronization

- Added `synchronizeTenantContractReviewDecision(...)` to the temporary Rental Home store.
- Successful RNT-06 approval updates the current tenant-side temporary RNT-01 contract status to `APPROVED`.
- Successful RNT-06 Return With Notes updates the current tenant-side temporary RNT-01 contract status to `RETURNED_WITH_NOTES`.
- Processed RNT-06 decisions disable `canReviewContract`.
- Processed RNT-06 decisions remove the completed Tenant Contract Review Needs Attention item.
- RNT-01 `needsAttentionCount` is recalculated after the completed review attention item is removed.
- Authoritative processed-state reload after conflict also synchronizes the current tenant-side RNT-01 store.
- Returning With Notes does not fabricate landlord edit permission in the tenant's local store.
- Returning With Notes does not fabricate landlord-only Returned With Notes attention in the tenant's local store.
- The landlord's separate Home state remains backend-authoritative and must be obtained from the landlord's own authoritative backend response after real integration.

#### Conflict, Authentication, and Privacy Hardening

- Added authoritative reload after already-processed review decisions.
- Added authoritative reload of the newer revision after a revision conflict.
- Added authoritative reload after a contract lifecycle/state conflict.
- Prevented Flutter from guessing which revision or decision state won a stale concurrent request.
- Added the exact stale-revision user feedback:
  - `A newer contract revision is available. Review the latest version.`
- Added `AUTHENTICATION_REQUIRED` as a dedicated failure type.
- Added the expired-session message:
  - `Your session has expired. Please sign in again.`
- Added `Session Required` full-screen presentation.
- Expired-session state hides protected review data.
- Expired-session state does not expose a normal Retry action.
- Permission-denied state hides protected review data.
- Not-found state hides protected review data.
- Retryable unavailable / network / server failures preserve explicit Retry behavior where appropriate.
- Prevented duplicate Approve / Return actions while one decision is already in progress.
- Kept processed reviews read-only.

#### Shared Rental Model Hardening

- Extracted `RentalPropertyType` from the RNT-02 draft model into `rental_contract_types.dart`.
- Extracted `RentalPaymentFrequency` from the RNT-02 draft model into `rental_contract_types.dart`.
- Re-exported the shared rental types from `rental_contract_draft.dart` to preserve existing imports and compatibility.
- Kept existing RNT-02 and RNT-03 behavior unchanged after the extraction.
- Added backend-ready shared-value mapping without creating duplicate enum definitions.

#### Documentation

- Updated `03_PROJECT_STATUS.md` to the RNT-06 implementation checkpoint.
- Updated `04_SCREEN_TRACKER.md` to mark RNT-06 as implemented and `API Pending`.
- Updated `05_API_CONTRACTS.md` with the approved RNT-06 read, Approve, Return, revision, conflict, authentication, and authoritative-schedule boundaries.
- Added this RNT-06 changelog milestone without rewriting historical RNT-01 through RNT-05 checkpoint entries.
- Preserved historical test counts and historical Next Screen statements inside older changelog entries as point-in-time project history.
- Recorded RNT-07 Contract Details as the next active Rentals screen.

#### Verified

- RNT-06 provider tests: 9 / 9 passed.
- RNT-06 screen widget tests: 9 / 9 passed.
- RNT-06 focused provider + screen tests: 18 / 18 passed.
- RNT-01 / RNT-05 Provider / RNT-06 focused cross-regression tests: 34 / 34 passed.
- Complete Flutter regression suite: 182 / 182 passed.
- `flutter analyze`: No issues found.
- `git diff --check`: No whitespace errors.
- Windows LF-to-CRLF working-copy warnings remain informational only.
- No known automated regression remains after the RNT-06 implementation.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android device runtime verification remains pending.

Latest verification:

~~~text
flutter test test/rental_tenant_contract_review_provider_test.dart
00:04 +9: All tests passed!

flutter test test/rental_tenant_contract_review_screen_test.dart
00:06 +9: All tests passed!

flutter test test/rental_tenant_contract_review_provider_test.dart test/rental_tenant_contract_review_screen_test.dart
00:05 +18: All tests passed!

flutter test test/rentals_home_screen_test.dart test/rental_tenant_verification_provider_test.dart test/rental_tenant_contract_review_provider_test.dart test/rental_tenant_contract_review_screen_test.dart
00:10 +34: All tests passed!

flutter test
00:44 +182: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 12.4s)
~~~

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 6 / 9 (66.7%).
- Mobile implemented screens: 24 / 39 (61.5%).
- Total core implemented screens: 24 / 46 (52.2%).

#### Pending

- RNT-07 Contract Details.
- RNT-08 Request Contract Termination.
- RNT-09 Review Contract Termination.
- Real NestJS API integration.
- Real Dio repository implementation.
- Shared Wallet / Payment Issue navigation decision.
- Release APK / physical Android device runtime verification.
- Final focused RNT-06 Git source-control checkpoint.

#### Next Development Checkpoint

**RNT-07 Contract Details**

RNT-07 is the backend-authoritative contract workspace for an authenticated landlord or tenant who has object-level access to the rental contract.

RNT-07 must preserve backend-authoritative contract status, revision, contextual role, permissions, payment/schedule data, and termination eligibility.

The `APPROVED` result produced by RNT-06 must remain `APPROVED` unless the backend returns a newer lifecycle state.

RNT-07 must preserve RNT-08 and RNT-09 as the dedicated termination workflow rather than inventing a direct termination path.

Upfront-payment remainder behavior, automatic activation/renewal behavior, and unresolved Contract Code lifecycle rules must remain unresolved until separately approved.

---

### RNT-07 Contract Details - 2026-08-13

#### Added

- Implemented RNT-07 Contract Details at `/rentals/:contractId`.
- Replaced the former Contract Details placeholder with the real `RentalContractDetailsScreen`.
- Added `rental_contract_details_models.dart`.
- Added `rental_contract_details_provider.dart`.
- Added `rental_contract_details_screen.dart`.
- Added three independent backend-ready read boundaries:
  - `GET /api/rentals/contracts/:contractId`
  - `GET /api/rentals/contracts/:contractId/payments?limit=6`
  - `GET /api/rentals/contracts/:contractId/history`
- Added separate Riverpod loading boundaries for Contract Details, Latest Payments, and Contract History.
- Added backend-authoritative contract identity, display ID, contextual role, lifecycle status, revision, parties, contract information, property information, payment configuration, schedule, history, termination summary, and action permissions.
- Added Latest 6 Payments as the latest six payment records, newest first.
- Added PAY-013 row presentation:
  - Backend-authoritative payment number/reference.
  - Covered period.
  - Due date.
  - Amount.
  - Status.
  - Mock payment date/time when available.
- Added distinct `paymentId` and user-facing `paymentNumber` handling.
- Added optional backend-authoritative `paidAt`.
- Added `DUE` as a rental payment state.
- Preserved `SCHEDULED` as the API wire representation of the business-baseline `Upcoming` concept.
- Supported payment states:
  - `SCHEDULED`
  - `DUE`
  - `PROCESSING`
  - `PAID`
  - `FAILED`
  - `RETRYING`
  - `OVERDUE`
- Added the Latest Payments empty state:
  - `No payment records are available yet.`
- Added the backend-authoritative Full Payment Schedule.
- Added compact first-three-row schedule presentation with same-screen expansion.
- Added Terms & Notes.
- Added Review & Contract History.
- Added independent retryable failure handling for Payments and History when protected contract access remains valid.
- Added protected full-screen handling for authentication, authorization, and not-found failures.
- Added protected supplemental-failure escalation so stale protected data is not left visible.
- Added backend-permission-driven Edit, Request Termination, and Review Termination actions.
- Added requester self-review prevention for pending termination requests.
- Added duplicate termination-request action prevention while a pending request exists.
- Added historical read-only presentation for Terminated and Expired contracts.
- Added dedicated RNT-07 provider tests.
- Added dedicated RNT-07 widget tests.

#### Changed

- RNT-07 now uses its own contract-details projection rather than the RNT-06 tenant-review model.
- Preserved `APPROVED` exactly as returned; Flutter does not locally promote it to `READY_TO_START` or `ACTIVE`.
- Prevented fabricated persisted payment data before agreement.
- Clarified that Latest Payments is record-based, not month-based.
- Preserved the same latest-six rule for 1-, 3-, and 6-month payment frequencies.
- Preserved the Full Payment Schedule as backend-authoritative data; Flutter does not recalculate it.
- Kept RNT-07 read-heavy; termination mutations remain in RNT-08 / RNT-09.
- Advanced the Rentals implementation checkpoint from RNT-01 through RNT-06 to RNT-01 through RNT-07.
- Recorded RNT-08 Request Contract Termination as the next active Rentals screen.

#### PAY-013 and Payment Contract Alignment

- Confirmed Latest Payments means the latest six payment records, not the latest six calendar months.
- Confirmed records are newest first.
- Confirmed PAY-013 requires payment number/reference, covered period, due date, amount, status, and mock payment date/time when available.
- Confirmed `paymentNumber` is backend-authoritative and user-facing.
- Confirmed `paymentNumber` is distinct from internal `paymentId` and from schedule `sequence`.
- Confirmed `paidAt` is optional and must never be fabricated from `scheduledDate`.
- Confirmed the current initial contract allows `paidAt` only for `PAID` records when available.
- Confirmed `DUE` is distinct from `OVERDUE`.
- Confirmed `OVERDUE` adds no fee, penalty, or interest.
- Confirmed `paymentId` is retained for future MOB-11 Payment Details navigation.
- Confirmed optional `transactionId` is retained for future MOB-10 Transaction Details navigation.

#### Shared-Screen Dependency Clarification

- MOB-11 Payment Details remains an approved shared-screen workflow destination.
- MOB-10 Transaction Details remains an approved shared-screen workflow destination for related transactions.
- Both remain deferred until those shared screens are implemented.
- RNT-07 does not invent substitute routes or final shared endpoint contracts.
- No PDF schedule-export endpoint or action was introduced.

#### Business Rules Preserved

- Only an authorized contract landlord or linked tenant may access protected RNT-07 data.
- Backend role, lifecycle status, revision, party relationship, permissions, payment data, schedule data, history, and termination eligibility remain authoritative.
- Automatic `APPROVED -> READY_TO_START -> ACTIVE` behavior remains unresolved.
- Upfront-payment remainder behavior remains unresolved.
- Contract Code expiry, attempts, cancellation, regeneration, and different-user concurrent pending requests remain unresolved.
- Contract expiry and renewal remain unresolved.
- Simulated payment retry count/timing remains unresolved.
- Contract PDF generation and attachments remain unresolved.
- Formal legal meaning of in-app approval remains unresolved.
- Partial payment, overpayment, payment splitting, interest, penalties, and late fees remain unsupported.
- All rental and financial information remains simulated training data until real backend integration.

#### API Contract Alignment

- Confirmed RNT-07 main read:
  - `GET /api/rentals/contracts/:contractId`
- Confirmed RNT-07 Latest Payments:
  - `GET /api/rentals/contracts/:contractId/payments?limit=6`
- Confirmed RNT-07 Contract History:
  - `GET /api/rentals/contracts/:contractId/history`
- Confirmed Latest Payments fields include:
  - `paymentId`
  - `paymentNumber`
  - `sequence`
  - `periodStart`
  - `periodEnd`
  - `scheduledDate`
  - `amount`
  - `status`
  - Optional `transactionId`
  - Optional `paidAt`
- Confirmed supported wire statuses:
  - `SCHEDULED`
  - `DUE`
  - `PROCESSING`
  - `PAID`
  - `FAILED`
  - `RETRYING`
  - `OVERDUE`
- Confirmed RNT-07 does not define termination mutations.
- Confirmed RNT-08 and RNT-09 API contracts remain preserved.
- Real NestJS / Dio integration remains pending.

#### Validation and Failure Hardening

- Added route `contractId` validation.
- Added contract identity, role, lifecycle, revision, party, payment, schedule, permission, and termination consistency validation.
- Added Latest Payments maximum-six validation.
- Added newest-first validation.
- Added non-empty unique `paymentId` validation.
- Added non-empty `paymentNumber` validation.
- Added positive `sequence` and `amount` validation.
- Added covered-period consistency validation.
- Added blank `transactionId` rejection when a transaction identifier is present.
- Added rejection of `paidAt` on non-`PAID` records.
- Added acceptance of optional `paidAt` for `PAID` records.
- Added explicit `DUE` mapping and presentation.
- Added verification that `DUE` does not fabricate a paid timestamp.
- Added section-scoped Retry behavior for safe Payments and History failures.

#### Navigation and Cross-Screen Integration

- RNT-04 View Contract opens RNT-07 using the authoritative `contractId`.
- RNT-05 Open Contract opens RNT-07 using the authoritative `contractId`.
- Successful RNT-06 Approve opens RNT-07 using the authoritative `contractId`.
- RNT-07 Edit remains backend-permission-driven and reuses the approved RNT-02 edit route.
- RNT-07 Request Termination opens RNT-08 only when `canRequestTermination` is true and no pending request exists.
- RNT-07 Review Termination opens RNT-09 only when `canReviewTermination` is true for the other party's pending request.
- The termination requester cannot review their own pending request.
- A pending termination request does not mean the contract is terminated.
- MOB-10 and MOB-11 remain deferred shared-screen integrations.

#### Documentation

- Updated `03_PROJECT_STATUS.md` through the RNT-07 checkpoint.
- Updated `04_SCREEN_TRACKER.md` to mark RNT-07 implemented and `API Pending`.
- Updated `05_API_CONTRACTS.md` for PAY-013, `paymentNumber`, optional `paidAt`, `DUE`, and deferred MOB-10 / MOB-11 integration.
- Preserved historical RNT-01 through RNT-06 changelog entries as point-in-time history.
- Preserved all unresolved Rentals business decisions.
- Recorded RNT-08 as the next active Rentals screen.

#### Verified

- RNT-07 provider-focused tests: 14 / 14 passed.
- RNT-07 screen widget tests: 13 / 13 passed.
- RNT-07 focused provider + screen tests: 27 / 27 passed.
- Complete Flutter regression suite: 209 / 209 passed.
- `flutter analyze`: No issues found.
- Focused RNT-07 result: `01:26 +27: All tests passed!`
- Full regression result: `00:52 +209: All tests passed!`
- Static analysis result: `No issues found! (ran in 71.6s)`
- `git diff --check` reported no whitespace errors for the audited checkpoint.
- Windows LF-to-CRLF warnings remain informational only where reported.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 7 / 9 (77.8%).
- Mobile implemented screens: 25 / 39 (64.1%).
- Total core implemented screens: 25 / 46 (54.3%).

#### Pending

- RNT-08 Request Contract Termination.
- RNT-09 Review Contract Termination.
- MOB-10 Transaction Details shared-screen integration.
- MOB-11 Payment Details shared-screen integration.
- Real NestJS API implementation.
- Real Dio repository implementation.
- Release APK / physical Android runtime verification.
- Final focused RNT-07 Git source-control checkpoint.

#### Next Development Checkpoint

**RNT-08 Request Contract Termination**

RNT-08 is the dedicated termination-request screen entered from RNT-07 only when backend-authoritative permissions allow it.

Creating a termination request does not terminate the contract by itself.

Only one effective pending termination request may exist for the contract.

The requester must not review their own pending request.

RNT-09 remains the other party's dedicated termination-review boundary.

RNT-08 must not invent automatic termination, auto-approval, timeout, cancellation, fee, penalty, or financial-settlement behavior that is not explicitly approved.
---

### RNT-08 Request Contract Termination - 2026-08-13

#### Added

- Implemented RNT-08 Request Contract Termination at `/rentals/:contractId/termination/request`.
- Replaced the former RNT-08 placeholder route with the real `RentalContractTerminationRequestScreen`.
- Added `rental_contract_termination_models.dart`.
- Added `rental_contract_termination_provider.dart`.
- Added `rental_contract_termination_request_screen.dart`.
- Added dedicated termination-request domain models for:
  - Request context.
  - Request command.
  - Request result.
  - Request status.
  - Typed failure states.
- Added a replaceable backend-ready contract-context loader boundary.
- Added a replaceable backend-ready termination-request mutation executor.
- Reused the approved `GET /api/rentals/contracts/:contractId` contract context instead of inventing a new RNT-08 read endpoint.
- Added backend-authoritative eligibility handling using:
  - Current contract status.
  - Current contextual role.
  - Other-party display context.
  - `canRequestTermination`.
  - Pending-termination state.
- Added the approved termination mutation boundary:
  - `POST /api/rentals/contracts/:contractId/termination-requests`
- Added normalized meaningful termination-reason submission.
- Added explicit user confirmation before sending a termination request.
- Added duplicate in-flight submission prevention.
- Added retry-safe `Idempotency-Key` behavior.
- Added reuse of the same `Idempotency-Key` for the same unresolved retryable intentional request.
- Added creation of a new `Idempotency-Key` when the user deliberately submits a different reason.
- Added safe success validation requiring the current `contractId`, non-empty `requestId`, `PENDING` request status, `TERMINATION_REQUESTED` contract status, requester role, and request timestamp.
- Added requester-side temporary Rentals Home synchronization after successful mock submission.
- Added protection against fabricating the other party's Needs Attention state in the requester's local Flutter store.
- Added explicit handling for:
  - Invalid request.
  - Authentication required.
  - Permission denied.
  - Contract not found.
  - Termination already pending.
  - Contract / termination state conflict.
  - Inconsistent response.
  - Network failure.
  - Temporary unavailable failure.
  - Server failure.
  - Unknown failure.
- Added safe retry for retryable submission failures.
- Added discard confirmation when leaving with an entered but unsent reason.
- Added successful navigation back to RNT-07 Contract Details.
- Added the training-only simulated-data notice.
- Added dedicated RNT-08 provider tests.
- Added dedicated RNT-08 widget tests.
- Extended the real Rentals router regression coverage to include RNT-08 while preserving the RNT-07 real-route regression.

#### Changed

- Advanced the Rentals Flutter implementation checkpoint from RNT-01 through RNT-07 to RNT-01 through RNT-08.
- RNT-08 now owns the termination-request mutation while RNT-07 remains the read-heavy contract workspace.
- Creating a termination request changes the current contract workflow state to `TERMINATION_REQUESTED`; it does not mark the contract `TERMINATED`.
- RNT-09 remains the other party's dedicated Approve / Reject boundary.
- The requester cannot review their own pending termination request.
- Successful temporary Flutter synchronization updates only the current requester's local contract summary.
- Successful requester-side mock synchronization disables another local termination request without inventing `canReviewTermination`.
- Conflict handling now requires authoritative state recovery rather than a blind duplicate create attempt.
- The current Flutter implementation does not hardcode an RNT-08-specific reason-length limit.
- The current Flutter implementation does not submit an effective termination date.
- Real NestJS / Dio integration remains pending.

#### Designer-Screen Corrections Preserved

- Removed the incorrect hardcoded Jam3ete-style identifier from the Rentals termination screen.
- Removed hardcoded `ACTIVE` lifecycle presentation and uses backend-authoritative status instead.
- Removed the hardcoded `0 / 500` reason counter because no RNT-08-specific fixed maximum length is approved.
- Removed local fake-success behavior as the source of truth; success now comes through the mutation boundary.
- Prevented wording or behavior that implies the request immediately terminates the contract.
- Kept RNT-08 inside the shared DARRA application shell.
- Kept the UI English-only.
- Kept all contract, payment, and termination information simulated for the training project.
- Did not introduce legal-signature or digital-signature framing.

#### Business Rules Preserved

- Only an authorized linked landlord or linked tenant may request termination.
- Backend `canRequestTermination` and current pending-request state remain authoritative.
- Only one effective pending termination request may exist for the contract.
- The termination reason is required and must contain meaningful non-whitespace text.
- Requester identity comes from the authenticated backend session and is not submitted as a user ID by Flutter.
- Creating a termination request does not terminate the contract.
- Creating a termination request does not by itself stop future scheduled payments.
- The requester cannot approve or reject their own request.
- RNT-09 remains the other party's approval / rejection workflow.
- Automatic termination remains unsupported.
- Auto-approval remains unsupported.
- Termination timeout remains unsupported.
- Termination-request cancellation remains unsupported until separately approved.
- No effective-date input was introduced.
- No termination fee was introduced.
- No penalty was introduced.
- No financial-settlement workflow was introduced.
- Partial payment remains unsupported.
- Overpayment remains unsupported.
- Payment splitting remains unsupported.
- Interest remains unsupported.
- Late fees remain unsupported.
- Upfront-payment remainder behavior remains unresolved.
- Automatic `APPROVED -> READY_TO_START -> ACTIVE` behavior remains unresolved.
- Contract Code expiry, maximum attempts, cancellation, regeneration, and different-user concurrent pending-request behavior remain unresolved.
- Final lifecycle and permission decisions remain backend-authoritative.

#### API Contract Alignment

- Confirmed RNT-08 mobile route:
  - `/rentals/:contractId/termination/request`
- Confirmed RNT-08 contract context reuses:
  - `GET /api/rentals/contracts/:contractId`
- Confirmed RNT-08 request creation uses:
  - `POST /api/rentals/contracts/:contractId/termination-requests`
- Confirmed mutation headers include:
  - `Authorization: Bearer <token>`
  - `Idempotency-Key: <unique-request-identifier>`
- Confirmed the request body contains only:
  - `reason`
- Confirmed Flutter normalizes surrounding whitespace before submission.
- Confirmed whitespace-only reasons are rejected before the mutation boundary while backend validation remains authoritative.
- Confirmed no RNT-08-specific fixed reason-length limit is introduced by Flutter.
- Confirmed retrying the same unresolved retryable request reuses the same `Idempotency-Key`.
- Confirmed deliberately changing the reason creates a new intentional mutation with a new `Idempotency-Key`.
- Confirmed successful creation returns:
  - `requestId`
  - `contractId`
  - Request status `PENDING`
  - Contract status `TERMINATION_REQUESTED`
  - `requestedByRole`
  - `requestedAt`
- Confirmed `RENTAL_TERMINATION_ALREADY_PENDING` and `RENTAL_TERMINATION_STATE_CONFLICT` require authoritative recovery.
- Confirmed RNT-08 does not define RNT-09 approval / rejection mutations.
- Real NestJS / Dio integration remains pending.

#### Cross-Screen State and Navigation

- RNT-07 Request Termination opens RNT-08 only when backend-authoritative permissions allow it and no pending request exists.
- RNT-08 success returns to RNT-07 Contract Details using the authoritative `contractId`.
- Temporary requester-side synchronization changes the current contract to `TERMINATION_REQUESTED`.
- Temporary requester-side synchronization disables another local termination request.
- Temporary requester-side synchronization does not create an RNT-09 review permission for the requester.
- Temporary requester-side synchronization does not fabricate a `TERMINATION_REQUEST` Needs Attention item for the other party.
- The other party's RNT-09 availability remains backend-authoritative.
- A successful RNT-08 request remains pending until the other party decides it through RNT-09.

#### Fixed During Verification

- Replaced the initial incompatible `StateNotifierProvider` / `StateNotifier` implementation with the project's current Riverpod `NotifierProvider` / `Notifier` pattern.
- Corrected the termination-status API mapping test to use the approved extension mapping helper.
- Corrected RNT-08 widget tests to scroll lazy `ListView` content into the viewport before interacting with the reason field and lower actions.
- Removed a duplicate RNT-08 route `builder` introduced during route replacement.
- Hardened the real router tests by navigating the global `appRouter` to the target route before mounting the router widget, preventing unrelated pending RNT-07 loader timers from leaking into the RNT-08 route test.
- Preserved the existing real RNT-07 route regression while adding the real RNT-08 route regression.

#### Documentation

- Updated `03_PROJECT_STATUS.md` to the RNT-08 implementation checkpoint.
- Updated `04_SCREEN_TRACKER.md` to mark RNT-08 implemented and `API Pending`.
- Updated `05_API_CONTRACTS.md` to synchronize the implemented RNT-08 Flutter boundary, retry-safe idempotency behavior, protected failure handling, and backend-authoritative termination rules.
- Added this RNT-08 changelog milestone without rewriting historical RNT-01 through RNT-07 checkpoint entries.
- Preserved historical test counts and historical Next Screen statements as point-in-time project history.
- Recorded RNT-09 Review Contract Termination as the next active Rentals screen.

#### Verified

- RNT-08 provider-focused tests: 13 / 13 passed.
- RNT-08 screen widget tests: 7 / 7 passed.
- Real Rentals router regression tests: 2 / 2 passed.
- RNT-08 focused provider + screen + router regression: 22 / 22 passed.
- Complete Flutter regression suite: 231 / 231 passed.
- `flutter analyze`: No issues found.
- Latest verified static-analysis result after RNT-08 route integration: `No issues found! (ran in 6.9s)`.
- Latest focused RNT-08 regression result: `00:05 +22: All tests passed!`.
- Latest complete Flutter regression result: `00:43 +231: All tests passed!`.
- RNT-08 source `git diff --check` completed with no whitespace errors.
- Updated `03_PROJECT_STATUS.md`, `04_SCREEN_TRACKER.md`, and `05_API_CONTRACTS.md` each passed targeted `git diff --check`.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.
- Final all-files Git diff / staged-source checkpoint remains pending before commit.

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 8 / 9 (88.9%).
- Mobile implemented screens: 26 / 39 (66.7%).
- Total core implemented screens: 26 / 46 (56.5%).

#### Pending

- RNT-09 Review Contract Termination.
- MOB-10 Transaction Details shared-screen integration.
- MOB-11 Payment Details shared-screen integration.
- Real NestJS API implementation.
- Real Dio repository implementation.
- Release APK / physical Android runtime verification.
- Final focused RNT-08 Git source-control checkpoint.

#### Next Development Checkpoint

**RNT-09 Review Contract Termination**

RNT-09 is the other party's dedicated termination-review screen for a current backend-authoritative Pending termination request.

The requester must not be allowed to approve or reject their own request.

RNT-09 must preserve mutual approval before `TERMINATED`, backend-authoritative lifecycle and permissions, historical termination data, and the existing no-fee / no-penalty rental rules.

The representation of future scheduled payment records after an approved termination must be aligned with the approved backend payment contract before RNT-09 is finalized; Flutter must not invent a new persisted payment status solely for termination.

---

### RNT-09 Review Contract Termination - 2026-08-15

#### Added

- Implemented RNT-09 Review Contract Termination at `/rentals/:contractId/termination/:requestId/review`.
- Replaced the former RNT-09 placeholder route with the real `RentalContractTerminationReviewScreen`.
- Added `rental_contract_termination_review_models.dart`.
- Added `rental_contract_termination_review_provider.dart`.
- Added `rental_contract_termination_review_screen.dart`.
- Added dedicated termination-review domain models for:
  - Requester identity and contextual role.
  - Review permissions.
  - Pending / Approved / Rejected request state.
  - Decision details.
  - Approve command and result.
  - Reject command and result.
  - Typed RNT-09 failure states.
- Added a route key containing both:
  - `contractId`
  - `requestId`
- Added a replaceable RNT-09 termination-request loader boundary.
- Reused the existing RNT-07 Contract Details boundary for authorized contract context.
- Added the approved termination-request read boundary:
  - `GET /api/rentals/contracts/:contractId/termination-request`
- Added strict route/request identity validation before protected review data or mutation actions are accepted.
- Added protection against a stale or inconsistent response whose returned `contractId` or `requestId` does not match the current route.
- Added requester self-review prevention.
- Added read-only requester-side direct-access behavior.
- Added read-only handling for already Approved and already Rejected termination requests.
- Added `APPROVE TERMINATION`.
- Added explicit approval confirmation explaining that mutual approval ends the simulated rental contract while historical data remains preserved.
- Added the approved Approve boundary:
  - `PATCH /api/rental-termination-requests/:requestId/approve`
- Added successful Approve validation requiring:
  - Matching `requestId`.
  - Matching `contractId`.
  - Request status `APPROVED`.
  - Contract status `TERMINATED`.
  - Backend-generated `effectiveAt`.
- Added `REJECT REQUEST`.
- Added optional rejection-note input.
- Added rejection-note normalization so whitespace-only input becomes `null`.
- Added the approved Reject boundary:
  - `PATCH /api/rental-termination-requests/:requestId/reject`
- Added successful Reject validation requiring:
  - Matching `requestId`.
  - Matching `contractId`.
  - Request status `REJECTED`.
  - Contract status `TERMINATION_REJECTED`.
- Added duplicate local decision prevention while Approve or Reject is in progress.
- Added authoritative refresh behavior after:
  - `RENTAL_TERMINATION_ALREADY_DECIDED`
  - `RENTAL_TERMINATION_STATE_CONFLICT`
- Added protected-data hiding for authentication, authorization, and not-found failures.
- Added explicit Retry for retryable RNT-09 read failures.
- Added `Refresh Status` recovery for decision failures that require fresh authoritative state before another action.
- Added current-user temporary Rentals Home synchronization after a processed RNT-09 decision.
- Added removal of the matching termination-review Needs Attention item after a successful processed decision.
- Added navigation back to RNT-07 Contract Details after successful Approve or Reject.
- Extended the real Rentals router regression suite to include the real RNT-09 route.

#### Changed

- Advanced the Rentals Flutter implementation checkpoint from RNT-01 through RNT-08 to RNT-01 through RNT-09.
- Completed the approved Rentals mobile screen scope at 9 / 9 screens.
- RNT-09 now owns the other party's Approve / Reject termination decision boundary.
- RNT-07 remains the read-heavy contract workspace and termination-entry point.
- RNT-08 remains the requester-side Pending termination-request creation boundary.
- RNT-09 does not treat Contract Code, property, payment, or schedule data as editable termination-review inputs.
- RNT-09 uses a concise Contract Summary and Termination Request review surface instead of duplicating the complete RNT-07 details screen.
- The requester remains unable to decide their own pending termination request.
- A successful Approve now results in:
  - Request `APPROVED`.
  - Contract `TERMINATED`.
  - Backend-generated `effectiveAt`.
- A successful Reject now results in:
  - Request `REJECTED`.
  - Contract `TERMINATION_REJECTED`.
- Flutter does not locally infer or restore `canRequestTermination` after a rejection.
- Future termination eligibility remains backend-authoritative.
- RNT-09 does not submit or select an effective termination date.
- `effectiveAt` is the backend server-side approval timestamp produced inside the authoritative termination-decision transaction.
- RNT-09 does not introduce a new payment status such as `CANCELLED` or `VOIDED`.
- Future obligations after approved termination remain backend-authoritative while original payment/schedule/history data remains preserved.
- RNT-09 does not introduce a new `Idempotency-Key` contract because the approved decision endpoints do not define one.
- Backend atomic Pending-state validation remains responsible for stale or concurrent decision protection.
- Temporary successful synchronization updates only the current user's Flutter training state and does not fabricate the other party's independent Home state.
- Updated the Rentals route regression suite from 2 / 2 at the RNT-08 checkpoint to 3 / 3 after RNT-09 route integration.

#### Designer-Screen Corrections Preserved

- Kept the approved screen name `Review Contract Termination`.
- Kept RNT-09 inside the shared DARRA application shell.
- Kept the UI English-only.
- Kept the training-only simulated-data notice.
- Removed RNT-03-style contract-review behavior from the supplied RNT-09 design direction.
- Did not add property images.
- Did not add full property-editing content.
- Did not add payment editing.
- Did not add Security Deposit.
- Did not add Grace Period.
- Did not add Contract Code generation.
- Did not add Edit Contract behavior.
- Did not add fee, penalty, settlement, automatic approval, timeout, cancellation, legal-signature, or digital-signature behavior.

#### Business Rules Preserved

- Only the linked non-requesting party may approve or reject a Pending termination request.
- The requester may view the request where authorized but cannot self-review.
- Only a current `PENDING` request may be decided.
- A termination request remains Pending until the other party decides it.
- Approving termination is the mutual-approval action that changes the contract to `TERMINATED`.
- Rejecting termination does not terminate the contract.
- `TERMINATION_REJECTED` must not be interpreted by Flutter as a terminated or inactive contract.
- Flutter does not decide future termination eligibility after a rejection.
- No RNT-09-specific rejection-note maximum length was invented.
- No RNT-09-specific `Idempotency-Key` was invented.
- Partial payment remains unsupported.
- Overpayment remains unsupported.
- Payment splitting remains unsupported.
- Interest remains unsupported.
- Penalties and late fees remain unsupported.
- Upfront-payment remainder behavior remains unresolved.
- Automatic `APPROVED -> READY_TO_START -> ACTIVE` behavior remains unresolved.
- Contract Code expiry, maximum attempts, cancellation, regeneration, and different-user concurrent pending-request behavior remain unresolved.
- Contract expiry and renewal behavior remain unresolved.
- Contract PDF generation and formal legal meaning of in-app approval remain unresolved.
- All rental, payment, termination, and financial information remains simulated training data until real backend integration.

#### API Contract Alignment

- Confirmed the RNT-09 mobile route:
  - `/rentals/:contractId/termination/:requestId/review`
- Confirmed RNT-09 contract context reuses:
  - `GET /api/rentals/contracts/:contractId`
- Confirmed RNT-09 termination-request read uses:
  - `GET /api/rentals/contracts/:contractId/termination-request`
- Confirmed RNT-09 approval uses:
  - `PATCH /api/rental-termination-requests/:requestId/approve`
- Confirmed RNT-09 rejection uses:
  - `PATCH /api/rental-termination-requests/:requestId/reject`
- Confirmed the route contains `requestId` even though the read endpoint is contract-scoped.
- Confirmed Flutter must validate that the returned termination request matches both the route `contractId` and route `requestId`.
- Confirmed Approve has no request body in the current approved mobile contract.
- Confirmed Reject may send an optional normalized `note`.
- Confirmed whitespace-only Reject note is represented as `null`.
- Confirmed no RNT-09-specific fixed rejection-note length is introduced by Flutter.
- Confirmed no RNT-09-specific `Idempotency-Key` header is defined or sent.
- Confirmed successful Approve returns:
  - `requestId`
  - `contractId`
  - Request status `APPROVED`
  - Contract status `TERMINATED`
  - Backend-generated `effectiveAt`
- Confirmed successful Reject returns:
  - `requestId`
  - `contractId`
  - Request status `REJECTED`
  - Contract status `TERMINATION_REJECTED`
  - Backend-authoritative decision timestamp where provided
- Confirmed `RENTAL_TERMINATION_ALREADY_DECIDED` requires authoritative refresh.
- Confirmed `RENTAL_TERMINATION_STATE_CONFLICT` requires authoritative refresh.
- Confirmed uncertain decision failures are not blindly retried before fresh authoritative state is loaded.
- Confirmed final persistence, concurrency, effective-time behavior, audit history, and future-obligation handling remain backend-authoritative.
- Real NestJS / Dio integration remains pending.

#### Cross-Screen State and Navigation

- RNT-07 Review Termination opens RNT-09 only when backend-authoritative permissions allow the current user to review the other party's Pending request.
- RNT-09 validates the route's `contractId` and `requestId` before showing actionable content.
- Requester-side direct access remains read-only.
- Successful Approve synchronizes the current temporary contract summary to `TERMINATED`.
- Successful Reject synchronizes the current temporary contract summary to `TERMINATION_REJECTED`.
- Successful processed decisions disable the current local review/request mutation permissions instead of fabricating future eligibility.
- Successful processed decisions remove the matching termination-review Needs Attention item from the current user's temporary Rentals Home state.
- Flutter does not fabricate the other party's independent Rentals Home state.
- Successful Approve returns to RNT-07, where the contract is presented as historical read-only.
- Successful Reject returns to RNT-07 with the backend-result status preserved.
- The real application router opens RNT-09 at:
  - `/rentals/rental-contract-004/termination/rental-termination-request-001/review`
  in the current training regression fixture.

#### Fixed During Verification

- Fixed the Reject dialog lifecycle issue where a `TextEditingController` could be disposed while the dialog exit animation still referenced it.
- Replaced the short-lived Reject-dialog controller with local `onChanged` note capture so the optional note survives safely through dialog dismissal.
- Fixed the RNT-09 mock-provider refresh behavior that could create a new delayed request-loader timer immediately after a successful Approve / Reject navigation.
- Removed unnecessary reactive self-refresh on successful decisions while preserving authoritative refresh after already-decided and state-conflict failures.
- Preserved RNT-07 state synchronization without forcing RNT-09 to restart its delayed request read after a successful decision.
- Confirmed the previous pending `320ms` timer regression no longer occurs in the RNT-09 screen test suite.
- Preserved current-user Home synchronization after both Approve and Reject.
- Preserved requester self-review protection after the provider lifecycle hardening.

#### Documentation

- Updated `03_PROJECT_STATUS.md` to the RNT-09 / complete Rentals mobile implementation checkpoint.
- Updated `04_SCREEN_TRACKER.md` to mark RNT-09 implemented and `API Pending`.
- Updated `05_API_CONTRACTS.md` with the finalized Flutter-aligned RNT-09 read, Approve, Reject, route/request identity, effective-time, concurrency, conflict, protected-data, and future-obligation rules.
- Added this RNT-09 changelog milestone without rewriting historical RNT-01 through RNT-08 point-in-time entries.
- Preserved historical test counts and historical Next Screen statements as historical checkpoints.
- Recorded the approved Rentals mobile screen group as 9 / 9 implemented.

#### Verified

- RNT-09 provider-focused tests: 11 / 11 passed.
- RNT-09 screen widget tests: 8 / 8 passed.
- RNT-09 focused provider + screen tests: 19 / 19 passed.
- Current real Rentals router regression tests: 3 / 3 passed.
- Complete Flutter regression suite: 251 / 251 passed.
- `flutter analyze`: No issues found.
- Verified RNT-09 screen result: `00:04 +8: All tests passed!`.
- Verified current real-router result: `00:07 +3: All tests passed!`.
- Verified complete Flutter regression result: `00:51 +251: All tests passed!`.
- Verified complete static-analysis result: `No issues found! (ran in 13.9s)`.
- `git diff --check` completed with no whitespace errors.
- No known automated regression remains after RNT-09 implementation.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 9 / 9 (100%).
- Mobile implemented screens: 27 / 39 (69.2%).
- Total core implemented screens: 27 / 46 (58.7%).

#### Pending

- Real NestJS API implementation.
- Real Dio repository implementation.
- MOB-10 Transaction Details shared-screen implementation/integration.
- MOB-11 Payment Details shared-screen implementation/integration.
- Remaining Shared / Account mobile screens outside the completed Jam3ete and Rentals groups.
- Administration Portal implementation.
- Release APK / physical Android runtime verification.
- Final focused RNT-09 documentation/source-control checkpoint.

#### Next Development Checkpoint

The approved Rentals mobile screen group is complete.

No additional Rentals screen should be invented beyond RNT-09 without a new approved product decision.

The next implementation phase must be selected from the remaining approved core scope while preserving:

- Existing 9 / 9 Rentals behavior.
- Existing 13 / 13 Jam3ete behavior.
- Backend-authoritative API boundaries.
- Deferred real NestJS / Dio integration.
- Deferred MOB-10 / MOB-11 shared payment navigation.
- Deferred release-APK / physical-device runtime QA.

---

### Documentation and Regression Checkpoint - Complete Rentals Mobile Screen Group - 2026-08-15

#### Changed

- Synchronized `03_PROJECT_STATUS.md` with the completed RNT-09 implementation.
- Synchronized `04_SCREEN_TRACKER.md` with RNT-09 implemented and Rentals 9 / 9.
- Synchronized `05_API_CONTRACTS.md` with the finalized RNT-09 Flutter/API alignment.
- Synchronized `06_CHANGELOG.md` with the RNT-09 implementation milestone and complete Rentals group checkpoint.
- Recorded Rentals screen implementation as 9 / 9 (100%).
- Recorded Jam3ete screen implementation as 13 / 13 (100%).
- Recorded mobile implementation as 27 / 39 (69.2%).
- Recorded total core implementation as 27 / 46 (58.7%).
- Preserved `API Pending` for mock-backed mobile screens until real NestJS / Dio integration.
- Preserved all older changelog milestones as point-in-time historical records rather than rewriting historical progress values.

#### Verified

- RNT-09 provider tests: 11 / 11 passed.
- RNT-09 screen tests: 8 / 8 passed.
- RNT-09 focused provider + screen tests: 19 / 19 passed.
- Current real Rentals router regression tests: 3 / 3 passed.
- Complete Flutter regression suite: 251 / 251 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Current technical blocker: None.
- Real NestJS / Dio integration remains pending.
- Final physical Android release-APK runtime verification remains pending.

#### Source Control

- The RNT-09 implementation and documentation are ready for final staged-diff review.
- The focused RNT-09 Git commit remains pending until the updated documentation is copied into the project and staged verification is completed.

---

### MOB-08 Unified Wallet - 2026-08-15

#### Added

- Implemented MOB-08 Unified Wallet at `/wallet`.
- Replaced the previous Unified Wallet placeholder with the real `UnifiedWalletScreen`.
- Added `wallet_models.dart`.
- Added `wallet_provider.dart`.
- Added `unified_wallet_screen.dart`.
- Added dedicated Wallet domain models for:
  - Lifetime wallet summary.
  - Current-month wallet summary.
  - Wallet permissions.
  - Wallet transaction records.
  - Wallet transaction direction.
  - Wallet transaction module.
  - Wallet transaction type.
  - Unified Wallet response data.
  - Typed Wallet failure states.
- Added a replaceable `walletLoaderProvider` boundary for later Dio / NestJS integration.
- Added the read-only `unifiedWalletProvider`.
- Disabled Riverpod automatic retry for the Wallet provider so retry remains explicit and user-triggered.
- Added backend-ready response validation for:
  - JOD currency.
  - Lifetime total reconciliation.
  - Valid current-month year / month data.
  - Finite reconciled Total Balance.
  - Non-negative credited, deducted, and current-month summary amounts.
  - Positive transaction amounts.
  - Valid transaction identity.
  - Unique transaction IDs.
  - Newest-first transaction ordering.
  - Maximum five recent MOB-08 transaction records.
- Added the Unified Wallet Total Balance card.
- Added lifetime `Total Added`.
- Added lifetime `Total Deducted`.
- Added dynamic current-month presentation.
- Added current-month `Rental Received`.
- Added current-month `Rental Paid`.
- Added current-month `Jam3ete Payouts`.
- Added current-month `Jam3ete Contributions`.
- Added latest-five Recent Activity.
- Added source display information for each Wallet transaction.
- Preserved backend-ready `transactionId` for MOB-10 Transaction Details.
- Preserved optional backend-ready `paymentId` for MOB-11 Payment Details.
- Added loading state.
- Added empty Recent Activity state.
- Added retryable network / availability failure state.
- Added authentication-required protected state.
- Added explicit Retry.
- Added pull-to-refresh.
- Added the simulated-wallet / training-mode notice.
- Added permission-driven `Manage Mock Card` navigation.
- Added `SEE ALL` navigation to the approved MOB-09 route.
- Added transaction-row navigation to MOB-10 or MOB-11 according to the record identity available.

#### Navigation

- Registered MOB-08 Unified Wallet:
  - `/wallet`
- Registered the approved future shared Wallet routes:
  - MOB-09 All Transactions: `/wallet/transactions`
  - MOB-10 Transaction Details: `/wallet/transactions/:transactionId`
  - MOB-11 Payment Details: `/wallet/payments/:paymentId`
  - MOB-16 Manage Mock Payment Card: `/wallet/card`
- Updated the shared DARRA shell with Wallet-aware page titles and back-navigation fallbacks.
- Preserved the existing application bottom navigation:
  - Home.
  - Wallet.
  - Alerts.
  - Profile.
- Kept Wallet as the existing main navigation destination rather than creating a duplicate Wallet-specific shell.
- MOB-09, MOB-10, MOB-11, and MOB-16 remain pending screens.
- Their current route registration is a navigation boundary only and does not mark those screens implemented.

#### Changed

- Replaced the designer title `Wallet Dashboard` with the approved user-facing name `Unified Wallet`.
- Removed the duplicate Wallet-specific header from the design direction and reused `DarraAppShell`.
- Removed the designer `+` Add Money / top-up action.
- Removed Bank Top-up behavior.
- Removed the `Secured Account` production-style claim.
- Replaced lifetime user-facing `Total Credited` wording with `Total Added`.
- Preserved `Total Deducted`.
- Replaced the hardcoded `OCT 2023` month with dynamic current-month data.
- Replaced abbreviated / inconsistent Jam3ete labels with the approved user-facing `Jam3ete` terminology.
- Replaced unsupported deposit-style activity with approved Rentals / Jam3ete simulated ledger activity.
- Kept MOB-08 read-only.
- Kept Wallet totals authoritative at the provider/backend boundary rather than deriving them from other feature providers.
- Flutter validates:
  - `totalBalance = totalCredited - totalDeducted`
  but does not become the source of truth for the Wallet total.
- Preserved the current training-only JOD financial model.
- Preserved the rule that all balances and transactions remain simulated.

#### Wallet Transaction Types

The MOB-08 implementation supports the approved simulated transaction types:

- `RENTAL_RECEIVED`
- `RENTAL_PAID`
- `JAM3ETE_PAYOUT`
- `JAM3ETE_CONTRIBUTION`

Direction behavior:

- `RENTAL_RECEIVED` -> Credit.
- `RENTAL_PAID` -> Debit.
- `JAM3ETE_PAYOUT` -> Credit.
- `JAM3ETE_CONTRIBUTION` -> Debit.

No Bank Top-up transaction type was introduced.

No Security Deposit transaction type was introduced.

#### Business Rules Preserved

- Unified Wallet is training-only.
- All Wallet balances and transactions are synthetic or simulated.
- No real money is stored.
- No real money is transferred.
- No real wallet funding is supported.
- No bank top-up is supported.
- No banking integration is supported.
- MOB-08 does not collect or store real payment-card credentials.
- Detailed training-only Mock Payment Card fields and behavior remain pending until MOB-16 is reviewed.
- MOB-08 does not create or mutate Wallet transactions.
- Wallet totals are authoritative at the backend/provider boundary.
- Flutter does not calculate the authoritative Wallet balance from Jam3ete and Rentals providers.
- Jam3ete and Rentals feed the same conceptual unified simulated ledger.
- Recent activity is newest first.
- MOB-08 displays at most the latest five records.
- Transaction identity remains stable for later detail-screen navigation.
- Authentication and authorization failures must not expose protected Wallet data.
- Retryable read failures use explicit user-triggered retry.
- Open MOB-09, MOB-10, MOB-11, and MOB-16 behavior is not invented prematurely.

#### API Contract Alignment

- Added the MOB-08 Unified Wallet read contract:
  - `GET /api/wallet`
- Added the MOB-08 recent unified transaction read contract:
  - `GET /api/transactions?limit=5`
- Confirmed the Wallet summary includes:
  - `currencyCode`
  - Lifetime `totalBalance`
  - Lifetime `totalCredited`
  - Lifetime `totalDeducted`
  - Current-month Rental Received
  - Current-month Rental Paid
  - Current-month Jam3ete Payouts
  - Current-month Jam3ete Contributions
  - `canManageMockCard`
- Confirmed recent transaction records preserve:
  - `transactionId`
  - Optional `paymentId`
  - Transaction type
  - Title
  - Source object ID
  - Source display name
  - Positive absolute amount
  - Authoritative transaction timestamp
- Confirmed `transactionId` is the future MOB-10 navigation identity.
- Confirmed `paymentId`, when available, is the future MOB-11 navigation identity.
- Preserved the RNT-07 `paymentId` / `transactionId` shared-screen identity model.
- Confirmed the final MOB-10 detail response contract remains pending:
  - `GET /api/transactions/:transactionId`
- Confirmed the final MOB-11 detail response contract remains pending:
  - `GET /api/payments/:paymentId`
- Confirmed MOB-16 mock-card backend behavior remains pending.
- Real NestJS / Dio integration remains pending.

#### Provider and Failure Handling

- Added typed Wallet failures for:
  - Authentication required.
  - Forbidden access.
  - Temporary unavailable.
  - Network failure.
  - Inconsistent response.
  - Server failure.
  - Unknown failure.
- Authentication-required failure hides protected Wallet data and does not expose normal retry.
- Retryable infrastructure failures expose explicit Retry.
- Provider automatic retry remains disabled.
- Inconsistent successful data is rejected before rendering.
- Duplicate transaction IDs are rejected as inconsistent.
- Incorrect newest-first ordering is rejected as inconsistent.
- More than five recent records are rejected by the MOB-08 boundary.
- Invalid transaction identity is rejected as inconsistent.
- Unreconciled lifetime totals are rejected as inconsistent.

#### Fixed During Verification

- Fixed the initial Wallet provider test timeout caused by Riverpod automatic retries by explicitly disabling automatic retry for `unifiedWalletProvider`.
- Fixed the Wallet screen test helper for the project's Riverpod override syntax.
- Fixed the monthly-summary card layout failure caused by using `Spacer` inside an unbounded vertical `SingleChildScrollView` context.
- Replaced the problematic monthly-card flex layout with bounded intrinsic content spacing.
- Fixed real Wallet router tests leaking the temporary `homeSummaryProvider` delay by overriding the unrelated Home summary provider with immediate deterministic test data.
- Preserved production `homeSummaryProvider` behavior; the router-test override is test-only.
- Confirmed the five Wallet routes resolve through the real app router instead of falling through to Page Not Found.

#### Automated Verification

- Wallet provider tests: 9 / 9 passed.
- Unified Wallet screen widget tests: 6 / 6 passed.
- Real Wallet router regression tests: 5 / 5 passed.
- MOB-08 focused automated coverage added: 20 tests.
- Complete Flutter regression suite: 271 / 271 passed.
- `flutter analyze`: No issues found.
- `git diff --check`: No whitespace errors.
- The Windows LF-to-CRLF warning for `mobile_app/lib/core/router/app_routes.dart` is informational only.

Latest verified commands:

~~~text
flutter test test\wallet_provider_test.dart
00:02 +9: All tests passed!

flutter test test\unified_wallet_screen_test.dart
00:06 +6: All tests passed!

flutter test test\app_router_wallet_test.dart
00:06 +5: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 25.4s)

flutter test
01:20 +271: All tests passed!

git diff --check
# No whitespace errors were reported.
# An informational LF-to-CRLF warning was reported for:
# mobile_app/lib/core/router/app_routes.dart
~~~

#### Documentation

- Updated `03_PROJECT_STATUS.md` for the MOB-08 implementation checkpoint.
- Updated `04_SCREEN_TRACKER.md` to mark MOB-08 implemented and `API Pending`.
- Updated `05_API_CONTRACTS.md` with the MOB-08 Wallet summary and recent-transaction contracts.
- Added this MOB-08 changelog milestone without rewriting historical Jam3ete or Rentals checkpoints.
- Preserved historical progress percentages, historical test counts, and historical Next Screen statements as point-in-time records.
- Preserved the complete RNT-09 / Rentals milestone history.
- Recorded the previous RNT-09 focused implementation commit as complete:
  - `fe7fe18 feat(rentals): implement RNT-09 termination review`

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 9 / 9 (100%).
- Mobile implemented screens: 28 / 39 (71.8%).
- Total core implemented screens: 28 / 46 (60.9%).
- Current shared/account completed implementation screen: MOB-08 Unified Wallet.
- Next active mobile screen: MOB-09 All Transactions.

#### Pending

- MOB-09 All Transactions.
- MOB-10 Transaction Details.
- MOB-11 Payment Details.
- MOB-12 Notifications.
- MOB-13 Favorites.
- MOB-14 Profile.
- MOB-15 Edit Profile.
- MOB-16 Manage Mock Payment Card.
- MOB-17 Settings.
- MOB-04 Forgot Password.
- MOB-05 Reset Password.
- Real NestJS API implementation.
- Real Dio repository implementation.
- Administration Portal implementation.
- Release APK / physical Android runtime verification.
- Final focused MOB-08 documentation/source-control checkpoint.

#### Next Development Checkpoint

**MOB-09 All Transactions**

MOB-09 must extend the approved Unified Wallet transaction history without changing MOB-08's established rules.

MOB-09 must preserve:

- The simulated/training-only Wallet model.
- Backend-authoritative transaction identity.
- `transactionId` navigation to MOB-10.
- Optional `paymentId` navigation to MOB-11.
- Jam3ete / Rentals source identity.
- No Bank Top-up.
- No Add Money.
- No real money transfer.
- No real banking integration.
- No real card storage.
- Backend-authoritative Wallet totals.
- Protected authentication / authorization behavior.
- Explicit retry where appropriate.

The detailed MOB-09 paging, filtering, grouping, and API query contract must be reviewed with the MOB-09 design before implementation and must not be inferred solely from MOB-08's `limit=5` recent-activity contract.

---

### MOB-09 All Transactions - 2026-08-16

#### Added

- Implemented MOB-09 All Transactions at `/wallet/transactions`.
- Replaced the previous All Transactions placeholder with the real `WalletTransactionsScreen`.
- Added `wallet_transactions_models.dart`.
- Added `wallet_transactions_provider.dart`.
- Added `wallet_transactions_screen.dart`.
- Extended the shared Wallet transaction model with backend-ready transaction status support:
  - `COMPLETED`
  - `PENDING`
  - `FAILED`
- Added backend-ready filter models for:
  - Module.
  - Direction.
  - Status.
  - Date range.
  - Conditional source selection.
- Added module filters:
  - All Modules.
  - Jam3ete.
  - Rentals.
- Added direction filters:
  - All.
  - Added.
  - Deducted.
- Added status filters:
  - All.
  - Completed.
  - Pending.
  - Failed.
- Added validated date-range filtering.
- Added the exact invalid-range feedback:
  - `The From date cannot be after the To date.`
- Added conditional source filtering:
  - Jam3ete module -> All Jam3ete or a specific Jam3ete.
  - Rentals module -> All Contracts or a specific rental contract.
- Added a replaceable backend-ready filter-options loader.
- Added a replaceable backend-ready paginated transaction loader.
- Added explicit cursor-based pagination.
- Added the fixed initial page size of 20 records.
- Added `nextCursor` and `hasMore` state.
- Added `LOAD MORE`.
- Added preservation of already loaded rows when Load More fails.
- Added retry for pagination failure without discarding the current transaction list.
- Added pull-to-refresh using the currently selected filters.
- Added explicit retry for initial/filter-reload failures.
- Added newest-first collection validation.
- Added duplicate transaction-ID rejection across combined pages.
- Added filter-option consistency validation.
- Added dynamic date grouping based on `occurredAt`.
- Added date groups such as:
  - Today.
  - Yesterday.
  - Formatted calendar date for older records.
- Added filtered and unfiltered empty states.
- Added `CLEAR FILTERS` for the filtered-empty state.
- Added visible Clear All behavior while filters are active.
- Added transaction status badges.
- Added loading placeholders.
- Added protected authentication / authorization handling.
- Added training-only simulated-transaction messaging.
- Added temporary backend-style mock transaction records and filter sources.
- Added dedicated MOB-09 provider tests.
- Added dedicated MOB-09 widget tests.
- Replaced the MOB-09 router placeholder with the real implemented screen.

#### Navigation

- MOB-08 `SEE ALL` now opens the real MOB-09 All Transactions screen.
- MOB-09 transaction-row navigation preserves the shared Wallet identity rules:
  - If `paymentId` exists, the row navigates to MOB-11 Payment Details.
  - Otherwise, the row navigates to MOB-10 Transaction Details.
- MOB-09 preserves `sourceObjectId` independently from `paymentId` and `transactionId`.
- When backend-authoritative `canOpenSource` is true:
  - Jam3ete transactions may open the related Jam3ete Details route.
  - Rental transactions may open the related Rental Contract route.
- Historical source names remain visible even when the source is no longer openable.
- Shared `DarraAppShell` remains responsible for application-level header and bottom navigation.
- No duplicate Wallet-specific header or bottom navigation was introduced.

#### Changed

- Replaced designer terminology such as `Jam'iya` / `Jam'iyat` with the approved user-facing `Jam3ete`.
- Removed unsupported Wallet transaction categories that are outside the approved catalogue.
- Did not add `Repair & Maintenance` as a Wallet transaction type.
- Did not add text search because no approved search field or query behavior exists in the baseline.
- Replaced hardcoded historical date labels with dynamic grouping derived from authoritative timestamps.
- Kept Wallet as the active shared bottom-navigation destination.
- Kept transaction amounts as positive absolute values in the data model with Added / Deducted presentation derived from direction.
- Preserved all Wallet activity as simulated training data.
- Preserved backend authority for transaction identity, status, amount, source identity, payment identity, timestamp, and access.

#### API Contract Alignment

- Added the approved MOB-09 collection boundary:
  - `GET /api/transactions`
- Added the approved MOB-09 query contract for:
  - `module`
  - `direction`
  - `status`
  - `from`
  - `to`
  - `sourceObjectId`
  - `limit`
  - `cursor`
- MOB-09 requests:
  - `limit=20`
- Added cursor-pagination response behavior:
  - `transactions`
  - `nextCursor`
  - `hasMore`
- Added the approved filter-options read boundary:
  - `GET /api/transactions/filter-options`
- Confirmed filter options must be scoped to Jam3ete / Rental sources visible to the authenticated user.
- Confirmed transaction results remain newest first.
- Confirmed transaction IDs must remain unique across loaded pages.
- Confirmed transaction status uses:
  - `COMPLETED`
  - `PENDING`
  - `FAILED`
- Confirmed direction filtering uses the approved Credit / Debit semantics while the UI displays Added / Deducted.
- Confirmed no text-search query is part of the approved MOB-09 contract.
- Confirmed no real financial mutation is introduced by MOB-09.
- Real NestJS / Dio integration remains pending.

#### Business Rules Preserved

- MOB-09 is read-only.
- All records remain synthetic or simulated.
- No Add Money.
- No Bank Top-up.
- No real money transfer.
- No real banking integration.
- No real card credential storage.
- No Security Deposit transaction type.
- Transaction type remains limited to:
  - `RENTAL_RECEIVED`
  - `RENTAL_PAID`
  - `JAM3ETE_PAYOUT`
  - `JAM3ETE_CONTRIBUTION`
- Transaction status remains backend-authoritative.
- Source opening remains backend-authoritative through `canOpenSource`.
- Knowing a source ID does not grant access to that source.
- Authentication and authorization failures must not expose protected transaction data.
- Pagination failure must not discard previously loaded authoritative rows.
- Flutter does not fabricate transaction, payment, or source identifiers.

#### Verified

- MOB-09 provider tests: 7 / 7 passed.
- MOB-09 screen widget tests: 5 / 5 passed.
- MOB-09 implementation remained green in the later full Wallet regression checkpoint.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

---

### MOB-10 Transaction Details - 2026-08-16

#### Added

- Implemented MOB-10 Transaction Details at `/wallet/transactions/:transactionId`.
- Replaced the previous Transaction Details placeholder with the real `WalletTransactionDetailsScreen`.
- Added `wallet_transaction_details_models.dart`.
- Added `wallet_transaction_details_provider.dart`.
- Added `wallet_transaction_details_screen.dart`.
- Added a replaceable backend-ready transaction-details loader by `transactionId`.
- Added transaction-detail consistency validation requiring:
  - Non-empty requested transaction identity.
  - Returned transaction identity matching the requested route ID.
  - Valid shared Wallet transaction data.
  - Current training currency `JOD`.
- Added typed MOB-10 failures for:
  - Authentication required.
  - Forbidden access.
  - Not found.
  - Temporary unavailable.
  - Network failure.
  - Inconsistent response.
  - Server failure.
  - Unknown failure.
- Added the complete transaction-details presentation:
  - Added / Deducted direction.
  - Signed JOD amount.
  - Transaction title/type.
  - Completed / Pending / Failed status.
  - Date and time.
  - Source Module.
  - Related source display name.
  - Optional Related Payment.
  - Backend-authoritative Transaction ID.
- Added Transaction ID copy support.
- Added the exact success feedback:
  - `Transaction ID copied.`
- Added conditional source navigation when `canOpenSource` is true.
- Added conditional MOB-11 Payment Details navigation when `paymentId` exists.
- Added a historical source-unavailable state that preserves the source name without exposing an invalid source action.
- Added loading skeletons.
- Added protected session / authorization states.
- Added the exact expired-session message:
  - `Your session has expired. Please sign in again.`
- Added the exact forbidden message:
  - `You do not have access to this transaction.`
- Added the exact not-found message:
  - `This transaction could not be found.`
- Added the exact network message:
  - `We could not load this information. Check your connection and try again.`
- Added explicit Retry only for retryable read failures.
- Added Sign In recovery for authentication-required state.
- Added Back to Wallet recovery.
- Added the training disclaimer:
  - `This is a simulated transaction and is not financial proof.`
- Added dedicated MOB-10 provider tests.
- Added dedicated MOB-10 screen tests.
- Updated the real Wallet router regression to open MOB-10 as a real screen.

#### Changed

- Reused the shared `DarraAppShell` rather than duplicating the designer header, back button, or profile control.
- Replaced production-style `Credit Received` wording with the approved Added / Deducted direction model.
- Replaced `Jam'iya`, `Jam'iyat`, and user-facing `Associations` wording with `Jam3ete`.
- Kept `Rentals` as the rental source-module label.
- Removed the designer `Amman Branch Processing` location section.
- Removed map / branch-location behavior because no business requirement supports it.
- Removed `Download PDF Receipt`.
- MOB-10 does not create or expose a PDF receipt because a simulated transaction detail is not financial proof.
- Kept the backend-provided transaction ID unchanged rather than generating a client-side `TRX` display identifier.
- Preserved optional `paymentId` as the MOB-11 navigation identity.
- Preserved source identity independently from payment identity.
- Kept transaction amount as an absolute positive value in the domain model and derived the signed presentation from the transaction direction.
- Disabled automatic Riverpod retry so transaction-detail retry remains explicit and user-triggered.

#### API Contract Alignment

- Finalized the MOB-10 read contract:
  - `GET /api/transactions/:transactionId`
- Confirmed a successful response includes:
  - `transactionId`
  - Optional `paymentId`
  - `type`
  - `status`
  - `title`
  - Source module
  - `sourceObjectId`
  - `sourceDisplayName`
  - `canOpenSource`
  - Positive absolute `amount`
  - `currencyCode`
  - `occurredAt`
- Confirmed `currencyCode` is `JOD` for the current training scope.
- Confirmed the backend identifies the current user from JWT authentication.
- Confirmed the backend must validate object-level access to the requested transaction.
- Confirmed knowing a valid transaction ID is not sufficient authorization.
- Confirmed the returned `transactionId` must match the requested path parameter.
- Confirmed `canOpenSource` is backend-authoritative.
- Confirmed `paymentId` is optional and must not be fabricated by Flutter.
- Confirmed the detail endpoint is read-only.
- Confirmed no PDF-receipt endpoint is introduced by MOB-10.
- Confirmed no branch/location data is part of the approved MOB-10 payload.
- Real NestJS / Dio integration remains pending.

#### Shared Wallet / Rentals Integration

- MOB-10 now provides the real shared transaction-detail destination previously reserved by MOB-08 and RNT-07.
- MOB-08 transaction rows can navigate to the real MOB-10 route when transaction details are the applicable destination.
- MOB-09 non-payment-backed transaction rows can navigate to MOB-10.
- RNT-07 may use its preserved related `transactionId` with the finalized MOB-10 route and API identity.
- MOB-11 Payment Details remains pending.
- MOB-10 does not replace the separate payment-detail screen.

#### Business and Security Rules Preserved

- The transaction detail is training-only.
- It is not a bank receipt.
- It is not legal or financial proof.
- No real money is moved or settled.
- No real payment-card data is exposed.
- No Bank Top-up behavior is introduced.
- No Security Deposit behavior is introduced.
- Authentication and object-level authorization remain backend-authoritative.
- `401`, `403`, and `404` states do not expose protected transaction details.
- Source authorization remains independent from transaction authorization.
- Payment-detail authorization remains independent and belongs to MOB-11.
- Flutter validates response consistency but does not become the source of truth.

#### Fixed During Verification

- Fixed MOB-10 widget-test viewport handling for lower screen actions.
- Replaced ambiguous `scrollUntilVisible` behavior with a direct drag against the uniquely keyed MOB-10 transaction-details list.
- Avoided multi-scrollable test ambiguity that previously produced `Bad state: Too many elements`.
- Preserved production screen behavior; the correction was test-only.
- Updated the Wallet router regression from a MOB-10 placeholder assertion to the real implemented screen.
- Added a deterministic transaction-details loader override to the router tests.

#### Verified

- MOB-10 provider tests: 8 / 8 passed.
- MOB-10 screen widget tests: 7 / 7 passed.
- Focused MOB-10 provider + screen + Wallet-router regression: 20 / 20 passed.
- Complete Flutter regression suite: 298 / 298 passed.
- `flutter analyze`: No issues found.
- `git diff --check`: No whitespace errors.
- No known automated regression remains after MOB-10 implementation.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

Latest verification:

~~~text
flutter test test\wallet_transaction_details_provider_test.dart
00:02 +8: All tests passed!

flutter test test\wallet_transaction_details_screen_test.dart
00:03 +7: All tests passed!

flutter test `
  test\wallet_transaction_details_provider_test.dart `
  test\wallet_transaction_details_screen_test.dart `
  test\app_router_wallet_test.dart
00:12 +20: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 7.4s)

flutter test
01:15 +298: All tests passed!

git diff --check
# No whitespace errors were reported.
~~~

---

### Documentation and Regression Checkpoint - MOB-09 / MOB-10 - 2026-08-16

#### Changed

- Synchronized `03_PROJECT_STATUS.md` through the MOB-09 / MOB-10 implementation checkpoint.
- Synchronized `04_SCREEN_TRACKER.md` to mark MOB-09 and MOB-10 implemented and `API Pending`.
- Synchronized `05_API_CONTRACTS.md` with:
  - MOB-09 filtered cursor-paginated transaction history.
  - MOB-09 filter-options boundary.
  - Shared transaction status fields.
  - MOB-10 Transaction Details response contract.
  - Object-level transaction authorization.
  - Shared Wallet / Rentals transaction identity.
- Updated `06_CHANGELOG.md` with the MOB-09 and MOB-10 implementation milestones.
- Preserved all older changelog entries as point-in-time historical records.
- Preserved historical test totals and historical Next Screen statements inside earlier milestones.
- Recorded MOB-08 source-control checkpoint as complete:
  - `bf8e3ab feat(wallet): implement MOB-08 unified wallet`
- Recorded Jam3ete implementation as 13 / 13 (100%).
- Recorded Rentals implementation as 9 / 9 (100%).
- Recorded Mobile implementation as 30 / 39 (76.9%).
- Recorded total Core implementation as 30 / 46 (65.2%).
- Recorded Shared / Account implementation through MOB-10.
- Recorded MOB-11 Payment Details as the next active mobile screen.

#### Current Wallet Status

Implemented:

- MOB-08 Unified Wallet.
- MOB-09 All Transactions.
- MOB-10 Transaction Details.

Pending in the current Wallet / Payments group:

- MOB-11 Payment Details.
- MOB-16 Manage Mock Payment Card.

Current approved Wallet routes:

```text
MOB-08  /wallet
MOB-09  /wallet/transactions
MOB-10  /wallet/transactions/:transactionId
MOB-11  /wallet/payments/:paymentId
MOB-16  /wallet/card
```

MOB-11 and MOB-16 remain pending screens and must not be treated as implemented merely because their routes are registered.

#### Verified

- MOB-09 provider tests: 7 / 7 passed.
- MOB-09 screen tests: 5 / 5 passed.
- MOB-10 provider tests: 8 / 8 passed.
- MOB-10 screen tests: 7 / 7 passed.
- Focused MOB-10 provider + screen + real Wallet-router regression: 20 / 20 passed.
- Complete Flutter regression suite: 298 / 298 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Current technical blocker: None.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

#### Source Control

- MOB-09 and MOB-10 implementation files are ready for the combined documentation/source-control checkpoint.
- The combined MOB-09 / MOB-10 Git commit remains pending until:
  - Updated documentation is copied into the project.
  - Final full quality gate is rerun if documentation changes affect the working tree.
  - Final Git status / staged diff is reviewed.

#### Next Development Checkpoint

**MOB-11 Payment Details**

MOB-11 must consume the shared backend-authoritative `paymentId` already preserved by:

- RNT-07 Latest Payments.
- MOB-08 Recent Activity where applicable.
- MOB-09 All Transactions where applicable.

MOB-11 must be reviewed as a separate shared Payment Details screen before its final response contract or detailed payment behavior is implemented.

MOB-11 must continue to preserve:

- Simulated/training-only payment data.
- Backend-authoritative payment identity.
- Backend-authoritative payment status.
- Backend-authoritative amount and timestamps.
- Existing RNT-07 payment number/reference rules.
- Existing transaction linkage where a related `transactionId` exists.
- No partial payment.
- No overpayment.
- No payment splitting.
- No penalties.
- No late fees.
- No real banking integration.
- No real card credential storage.
- No fabricated PDF receipt or financial-proof behavior unless separately approved.
---

### MOB-11 Payment Details - 2026-08-17

#### Added

- Implemented MOB-11 Payment Details at `/wallet/payments/:paymentId`.
- Replaced the previous Payment Details placeholder with the real `WalletPaymentDetailsScreen`.
- Added `wallet_payment_details_models.dart`.
- Added `wallet_payment_details_provider.dart`.
- Added `wallet_payment_details_screen.dart`.
- Added dedicated payment-detail domain models for:
  - Payment source module.
  - Payment source identity and display information.
  - Rental covered-period context.
  - Jam3ete cycle/share context.
  - Payment lifecycle status.
  - Payment timeline events.
  - Payment detail response.
  - Typed Payment Details failures.
- Added a replaceable backend-ready payment-details loader by `paymentId`.
- Added strict requested-ID / returned-ID consistency validation.
- Added JOD-only currency validation for the current training scope.
- Added supported simulated payment statuses:
  - `SCHEDULED`
  - `DUE`
  - `PROCESSING`
  - `PAID`
  - `FAILED`
  - `RETRYING`
  - `OVERDUE`
- Added Payment Number as the backend-authoritative user-facing payment reference.
- Preserved `paymentId` as the internal route/object identity.
- Added payment amount presentation.
- Added payment status presentation.
- Added Due Date.
- Added Rental covered-period presentation.
- Added Jam3ete cycle/share presentation.
- Added source-module and source-display presentation.
- Added backend-authoritative source-open permission handling.
- Added optional `paidAt`.
- Added optional related `transactionId`.
- Added navigation from MOB-11 to the implemented MOB-10 Transaction Details screen when a related transaction exists.
- Added navigation from MOB-11 to the related Rentals or Jam3ete source only when backend-authoritative source permission allows it.
- Added Payment ID copy support.
- Added payment lifecycle timeline presentation.
- Added loading state.
- Added authentication-required state.
- Added forbidden state.
- Added not-found state.
- Added network failure state.
- Added temporary-unavailable state.
- Added server failure state.
- Added inconsistent-response state.
- Added unknown failure state.
- Added explicit Retry only for retryable read failures.
- Added protected-data hiding for authentication, authorization, and not-found failures.
- Added the training notice:
  - `No real money was processed. This payment record is for training only.`
- Added dedicated MOB-11 provider tests.
- Added dedicated MOB-11 screen tests.
- Added MOB-10 / MOB-11 integration tests.

#### Changed

- MOB-11 is now the implemented shared payment-detail destination for both Rentals and Wallet flows.
- RNT-07 payment records now have a real shared Payment Details destination.
- MOB-09 payment-backed transaction rows now have a real Payment Details destination.
- MOB-10 related-payment navigation now opens the real MOB-11 screen.
- MOB-11 related-transaction navigation opens MOB-10.
- Hardened the temporary MOB-10 mock loader so RNT-07 transaction identities remain resolvable during mock-only development.
- Kept MOB-11 read-only.
- Disabled automatic Riverpod retry so payment-detail retry remains explicit and user-triggered.
- Kept Payment Number distinct from internal `paymentId`.
- Kept the payment timeline backend-authoritative for the final API design.
- Allowed the current temporary Flutter mock to synthesize deterministic timeline values only as training fixture data.
- Preserved the existing shared DARRA application shell instead of introducing a Payment-specific shell.

#### API Contract Alignment

- Finalized the MOB-11 read boundary:
  - `GET /api/payments/:paymentId`
- Confirmed the backend identifies the current user from JWT authentication.
- Confirmed knowing a valid `paymentId` does not grant object access.
- Confirmed the returned `paymentId` must match the requested path identifier.
- Confirmed the backend remains authoritative for:
  - Payment ownership.
  - Payment identity.
  - Payment Number.
  - Source module.
  - Source object identity.
  - Source-open permission.
  - Amount.
  - Currency.
  - Payment status.
  - Due date.
  - Rental covered period.
  - Jam3ete cycle/share coverage.
  - Optional `paidAt`.
  - Optional related `transactionId`.
  - Payment timeline events and timestamps.
- Confirmed MOB-11 does not introduce a payment mutation.
- Confirmed MOB-11 does not introduce a PDF receipt endpoint.
- Real NestJS / Dio integration remains pending.

#### Business and Training Rules Preserved

- MOB-11 is training-only.
- No real money is processed.
- No `PAY NOW` action is introduced.
- No client-side payment retry mutation is introduced.
- No partial payment is supported.
- No overpayment is supported.
- No payment splitting is supported.
- No interest is supported.
- No penalties are supported.
- No late fees are supported.
- No real bank integration is supported.
- No real card number, CVV/CVC, PIN, or bank-account credential is collected or displayed.
- No financial-proof PDF receipt is produced.
- Flutter validates response consistency but does not become the authoritative payment lifecycle engine.

#### Verified

- MOB-11 provider tests: 9 / 9 passed.
- MOB-11 screen widget tests: 10 / 10 passed.
- MOB-11 Payment / Transaction integration tests: 2 / 2 passed.
- MOB-11 focused Wallet regression: 41 / 41 passed.
- MOB-11 remained green in the later complete 340-test Flutter regression checkpoint.
- `flutter analyze`: No issues found.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

---

### MOB-12 Notifications - 2026-08-17

#### Added

- Implemented MOB-12 Notifications at `/notifications`.
- Replaced the previous Alerts placeholder route with the real `NotificationsScreen`.
- Added `notification_models.dart`.
- Added `notification_unread_count_provider.dart`.
- Added `notifications_provider.dart`.
- Added `notifications_screen.dart`.
- Added dedicated notification domain models for:
  - Notification modules.
  - Notification types.
  - Notification filters.
  - Typed notification targets.
  - Notification records.
  - Cursor-page results.
  - Read-one result.
  - Read-all result.
  - Typed Notifications failures.
- Added supported notification modules:
  - `JAM3ETE`
  - `RENTALS`
  - `WALLET`
  - `SYSTEM`
- Added visible MOB-12 filters:
  - All
  - Jam3ete
  - Rentals
  - Wallet
- Added a shared unread-count provider used by:
  - MOB-12.
  - Shared application header badge.
  - Shared bottom-navigation badge.
- Added initial unread-count synchronization from the Home summary.
- Added backend-ready authoritative unread-count synchronization from Notifications responses.
- Added dynamic date grouping:
  - Today.
  - Yesterday.
  - Formatted calendar date.
- Added read / unread presentation.
- Added unread indicators.
- Added pull-to-refresh.
- Added cursor-ready pagination.
- Added the fixed initial page size of 20.
- Added explicit `LOAD MORE`.
- Added preservation of already loaded rows when pagination fails.
- Added `Mark all read`.
- Added Mark One Read when an unread notification is opened.
- Added optimistic read-state updates.
- Added rollback when a read mutation fails.
- Added backend-authoritative successful `readAt`.
- Added backend-authoritative successful global `unreadCount`.
- Added serialized read mutations to avoid refresh/filter/pagination races.
- Added the exact Mark All success feedback:
  - `All notifications marked as read.`
- Added the approved empty state:
  - `You have no notifications.`
- Added loading placeholders.
- Added authentication-required state.
- Added forbidden state.
- Added network failure handling.
- Added temporary-unavailable handling.
- Added server failure handling.
- Added inconsistent-response handling.
- Added unknown failure handling.
- Added typed notification target navigation.
- Added unavailable-target handling:
  - `This notification target is no longer available.`
- Added target mappings for:
  - Jam3ete Details.
  - Jam3ete Invitations.
  - Jam3ete Join Request.
  - Rental Details.
  - Rental Verification Request.
  - Rental Tenant Review.
  - Rental Termination Review.
  - MOB-11 Payment Details.
  - MOB-10 Transaction Details.
- Added dedicated MOB-12 provider tests.
- Added dedicated MOB-12 screen tests.
- Added a real `/notifications` app-router test.

#### Changed

- Renamed the user-facing shared navigation destination from `Alerts` to `Notifications`.
- Preserved `AppRoutes.alerts` only as a temporary internal compatibility alias to `AppRoutes.notifications`.
- Kept Notifications as shared-shell branch index 2.
- Updated Main Module Selection navigation regression expectations from `Alerts` to `Notifications`.
- Reused `DarraAppShell`; no Notifications-specific application shell was introduced.
- Reused the shared bottom navigation.
- Replaced all designer `Jam'iya` wording with the approved `Jam3ete` terminology.
- Removed the designer's direct `Accept` action from notification rows.
- Preserved the rule that a notification opens the owning business workflow instead of performing the business decision directly.
- Removed designer-only confetti behavior.
- Kept notification targets typed instead of accepting arbitrary Flutter route strings from the backend.
- Kept target availability backend-authoritative.
- Kept destination authorization independent from notification authorization.
- Disabled Riverpod automatic retry so Notifications retry behavior remains explicit and user-controlled.

#### API Contract Alignment

- Finalized the MOB-12 read boundary:
  - `GET /api/notifications`
- Finalized Mark One Read:
  - `PATCH /api/notifications/:notificationId/read`
- Finalized Mark All Read:
  - `PATCH /api/notifications/read-all`
- Confirmed MOB-12 uses:
  - Optional module filtering.
  - `limit=20`.
  - Opaque cursor pagination.
  - Newest-first ordering.
  - Global backend-authoritative unread count.
- Confirmed read-one and read-all success responses return authoritative:
  - `readAt`
  - `unreadCount`
- Confirmed Mark All Read is user-scoped, not filter-scoped.
- Confirmed typed target metadata is returned instead of a raw Flutter route.
- Confirmed target availability remains backend-authoritative.
- Confirmed the target destination must independently authorize access.
- Confirmed a notification does not replace the target business workflow.
- Confirmed authentication / authorization failures must not expose protected notification content.
- Real NestJS / Dio integration remains pending.

#### Business, Privacy, and Navigation Rules Preserved

- Notifications are authenticated-user data.
- Knowing a notification ID does not grant access.
- Knowing a target object ID does not grant access to the target object.
- Notification read state is distinct from the target business lifecycle state.
- An Association Invitation notification does not accept the invitation.
- A Rental Termination notification does not approve or reject termination.
- A Payment notification does not create or settle a payment.
- A Transaction notification does not mutate transaction status.
- Notification records and referenced financial data remain simulated training data.
- No SMS, email, push-service, or external notification provider is introduced by MOB-12.
- No direct financial action is introduced.
- No designer confetti is introduced.

#### Fixed During Verification

- Corrected the Notifications screen-test helper to match the Riverpod override syntax supported by the project version.
- Replaced the old `List<Override>` test-helper pattern that caused static-analysis failure.
- Updated `DarraBottomNavigation` from `Alerts` to `Notifications`.
- Updated the older Main Module Selection regression test from `Alerts` to `Notifications`.
- Confirmed the old user-facing Alerts placeholder no longer appears in the real router.
- Preserved `AppRoutes.alerts` only as a compatibility alias.

#### Verified

- MOB-12 provider tests: 11 / 11 passed.
- MOB-12 screen widget tests: 9 / 9 passed.
- MOB-12 real router test: 1 / 1 passed.
- MOB-12 focused provider + screen + protected-data + router verification: 27 / 27 passed.
- Main Module Selection navigation regression: 2 / 2 passed.
- Complete Flutter regression suite: 346 / 346 passed.
- `flutter analyze`: No issues found.
- Verified complete static-analysis result:
  - `No issues found! (ran in 16.6s)`
- Verified complete Flutter test result:
  - `01:24 +346: All tests passed!`
- `git diff --check`: No whitespace errors.
- Windows LF-to-CRLF warnings for `app_routes.dart` and `darra_bottom_navigation.dart` are informational only.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

---

### Documentation and Regression Checkpoint - MOB-11 / MOB-12 - 2026-08-17

#### Changed

- Synchronized `03_PROJECT_STATUS.md` through the MOB-11 / MOB-12 implementation checkpoint.
- Synchronized `04_SCREEN_TRACKER.md` to mark MOB-11 and MOB-12 implemented and `API Pending`.
- Synchronized `05_API_CONTRACTS.md` with:
  - MOB-11 Payment Details.
  - Shared Wallet / Rentals payment identity.
  - Payment Number vs internal `paymentId`.
  - MOB-11 status, coverage, source, related-transaction, and timeline rules.
  - MOB-12 notification list.
  - MOB-12 cursor pagination.
  - Global unread-count semantics.
  - Mark One Read.
  - Mark All Read.
  - Typed notification targets.
  - Notification / target authorization separation.
- Updated `06_CHANGELOG.md` with the MOB-11 and MOB-12 implementation milestones.
- Preserved all older changelog entries as point-in-time historical records.
- Preserved historical progress percentages, historical test totals, and historical Next Screen statements.
- Recorded the previous MOB-09 / MOB-10 source-control checkpoint as complete:
  - `6fe5bf9 feat(wallet): implement MOB-09 and MOB-10`
- Recorded Jam3ete implementation as 13 / 13 (100%).
- Recorded Rentals implementation as 9 / 9 (100%).
- Recorded Shared / Account implementation as 10 / 17 screens.
- Recorded Mobile implementation as 32 / 39 (82.1%).
- Recorded total Core implementation as 32 / 46 (69.6%).
- Recorded MOB-13 Favorites as the next active mobile screen.

#### Current Shared / Account Status

Implemented:

- MOB-08 Unified Wallet.
- MOB-09 All Transactions.
- MOB-10 Transaction Details.
- MOB-11 Payment Details.
- MOB-12 Notifications.

Pending:

- MOB-13 Favorites.
- MOB-14 Profile.
- MOB-15 Edit Profile.
- MOB-16 Manage Mock Payment Card.
- MOB-17 Settings.
- MOB-04 Forgot Password.
- MOB-05 Reset Password.

Current approved shared routes include:

```text
MOB-08  /wallet
MOB-09  /wallet/transactions
MOB-10  /wallet/transactions/:transactionId
MOB-11  /wallet/payments/:paymentId
MOB-12  /notifications
MOB-16  /wallet/card
```

`AppRoutes.alerts` remains a temporary compatibility alias to `/notifications` only.

The approved user-facing navigation label is `Notifications`.

#### Verified

- MOB-11 provider tests: 9 / 9 passed.
- MOB-11 screen tests: 10 / 10 passed.
- MOB-11 Payment / Transaction integration tests: 2 / 2 passed.
- MOB-11 focused Wallet regression: 41 / 41 passed.
- MOB-12 provider tests: 11 / 11 passed.
- MOB-12 screen tests: 9 / 9 passed.
- MOB-12 real router test: 1 / 1 passed.
- MOB-12 protected-data hardening tests: 6 / 6 passed.
- MOB-12 focused verification including protected-data hardening: 27 / 27 passed.
- Main Module Selection navigation regression: 2 / 2 passed.
- Complete Flutter regression suite: 346 / 346 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; only informational Windows line-ending warnings.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

#### Source Control

- MOB-11 and MOB-12 implementation files are currently part of the same pending source-control checkpoint.
- Documentation synchronization for `03_PROJECT_STATUS.md`, `04_SCREEN_TRACKER.md`, `05_API_CONTRACTS.md`, and `06_CHANGELOG.md` is being completed before staging.
- Final staged-diff review and focused Git commit remain pending.
- Protected-data hardening is complete. The checkpoint remains pending only final documentation copy/review, working-tree review, staging verification, and commit.

#### Protected-Data Hardening - Verified

- Audited the current MOB-12 Notifications provider against the approved protected-data contract.
- Hardened initial load, refresh/filter reload, pagination, Mark One Read, and Mark All Read so `401 Unauthorized` / `403 Forbidden` do not preserve protected notification rows or the shared unread badge.
- Protected authentication / authorization failures now clear the shared unread count to `0` and move Notifications into a blocking protected state.
- Transient network / availability failures may still preserve already loaded safe in-memory presentation with Retry feedback.
- Hardened unread-notification target navigation so a failed `markRead` caused by authentication / authorization failure cannot continue to the target route.
- Added `notifications_protected_data_test.dart` with 6 dedicated protected-data tests.
- Verified protected-data hardening tests: 6 / 6 passed.
- Verified complete MOB-12 focused provider + screen + protected-data + router suite: 27 / 27 passed.
- Verified complete Flutter regression suite after hardening: 346 / 346 passed.
- Verified complete `flutter analyze`: No issues found (`11.5s`).
- `git diff --check` reported no whitespace errors; Windows LF-to-CRLF warnings remain informational only.

#### Next Development Checkpoint

**MOB-13 Favorites**

MOB-13 must preserve:

- The existing shared DARRA shell.
- English-only UI.
- Existing Jam3ete, Rentals, Wallet, and Notifications navigation.
- Backend-authoritative object-level permissions.
- Training-only simulated-data boundaries.
- No invention of backend APIs, mutations, or unsupported business behavior before the MOB-13 product/design review.

---

### Scope Decision - MOB-13 Favorites Removed - 2026-08-17

#### Removed

- Removed MOB-13 Favorites from the approved DARRA training core scope.
- Removed the need for a Favorites route, Favorites provider/store, Favorite/Save buttons, Favorites persistence, and Favorites backend API.
- Removed Favorites from the Profile action list.

#### Reason

- No approved Jam3ete workflow creates or consumes favorite/bookmark state.
- No approved Rentals workflow creates or consumes favorite/bookmark state.
- No approved Wallet, Notifications, Profile, or account workflow depends on favorites.
- Implementing Favorites would require inventing cross-module business behavior solely to justify a screen.
- The training project should remain complete without unnecessary feature inflation.

#### Scope Change

- Previous Mobile scope: 39 screens.
- Current approved Mobile scope: 38 screens.
- Administration scope remains: 7 screens.
- Previous total Core scope: 46 screens.
- Current approved total Core scope: 45 screens.
- Historical 39 / 46 references remain preserved as point-in-time history.

#### Governance

- DEC-032 records the formal scope change.
- MOB-13 remains traceable in the Screen Tracker as `Removed from Scope` and is excluded from current totals.
- Reintroducing Favorites requires a new approved business requirement and a new Decision Log entry.

---

### MOB-14 Profile - 2026-08-17

#### Added

- Implemented MOB-14 Profile at `/profile`.
- Added `profile_models.dart`.
- Added `profile_provider.dart`.
- Added `profile_screen.dart`.
- Added MOB-14 focused provider tests.
- Added MOB-14 screen widget tests.
- Added real-router Profile regression test.
- Added `AppRoutes.profileEdit` as `/profile/edit`.
- Added `AppRoutes.profileSettings` as `/profile/settings`.
- Replaced the `/profile` shell placeholder with the real `ProfileScreen`.
- Registered MOB-15 Edit Profile as the `/profile/edit` placeholder destination.
- Registered MOB-17 Settings as the `/profile/settings` placeholder destination.
- Preserved MOB-16 Manage Mock Payment Card at `/wallet/card`.

#### Product and Design Decisions

- MOB-14 is the authenticated user's Account Hub.
- Reused the shared `DarraAppShell`; no duplicate designer header or bottom navigation was introduced.
- Profile is a root bottom-navigation destination and therefore has no back button.
- Replaced the designer's external profile image with safe initials derived from the full name.
- Did not add profile-photo upload or external-image behavior.
- Replaced designer `Jam'iya` wording with approved `Jam3ete`.
- Preserved Full Name and Username.
- Preserved Jam3ete count.
- Preserved Rental Contracts count.
- Preserved Wallet balance.
- Wallet summary opens MOB-08 Unified Wallet.
- Jam3ete and Contracts counts remain informational.
- Added permission-driven actions:
  - Edit Profile -> MOB-15 `/profile/edit`
  - Manage Mock Payment Card -> MOB-16 `/wallet/card`
  - Settings -> MOB-17 `/profile/settings`
- Removed Favorites in line with DEC-032.
- Removed Support Center because no approved support-center workflow exists.
- Added explicit Log Out confirmation.
- Current training logout returns to `/login`.
- Did not claim real JWT/access-token/refresh-token cleanup because the Auth/session layer is not implemented yet.
- Preserved training-only framing.

#### Profile Model and Provider Boundary

- Added backend-ready authenticated-user Profile projection.
- Current mock profile contains:
  - `userId`
  - `fullName`
  - `username`
  - `jam3eteCount`
  - `rentalContractsCount`
  - `walletBalance`
  - `currencyCode`
  - `canEditProfile`
  - `canManageMockCard`
  - `canOpenSettings`
- Flutter derives safe initials from `fullName`.
- Profile response validation rejects:
  - Empty user ID.
  - Empty full name.
  - Empty username.
  - Username whitespace.
  - Negative Jam3ete count.
  - Negative Rental Contracts count.
  - Non-finite wallet balance.
  - Currency other than `JOD` in the current training scope.
- Profile summary values are supplied by the Profile provider/backend boundary and are not calculated by aggregating unrelated Jam3ete, Rentals, and Wallet providers.
- Riverpod automatic retry remains disabled.
- Pull-to-refresh reloads the Profile projection.
- Authentication / authorization failures hide protected Profile content.
- Retryable read failures expose explicit retry behavior.

#### Backend-Ready Contract

- Approved MOB-14 read endpoint:
  - `GET /api/users/me/profile`
- The backend identifies the user from the authenticated session.
- Flutter does not send a target user ID to select another profile.
- Backend remains authoritative for identity, summary values, currency, and action permissions.
- No Profile update endpoint is approved yet; MOB-15 will finalize update fields and mutation contract.
- No profile-photo endpoint is approved.
- No Favorites API is approved.

#### Fixed During Verification

- Flutter tests detected that `ListTile` action rows were wrapped by a colored `DecoratedBox`, which could hide Material ink/background effects.
- Replaced the Profile action-list surface with its own `Material` + rounded shape and clipping.
- Preserved the approved visual appearance while restoring correct Material behavior.

#### Verified

- MOB-14 focused provider + screen + real-router tests: 13 / 13 passed.
- Complete Flutter regression suite: 359 / 359 passed.
- `flutter analyze`: No issues found.
- Verified complete static-analysis result:
  - `No issues found! (ran in 11.5s)`
- `git diff --check`: No whitespace errors.
- Windows LF-to-CRLF warning for `mobile_app/lib/core/router/app_routes.dart` is informational only.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

#### Progress

- Jam3ete implemented screens: 13 / 13 (100%).
- Rentals implemented screens: 9 / 9 (100%).
- Shared / Account approved screens: 16.
- Shared / Account implemented screens: 11 / 16 (68.8%).
- Mobile approved screens: 38.
- Mobile implemented screens: 33 / 38 (86.8%).
- Administration approved screens: 7.
- Total Core approved screens: 45.
- Total Core implemented screens: 33 / 45 (73.3%).

#### Source Control

- Previous combined shared checkpoint is committed:
  - `4e25d8d feat(mobile): implement MOB-11 and MOB-12`
- MOB-14 implementation and MOB-13 scope-removal documentation form the current pending focused checkpoint.
- The checkpoint must not be committed until the final documentation diff, staged diff, and working-tree scope are reviewed.

#### Next Development Checkpoint

**MOB-15 Edit Profile**

MOB-15 must preserve:

- `/profile/edit` as the approved route.
- MOB-14 as the Profile Account Hub.
- Backend-authoritative authenticated-user identity.
- English-only UI.
- Training-only account data.
- Safe field validation.
- Clear editable versus read-only account fields.
- Unsaved-change protection where applicable.
- No unsupported profile-photo, government-ID, OTP, SMS, email-verification, real-card, or real-payment behavior.
- Final profile-update API method and fields must be approved during the MOB-15 product/design review before implementation.

---

### MOB-15 Edit Profile - 2026-08-17

#### Added

- Implemented MOB-15 Edit Profile at `/profile/edit`.
- Replaced the previous Edit Profile placeholder with the real implementation.
- Added a dedicated backend-ready edit-profile state / mutation abstraction.
- Added duplicate-save prevention while an update is in progress.
- Added validation and normalization at the Flutter boundary.
- Added retryable update-failure handling.
- Added authentication-required handling.
- Added permission-denied handling.
- Added inconsistent-response protection.
- Added unsaved-change protection where applicable.
- Added safe return to MOB-14 Profile after a successful authoritative update.
- Added dedicated MOB-15 automated coverage.

#### Changed

- MOB-15 reuses the authenticated Profile account context rather than introducing a second account identity model.
- Backend authority is preserved for authenticated identity, editable-field permission, validation, uniqueness rules where applicable, persistence, and final returned state.
- Flutter does not mutate unrelated Jam3ete, Rentals, Wallet, or Notifications state to fabricate authoritative Profile changes.
- Unsupported profile-photo upload remains outside the approved first version.
- Favorites remains removed from scope under DEC-032.
- Support Center remains excluded because no approved workflow exists.
- Government-identity, OTP, SMS, email-verification, real-card, banking, and unrelated account-metadata behavior were not introduced.

#### API Contract Alignment

- MOB-15 is implemented and verified in Flutter.
- The exact transport-level mutation contract is intentionally **not frozen in this changelog**.
- The final HTTP method, REST path, request DTO field names, validation limits, stable backend error-code names, and exact success response shape must remain synchronized with `05_API_CONTRACTS.md`, the committed MOB-15 source, and the future NestJS DTO/service implementation.
- Flutter does not submit a target user ID to edit another user's Profile.
- Backend authorization and validation remain mandatory even when Flutter disables an action or blocks duplicate submission.
- Real NestJS / Dio integration remains pending.

#### Verified

- MOB-15 focused automated tests: 19 / 19 passed.
- Complete Flutter regression suite at the MOB-15 checkpoint: 377 / 377 passed.
- `flutter analyze`: No issues found.
- `git diff --check`: No whitespace errors.
- No known automated regression remained after the MOB-15 checkpoint.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

#### Source Control

- MOB-15 implementation was committed as:
  - `e988525 feat(profile): implement MOB-15 edit profile`

---

### MOB-16 Manage Mock Payment Card - 2026-08-17

#### Added

- Implemented MOB-16 Manage Mock Payment Card at `/wallet/card`.
- Replaced the previous Mock Payment Card placeholder with the real implementation.
- Added the dedicated mock-payment-card domain/provider/screen boundary used by the current Flutter implementation.
- Added support for zero or one active synthetic mock-card profile per authenticated training account.
- Added Create behavior when no current mock card exists.
- Added View behavior when a current mock card exists.
- Added Remove behavior for the current mock card.
- Added loading, empty, creating, removing, retryable failure, protected authentication/authorization, conflict, and inconsistent-response states.
- Added source-aware navigation between Wallet / Profile and MOB-16.
- Added dedicated MOB-16 automated coverage.

#### Changed

- MOB-16 is explicitly a synthetic training-card profile, not a real payment-card vault or payment gateway.
- The approved first version supports Create, View, and Remove only.
- Editing or replacing an existing mock card is not approved.
- Cardholder display identity remains tied to the authenticated Profile context.
- Flutter does not request or store a real PAN, CVV/CVC, PIN, IBAN, bank-account credentials, gateway credentials, or processor secrets.
- Creating or removing the mock card does not change Unified Wallet balance, totals, payments, or transaction ledger entries.
- Removing the mock card does not erase historical payments, transactions, Jam3ete records, Rental records, or audit history.
- Conflict recovery reloads authoritative state rather than guessing the final card state.
- All mock-card data remains synthetic training data.

#### API Contract Alignment

Approved current-user boundaries:

```http
GET /api/users/me/mock-payment-card
POST /api/users/me/mock-payment-card
DELETE /api/users/me/mock-payment-card
```

- The backend identifies the account from the authenticated session.
- Flutter does not submit a target user ID.
- A user with no active mock card is a valid account state.
- Create must recheck the authoritative existing-card state.
- Remove must recheck the authoritative current-card state.
- Already-existing and stale/already-removed conflicts require authoritative reload rather than client-side guessing.
- No `PATCH` or `PUT` mock-card endpoint is approved for the first version.
- Exact DTO fields, response JSON shape, validation table, and stable backend error-code names are not frozen here unless confirmed from source-level implementation evidence.
- Real NestJS / Dio integration remains pending.

#### Verified

- MOB-16 focused automated tests: 33 / 33 passed.
- Complete Flutter regression suite at the MOB-16 checkpoint: 398 / 398 passed.
- `flutter analyze`: No issues found.
- `git diff --check`: No whitespace errors.
- Working tree was clean after the focused MOB-16 commit.
- No known automated regression remained after the MOB-16 checkpoint.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

#### Source Control

- MOB-16 implementation was committed as:
  - `d18f396 feat(wallet): implement MOB-16 mock payment card`

#### Next Development Checkpoint

**MOB-17 Settings**

MOB-17 must preserve the existing Profile child-route structure, English-only first-version UI, reuse of MOB-06 Terms and Conditions, backend-authoritative account preferences, and centralized future Auth/session cleanup.

---

### MOB-17 Settings - 2026-08-17

#### Added

- Implemented MOB-17 Settings at `/profile/settings`.
- Replaced the previous Settings placeholder with the real `SettingsScreen`.
- Added `settings_models.dart`.
- Added `settings_provider.dart`.
- Added `settings_screen.dart`.
- Added the reusable `darra_logout_button.dart`.
- Reused the shared logout component from MOB-14 Profile and MOB-17 Settings.
- Added the approved In-app Notifications preference.
- Added backend-ready permission state controlling whether the preference can be changed.
- Added permission-disabled presentation.
- Added optimistic preference presentation with authoritative success replacement and rollback on failure.
- Added duplicate / in-flight preference-update prevention.
- Added Language display as `English`.
- Added Terms and Conditions navigation to the existing MOB-06 screen using Settings read-only context.
- Added logout confirmation, cancellation, and current training navigation back to `/login`.
- Added loading, authentication-required, retryable load failure, explicit retry, update failure, rollback, and inconsistent-response handling.
- Added dedicated Settings provider and screen tests.
- Updated the Profile router regression to verify the real Settings route.

#### Changed

- `/profile/settings` now resolves to `SettingsScreen` instead of the former placeholder.
- The approved first-version Settings surface remains intentionally small:
  - In-app Notifications.
  - English language display.
  - Terms and Conditions.
  - Log Out.
- MOB-17 does not add Change Password, Email Alerts, a separate Push Notifications setting, an Arabic toggle, multi-language switching, 2FA, or a duplicate legal-content backend.
- Terms and Conditions continues to reuse MOB-06.
- The Profile-specific logout implementation was extracted into reusable `DarraLogoutButton`.
- Secure logout/token cleanup remains outside individual UI widgets.

#### API Contract Alignment

Approved backend-ready boundaries:

```http
GET /api/users/me/settings
PATCH /api/users/me/settings
```

- The authenticated backend session identifies the account.
- The approved first-version mutation changes only the In-app Notifications preference.
- Language remains English-only and is not part of the approved first-version mutation.
- Email Alerts, separate Push Notifications categories, SMS settings, password/authentication settings, and legal-content state are not implied by this PATCH boundary.
- Backend permission must be rechecked at mutation time.
- A successful mutation returns authoritative persisted Settings state.
- A failed optimistic update restores the prior authoritative client value.
- No Settings-specific `Idempotency-Key` contract is approved.
- Exact DTO property names, full JSON envelope, and stable HTTP/error-code table must remain synchronized with `05_API_CONTRACTS.md`, the staged Settings source, and the future NestJS DTO/service implementation.
- Real NestJS / Dio integration remains pending.

#### Logout Architecture

- MOB-17 reuses the same confirmation behavior as MOB-14.
- Current training behavior returns to `/login` after explicit confirmation.
- This navigation does not claim final secure logout.
- Access-token / refresh-token invalidation, rotation/revocation, secure-storage cleanup, and centralized session-state invalidation remain responsibilities of the future Authentication/session layer.
- Secure token cleanup must not be implemented as ad-hoc Profile or Settings widget logic.

#### Navigation and Cross-Screen Integration

- MOB-14 Profile opens MOB-17 through `/profile/settings`.
- MOB-17 Terms and Conditions opens MOB-06 in Settings read-only context using `source=settings` and `section=terms`.
- Settings back navigation returns to Profile context.
- Logout Cancel keeps the user on Settings.
- Confirmed Logout returns to Login.
- The real route no longer displays the previous Settings placeholder and does not fall through to Page Not Found.

#### Fixed During Verification

- Fixed two Settings widget-test helper calls that omitted the required positional `WidgetTester` argument.
- Fixed the logout confirmation widget test where two `FilledButton` widgets shared the `Log Out` text.
- Scoped the confirm-logout finder to the `AlertDialog`.
- Preserved production Settings behavior; these corrections were test-only.
- Reviewed the Profile logout extraction and confirmed that the removed private logout-widget behavior was preserved by `DarraLogoutButton`.

#### Verified

- Targeted Settings provider + Settings screen + Profile router tests: 18 / 18 passed.
- Complete Flutter regression suite after MOB-17: 415 / 415 passed.
- `flutter analyze`: No issues found.
- Verified full static-analysis result:
  - `No issues found! (ran in 4.9s)`
- `git diff --check`: No whitespace errors before staging.
- `git diff --cached --check`: No whitespace errors for the currently staged MOB-17 code/test checkpoint.
- Profile -> Settings real-route integration is verified.
- Terms read-only Settings-context navigation is verified.
- Notification preference success, permission-disabled, rollback, authentication, and retry states are verified.
- Logout Cancel and confirmed Logout navigation are verified.
- No known automated regression remains in the current full Flutter suite.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

#### Source Control

MOB-17 implementation code and tests are currently staged and intentionally remain uncommitted while the four project documentation files are synchronized and reviewed.

Current staged implementation scope includes:

- `mobile_app/lib/core/router/app_router.dart`
- `mobile_app/lib/features/profile/domain/models/settings_models.dart`
- `mobile_app/lib/features/profile/presentation/providers/settings_provider.dart`
- `mobile_app/lib/features/profile/presentation/screens/profile_screen.dart`
- `mobile_app/lib/features/profile/presentation/screens/settings_screen.dart`
- `mobile_app/lib/features/profile/presentation/widgets/darra_logout_button.dart`
- `mobile_app/test/app_router_profile_test.dart`
- `mobile_app/test/settings_provider_test.dart`
- `mobile_app/test/settings_screen_test.dart`

The final MOB-17 commit must not be created until documentation synchronization and final staged-diff review are complete.

---

### Documentation and Regression Checkpoint - MOB-15 / MOB-16 / MOB-17 - 2026-08-17

#### Changed

- Synchronized `03_PROJECT_STATUS.md` with the implemented MOB-15, MOB-16, and MOB-17 checkpoints.
- Synchronized `04_SCREEN_TRACKER.md` with MOB-15, MOB-16, and MOB-17 implemented and `API Pending`.
- Synchronized `05_API_CONTRACTS.md` with:
  - MOB-15 implementation status and explicit transport-contract pending state.
  - MOB-16 approved Mock Payment Card GET / POST / DELETE endpoint family and product rules.
  - MOB-17 approved Settings GET / PATCH endpoint boundary and first-version preference rules.
  - Centralized Auth/session logout boundary.
- Updated `06_CHANGELOG.md` with the MOB-15, MOB-16, MOB-17, and current documentation/regression milestones.
- Preserved all older changelog milestones as point-in-time historical records.
- Preserved historical screen counts, progress percentages, test totals, pending lists, and historical Next Screen statements inside older milestones.
- Preserved MOB-13 Favorites as formally removed from the approved core scope.
- Preserved Jam3ete implementation as 13 / 13 (100%).
- Preserved Rentals implementation as 9 / 9 (100%).
- Recorded Shared / Account implementation as 14 / 16 (87.5%).
- Recorded Mobile implementation as 36 / 38 (94.7%).
- Recorded Total Core implementation as 36 / 45 (80.0%).
- Recorded MOB-04 Forgot Password and MOB-05 Reset Password as the only remaining approved mobile screens.

#### Current Shared / Account Status

Implemented:

- MOB-01 Splash Screen.
- MOB-02 Login.
- MOB-03 Create Account.
- MOB-06 Terms and Conditions.
- MOB-07 Main Module Selection.
- MOB-08 Unified Wallet.
- MOB-09 All Transactions.
- MOB-10 Transaction Details.
- MOB-11 Payment Details.
- MOB-12 Notifications.
- MOB-14 Profile.
- MOB-15 Edit Profile.
- MOB-16 Manage Mock Payment Card.
- MOB-17 Settings.

Removed from approved scope:

- MOB-13 Favorites.

Remaining approved mobile screens:

- MOB-04 Forgot Password.
- MOB-05 Reset Password.

#### Current Approved Shared Routes

```text
MOB-08  /wallet
MOB-09  /wallet/transactions
MOB-10  /wallet/transactions/:transactionId
MOB-11  /wallet/payments/:paymentId
MOB-12  /notifications
MOB-14  /profile
MOB-15  /profile/edit
MOB-16  /wallet/card
MOB-17  /profile/settings
```

#### Current Backend-Ready Account Boundaries

```text
MOB-14 Profile
GET /api/users/me/profile

MOB-15 Edit Profile
Transport method / path / DTO: pending source-level synchronization

MOB-16 Manage Mock Payment Card
GET /api/users/me/mock-payment-card
POST /api/users/me/mock-payment-card
DELETE /api/users/me/mock-payment-card

MOB-17 Settings
GET /api/users/me/settings
PATCH /api/users/me/settings
```

Authentication, access-token / refresh-token lifecycle, secure logout, password recovery, and final session management remain governed by the future Authentication implementation.

#### Verified

- MOB-15 focused tests: 19 / 19 passed.
- MOB-15 full regression checkpoint: 377 / 377 passed.
- MOB-15 source-control checkpoint:
  - `e988525 feat(profile): implement MOB-15 edit profile`
- MOB-16 focused tests: 33 / 33 passed.
- MOB-16 full regression checkpoint: 398 / 398 passed.
- MOB-16 source-control checkpoint:
  - `d18f396 feat(wallet): implement MOB-16 mock payment card`
- MOB-17 targeted Settings provider + screen + Profile router tests: 18 / 18 passed.
- Current complete Flutter regression suite: 415 / 415 passed.
- Current `flutter analyze`: No issues found (`4.9s`).
- Final pre-commit `git diff --cached --check`: No whitespace errors for the MOB-17 implementation/documentation checkpoint.
- Current technical blocker: None.
- Real NestJS / Dio integration remains pending.
- Final release APK / physical Android runtime verification remains pending.

#### Source Control

- MOB-15 is committed.
- MOB-16 is committed.
- MOB-17 implementation, tests, and synchronized documentation are maintained together as one focused source-control checkpoint.
- Final pre-commit verification included documentation diff review, staged-scope review, and a clean `git diff --cached --check` result.
- No destructive Git cleanup should be performed during this checkpoint.

#### Next Development Checkpoint

After the MOB-17 documentation/source-control checkpoint is completed, the remaining approved mobile implementation sequence is:

1. MOB-04 Forgot Password.
2. MOB-05 Reset Password.

Password recovery must remain training/simulated in the current mobile phase until the Authentication backend is implemented.

The mobile client must not invent real OTP, SMS, email-verification, government-identity recovery, or secure-token reset behavior before the approved Authentication contract is finalized.

Real NestJS / Dio integration remains pending.

---

### MOB-04 Forgot Password - 2026-08-17

#### Added

- Implemented MOB-04 Forgot Password at `/forgot-password`.
- Replaced the previous Forgot Password placeholder with the real Flutter screen.
- Added privacy-safe identifier validation and a replaceable training recovery executor/provider boundary.
- Added an opaque synthetic `PasswordRecoveryContext` for transition to MOB-05.
- Added loading, validation, duplicate-submit prevention, retryable failure handling, and router coverage.
- Added dedicated provider and screen tests.

#### Changed

- Removed the prototype implication that DARRA sends real reset instructions.
- Removed the prototype `Check your inbox!` success state.
- Changed the primary action to `Continue`.
- Unknown-account behavior does not expose whether an account is registered.
- No real OTP, SMS, email, government-identity, or external-verification workflow was introduced.

#### Verified

- Flutter static analysis: No issues found.
- Complete Flutter regression after MOB-04: 427 / 427 passed.
- `git diff --cached --check`: clean before commit.
- Working tree clean after commit.

#### Source Control

- `d023211 feat(auth): implement MOB-04 forgot password`

---

### MOB-05 Reset Password - 2026-08-17

#### Added

- Implemented MOB-05 Reset Password at `/reset-password`.
- Replaced the previous Reset Password placeholder with the real Flutter screen.
- Added new-password and confirmation fields with show/hide controls.
- Added live training password-requirement feedback.
- Added missing/expired recovery-context blocking.
- Added weak-password and mismatch validation.
- Added loading, duplicate-submit protection, retryable failure handling, retry action, and recovery-context cleanup.
- Added dedicated provider and screen tests.
- Extended authentication-router regression coverage to MOB-05.

#### Changed

- Removed the prototype `END-TO-END ENCRYPTED` claim because the current training client cannot substantiate that guarantee.
- Removed wording implying protection of real financial data.
- Direct `/reset-password` entry without valid recovery context no longer exposes the reset form.
- Successful training reset clears the recovery context and returns to Login.
- The current Flutter training password feedback is not frozen as the future NestJS password-policy contract.
- Flutter does not claim real password persistence, old-password invalidation, or token/session revocation before the Authentication backend exists.

#### Verified

- MOB-04 + MOB-05 targeted recovery suite: 27 / 27 passed.
- Complete Flutter regression after MOB-05: 442 / 442 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: clean.
- `git diff --cached --check`: clean before commit.
- Staged MOB-05 scope contained exactly 7 expected files.
- Working tree clean after commit.

#### Source Control

- `284149d feat(auth): implement MOB-05 reset password`

---

### Flutter Mobile Screen Scope Completion - 2026-08-17

#### Completed

- Jam3ete mobile implementation: 13 / 13 (100%).
- Rentals mobile implementation: 9 / 9 (100%).
- Shared / Account mobile implementation: 16 / 16 (100%).
- Approved Flutter mobile implementation: 38 / 38 (100%).
- MOB-13 Favorites remains formally removed from approved scope.
- Total approved core implementation: 38 / 45 (84.4%).
- The remaining 7 approved core screens are the Administration Portal scope, not missing Flutter mobile screens.

#### Final Mobile Verification

- Final complete Flutter regression: 442 / 442 passed.
- Flutter static analysis: No issues found.
- MOB-04 commit: `d023211 feat(auth): implement MOB-04 forgot password`.
- MOB-05 commit: `284149d feat(auth): implement MOB-05 reset password`.
- Working tree after MOB-05 commit: clean.
- No approved Flutter mobile implementation screen remains pending.

#### Pending

- Final documentation synchronization.
- Android release APK build and artifact verification.
- Android emulator / physical-device runtime QA.
- Real NestJS APIs and Dio repositories.
- Approved 7-screen Administration Portal implementation.