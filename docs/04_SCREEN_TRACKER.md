# DARRA Screen Tracker

- Last Updated: 2026-08-09
- Total Mobile Screens: 39
- Total Administration Screens: 7
- Total Core Screens: 46
- Current Screen Group: Group 2 - Jam3ete Core Experience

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
| Completed | Design, UI, API, testing, documentation, runtime verification, and Git commit are complete. |
| Blocked | Work cannot continue until a listed issue is resolved. |

---

## Completion Rules

A screen is not considered Completed until:

- Its design is approved.
- Its route and navigation work correctly.
- Required fields and validation are implemented.
- Loading, empty, error, unauthorized, and success states are handled where applicable.
- Duplicate submissions are prevented.
- The screen is connected to the required backend API.
- It has been tested on the Android Emulator or browser where applicable.
- Static analysis completes successfully.
- Automated tests pass.
- The tracker and project status files are updated.
- A Git commit is created.

Screens implemented using mock providers remain `API Pending` until NestJS integration is completed.

---

# 1. Shared and Account Mobile Screens

| ID | Screen | Design | UI | Mock Data | API | Tested | Status |
|---|---|---|---|---|---|---|---|
| MOB-01 | Splash Screen | Approved | Yes | Temporary | Pending | Yes | API Pending |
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
| ASC-07 | Jam3ete Created & Share | Approved | Yes | Mock Result | Pending | Yes | API Pending |
| ASC-08 | Jam3ete Management | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| ASC-09 | Members and Shares | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| ASC-10 | Receiving Schedule | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| ASC-11 | Join Requests | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| ASC-12 | Invite Members | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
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
- Latest Verified Date: 2026-08-09
- Implemented Screens: 12 / 13
- Jam3ete Implementation Progress: 92.3%

## Implemented Screens

- ASC-01 Jam3ete Home
- ASC-02 Public Jam3ete
- ASC-03 Jam3ete Details
- ASC-04 Join by Code
- ASC-05 Create Jam3ete
- ASC-06 Review Jam3ete
- ASC-07 Jam3ete Created & Share
- ASC-08 Jam3ete Management
- ASC-09 Members and Shares
- ASC-10 Receiving Schedule
- ASC-11 Join Requests
- ASC-12 Invite Members

## Remaining Screen

- ASC-13 Association Invitations

---

## Current Jam3ete Workflow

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
Jam3ete Created & Share
    ↓
Jam3ete Management
    ├── Members & Shares
    ├── Receiving Schedule
    ├── Join Requests
    ├── Invite Members
    └── Jam3ete Details

Member-side invitation flow
    ↓
ASC-13 Association Invitations
~~~

---

## Implemented ASC-08 Behavior

- Provides the official owner-management hub for a Jam3ete.
- Uses the technical route `/associations/{associationId}/manage`.
- Restricts owner-management actions to the Jam3ete owner.
- Prevents approved members from seeing the Open Management action in ASC-03.
- Enforces `canManage` as the primary management-permission gate.
- Displays the backend-ready Jam3ete display ID, lifecycle status, filled shares, total shares, available shares, active members, planned start date, and receiving day.
- Provides navigation to Members & Shares, Receiving Schedule, Join Requests, and Invite Members.
- Displays a pending-request badge only when the returned count is greater than zero.
- Supports Private Jam3ete invitation availability rules.
- Supports Public Jam3ete sharing without a Private Join Code.
- Displays one prioritized management insight returned by the data source.
- Reuses ASC-03 for View Jam3ete Details.
- Supports pull-to-refresh and manually controlled retry.
- Supports loading, not-found, permission-denied, management-disabled, temporary-unavailable, and unknown-error states.
- Disables automatic Riverpod retries for the management provider.
- Keeps current management data simulated until NestJS integration is completed.

---

## Implemented ASC-09 Behavior

- Provides the owner-only Members & Shares management screen.
- Uses `/associations/{associationId}/manage/members`.
- Requires both `canManage` and `canManageMembers`.
- Displays approved members only.
- Displays total approved members, filled shares, total shares, and available shares.
- Supports Owner and Member roles.
- Supports members with one or multiple shares.
- Requires one receiving turn per share.
- Displays complete, partial, and unassigned receiving-turn states.
- Supports member sorting.
- Allows share adjustment while capacity is available.
- Prevents the owner from being reduced below one share.
- Allows non-owner members to be removed after confirmation.
- Prevents removal of the owner.
- Releases removed members' shares back to available capacity.
- Routes receiving-turn assignment to ASC-10 with the selected `memberId`.
- Routes member invitations to ASC-12.
- Supports loading, error, permission, inconsistent-data, and retry states.
- Becomes read-only for Active, Suspended, Cancelled, and Completed lifecycle states.
- Keeps member-management operations simulated until NestJS integration.

---

## Implemented ASC-10 Behavior

- Provides the owner-only Receiving Schedule screen.
- Uses `/associations/{associationId}/manage/schedule`.
- Supports an optional `memberId` query parameter from ASC-09 or ASC-11.
- Requires both `canManage` and `canManageSchedule`.
- Maintains one receiving turn for every share.
- Keeps the owner's creation-time receiving turn reserved and non-editable.
- Displays assigned, unassigned, and owner-reserved turns.
- Supports assigning, changing, and clearing receiving-turn assignments.
- Prevents a member from receiving more turns than the number of shares they own.
- Supports partial schedule saves.
- Detects whether the schedule has unsaved changes.
- Warns before navigating away with unsaved changes.
- Displays schedule completeness.
- Becomes read-only after the Jam3ete lifecycle begins.
- Keeps lifecycle and authoritative schedule validation as backend responsibilities.
- Uses a backend-ready whole-schedule save contract with optimistic version support.
- Keeps schedule operations simulated until NestJS integration.

---

## Implemented ASC-11 Behavior

- Provides the owner-only Join Requests review screen.
- Uses `/associations/{associationId}/manage/join-requests`.
- Requires both `canManage` and `canReviewJoinRequests`.
- Displays pending join requests only.
- Displays request source as Public Listing or Private Code.
- Displays requested shares and current available-share capacity.
- Allows the owner to Approve or Reject a pending request.
- Revalidates available-share capacity before approval.
- Approval creates an approved member with the requested shares.
- Approval does not automatically assign receiving turns.
- Newly approved members remain unassigned until ASC-10 is used.
- Provides an optional Assign Turn action after approval.
- Rejecting a request does not affect share capacity.
- Updates pending-request counts after Approve or Reject.
- Becomes read-only for Active, Suspended, Cancelled, and Completed lifecycle states.
- Supports loading, empty, permission, conflict, unavailable, inconsistent-data, and failure states.
- Keeps approval and rejection operations simulated until NestJS integration.

---

## Implemented ASC-12 Behavior

- Provides the owner-only Invite Members screen.
- Uses `/associations/{associationId}/manage/invite`.
- Requires both `canManage` and `canInviteMembers`.
- Allows the owner to invite a user by username.
- Supports selecting the number of requested shares.
- Prevents invalid usernames.
- Prevents invitations to existing members.
- Prevents duplicate pending invitations.
- Prevents requests above current available-share capacity.
- Sending an invitation does not reserve shares.
- Share availability must be revalidated when the invitation is accepted.
- Displays invitation history with Pending, Accepted, Declined, and Cancelled states.
- Allows only Pending invitations to be cancelled.
- Cancelling an invitation does not change share capacity.
- Private Jam3ete displays its Private Join Code.
- Supports copying the Private Join Code.
- Supports a lightweight invitation-message preview without requiring a native sharing dependency.
- Becomes read-only when the lifecycle no longer allows new invitations.
- Keeps invitation operations simulated until NestJS integration.

---

# 7. Current Backend Dependencies

## Jam3ete Creation

- `POST /api/associations`
- Server-generated association identifier.
- Server-generated display identifier.
- Server-generated Private Join Code.
- Association lifecycle status.
- Available and filled shares.
- Public-directory visibility.
- Duplicate-submission protection.
- Owner membership.
- Owner receiving-turn reservation.

## Jam3ete Management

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

## Members & Shares Management

- `GET /api/associations/{associationId}/management/members`
- `PATCH /api/associations/{associationId}/members/{memberId}/shares`
- `DELETE /api/associations/{associationId}/members/{memberId}`
- Owner-management authorization.
- Share-capacity validation.
- Owner minimum-share enforcement.
- Owner-removal protection.
- Lifecycle restrictions.

## Receiving Schedule Management

- `GET /api/associations/{associationId}/management/schedule`
- `PUT /api/associations/{associationId}/management/schedule`
- Owner-management authorization.
- Schedule-management permission.
- Whole-schedule atomic update.
- One receiving turn per share.
- Owner reserved-turn protection.
- Server-authoritative lifecycle validation.
- Optimistic version validation.
- Stale-update conflict handling.

## Join Requests Management

- `GET /api/associations/{associationId}/management/join-requests`
- `PATCH /api/association-join-requests/{requestId}/approve`
- `PATCH /api/association-join-requests/{requestId}/reject`
- Owner-management authorization.
- Join-request review permission.
- Share-capacity revalidation.
- Atomic membership creation after approval.
- Updated pending-request count.
- No automatic receiving-turn assignment after approval.
- Conflict handling when available capacity changes.

## Invitations Management

- `GET /api/associations/{associationId}/management/invitations`
- `POST /api/associations/{associationId}/management/invitations`
- `PATCH /api/association-invitations/{invitationId}/cancel`
- Owner-management authorization.
- Invitation-management permission.
- Username resolution.
- Existing-member validation.
- Duplicate-pending-invitation validation.
- Share-capacity validation.
- Invitation creation without share reservation.
- Pending-only cancellation.
- Private Join Code visibility where authorized.
- Acceptance-time capacity revalidation remains a backend responsibility.

The current Flutter implementation uses temporary Riverpod providers and mock responses until NestJS integration is completed.

---

# 8. Verification

Latest verification on 2026-08-09:

- `flutter analyze lib`: No issues found.
- ASC-10 Receiving Schedule tests: Passed.
- ASC-11 Join Requests tests: 9 / 9 passed.
- ASC-12 Invite Members tests: 9 / 9 passed.
- Complete Flutter test suite: 90 / 90 passed.
- No Android Emulator verification has been performed for the final Jam3ete group yet.

---

# 9. Deferred Authentication Screens

- MOB-04 Forgot Password
- MOB-05 Reset Password

These screens remain deferred until the authentication backend and account-recovery workflow are reviewed.

---

# 10. Next Screen

## ASC-13 Association Invitations

ASC-13 is the remaining Jam3ete mobile screen.

It must define the member-side invitation workflow, including:

- Viewing received invitations.
- Invitation status.
- Jam3ete summary.
- Requested share count.
- Accept action.
- Decline action.
- Capacity revalidation on acceptance.
- Membership creation after successful acceptance.
- Receiving turns remaining unassigned until ASC-10.
- Loading, empty, error, and action states.
- Navigation after acceptance.
- Backend-ready API contract.

ASC-13 must be reviewed and approved before implementation.

---