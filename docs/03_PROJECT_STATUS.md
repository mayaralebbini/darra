# DARRA Project Status

- Last Updated: 2026-08-10 14:41 +03:00
- Project Location: D:\Development\Projects\darra
- Current Branch: main
- Overall Status: Jam3ete mobile implementation complete; DARRA mobile branding foundation implemented; Rentals preparation ready
- Current Mobile Tests: 101 / 101 passed
- Flutter Analysis: No issues found
- Current Jam3ete Progress: 13 / 13 screens implemented (100%)
- Jam3ete Runtime QA: Pending final APK / physical Android device verification
- Current Backend Connection: Mock / API Pending

---

## 1. Current Phase

Mobile Branding Foundation Finalization / Rentals Preparation

The approved Jam3ete mobile screen implementation is complete.

Implemented:

- ASC-01 through ASC-13
- DARRA Android launcher icon
- DARRA Android native splash screen
- Animated Flutter splash experience for MOB-01
- Updated splash regression test
- Complete Flutter regression verification

Current checkpoint:

- Jam3ete screen implementation: 13 / 13
- Jam3ete implementation progress: 100%
- Mobile implemented screens: 18 / 39
- Overall core implemented screens: 18 / 46
- Full Flutter regression suite: 101 / 101 passed
- Flutter static analysis: No issues found
- Android launcher icon generation: Complete
- Android native splash generation: Complete
- Animated MOB-01 implementation: Complete
- APK / physical-device visual verification: Pending

Jam3ete runtime QA is intentionally deferred until an APK is installed on a physical Android device.

This deferred runtime verification does not block development of the Rentals module.

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

Real NestJS API integration is not part of the current Flutter UI implementation checkpoint.

## 2. Current Objective

Finalize the DARRA mobile branding source-control checkpoint, then begin the Rentals mobile module without reopening completed Jam3ete scope unless a defect is discovered.

Approved sequence:

1. Finalize DARRA branding documentation.
2. Review the final branding Git diff.
3. Create a focused branding Git commit.
4. Confirm the working tree is clean.
5. Begin the Rentals mobile screen group.
6. Continue running Flutter analysis and regression tests after shared-navigation, theme, router, or shell changes.
7. Build a release APK when runtime QA time is available.
8. Perform the final Jam3ete runtime test on a physical Android device.
9. Record and fix any runtime-only Jam3ete issue discovered during APK verification.

The final Jam3ete APK test remains required before the Jam3ete module receives final runtime QA approval.

## 3. Project Governance

### Approved Product Decisions

- Official project name: DARRA.
- User-facing Associations module name: Jam3ete.
- Application UI language for the first version: English only.
- Project type: Training / educational full-stack application.
- All users, associations, rentals, wallets, payments, cards, balances, and transactions are synthetic or simulated.
- No real payment processing is included.
- No real banking integration is included.
- No real card credentials are stored.
- No CVV/CVC or PIN collection is permitted.
- Mobile and Administration clients communicate only with the NestJS REST API.
- NestJS is the authoritative business layer.
- Prisma communicates with PostgreSQL.
- Flutter and Next.js never communicate directly with PostgreSQL.

### Approved Technology Stack

Mobile:

- Flutter
- Dart
- Riverpod
- go_router
- Dio
- flutter_secure_storage

Backend:

- Node.js
- NestJS
- TypeScript
- REST API

Database:

- PostgreSQL
- Prisma ORM
- Prisma Migrate

Administration Portal:

- Next.js
- React
- TypeScript
- Tailwind CSS
- shadcn/ui

---

## 4. Flutter Foundation

Flutter project:

`D:\Development\Projects\darra\mobile_app`

Dart package:

`darra_app`

Android application ID:

`com.darra.darra_app`

Implemented foundation:

- Shared DARRA theme.
- Shared application shell.
- Riverpod state management.
- go_router navigation.
- Dio dependency prepared for NestJS integration.
- flutter_secure_storage prepared for JWT storage.
- Official DARRA branding assets integrated.
- English-only mobile UI.
- Backend-ready feature separation.
- Mock provider architecture for development.
- Screen-specific widget tests.
- Full Flutter regression testing.

Flutter static analysis is currently clean.

---

## 5. Source Control Status

Git repository:

`D:\Development\Projects\darra`

Branch:

`main`

Verified completed commits include:

- ASC-08 Jam3ete Management
- ASC-09 Members & Shares
- ASC-10 Receiving Schedule
- ASC-11 Join Requests
- ASC-12 Invite Members

ASC-09 commit:

`09974f7 feat: complete ASC-09 members and shares management`

ASC-10 commit:

`a1f2295 feat: complete ASC-10 receiving schedule management`

ASC-11 / ASC-12 commit:

`17787d7 feat: complete ASC-11 and ASC-12 association management`

ASC-13 implementation and documentation are committed in:

`a1bee7e feat: complete ASC-13 association invitations`
Do not use destructive Git cleanup commands such as:

`git clean -fd`

The working tree must be reviewed before each commit.

## 6. Mobile Screen Progress

### Implemented Shared / Account Screens

- MOB-01 Splash Screen
- MOB-02 Login
- MOB-03 Create Account
- MOB-06 Terms and Conditions
- MOB-07 Main Module Selection

Temporarily deferred:

- MOB-04 Forgot Password
- MOB-05 Reset Password

### Implemented Jam3ete Screens

- ASC-01 Jam3ete Home
- ASC-02 Public Jam3ete
- ASC-03 Jam3ete Details
- ASC-04 Join by Code
- ASC-05 Create Jam3ete
- ASC-06 Review Jam3ete
- ASC-07 Jam3ete Created & Share
- ASC-08 Jam3ete Management
- ASC-09 Members & Shares
- ASC-10 Receiving Schedule
- ASC-11 Join Requests
- ASC-12 Invite Members
- ASC-13 Association Invitations

### Progress

- Implemented Jam3ete screens: 13 / 13
- Jam3ete implementation progress: 100%
- Implemented mobile screens: 18 / 39
- Mobile implementation progress: 46.2%
- Implemented core screens: 18 / 46
- Overall core implementation progress: 39.1%

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

The 100% Jam3ete value refers to implementation of the approved 13 Jam3ete mobile screens, not real-backend completion.

## 7. Jam3ete Workflow Status

Current implemented flow:

~~~text
Main Module Selection
    |
Jam3ete Home
    +-- Public Jam3ete
    +-- Join by Code
    +-- Create Jam3ete
    +-- Association Invitations
    +-- Existing Jam3ete
            |
      Jam3ete Details
            |
      Jam3ete Management
            +-- Members & Shares
            +-- Receiving Schedule
            +-- Join Requests
            +-- Invite Members
            +-- Jam3ete Details
~~~

Implemented member-side invitation flow:

~~~text
Invitation Received
    |
ASC-13 Association Invitations
    +-- Pending
    |     +-- View Details -> ASC-03
    |     +-- Accept
    |     |     +-- Revalidate invitation
    |     |     +-- Revalidate capacity
    |     |     +-- Create membership
    |     |     +-- Assign requested shares
    |     |     +-- No automatic receiving turn
    |     +-- Decline
    |
    +-- History
          +-- Accepted
          +-- Declined
          +-- Cancelled
          +-- Expired
~~~

ASC-12 sends and manages owner-side invitations.

ASC-13 handles the invited user's response.

ASC-10 remains responsible for receiving-turn assignment after a successful acceptance.

## 8. Implemented Jam3ete Management Capabilities

### ASC-08 - Jam3ete Management

Route:

`/associations/{associationId}/manage`

Implemented:

- Owner-management hub.
- Primary `canManage` authorization gate.
- Individual management-action permissions.
- Jam3ete lifecycle status.
- Total shares.
- Filled shares.
- Available shares.
- Active members.
- Pending join requests.
- Planned start date.
- Receiving day.
- Private access availability.
- Management insight.
- Navigation to ASC-09.
- Navigation to ASC-10.
- Navigation to ASC-11.
- Navigation to ASC-12.
- Reuse of ASC-03 for details.
- Loading state.
- Permission state.
- Retry state.
- Failure states.
- Lifecycle restrictions.

---

## 9. ASC-09 - Members & Shares

Route:

`/associations/{associationId}/manage/members`

Authorization:

`canManage && canManageMembers`

Implemented:

- Approved member directory.
- Owner and Member roles.
- One or multiple shares per member.
- Receiving-turn information.
- Contribution status.
- Share-capacity totals.
- Member sorting.
- Share adjustment.
- Owner minimum-share protection.
- Member removal.
- Owner removal protection.
- Capacity restoration after member removal.
- Navigation to ASC-10 with selected `memberId`.
- Navigation to ASC-12.
- Lifecycle-based read-only behavior.
- Loading state.
- Permission state.
- Retry behavior.
- Inconsistent-data handling.
- Error handling.

Important rule:

One share requires one receiving turn.

Pending join requests do not appear as approved members.

---

## 10. ASC-10 - Receiving Schedule

Route:

`/associations/{associationId}/manage/schedule`

Optional focus query:

`?memberId={memberId}`

Authorization:

`canManage && canManageSchedule`

Implemented:

- Complete receiving-turn timeline.
- One turn per share.
- Members owning multiple shares may receive multiple turns.
- Owner creation-time turn reservation.
- Owner reserved turn is protected.
- Assigned turns.
- Unassigned turns.
- Change assignment.
- Clear assignment.
- Partial schedule state.
- Complete schedule state.
- Schedule completeness validation.
- Duplicate assignment prevention.
- Member assignment limits.
- Selected-member focus.
- Dirty-state tracking.
- Partial schedule save.
- Unsaved changes protection.
- Lifecycle-based read-only behavior.
- Backend-ready optimistic version support.
- Loading state.
- Permission state.
- Error state.
- Retry state.

The Flutter application does not independently change the authoritative Jam3ete lifecycle.

---

## 11. ASC-11 - Join Requests

Route:

`/associations/{associationId}/manage/join-requests`

Authorization:

`canManage && canReviewJoinRequests`

Implemented:

- Pending join request list.
- Public Listing request source.
- Private Code request source.
- Requested share count.
- Available-share display.
- Approve action.
- Reject action.
- Confirmation dialogs.
- Capacity validation.
- Membership creation in simulated state after approval.
- Pending-request count synchronization.
- Member-store synchronization.
- Management-store synchronization.
- Optional Assign Turn action after approval.
- Navigation to ASC-10 using the approved member ID.
- Read-only lifecycle handling.
- Loading state.
- Empty state.
- Permission state.
- Conflict state.
- Temporary-unavailable state.
- Inconsistent-data state.
- Failure state.

Important approval rule:

Approval creates the member and assigns the requested number of shares.

Approval does not automatically assign receiving turns.

Receiving turns are assigned later through ASC-10.

Important rejection rule:

Rejecting a request does not change share capacity.

---

## 12. ASC-12 - Invite Members

Route:

`/associations/{associationId}/manage/invite`

Authorization:

`canManage && canInviteMembers`

Implemented:

- Invite by username.
- Requested-share selector.
- Username validation.
- Existing-member validation.
- Duplicate pending invitation validation.
- Available-share validation.
- Pending invitation history.
- Accepted invitation history.
- Declined invitation history.
- Cancelled invitation history.
- Pending invitation cancellation.
- Private Join Code display.
- Copy Private Join Code.
- Lightweight invitation-message preview.
- Lifecycle-based read-only behavior.
- Loading state.
- Empty state.
- Permission state.
- Validation states.
- Conflict handling.
- Failure handling.

Important invitation rule:

Sending an invitation does not reserve shares.

Available share capacity is revalidated when the invitation is accepted.

Cancelling a pending invitation does not change share capacity.

---

## 12A. ASC-13 - Association Invitations

Route:

`/associations/invitations`

Primary user:

Authenticated user who has received Jam3ete invitations.

Implemented:

- Pending and History views.
- Received invitation summary.
- Jam3ete display ID and name.
- Inviter information.
- Requested shares.
- Monthly contribution per share.
- Planned start date.
- Sent and expiration dates.
- Pending, Accepted, Declined, Cancelled, and Expired states.
- Accept confirmation.
- Decline confirmation.
- Duplicate-action prevention.
- Acceptance-time share-capacity validation.
- Membership creation in simulated state after successful acceptance.
- Filled-share and available-share synchronization after acceptance.
- No automatic receiving-turn assignment after acceptance.
- Decline without share-capacity modification.
- Already-member defensive state.
- Expired invitation handling.
- View Details navigation to ASC-03.
- Jam3ete Home invitation synchronization.
- ASC-03 relationship synchronization.
- Loading state.
- Empty state.
- Temporary-unavailable state.
- Capacity-conflict state.
- Processed / stale state handling.
- Error handling.

Approved member-side API contracts:

- `GET /api/users/me/association-invitations`
- `PATCH /api/association-invitations/{invitationId}/accept`
- `PATCH /api/association-invitations/{invitationId}/decline`

Important acceptance rule:

Accepting an invitation assigns the invitation's requested shares to the new membership only after authoritative capacity revalidation.

Receiving turns remain unassigned until the Jam3ete owner configures them through ASC-10.

ASC-13 focused tests: 11 / 11 passed.

## 13. Current Flutter Data Architecture

The current Jam3ete implementation uses temporary Riverpod providers and simulated backend-ready stores.

The mock architecture exists only to:

- Support UI development.
- Support navigation.
- Validate business flows.
- Test cross-screen consistency.
- Prepare API boundaries.

The backend remains authoritative for:

- Authentication.
- Authorization.
- Object-level access.
- Jam3ete lifecycle.
- Share capacity.
- Membership.
- Join requests.
- Invitations.
- Receiving turns.
- Contribution state.
- Owner restrictions.
- Concurrency validation.
- Final data persistence.

Mock stores must not be treated as the final production data source.

---

## 14. Planned Jam3ete Backend Endpoints

### Jam3ete Management

- `GET /api/associations/{associationId}/management`

### Members & Shares

- `GET /api/associations/{associationId}/management/members`
- `PATCH /api/associations/{associationId}/members/{memberId}/shares`
- `DELETE /api/associations/{associationId}/members/{memberId}`

### Receiving Schedule

- `GET /api/associations/{associationId}/management/schedule`
- `PUT /api/associations/{associationId}/management/schedule`

The schedule update must be atomic.

The backend must validate:

- One receiving turn per share.
- Owner reserved turn.
- Share ownership.
- Schedule completeness.
- Lifecycle eligibility.
- Optimistic version / stale updates.

### Join Requests

- `GET /api/associations/{associationId}/management/join-requests`
- `PATCH /api/association-join-requests/{requestId}/approve`
- `PATCH /api/association-join-requests/{requestId}/reject`

Approval must revalidate share capacity inside the backend transaction.

Expected capacity conflict:

`INSUFFICIENT_SHARE_CAPACITY`

### Owner-Side Invitations Management

- `GET /api/associations/{associationId}/management/invitations`
- `POST /api/associations/{associationId}/management/invitations`
- `PATCH /api/association-invitations/{invitationId}/cancel`

Invitation creation must not reserve shares.

### Member-Side Received Invitations

- `GET /api/users/me/association-invitations`
- `PATCH /api/association-invitations/{invitationId}/accept`
- `PATCH /api/association-invitations/{invitationId}/decline`

Acceptance must:

- Verify invitation ownership.
- Verify the latest invitation is still Pending.
- Verify expiration and lifecycle eligibility.
- Revalidate current share capacity.
- Create membership atomically.
- Assign the requested shares.
- Update authoritative filled and available shares.
- Mark the invitation Accepted.
- Leave receiving turns unassigned.

Decline must not change Jam3ete share capacity.

## 15. Quality Verification

Latest verified date:

2026-08-09

Current results:

- Flutter static analysis: No issues found.
- ASC-11 Join Requests tests: 9 / 9 passed.
- ASC-12 Invite Members tests: 9 / 9 passed.
- ASC-13 Association Invitations tests: 11 / 11 passed.
- ASC-01 focused regression tests after invitation synchronization update: 2 / 2 passed.
- Complete Flutter regression suite: 101 / 101 passed.

Latest commands:

~~~text
flutter test
00:39 +101: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 2.9s)
~~~

ASC-13 focused verification:

~~~text
flutter test ".\test\association_invitations_screen_test.dart"
00:06 +11: All tests passed!
~~~

The current implemented Flutter code has no known failing automated test.

Final release APK / physical Android device runtime verification for the complete Jam3ete module remains pending.

## 16. Backend Tools Status

Backend installation and verification have not started yet.

Pending foundation:

- Node.js
- npm
- NestJS CLI
- PostgreSQL
- pgAdmin
- Prisma
- Postman

Approved architecture:

~~~text
Flutter Mobile
      �
      � REST / JSON
      ?
NestJS Backend
      �
      ?
Prisma ORM
      �
      ?
PostgreSQL

Next.js Administration Portal
      �
      +---- REST / JSON ----> NestJS Backend
~~~

Client applications never communicate directly with PostgreSQL.

---

## 17. Current Blockers

No active technical blocker.
ASC-13 implementation, automated testing, documentation, and focused Git commit are complete.

The complete Flutter regression suite is green:

- Full Flutter tests: 101 / 101 passed.
- Flutter static analysis: No issues found.

The DARRA mobile branding foundation is now implemented:

- Android launcher icon generated from the official DARRA icon asset.
- Android native splash screen generated.
- MOB-01 upgraded from the temporary static splash to the animated Flutter splash experience.
- Splash regression testing updated and passed.

Final visual runtime QA for the launcher icon, native splash, animated splash, and complete Jam3ete module remains pending on a physical Android device using a release APK.

This runtime QA is intentionally deferred and does not block continued Flutter development.

The next active development phase is the Rentals mobile module.

Jam3ete remains closed for new implementation work unless a defect is discovered during regression testing or final APK runtime QA.

Real NestJS API integration remains pending and will be handled in the backend integration phase.

iOS compilation and simulator testing require macOS with Xcode and are not part of the current Windows development environment.
## 18. Next Development Phase

### Rentals Mobile Module

The approved Jam3ete mobile screen implementation is complete.

Current Jam3ete status:

- 13 / 13 approved screens implemented.
- Jam3ete screen implementation: 100%.
- Full Flutter regression suite: 101 / 101 passed.
- Flutter static analysis: No issues found.
- ASC-13 implementation and focused Git commit: Complete.
- Final release APK / physical Android device runtime QA: Pending.
- Real NestJS API integration: Pending.

The deferred Jam3ete runtime QA does not block continued Flutter development.

The next active development module is:

**Rentals**

Before implementing the first Rentals screen, the Rentals screen scope, business workflow, navigation, shared components, mock-data architecture, and backend-ready boundaries must be reviewed against the approved project documentation.

Jam3ete should not be reopened for new scope while Rentals development is in progress unless:

- A regression test fails.
- A shared application change introduces a Jam3ete defect.
- A defect is discovered during final APK / physical-device runtime QA.

Shared changes to the router, application shell, navigation, theme, or common widgets must continue to be followed by Flutter analysis and regression testing.
## 19. Current Documentation Checkpoint

The Jam3ete implementation documentation has been synchronized through ASC-13.

Current documented state:

- ASC-01 through ASC-13 are implemented.
- Jam3ete mobile screen implementation is 13 / 13 (100%).
- ASC-13 implementation and documentation are committed.
- Full Flutter regression suite is 101 / 101 passed.
- Flutter static analysis reports no issues.
- Jam3ete screens remain API Pending until real NestJS integration is completed.

The DARRA mobile branding foundation has now been added to the current source-control checkpoint:

- Android launcher icon generated from the official DARRA icon asset.
- Android native splash screen generated.
- MOB-01 upgraded to the animated Flutter splash experience.
- Splash widget test updated for the animated behavior.
- Branding changes passed Flutter analysis.
- Complete Flutter regression suite remains green at 101 / 101.

Final visual verification of the launcher icon, native splash, animated splash, and complete Jam3ete flow will be performed later using a release APK on a physical Android device.

This deferred runtime QA does not block Rentals development.

Current documentation objective:

1. Record the DARRA branding foundation changes.
2. Review the final Git diff.
3. Run `git diff --check`.
4. Create a focused branding Git commit.
5. Confirm the working tree is clean.
6. Begin the Rentals mobile module.
7. Perform the deferred Jam3ete APK / physical-device runtime QA when appropriate.

## 20. Working Rule

For every screen:

1. Review the approved product specification.
2. Review any supplied design.
3. Resolve business rules before implementation.
4. Resolve permission rules before implementation.
5. Approve navigation.
6. Approve backend/API boundaries.
7. Implement domain models.
8. Implement Riverpod providers.
9. Implement reusable widgets.
10. Implement the screen.
11. Implement loading, empty, success, validation, permission, conflict, and error states as applicable.
12. Connect routing.
13. Run Dart formatting.
14. Run static analysis.
15. Run screen-specific tests.
16. Run the complete Flutter regression suite.
17. Update project documentation.
18. Review Git diff.
19. Create a focused Git commit.
20. Confirm the working tree is clean.

Do not move unresolved business decisions into hidden client-side behavior.

Do not allow Flutter or Next.js to communicate directly with PostgreSQL.

NestJS remains the authoritative business layer when backend integration begins.

---

## 21. Latest Verified Milestone

### Milestone

ASC-13 Association Invitations + Complete Jam3ete Mobile Screen Implementation

### Verified Date

2026-08-09

### Status

Implementation Completed and Automated Tests Passed

### Verification

- ASC-13 implementation complete.
- ASC-13 tests: 11 / 11 passed.
- ASC-01 focused regression tests: 2 / 2 passed.
- Full Flutter regression suite: 101 / 101 passed.
- Flutter analysis: No issues found.
- ASC-13 route integrated.
- Pending and History invitation states implemented.
- Acceptance-time capacity validation implemented.
- Successful acceptance creates simulated membership and assigns the requested shares.
- Successful acceptance does not automatically assign receiving turns.
- Decline preserves Jam3ete share capacity.
- Expired and already-member states are handled defensively.
- Jam3ete Home invitation state is synchronized.
- ASC-03 relationship state is synchronized.
- Approved ASC-13 member-side API contracts are documented.
- Android Emulator final Jam3ete verification remains pending.
- NestJS backend implementation remains pending.

All 13 approved Jam3ete mobile screens are now implemented.

## 22. Current Screen Checkpoint

- Current Completed Implementation Screen: ASC-13 Association Invitations
- Next Jam3ete Screen: None
- Jam3ete Implemented Screens: 13 / 13
- Jam3ete Screen Implementation: 100%
- Mobile Implemented Screens: 18 / 39
- Mobile Implementation: 46.2%
- Total Core Implemented Screens: 18 / 46
- Total Core Implementation: 39.1%
- Full Flutter Tests: 101 / 101 passed
- Flutter Analysis: No issues found
- Current Backend Connection: Mock / API Pending
- Android Emulator Final Jam3ete Verification: Pending
- Current Technical Blocker: None
