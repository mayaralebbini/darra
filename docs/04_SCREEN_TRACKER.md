# DARRA Screen Tracker

- Last Updated: 2026-08-10
- Total Mobile Screens: 39
- Total Administration Screens: 7
- Total Core Screens: 46
- Current Screen Group: Group 3 - Rentals Mobile Module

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
| ASC-13 | Association Invitations | Approved | Yes | Mock Provider | Pending | Yes | API Pending |

---

# 3. Rentals Mobile Screens

| ID | Screen | Design | UI | Mock Data | API | Tested | Status |
|---|---|---|---|---|---|---|---|
| RNT-01 | Rentals Home | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| RNT-02 | Create / Edit Contract Profile | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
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
- Group Name: Group 3 - Rentals Mobile Module
- Status: RNT-01 and RNT-02 Implemented; API Integration Pending
- Start Date: 2026-08-10
- Latest Verified Date: 2026-08-11
- Implemented Rentals Screens: 2 / 9
- Rentals Implementation Progress: 22.2%
- Current Completed Implementation Screen: RNT-02 Create / Edit Contract Profile
- Next Active Screen: RNT-03 Review Contract
- Jam3ete Implementation Status: 13 / 13 screens implemented (100%)
## Implemented Rentals Screen

- RNT-01 Rentals Home
- RNT-02 Create / Edit Contract Profile
- RNT-01 Rentals Home

## Remaining Rentals Screens

- RNT-03 Review Contract
- RNT-04 Contract Saved and Share
- RNT-05 Tenant Verification Request
- RNT-06 Tenant Contract Review
- RNT-07 Contract Details
- RNT-08 Request Contract Termination
- RNT-09 Review Contract Termination

---

## Current Rentals Workflow

~~~text
Rentals Home
    |
    +-- Create Contract
    |      |
    |      +-- Review Contract
    |             |
    |             +-- Contract Saved and Share
    |
    +-- Submit Contract Code
    |      |
    |      +-- Landlord Tenant Verification
    |             |
    |             +-- Tenant Contract Review
    |                    +-- Approve -> Contract Details
    |                    +-- Return with Notes -> Reuse Create / Edit flow
    |
    +-- Existing Contract
           |
           +-- Contract Details
                  |
                  +-- Request Termination
                         |
                         +-- Other Party Review
~~~

Important current Rentals rules:

- Contract Code submission creates a verification request only.
- Contract details remain private until the landlord verifies the tenant account.
- Flutter must not reveal rent, property details, schedule details, or landlord private details before verification.
- Backend permissions and lifecycle state remain authoritative.
- Payment frequency supports 1, 3, or 6 months.
- Partial payment, overpayment, payment splitting, interest, penalties, and late fees are not supported.
- Contract termination requires approval from the other party.
- Duplicate significant submissions require client-side protection and backend idempotency.
- Open business decisions must not be invented in Flutter behavior.

---
## Implemented RNT-02 Behavior

- Provides Create mode at `/rentals/create`.
- Provides Edit mode at `/rentals/:contractId/edit`.
- Reuses one contract-form implementation for Create and Edit modes.
- Preserves the current contract draft when navigating to RNT-03 Review Contract.
- Supports the approved payment frequency values of 1, 3, and 6 months.
- Captures contract name, dates, monthly rent, description, terms, and landlord notes.
- Captures property name, type, governorate, city / area, detailed address, building, floor, unit, rooms, bathrooms, area, furnished state, and property description.
- Supports simulated upfront-payment entry.
- Calculates scheduled-payment preview for immediate UI feedback.
- Calculates full months covered by an upfront amount.
- Detects an upfront-payment remainder without inventing an unapproved allocation rule.
- Validates required fields before navigation to RNT-03.
- Protects unsaved changes before leaving the form.
- Loads backend-authoritative edit data for Returned With Notes contracts.
- Displays Tenant Return Notes as read-only.
- Preserves the backend revision number for later RNT-03 resubmission.
- Rejects inconsistent or stale edit responses.
- Handles authentication, authorization, not-found, state-conflict, unavailable, network, server, and inconsistent-data failures.
- Provides explicit user-triggered Retry for retryable edit-load failures.
- Does not automatically retry failed edit-load requests behind the user's action.
- Connects RNT-01 Returned With Notes actions to RNT-02 Edit.
- Keeps landlord identity session-derived and non-editable.
- Does not select or expose a tenant identity from RNT-02.
- Keeps final permissions, calculations, persistence, revision validation, and lifecycle transitions backend-authoritative.
- Keeps all rental and payment data simulated.

RNT-02 routes:

- `/rentals/create`
- `/rentals/create/review`
- `/rentals/:contractId/edit`
- `/rentals/:contractId/edit/review`

RNT-02 edit-load API boundary:

- `GET /api/rentals/contracts/:contractId/edit`

RNT-02 focused automated tests:

- 13 / 13 passed.

RNT-01 → RNT-02 Returned With Notes navigation:

- Passed.
---

## Previous Completed Work Group - Jam3ete

- Group Name: Group 2 - Jam3ete Core Experience
- Status: Screen Implementation Complete; API Integration Pending
- Implemented Screens: 13 / 13
- Jam3ete Implementation Progress: 100%

Implemented Jam3ete screens:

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
- ASC-13 Association Invitations

Jam3ete remains API Pending until NestJS integration.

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

## Implemented ASC-13 Behavior

- Provides the member-side Association Invitations screen.
- Uses `/associations/invitations`.
- Separates Pending invitations from invitation History.
- Displays Jam3ete summary, inviter, requested shares, monthly contribution, planned start date, sent date, and expiry information.
- Supports Pending, Accepted, Declined, Cancelled, and Expired invitation states.
- Allows only actionable Pending invitations to be accepted or declined.
- Requires explicit confirmation before Accept or Decline.
- Revalidates available share capacity before simulated acceptance.
- Blocks acceptance when the requested shares no longer fit the current available capacity.
- Successful acceptance creates simulated approved membership with the invitation's requested shares.
- Successful acceptance updates filled and available share capacity.
- Successful acceptance does not automatically assign receiving turns.
- Receiving turns remain owner-managed through ASC-10.
- Declining an invitation does not change filled shares, available shares, or receiving schedule.
- Cancelled and Expired invitations are read-only.
- Handles a stale already-member invitation defensively without exposing response actions.
- Reuses ASC-03 for View Details.
- Synchronizes member-side invitation state with Jam3ete Home.
- Synchronizes accepted / declined relationship state with ASC-03.
- Supports loading, empty, unavailable, conflict, and historical states.
- Keeps invitation operations simulated until NestJS integration.

Approved member-side backend endpoints:

- `GET /api/users/me/association-invitations`
- `PATCH /api/association-invitations/{invitationId}/accept`
- `PATCH /api/association-invitations/{invitationId}/decline`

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

## Received Invitations

- `GET /api/users/me/association-invitations`
- `PATCH /api/association-invitations/{invitationId}/accept`
- `PATCH /api/association-invitations/{invitationId}/decline`
- Authenticated invited-user ownership validation.
- Pending-only action validation.
- Expiration validation.
- Acceptance-time lifecycle and share-capacity revalidation.
- Atomic membership creation after acceptance.
- Accepted requested-share allocation.
- Authoritative filled-share and available-share update.
- No automatic receiving-turn assignment.
- Decline without capacity modification.
- Processed-invitation conflict handling.

## Rentals Home

- `GET /api/rentals/contracts/me`
- `POST /api/rentals/contracts/link-requests/by-code`
- Authenticated-user context.
- Backend-authoritative summary counts.
- Backend-authoritative contract permissions.
- Backend-authoritative Needs Attention items.
- Contract Code normalization and validation on the backend.
- `Idempotency-Key` support for Contract Code submissions.
- Duplicate-link-request protection.
- Privacy-safe response before landlord verification.
- No protected contract details in Contract Code submission success or error responses.
- Stable authentication, invalid-code, unavailable-code, duplicate-request, rate-limit, network, and server failure handling.

Additional RNT-03 through RNT-09 backend contracts are documented in `05_API_CONTRACTS.md` and remain implementation pending.

RNT-02 Flutter implementation is complete, while its real NestJS / Dio integration remains pending.

The current Flutter implementation uses temporary Riverpod providers and mock responses until NestJS integration is completed.

---

# 8. Verification

Latest verification on 2026-08-10:

- `flutter analyze`: No issues found.
- ASC-11 Join Requests tests: 9 / 9 passed.
- ASC-12 Invite Members tests: 9 / 9 passed.
- ASC-13 Association Invitations tests: 11 / 11 passed.
- ASC-01 focused regression tests after invitation synchronization: 2 / 2 passed.
- RNT-01 Rentals Home focused tests: 11 / 11 passed.
- Complete Flutter test suite: 112 / 112 passed.
- RNT-01 routing to RNT-05, RNT-06, RNT-07, and RNT-09 is covered by automated tests.
- Contract Code duplicate-submit protection is covered by automated tests.
- Contract Code retry idempotency-key reuse is covered by automated tests.
- Final release APK / physical Android device runtime verification remains pending.
- Real NestJS API integration remains pending.


- RNT-01 Rentals Home focused tests: 11 / 11 passed.
- RNT-02 Create / Edit Contract Profile focused tests: 13 / 13 passed.
- RNT-01 Returned With Notes → RNT-02 Edit navigation test: Passed.
- Rentals regression suite: 25 / 25 passed.
- Complete Flutter test suite: 126 / 126 passed.
- Flutter static analysis: No issues found.
- Final release APK / physical Android device runtime verification remains pending.
- Real NestJS API integration remains pending.
Latest verified commands:

~~~text
flutter test
00:49 +126: All tests passed!


flutter analyze
Analyzing mobile_app...
No issues found! (ran in 19.1s)
~~~

RNT-01 focused verification:

~~~text
flutter test ".\test\rentals_home_screen_test.dart"
00:04 +11: All tests passed!
~~~

# 9. Deferred Authentication Screens

- MOB-04 Forgot Password
- MOB-05 Reset Password

These screens remain deferred until the authentication backend and account-recovery workflow are reviewed.

---
# 10. Next Screen

## RNT-03 - Review Contract

RNT-01 Rentals Home and RNT-02 Create / Edit Contract Profile are implemented.

Current Rentals group:

- Implemented: 2 / 9
- Rentals screen implementation progress: 22.2%
- RNT-01 API integration: Pending
- RNT-02 API integration: Pending
- RNT-02 focused tests: 13 / 13 passed
- Rentals regression suite: 25 / 25 passed
- Full Flutter regression suite: 126 / 126 passed
- Flutter analysis: No issues found
- Final release APK / physical-device runtime verification: Pending

Next active screen:

**RNT-03 Review Contract**

RNT-03 must consume the RNT-02 draft and act as the review boundary before create or resubmit mutations.

For Returned With Notes edit flow, the backend revision loaded in RNT-02 must be preserved into RNT-03 for concurrency-safe resubmission.

Final create / resubmit mutations remain backend-authoritative.

Unresolved business decisions must remain unresolved and must not be invented by Flutter.