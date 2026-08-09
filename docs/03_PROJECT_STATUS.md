# DARRA Project Status

- Last Updated: 2026-08-09 08:45 +03:00
- Project Location: D:\Development\Projects\darra
- Overall Status: ASC-10 Receiving Schedule implemented and tested

---

## 1. Current Phase

Jam3ete Management Workflow Implementation

---

## 2. Current Objective

Complete the documentation and focused Git commit for ASC-09 Members & Shares, then review and approve ASC-10 Receiving Schedule before implementation.

---

## 3. Completed

### Project Governance

- Approved the official project name: DARRA.
- Confirmed the approved technology stack.
- Confirmed that DARRA starts from a new codebase.
- Created and verified all six project control documents.
- Registered the mobile screen inventory.
- Approved and stored the official DARRA logo assets.
- Registered the official logo decision as DEC-011.
- Confirmed English-only application UI for the first version.
- Confirmed Jam3ete as the user-facing name for the Associations module.
- Confirmed that all payment, wallet, association, and rental data remain simulated for training purposes.

### Flutter Foundation

- Created the new Flutter project at:

  D:\Development\Projects\darra\mobile_app

- Dart package name:

  darra_app

- Android application ID:

  com.darra.darra_app

- Android is the initial Flutter runtime platform.
- Riverpod state management configured.
- go_router navigation configured.
- Dio installed for future NestJS REST integration.
- flutter_secure_storage installed for future JWT token storage.
- Shared DARRA theme configured.
- Shared application shell implemented.
- Official DARRA branding assets integrated.
- Flutter static analysis currently passes with no issues.

### Source Control

- Initialized Git from the DARRA project root.
- Created the root `.gitignore` file.
- Changed the official Git branch from `master` to `main`.
- Previous implemented screens were committed through ASC-08.
- ASC-09 changes are currently prepared for final documentation and a focused commit.

---

## 4. Current Screen Group

Group 2 - Jam3ete Core Experience

Completed screens:

- MOB-01 Splash Screen
- MOB-02 Login
- MOB-03 Create Account
- MOB-06 Terms and Conditions
- MOB-07 Main Module Selection
- ASC-01 Jam3ete Home
- ASC-02 Public Jam3ete
- ASC-03 Jam3ete Details
- ASC-04 Join by Code
- ASC-05 Create Jam3ete
- ASC-06 Review Jam3ete
- ASC-07 Jam3ete Created and Share
- ASC-08 Jam3ete Management
- ASC-09 Members & Shares

Next screen:

- ASC-10 Receiving Schedule

Deferred temporarily:

- MOB-04 Forgot Password
- MOB-05 Reset Password

---

## 5. Current Implementation Status

### Mobile Application

- Flutter application foundation completed.
- Shared DARRA application shell implemented.
- Authentication UI foundation implemented using simulated session data.
- Jam3ete creation workflow implemented from data entry through successful creation.
- Private and Public Jam3ete success states implemented.
- Join Code copying implemented through the device clipboard.
- Native sharing implemented through `share_plus`.
- Owner-only Jam3ete management hub implemented.
- Members are prevented from accessing owner-management actions.
- Management summary, permissions, insights, refresh, retry, and failure states implemented.
- ASC-09 Members & Shares implemented and connected to the management workflow.
- ASC-09 uses the technical route:

  `/associations/{associationId}/manage/members`

- ASC-08 and ASC-09 now use a shared authoritative mock catalog to prevent management-data divergence.
- Approved members are displayed in ASC-09.
- Pending membership requests remain separated for ASC-11.
- Member roles, shares, receiving turns, and contribution states are modeled.
- Members may own one or multiple shares.
- Each share requires exactly one receiving turn.
- Complete, partial, and unassigned receiving-turn states are represented.
- Members can be sorted by receiving turn, name, or share count.
- Unassigned members remain last when sorting by receiving turn.
- The owner can adjust member share counts while capacity permits.
- The owner must retain at least one share.
- Non-owner members can be removed after confirmation.
- The Jam3ete owner cannot be removed.
- Removing a member releases their shares back into available capacity.
- ASC-09 navigation to ASC-10 includes the selected `memberId`.
- ASC-09 navigation to ASC-12 Invite Members is connected.
- ASC-10, ASC-11, and ASC-12 remain pending implementation.
- Management actions become read-only for Active, Suspended, Cancelled, and Completed lifecycle states.
- Loading, retry, permission, unavailable, inconsistent-data, and unknown-error states are supported.
- Current application data and authentication remain simulated until backend integration.

### Screen Progress

- Completed mobile screens: 14 of 39.
- Mobile completion: 35.9%.
- Completed total screens: 14 of 46.
- Overall completion: 30.4%.

### Quality Verification

- `flutter analyze lib test`: No issues found.
- ASC-03 widget tests: 4 passed.
- ASC-08 widget tests: 7 passed.
- ASC-09 tests: 12 passed.
- Full Flutter test suite: 61 tests passed.
- ASC-09 verification covers loading, successful data display, member roles, shares, receiving turns, sorting, permissions, retry, share adjustment, member removal, owner protection, lifecycle read-only behavior, ASC-10 navigation, and ASC-12 navigation.

---

## 6. Current Work

ASC-09 Members & Shares is implemented and technically verified.

Completed during ASC-09:

- Backend-ready member and share domain models implemented.
- Shared ASC-08 / ASC-09 mock data catalog implemented.
- Members provider implemented.
- Member-management action provider implemented.
- Member share adjustment implemented.
- Member removal implemented.
- Owner protection implemented.
- Receiving-turn completeness rules represented.
- Member sorting implemented.
- Loading and error states implemented.
- Lifecycle read-only behavior implemented.
- Router integration completed.
- ASC-10 selected-member navigation prepared.
- ASC-12 invitation navigation prepared.
- ASC-09 test suite completed.
- Full Flutter regression suite completed successfully.
- Screen Tracker updated for ASC-09.

Current documentation work:

- Update project status.
- Record ASC-09 product and technical decisions.
- Update API contracts.
- Update the changelog.
- Review the final Git diff.
- Create the focused Git commit for ASC-09.
- Verify the working tree is clean after the commit.

---

## 7. Backend Tools Status

Backend installation and verification have not started yet.

Pending tools:

- Node.js
- npm
- NestJS CLI
- PostgreSQL
- pgAdmin
- Prisma
- Postman

The approved architecture remains:

- Flutter and Next.js communicate only with the NestJS REST API.
- NestJS is the authoritative business layer.
- Prisma communicates with PostgreSQL.
- Client applications never communicate directly with PostgreSQL.
- Mobile calculations, permissions, mock providers, and simulated actions are temporary development previews only.
- The backend remains authoritative for authentication and authorization.
- The backend remains authoritative for Jam3ete lifecycle status.
- The backend remains authoritative for management access and individual action permissions.
- The backend remains authoritative for total, filled, and available share capacity.
- The backend remains authoritative for approved members and pending membership requests.
- The backend remains authoritative for member roles.
- The backend remains authoritative for member share ownership.
- The backend remains authoritative for receiving-turn assignments.
- The backend remains authoritative for contribution status.
- The backend remains authoritative for owner minimum-share enforcement.
- The backend remains authoritative for owner-removal protection.
- The backend remains authoritative for lifecycle-based edit restrictions.

### ASC-09 Planned Backend Endpoints

- `GET /api/associations/{associationId}/management/members`
- `PATCH /api/associations/{associationId}/members/{memberId}/shares`
- `DELETE /api/associations/{associationId}/members/{memberId}`

Receiving-schedule mutations will be implemented as part of ASC-10 rather than ASC-09.

---

## 8. Current Blockers

No active technical blocker.

The current Flutter implementation is ready to continue using mock providers until the approved backend foundation is installed and verified.

The Android Emulator remains optional and is used only when runtime visual verification is required to reduce unnecessary laptop load.

iOS compilation and simulator testing require macOS with Xcode and therefore are not part of the current Windows development environment.

---

## 9. Next Step

Complete the remaining ASC-09 documentation updates and create the final focused Git commit.

After the commit is verified and the working tree is clean, review and approve:

- ASC-10 Receiving Schedule

ASC-10 review must define:

- Receiving-turn assignment behavior.
- One receiving turn per share.
- Multiple turns for members owning multiple shares.
- Partial schedule states.
- Complete schedule validation.
- Duplicate-turn prevention.
- Unassigned-turn handling.
- Owner permissions.
- Lifecycle-based edit restrictions.
- Conflict handling.
- Navigation from ASC-09 using `memberId`.
- Loading, success, validation, permission, and error states.
- Backend API requirements.

No ASC-10 implementation should begin before its design, business behavior, permissions, states, validations, and navigation are approved.

---

## 10. Working Rule

For every screen:

1. Review the supplied design.
2. Approve the final product behavior and navigation.
3. Resolve business rules and permission rules before implementation.
4. Implement backend-ready models, providers, screens, and reusable widgets.
5. Add loading, success, empty, validation, permission, and error states as applicable.
6. Use shared authoritative mock data when multiple screens represent the same business entity.
7. Run Dart formatting.
8. Run static analysis.
9. Run the screen-specific tests.
10. Run the complete mobile regression test suite.
11. Update the project documentation.
12. Review the Git diff.
13. Create a focused Git commit.
14. Confirm that the working tree is clean.

No client application may communicate directly with PostgreSQL.

NestJS remains the authoritative business layer once backend integration begins.

---

## 11. Latest Verified Milestone

- Milestone: ASC-09 Members & Shares
- Verified Date: 2026-08-09
- Status: Implementation Completed and Verified

Verified items:

- Owner-only Members & Shares screen implemented.
- Technical route connected to `/associations/{associationId}/manage/members`.
- ASC-09 connected from ASC-08 Jam3ete Management.
- `canManage` enforced as the primary Jam3ete management gate.
- `canManageMembers` enforced for member-management operations.
- Dedicated backend-ready member domain models implemented.
- Member-management permission models implemented.
- Shared ASC-08 / ASC-09 mock catalog implemented.
- Shared catalog prevents conflicting management totals between screens.
- Approved-member directory implemented.
- Pending join requests excluded from the approved-member directory.
- Owner and Member roles implemented.
- Member share counts implemented.
- Multiple shares per member supported.
- Receiving-turn lists implemented.
- One receiving turn per share represented as the scheduling rule.
- Complete receiving-turn assignment state implemented.
- Partial receiving-turn assignment state implemented.
- Unassigned receiving-turn state implemented.
- Contribution statuses implemented:
  - Not Started
  - Due
  - Paid
  - Overdue
  - Completed
- Sorting by receiving turn implemented.
- Sorting by member name implemented.
- Sorting by share count implemented.
- Unassigned members remain last in receiving-turn sorting.
- Share adjustment flow implemented.
- Share-capacity validation implemented.
- Owner minimum of one share enforced.
- Member removal flow implemented with confirmation.
- Owner removal prevented.
- Removed member shares return to available capacity.
- Member-management totals update after share changes.
- Member-management totals update after member removal.
- ASC-10 navigation prepared with the selected `memberId`.
- ASC-12 invitation navigation connected.
- Lifecycle-based read-only behavior implemented.
- Active Jam3ete management restrictions implemented.
- Suspended Jam3ete management restrictions represented.
- Cancelled Jam3ete management restrictions represented.
- Completed Jam3ete management restrictions represented.
- Initials implemented as avatar fallback.
- Fake online-presence indicators intentionally excluded.
- Loading state implemented.
- Permission-denied state implemented.
- Temporary-unavailable state implemented.
- Retry behavior implemented.
- Inconsistent-data handling implemented.
- Unknown-error handling implemented.
- Automatic Riverpod retries disabled where controlled retry behavior is required.
- Riverpod provider lifecycle issue discovered during testing and corrected.
- Members statistics layout issue discovered during testing and corrected.
- Member-list scrolling behavior verified through widget tests.
- `flutter analyze lib test`: No issues found.
- ASC-09 tests: 12 passed.
- Full Flutter test suite: 61 passed.

### Current ASC-09 Backend Readiness

Planned endpoints:

- `GET /api/associations/{associationId}/management/members`
- `PATCH /api/associations/{associationId}/members/{memberId}/shares`
- `DELETE /api/associations/{associationId}/members/{memberId}`

The Flutter implementation currently uses mock providers and simulated mutations while preserving backend-ready boundaries.

### Next Approved Activity

Complete ASC-09 documentation updates and create the focused ASC-09 Git commit.

After the ASC-09 commit is verified and the working tree is clean:

- Review ASC-10 Receiving Schedule.
- Approve its scheduling rules.
- Approve its validation rules.
- Approve its permissions.
- Approve its navigation.
- Approve its backend contract.
- Then begin ASC-10 implementation.

---

## 12. Current Screen Checkpoint

- Screen: ASC-10 Receiving Schedule
- Flutter UI: Implemented
- Design Status: Approved with documented adaptations
- Language: English only
- Route: `/associations/{associationId}/manage/schedule`
- Optional Focus Query: `?memberId={memberId}`
- Owner Access: `canManage && canManageSchedule`
- Receiving-Turn Timeline: Implemented
- Owner Reserved Turn: Protected and read-only
- Assigned / Unassigned Turns: Implemented
- Assign / Change / Clear: Implemented before activation
- Partial Schedule Save: Supported
- Version Conflict Protection: Prepared in provider contract
- Lifecycle Read-only: Active / Suspended / Cancelled / Completed
- Loading / Permission / Error / Retry States: Implemented
- Unsaved Changes Protection: Implemented
- ASC-09 Member Focus Integration: Implemented
- Provider: Temporary simulated backend-ready data
- Backend API: Contract approved; NestJS implementation pending
- ASC-10 Tests: 11 passed
- Full Flutter Tests: 72 passed
- flutter analyze: No issues found
- Next Screen: ASC-11 Join Requests Management
