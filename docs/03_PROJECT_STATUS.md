# DARRA Project Status

- Last Updated: 2026-08-09 13:51 +03:00
- Project Location: D:\Development\Projects\darra
- Current Branch: main
- Overall Status: ASC-01 through ASC-12 implemented; ASC-13 remains
- Current Mobile Tests: 90 / 90 passed
- Current Jam3ete Progress: 12 / 13 screens implemented

---

## 1. Current Phase

Group 2 - Jam3ete Core Experience

The Jam3ete module is in its final mobile implementation stage.

Implemented:

- ASC-01 through ASC-12

Remaining:

- ASC-13 Association Invitations

The current priority is to close the ASC-11 and ASC-12 documentation and source-control checkpoint, then review and implement ASC-13.

---

## 2. Current Objective

Complete the documentation baseline for:

- ASC-11 Join Requests
- ASC-12 Invite Members

Then:

1. Review the Git diff.
2. Create the combined ASC-11 / ASC-12 focused Git commit.
3. Review and approve ASC-13 Association Invitations.
4. Implement ASC-13.
5. Run the complete Jam3ete regression suite.
6. Perform one final Android Emulator verification for the complete Jam3ete module.

---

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

ASC-09 commit:

`09974f7 feat: complete ASC-09 members and shares management`

ASC-10 commit:

`a1f2295 feat: complete ASC-10 receiving schedule management`

ASC-11 and ASC-12 implementation changes are currently pending their final documentation update and combined focused commit.

Do not use destructive Git cleanup commands such as:

`git clean -fd`

The working tree must be reviewed before each commit.

---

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

### Remaining Jam3ete Screen

- ASC-13 Association Invitations

### Progress

- Implemented Jam3ete screens: 12 / 13
- Jam3ete implementation progress: 92.3%
- Implemented mobile screens: 17 / 39
- Mobile implementation progress: 43.6%
- Implemented core screens: 17 / 46
- Overall core implementation progress: 37.0%

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

---

## 7. Jam3ete Workflow Status

Current implemented flow:

~~~text
Main Module Selection
    ↓
Jam3ete Home
    ├── Public Jam3ete
    ├── Join by Code
    ├── Create Jam3ete
    └── Existing Jam3ete
            ↓
      Jam3ete Details
            ↓
      Jam3ete Management
            ├── Members & Shares
            ├── Receiving Schedule
            ├── Join Requests
            ├── Invite Members
            └── Jam3ete Details
~~~

Remaining member-side invitation flow:

~~~text
Invitation Received
    ↓
ASC-13 Association Invitations
    ↓
Review Invitation
    ├── Accept
    └── Decline
~~~

---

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

### Invitations Management

- `GET /api/associations/{associationId}/management/invitations`
- `POST /api/associations/{associationId}/management/invitations`
- `PATCH /api/association-invitations/{invitationId}/cancel`

Invitation creation must not reserve shares.

Acceptance must revalidate capacity before creating membership.

Member-side invitation acceptance and decline contracts will be finalized during ASC-13.

---

## 15. Quality Verification

Latest verified date:

2026-08-09

Current results:

- Flutter static analysis: No issues found.
- ASC-10 Receiving Schedule tests: 11 passed.
- ASC-11 Join Requests tests: 9 / 9 passed.
- ASC-12 Invite Members tests: 9 / 9 passed.
- Complete Flutter regression suite: 90 / 90 passed.

Latest command:

~~~text
flutter test
00:30 +90: All tests passed!
~~~

ASC-12 focused verification:

~~~text
flutter test ".\test\invite_members_screen_test.dart"
00:05 +9: All tests passed!
~~~

The current implemented mobile code has no known failing automated test.

---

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
      │
      │ REST / JSON
      ▼
NestJS Backend
      │
      ▼
Prisma ORM
      │
      ▼
PostgreSQL

Next.js Administration Portal
      │
      └──── REST / JSON ────> NestJS Backend
~~~

Client applications never communicate directly with PostgreSQL.

---

## 17. Current Blockers

No active technical blocker.

ASC-11 and ASC-12 automated testing is complete.

The remaining work is:

- Documentation.
- Git checkpoint.
- ASC-13 review and implementation.
- Final Jam3ete runtime verification.

Android Emulator runtime verification is intentionally deferred until the complete Jam3ete group is implemented, to avoid unnecessary development-machine load.

iOS compilation and simulator testing require macOS with Xcode and are not part of the current Windows development environment.

---

## 18. Next Screen

### ASC-13 - Association Invitations

Primary user:

Invited Jam3ete user.

Purpose:

Allow the invited user to review private Jam3ete invitations and accept or decline them.

Before implementation, the following must be approved:

- Screen route.
- Invitation list structure.
- Pending / Accepted / Declined / Cancelled status handling.
- Jam3ete summary shown to the invited user.
- Requested shares.
- Accept confirmation.
- Decline confirmation.
- Capacity conflict behavior.
- Acceptance-time share revalidation.
- Membership creation.
- Receiving-turn behavior after acceptance.
- Navigation after successful acceptance.
- Empty state.
- Loading state.
- Permission state.
- Error state.
- Backend API contracts.
- Cross-screen synchronization.

Important rule:

Accepting an invitation must not silently create or assign receiving turns.

After successful acceptance, the new member owns the accepted shares but receiving turns remain unassigned until they are configured through the Jam3ete management schedule.

---

## 19. Current Documentation Work

The following project-control files are being updated to the ASC-12 checkpoint:

- `03_PROJECT_STATUS.md`
- `04_SCREEN_TRACKER.md`
- `05_API_CONTRACTS.md`
- `02_DECISION_LOG.md`
- `06_CHANGELOG.md`

Screen Tracker status:

- Updated through ASC-12.
- ASC-13 remains Not Started.
- Complete regression count updated to 90 / 90.

Project Status:

- This file represents the current ASC-12 checkpoint.

After all documentation is synchronized:

1. Review `git status`.
2. Review `git diff`.
3. Create the ASC-11 / ASC-12 focused commit.
4. Confirm the committed checkpoint.
5. Begin ASC-13 review.

---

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

ASC-11 Join Requests + ASC-12 Invite Members

### Verified Date

2026-08-09

### Status

Implementation Completed and Automated Tests Passed

### Verification

- ASC-11 implementation complete.
- ASC-12 implementation complete.
- ASC-11 tests: 9 / 9 passed.
- ASC-12 tests: 9 / 9 passed.
- ASC-11 + ASC-12 focused tests: 18 / 18 passed.
- Full Flutter regression suite: 90 / 90 passed.
- Flutter analysis: No current implementation issue reported.
- ASC-11 route integrated.
- ASC-12 route integrated.
- Cross-screen mock state synchronization implemented.
- Share capacity behavior verified.
- Invitation cancellation behavior verified.
- Invitation sending does not reserve shares.
- Join approval creates membership without automatically assigning receiving turns.

The next implementation milestone is ASC-13 Association Invitations.

---

## 22. Current Screen Checkpoint

- Current Completed Screen: ASC-12 Invite Members
- Next Screen: ASC-13 Association Invitations
- Jam3ete Implemented Screens: 12 / 13
- Jam3ete Implementation: 92.3%
- Mobile Implemented Screens: 17 / 39
- Mobile Implementation: 43.6%
- Total Core Implemented Screens: 17 / 46
- Total Core Implementation: 37.0%
- Full Flutter Tests: 90 / 90 passed
- Current Backend Connection: Mock / API Pending
- Android Emulator Final Jam3ete Verification: Pending
- Current Technical Blocker: None