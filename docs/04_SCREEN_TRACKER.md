# DARRA Screen Tracker

- Last Updated: 2026-08-04
- Total Mobile Screens: 39
- Total Administration Screens: 7
- Total Core Screens: 46
- Current Screen Group: Group 1 - Core Entry and Authentication UI

---

## Status Definitions

| Status | Meaning |
|---|---|
| Not Started | No implementation work has started. |
| Design Pending | Waiting for the approved UI design. |
| Design Approved | The design has been reviewed and approved. |
| UI In Progress | Screen implementation is currently in progress. |
| UI Implemented | UI and navigation are implemented using mock or temporary data. |
| API Pending | UI is ready, but the backend API is not connected. |
| API Connected | The screen is connected to the real backend API. |
| Testing | Success, validation, loading, permission, and error scenarios are being tested. |
| Completed | Design, UI, API, testing, documentation, and Git commit are complete. |
| Blocked | Work cannot continue until a listed issue is resolved. |

---

## Completion Rules

A screen is not considered completed until:

- Its design is approved.
- Its route and navigation work correctly.
- Required fields and validation are implemented.
- Loading, empty, error, unauthorized, and success states are handled where applicable.
- Duplicate submissions are prevented.
- The screen is prepared for or connected to the backend API.
- It has been tested on the Android Emulator or browser.
- Static analysis completes successfully.
- The tracker and project status files are updated.
- A Git commit is created.

---

# 1. Shared and Account Mobile Screens

| ID | Screen | Design | UI | Mock Data | API | Tested | Status |
|---|---|---|---|---|---|---|---|
| MOB-01 | Splash Screen | Pending | No | No | No | No | Not Started |
| MOB-02 | Login | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-03 | Create Account | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-04 | Forgot Password | Pending | No | No | No | No | Not Started |
| MOB-05 | Reset Password | Pending | No | No | No | No | Not Started |
| MOB-06 | Terms and Conditions | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-07 | Main Module Selection | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-08 | Unified Wallet | Pending | No | No | No | No | Not Started |
| MOB-09 | All Transactions | Pending | No | No | No | No | Not Started |
| MOB-10 | Transaction Details | Pending | No | No | No | No | Not Started |
| MOB-11 | Payment Details | Pending | No | No | No | No | Not Started |
| MOB-12 | Notifications | Pending | No | No | No | No | Not Started |
| MOB-13 | Favorites | Pending | No | No | No | No | Not Started |
| MOB-14 | Profile | Pending | No | No | No | No | Not Started |
| MOB-15 | Edit Profile | Pending | No | No | No | No | Not Started |
| MOB-16 | Manage Mock Payment Card | Pending | No | No | No | No | Not Started |
| MOB-17 | Settings | Pending | No | No | No | No | Not Started |

---

# 2. Associations Mobile Screens

| ID | Screen | Design | UI | Mock Data | API | Tested | Status |
|---|---|---|---|---|---|---|---|
| ASC-01 | Jam3ete Home | Approved | Yes | Temporary | Pending | Yes | API Pending |
| ASC-02 | Public Jam3ete | Approved | Yes | Temporary | Pending | Yes | API Pending |
| ASC-03 | Jam3ete Details | Approved | Yes | Temporary | Pending | Yes | API Pending |
| ASC-04 | Join by Code | Approved | Yes | Temporary | Pending | Yes | API Pending |
| ASC-05 | Create Jam3ete | Approved | Yes | Temporary Draft | Pending | Yes | API Pending |
| ASC-06 | Review Jam3ete | Approved | Yes | Riverpod Draft + Mock Executor | Pending | Yes | API Pending |
| ASC-07 | Jam3ete Created & Share | Approved | Yes | Mock Result + Native Share | Pending | Yes | API Pending |
| ASC-08 | Jam3ete Management | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| ASC-09 | Members and Shares | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| ASC-10 | Receiving Schedule | Approved | Yes | Temporary | Pending | Yes | API Pending |
| ASC-11 | Join Requests | Pending | No | No | No | No | Not Started |
| ASC-12 | Invite Members | Pending | No | No | No | No | Not Started |
| ASC-13 | Association Invitations | Pending | No | No | No | No | Not Started |

---

# 3. Rentals Mobile Screens

| ID | Screen | Design | UI | Mock Data | API | Tested | Status |
|---|---|---|---|---|---|---|---|
| RNT-01 | Rentals Home | Pending | No | No | No | No | Not Started |
| RNT-02 | Create / Edit Contract Profile | Pending | No | No | No | No | Not Started |
| RNT-03 | Review Contract | Pending | No | No | No | No | Not Started |
| RNT-04 | Contract Saved and Share | Pending | No | No | No | No | Not Started |
| RNT-05 | Tenant Verification Request | Pending | No | No | No | No | Not Started |
| RNT-06 | Tenant Contract Review | Pending | No | No | No | No | Not Started |
| RNT-07 | Contract Details | Pending | No | No | No | No | Not Started |
| RNT-08 | Request Contract Termination | Pending | No | No | No | No | Not Started |
| RNT-09 | Review Contract Termination | Pending | No | No | No | No | Not Started |

---

# 4. Administration Portal Screens

| ID | Screen | Design | UI | Mock Data | API | Tested | Status |
|---|---|---|---|---|---|---|---|
| ADM-01 | Admin Login | Pending | No | No | No | No | Not Started |
| ADM-02 | Admin Dashboard | Pending | No | No | No | No | Not Started |
| ADM-03 | Users Management | Pending | No | No | No | No | Not Started |
| ADM-04 | User Details | Pending | No | No | No | No | Not Started |
| ADM-05 | Associations Management | Pending | No | No | No | No | Not Started |
| ADM-06 | Association Details | Pending | No | No | No | No | Not Started |
| ADM-07 | Mock Transactions | Pending | No | No | No | No | Not Started |

---

# 5. Optional Scope

The following screens are not included in the approved core scope:

| ID | Screen | Status |
|---|---|---|
| OPT-ADM-01 | Rental Contracts Management | Not Approved |
| OPT-ADM-02 | Rental Contract Details | Not Approved |

They must not be implemented unless a new approved decision is added to the Decision Log.

---
# 6. Current Work Group

- Group Name: Group 2 - Jam3ete Core Experience
- Status: In Progress
- Start Date: 2026-08-05
- Latest Verified Date: 2026-08-06

## Completed Screens

- ASC-01 Jam3ete Home
- ASC-02 Public Jam3ete
- ASC-03 Jam3ete Details
- ASC-04 Join by Code
- ASC-05 Create Jam3ete
- ASC-06 Review Jam3ete
- ASC-07 Jam3ete Created and Share
- ASC-08 Jam3ete Management

## Completed Workflow

~~~text
Jam3ete Home
    ↓
Public Jam3ete / Join by Code / Create Jam3ete
    ↓
Create Jam3ete
    ↓
Review Jam3ete
    ↓
POST /api/associations
    ↓
Jam3ete Created and Share
    ↓
Jam3ete Management
    ├── Members & Shares
    ├── Receiving Schedule
    ├── Join Requests
    ├── Invite Members
    └── Jam3ete Details
~~~

## Implemented ASC-08 Behavior

- Provides the official owner-management hub for a Jam3ete.
- Uses the technical route `/associations/{associationId}/manage`.
- Restricts owner-management actions to the Jam3ete owner.
- Prevents approved members from seeing the Open Management action in ASC-03.
- Displays an informational membership state to approved members.
- Enforces `canManage` as the primary management-permission gate.
- Displays the backend-ready Jam3ete display ID, lifecycle status, filled shares, total shares, available shares, active members, planned start date, and receiving day.
- Provides navigation to Members & Shares, Receiving Schedule, Join Requests, and Invite Members.
- Uses the implemented ASC-09 Members & Shares route and temporary placeholder routes for ASC-10 through ASC-12    until those screens are implemented.
- Displays a pending-request badge only when the returned count is greater than zero.
- Supports Private Jam3ete invitation availability rules.
- Supports Public Jam3ete sharing without a Private Join Code.
- Displays one prioritized management insight returned by the data source.
- Reuses ASC-03 for View Jam3ete Details.
- Supports pull-to-refresh and manually controlled retry.
- Supports loading, not-found, permission-denied, management-disabled, temporary-unavailable, and unknown-error states.
- Disables automatic Riverpod retries for the management provider.
- Keeps all current members, shares, schedules, payments, and wallet data simulated.
## Implemented ASC-09 Behavior

- Provides the owner-only Members & Shares management screen for a Jam3ete.
- Uses the technical route `/associations/{associationId}/manage/members`.
- Requires both `canManage` and `canManageMembers`.
- Displays approved members only; pending join requests remain in ASC-11.
- Displays total approved members, filled shares, total shares, and available shares.
- Uses the same authoritative mock catalog as ASC-08 to keep management totals synchronized.
- Displays each member's role, number of shares, receiving turns, and contribution status.
- Supports Owner and Member roles.
- Uses contribution states: Not Started, Due, Paid, Overdue, and Completed.
- Supports members with one or multiple shares.
- Requires one receiving turn per share before the Jam3ete can be considered fully scheduled.
- Clearly displays complete, partial, and unassigned receiving-turn states.
- Supports sorting members by receiving turn, member name, and share count.
- Keeps members without assigned receiving turns last when sorting by receiving turn.
- Allows the owner to adjust member shares while capacity is available.
- Prevents the owner from being reduced below one share.
- Allows non-owner members to be removed after confirmation.
- Prevents removal of the Jam3ete owner.
- Releases removed members' shares back to the available-share count.
- Routes receiving-turn assignment and editing to ASC-10 with the selected `memberId`.
- Routes member invitations to ASC-12.
- Supports loading, retryable unavailable, permission-denied, inconsistent-data, and unknown-error states.
- Becomes read-only once the Jam3ete lifecycle reaches Active, Suspended, Cancelled, or Completed.
- Uses initials as the avatar fallback and does not simulate online-presence indicators.
- Keeps all member-management operations simulated until NestJS integration is completed.

## Current Backend Dependencies

### Jam3ete Creation

- `POST /api/associations`
- Server-generated association identifier.
- Server-generated display identifier.
- Server-generated Private Join Code.
- Association lifecycle status.
- Available and filled shares.
- Invitation availability.
- Public-directory visibility.
- Duplicate-submission protection.
- Persisted creation result.
- Owner membership and receiving-turn reservation.

### Jam3ete Management

- `GET /api/associations/{associationId}/management`
- Owner-management authorization.
- Primary `canManage` permission.
- Individual management-action permissions.
- Active-member count.
- Pending join-request count.
- Total, filled, and available shares.
- Planned start date.
- Monthly receiving day.
- Private Join Code availability.
- Invitation availability.
- Prioritized management insight.
- Current lifecycle status.

The current Flutter implementation uses temporary Riverpod providers and mock responses until NestJS integration is completed.


### Members & Shares Management

- `GET /api/associations/{associationId}/management/members`
- `PATCH /api/associations/{associationId}/members/{memberId}/shares`
- `DELETE /api/associations/{associationId}/members/{memberId}`
- Owner-management authorization.
- Member-management permission.
- Approved-member directory.
- Member roles.
- Share ownership and capacity validation.
- Receiving-turn assignments.
- Contribution status.
- Owner minimum-share enforcement.
- Owner-removal protection.
- Lifecycle-based edit restrictions.
- Updated member, filled-share, and available-share totals.

## Verification

- `flutter analyze lib test`: No issues found.
- ASC-03 widget tests: 4 passed.
- ASC-08 widget tests: 7 passed.
- ASC-09 tests: 12 passed.
- Complete Flutter test suite: 61 passed.
## Deferred Authentication Screens

- MOB-04 Forgot Password
- MOB-05 Reset Password

These screens remain deferred until the authentication backend and account-recovery workflow are reviewed.

## Next Screen

- ASC-10 Receiving Schedule

ASC-10 must be reviewed and approved before implementation, including receiving-turn assignment, one-turn-per-share enforcement, scheduling completeness, owner permissions, lifecycle restrictions, conflict handling, and navigation from ASC-09.


ASC-09 must be reviewed and approved before implementation, including member roles, share ownership, owner permissions, empty states, member-removal rules, and navigation.
