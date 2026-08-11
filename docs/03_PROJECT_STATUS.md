# DARRA Project Status

- Last Updated: 2026-08-11 18:44 +03:00
- Project Location: D:\Development\Projects\darra
- Current Branch: main
- Overall Status: Jam3ete mobile implementation complete; DARRA mobile branding foundation implemented; Rentals implementation active with RNT-01 through RNT-03 complete
- Current Mobile Tests: 145 / 145 passed
- Flutter Analysis: No issues found
- Current Jam3ete Progress: 13 / 13 screens implemented (100%)
- Current Rentals Progress: 3 / 9 screens implemented (33.3%)
- Jam3ete Runtime QA: Pending final APK / physical Android device verification
- Current Backend Connection: Mock / API Pending

---

## 1. Current Phase

Rentals Mobile Module Implementation

The approved Jam3ete mobile screen implementation is complete.

Implemented:

- ASC-01 through ASC-13.
- DARRA Android launcher icon and native splash foundation.
- Animated Flutter splash experience for MOB-01.
- Complete Flutter regression verification.
- Rentals routing and API foundation.
- RNT-01 Rentals Home.
- RNT-02 Create / Edit Contract Profile.
- RNT-03 Review Contract.
- RNT-02 create-mode contract draft flow.
- RNT-02 backend-authoritative edit-load flow for Returned With Notes.
- RNT-01 Returned With Notes navigation to RNT-02 Edit.
- RNT-03 create and resubmit review/submission boundary.
- RNT-03 duplicate-submit and idempotency handling.
- RNT-03 month-end schedule ambiguity protection.
- RNT-03 authoritative-reload handling for revision/lifecycle conflicts.

Current checkpoint:

- Jam3ete screen implementation: 13 / 13.
- Jam3ete implementation progress: 100%.
- Rentals implemented screens: 3 / 9.
- Rentals implementation progress: 33.3%.
- Mobile implemented screens: 21 / 39.
- Mobile implementation progress: 53.8%.
- Overall core implemented screens: 21 / 46.
- Overall core implementation progress: 45.7%.
- RNT-03 focused tests: 19 / 19 passed.
- Rentals regression tests: 43 / 43 passed.
- Full Flutter regression suite: 145 / 145 passed.
- Flutter static analysis: No issues found.
- Android launcher icon generation: Complete.
- Android native splash generation: Complete.
- Animated MOB-01 implementation: Complete.
- APK / physical-device visual verification: Pending.

Jam3ete runtime QA is intentionally deferred until a release APK is installed on a physical Android device.

This deferred runtime verification does not block development of the Rentals module.

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

Real NestJS API integration is not part of the current Flutter UI implementation checkpoint.

## 2. Current Objective

Finalize the corrected RNT-03 Review Contract source-control checkpoint, then begin RNT-04 Contract Saved and Share without reopening completed Jam3ete or completed Rentals scope unless a defect is discovered.

Approved sequence:

1. Synchronize the Project Status, Screen Tracker, API Contracts, and Changelog with the verified RNT-03 edge-case fixes and final test counts.
2. Record the RNT-03 month-end schedule ambiguity protection.
3. Record the corrected unresolved-request `Idempotency-Key` behavior after visible feedback is cleared.
4. Review the complete RNT-03 Git diff.
5. Run `git diff --check`.
6. Run final Flutter analysis and regression verification if any source file changes again.
7. Finalize the focused RNT-03 source-control checkpoint.
8. Confirm the working tree is clean.
9. Begin RNT-04 Contract Saved and Share.
10. Continue running Flutter analysis and regression tests after shared-navigation, theme, router, shell, or Rentals-state changes.
11. Build a release APK when runtime QA time is available.
12. Perform final runtime verification on a physical Android device.

Jam3ete runtime QA remains deferred until release-APK verification on a physical Android device.

This deferred runtime verification does not block continued Rentals development.

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

Real NestJS API integration is not part of the current Flutter UI implementation checkpoint.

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

DARRA mobile branding foundation is committed in:

`0f9af0d feat: complete DARRA mobile branding foundation`

Rentals routing and API foundation is committed in:

`a765f91 feat: establish Rentals routing and API foundation`

RNT-01 implementation is committed in:

`e80a723 feat: complete RNT-01 rentals home`

RNT-02 implementation is committed in:

`00127fe feat: complete RNT-02 rental contract profile`

RNT-03 implementation and documentation are verified but the focused RNT-03 commit is still pending.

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

### Implemented Rentals Screens

- RNT-01 Rentals Home
- RNT-02 Create / Edit Contract Profile
- RNT-03 Review Contract

Pending Rentals screens:

- RNT-04 Contract Saved and Share
- RNT-05 Tenant Verification Request
- RNT-06 Tenant Contract Review
- RNT-07 Contract Details
- RNT-08 Request Contract Termination
- RNT-09 Review Contract Termination

### Progress

- Implemented Jam3ete screens: 13 / 13
- Jam3ete implementation progress: 100%
- Implemented Rentals screens: 3 / 9
- Rentals implementation progress: 33.3%
- Implemented mobile screens: 21 / 39
- Mobile implementation progress: 53.8%
- Implemented core screens: 21 / 46
- Overall core implementation progress: 45.7%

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

## 7A. Rentals Workflow Status

Approved Rentals flow:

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

Important Rentals rules:

- Contract Code submission does not reveal protected contract details.
- The landlord verifies the tenant account before the tenant can review contract details.
- Tenant approval or return-with-notes is authoritative through the backend.
- Payment frequency supports 1, 3, or 6 months.
- Partial payment, overpayment, payment splitting, interest, penalties, and late fees are not supported.
- Contract termination requires approval from the other party.
- A termination request alone does not terminate the contract.
- Backend-calculated permissions and lifecycle status remain authoritative.
- Significant mutations require duplicate-submission protection and backend idempotency.
- Open business decisions must not be invented in Flutter behavior.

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

## 12B. RNT-01 - Rentals Home

Route:

`/rentals`

Status:

Implemented and automated tests passed.

Implemented:

- Rentals hero and Create Contract action.
- Contract Code entry.
- Contract Code normalization without client-side invention of the final code format.
- Contract Code submission state.
- Duplicate-submit protection.
- Idempotency-Key reuse for unresolved retryable submissions.
- Privacy-safe Contract Code success response.
- No protected contract preview before landlord verification.
- Rental summary counts.
- Needs Attention list.
- My Rentals list.
- All / Landlord / Tenant filters.
- Contract role display.
- Contract status display.
- Other-party display with safe unlinked state.
- Monthly rent display.
- Payment-frequency display.
- Start and end dates.
- Backend-authoritative permissions.
- Loading state.
- Empty state.
- Network / unavailable error state.
- Contract Code validation and conflict feedback.
- Navigation to RNT-05 Tenant Verification.
- Navigation to RNT-06 Tenant Contract Review.
- Navigation to RNT-07 Contract Details.
- Navigation to RNT-09 Review Contract Termination.
- Safe non-navigation for unresolved Returned With Notes edit routing.
- Safe non-navigation for Payment Issue until the shared Wallet / Payments route is approved.
- Training-mode notice.
- English-only UI.

RNT-01 backend-ready endpoints:

- `GET /api/rentals/contracts/me`
- `POST /api/rentals/contracts/link-requests/by-code`

Important privacy rule:

Submitting a Contract Code creates a landlord-verification request only.

Flutter must not reveal contract terms, rent, property details, schedule details, or landlord private details before the landlord verifies the tenant account.

Important idempotency rule:

Retrying the same unresolved intentional Contract Code submission reuses the same `Idempotency-Key`.

The backend remains responsible for authoritative duplicate protection and final mutation consistency.

RNT-01 focused tests: 11 / 11 passed.


## 12C. RNT-02 - Create / Edit Contract Profile

Routes:

- Create: `/rentals/create`
- Create Review: `/rentals/create/review`
- Edit: `/rentals/:contractId/edit`
- Edit Review: `/rentals/:contractId/edit/review`

Status:

Implemented and automated tests passed.

Implemented:

- Create and Edit modes using one shared contract form.
- Backend-ready shared rental contract draft model.
- Riverpod draft-state ownership.
- Unsaved-change detection and discard protection.
- Contract name.
- Start and end dates.
- Monthly rent.
- Payment frequency of 1, 3, or 6 months.
- Contract description.
- Terms.
- Landlord notes.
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
- Approximate property area.
- Furnished state.
- Property description.
- Upfront-payment capture for simulated training data.
- Scheduled-payment preview.
- Full-month upfront coverage calculation.
- Upfront remainder detection without inventing an unapproved allocation rule.
- Required-field validation before RNT-03.
- Create draft preservation when navigating to RNT-03 and back.
- Returned With Notes edit flow.
- Read-only Tenant Return Notes.
- Backend-authoritative editable revision loading.
- Revision-number preservation for later resubmission.
- Invalid/stale backend edit-response protection.
- Authentication, authorization, not-found, state-conflict, network, server, unavailable, and inconsistent-data handling.
- Explicit user Retry behavior.
- Riverpod automatic retry disabled for edit loading so requests remain deterministic.
- RNT-01 Returned With Notes actions connected to RNT-02 Edit.

RNT-02 API boundary:

- `GET /api/rentals/contracts/:contractId/edit`

The endpoint loads the latest backend-authoritative editable revision for a landlord contract in the approved editable workflow state.

RNT-02 does not persist or resubmit the contract.

Create submission and Returned With Notes resubmission remain responsibilities of RNT-03 Review Contract.

Important rules:

- Landlord identity comes from the authenticated session and is not editable.
- Tenant selection does not occur in RNT-02.
- Tenant Return Notes are read-only.
- Backend permissions, lifecycle state, revision validation, and final payment calculations remain authoritative.
- Flutter may calculate payment previews for immediate UI feedback only.
- Partial payments, overpayments, payment splitting, interest, penalties, and late fees remain unsupported.
- Upfront-payment remainder handling remains intentionally unresolved and is not fabricated by Flutter.
- All rental and payment data remains simulated training data.

Verification:

- RNT-02 focused tests: 13 / 13 passed.
- RNT-01 → RNT-02 Returned With Notes navigation test: Passed.
- Rentals regression suite: 25 / 25 passed.
- Full Flutter regression suite: 126 / 126 passed.
- Flutter analysis: No issues found.

## 12D. RNT-03 - Review Contract

Routes:

- Create Review: `/rentals/create/review`
- Edit Review: `/rentals/:contractId/edit/review`

Status:

Implemented and automated tests passed.

Implemented:

- Explicit read-only final review boundary for initial Create and Returned With Notes resubmission.
- Validated RNT-02 draft consumption without duplicating editable form state.
- Contract information review.
- Contract description review.
- Terms review.
- Landlord notes review.
- Property review.
- Payment-configuration review.
- Upfront-payment review.
- Local schedule preview using `PREVIEW` rows only.
- Read-only Tenant Return Notes for the Returned With Notes workflow.
- Backend revision-number preservation for resubmission.
- Create submission through `POST /api/rentals/contracts`.
- Returned With Notes resubmission through `PATCH /api/rentals/contracts/:contractId/resubmit`.
- Duplicate-submit protection while a mutation is in progress.
- `Idempotency-Key` support for significant Create and Resubmit mutations.
- Reuse of the same unresolved request key for the same retryable payload.
- Preservation of that unresolved key even when visible feedback is cleared before retry.
- New key generation when the submitted payload changes.
- Authentication, authorization, not-found, validation, unavailable, network, server, inconsistent-response, revision-conflict, and state-conflict handling.
- Authoritative reload requirement for revision or lifecycle conflicts.
- Navigation protection during submission.
- Successful initial Create navigation to RNT-04.
- Successful Returned With Notes resubmission navigation to RNT-07.
- Draft clearing only after confirmed successful mutation.

Month-end schedule safety:

- Flutter does not silently clamp a calendar date and then continue building a potentially drifting local schedule.
- Calendar-boundary cases such as a day that does not exist in the target month are marked as requiring backend confirmation.
- The temporary mock submission layer also refuses to fabricate an authoritative schedule for such ambiguous calendar-boundary cases.
- The backend remains authoritative for the final persisted schedule and any future approved month-end scheduling policy.

Important rules:

- Landlord identity is session-derived.
- Tenant selection does not occur during initial Create.
- Contract Code generation remains backend-authoritative.
- Share-link generation remains backend-authoritative.
- Flutter does not generate the authoritative persisted schedule.
- Payment frequency remains limited to 1, 3, or 6 months.
- Partial payment, overpayment, payment splitting, interest, penalties, and late fees remain unsupported.
- Upfront-payment remainder allocation remains unresolved.
- Contract Code expiry, regeneration, attempt limits, and different-user concurrent-request behavior remain unresolved.
- Automatic activation / renewal behavior remains unresolved.
- Open business decisions are not converted into permanent Flutter rules.
- All rental, payment, Contract Code, and share data remains simulated until real backend integration.

Verification:

- RNT-03 focused tests: 19 / 19 passed.
- Rentals regression suite: 43 / 43 passed.
- Complete Flutter regression suite: 145 / 145 passed.
- Flutter analysis: No issues found.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android device runtime verification: Pending.

## 13. Current Flutter Data Architecture

The current Jam3ete and Rentals implementations use temporary Riverpod providers and simulated backend-ready stores.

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
- Rental contract lifecycle.
- Rental contextual party permissions.
- Rental revision validation.
- Rental Contract Code generation.
- Rental share-link generation.
- Rental schedule calculation and persistence.
- Rental duplicate-submission protection.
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

### Rentals Home

- `GET /api/rentals/contracts/me`
- `POST /api/rentals/contracts/link-requests/by-code`

The Rentals Home response includes backend-authoritative summary counts, permissions, Needs Attention items, and contract summaries.

Contract Code submission:

- Uses authenticated-user context.
- Does not submit a tenant user ID from Flutter.
- Uses an `Idempotency-Key`.
- Must not reveal protected contract details before landlord verification.
- Must protect against duplicate requests.
- Leaves unresolved Contract Code expiry, regeneration, maximum-attempt, and concurrent-different-user policies to the backend contract.

RNT-02 and RNT-03 approved endpoints include:

- `GET /api/rentals/contracts/:contractId/edit`
- `POST /api/rentals/contracts`
- `PATCH /api/rentals/contracts/:contractId/resubmit`

RNT-04 through RNT-09 API contracts remain documented in `05_API_CONTRACTS.md` and backend implementation remains pending.

## 15. Quality Verification

Latest verified date:

2026-08-11

- RNT-01 Rentals Home focused tests: 11 / 11 passed.
- RNT-02 Create / Edit Contract Profile focused tests: 13 / 13 passed.
- RNT-01 Returned With Notes → RNT-02 Edit navigation: Passed.
- RNT-03 Review Contract focused tests: 19 / 19 passed.
- Rentals regression suite: 43 / 43 passed.
- Complete Flutter regression suite: 145 / 145 passed.
- Flutter static analysis: No issues found.

Latest RNT-03 edge-case verification:

~~~text
dart format .\lib\features\rentals\domain\models\rental_contract_review_models.dart .\lib\features\rentals\presentation\providers\rental_contract_submission_provider.dart .\test\rental_contract_review_screen_test.dart
Formatted 3 files (3 changed) in 0.15 seconds.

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

Verified edge cases:

- Month-end calendar clamping no longer produces a potentially drifting local schedule.
- Ambiguous month-end schedule cases require backend confirmation.
- The training mock refuses to fabricate an authoritative month-end schedule.
- Retrying the same unresolved request after `clearFeedback()` reuses the same `Idempotency-Key`.
- A changed submission payload receives a new `Idempotency-Key`.

The current implemented Flutter code has no known failing automated test.

Final release APK / physical Android device runtime verification remains pending.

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
      ?
      ? REST / JSON
      ?
NestJS Backend
      ?
      ?
Prisma ORM
      ?
      ?
PostgreSQL

Next.js Administration Portal
      ?
      +---- REST / JSON ----> NestJS Backend
~~~

Client applications never communicate directly with PostgreSQL.

---
## 17. Current Blockers

No active technical blocker.

Jam3ete implementation remains complete at 13 / 13 screens.

The completed Rentals implementation currently includes:

- RNT-01 Rentals Home.
- RNT-02 Create / Edit Contract Profile.
- RNT-03 Review Contract.

RNT-03 implementation, routing, submission-state handling, static analysis, focused automated testing, Rentals regression testing, and full Flutter regression verification are complete.

Current verified test state:

- RNT-03 focused tests: 19 / 19 passed.
- Rentals regression tests: 43 / 43 passed.
- Full Flutter tests: 145 / 145 passed.
- Flutter static analysis: No issues found.

Final visual runtime QA for the launcher icon, native splash, animated splash, Jam3ete module, and current Rentals implementation remains pending on a physical Android device using a release APK.

This runtime QA is intentionally deferred and does not block continued Flutter development.

The next active implementation screen is RNT-04 Contract Saved and Share.

Real NestJS API integration remains pending and will be handled in the backend integration phase.

iOS compilation and simulator testing require macOS with Xcode and are not part of the current Windows development environment.
## 18. Next Development Phase

### Continue Rentals Mobile Module

Current Rentals status:

- RNT-01 Rentals Home: Implemented.
- RNT-02 Create / Edit Contract Profile: Implemented.
- RNT-03 Review Contract: Implemented.
- Rentals implemented screens: 3 / 9.
- Rentals implementation progress: 33.3%.
- RNT-03 focused tests: 19 / 19 passed.
- Rentals regression tests: 43 / 43 passed.
- Full Flutter regression suite: 145 / 145 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

The next active Rentals screen is:

**RNT-04 Contract Saved and Share**

Before implementing RNT-04:

- Review the approved RNT-04 Screen Details and supplied design.
- Reuse the successful RNT-03 contract-creation result already retained by the submission state.
- Do not send a second contract-creation request from RNT-04.
- Do not generate a Contract Code in Flutter.
- Do not fabricate the application share link locally.
- Treat the backend-returned `contractId`, `displayId`, `revisionNumber`, Contract Code, application link, share availability, upfront result, and authoritative schedule as authoritative.
- Define safe behavior for direct access to RNT-04 when no successful RNT-03 creation result exists locally.
- Preserve the distinction between Create success and Returned With Notes resubmission; RNT-04 belongs to successful initial creation only.
- Keep all displayed payment and sharing information simulated until real NestJS integration.
- Preserve unresolved Contract Code expiry, regeneration, attempt-limit, and similar business decisions as unresolved.
- Do not introduce extra screens or workflow steps that are not part of the approved Rentals flow.

Jam3ete should not be reopened for new scope while Rentals development is in progress unless:

- A regression test fails.
- A shared application change introduces a Jam3ete defect.
- A defect is discovered during final APK / physical-device runtime QA.

Shared changes to the router, application shell, navigation, theme, or common widgets must continue to be followed by Flutter analysis and regression testing.

## 19. Current Documentation Checkpoint

The Jam3ete implementation documentation remains synchronized through ASC-13.

The DARRA mobile branding foundation and Rentals routing/API foundation remain established.

The current completed implementation checkpoint is RNT-03 Review Contract.

Current documented state:

- ASC-01 through ASC-13 are implemented.
- Jam3ete mobile screen implementation is 13 / 13 (100%).
- RNT-01 Rentals Home is implemented.
- RNT-02 Create / Edit Contract Profile is implemented.
- RNT-03 Review Contract is implemented.
- Rentals mobile screen implementation is 3 / 9 (33.3%).
- Mobile implemented screens are 21 / 39 (53.8%).
- Overall core implemented screens are 21 / 46 (45.7%).
- RNT-03 focused tests are 19 / 19 passed.
- Rentals regression tests are 43 / 43 passed.
- Full Flutter regression suite is 145 / 145 passed.
- Flutter static analysis reports no issues.
- Jam3ete and Rentals screens remain API Pending until real NestJS integration is completed.
- Final release APK / physical Android runtime verification remains pending.
- No active technical blocker exists.

Current documentation objective:

1. Synchronize all RNT-03 documentation with the final 19 / 43 / 145 verification results.
2. Record the month-end calendar-boundary protection.
3. Record the corrected unresolved-request `Idempotency-Key` behavior after visible feedback is cleared.
4. Preserve backend authority and all unresolved business decisions.
5. Review the final RNT-03 Git diff.
6. Run `git diff --check`.
7. Finalize the focused RNT-03 source-control checkpoint.
8. Confirm the working tree is clean.
9. Begin RNT-04 Contract Saved and Share.
10. Perform deferred APK / physical-device runtime QA when appropriate.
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

RNT-03 Review Contract

### Verified Date

2026-08-11

### Status

Implementation Completed and Automated Tests Passed

### Verification

- RNT-03 review-only Create flow complete.
- RNT-03 Returned With Notes resubmit review flow complete.
- Create and Resubmit request models complete.
- Submission provider and replaceable executor boundaries complete.
- Duplicate-submit protection complete.
- Retryable unresolved-request idempotency reuse complete.
- `clearFeedback()` retry edge case corrected so the same unresolved payload keeps the same request key.
- Changed-payload idempotency behavior verified.
- Month-end schedule date-drift risk corrected.
- Ambiguous calendar-boundary preview cases defer to backend confirmation.
- Training mock refuses to fabricate an authoritative schedule for ambiguous month-end cases.
- Revision/lifecycle conflict recovery requires authoritative reload.
- Initial Create success routes to RNT-04.
- Returned With Notes resubmit success routes to RNT-07.
- RNT-03 focused tests: 19 / 19 passed.
- Rentals regression suite: 43 / 43 passed.
- Complete Flutter regression suite: 145 / 145 passed.
- Flutter analysis: No issues found.
- Real NestJS backend implementation remains pending.
- Release APK / physical Android device runtime verification remains pending.
- RNT-03 focused Git commit remains pending until the final documentation and diff review is complete.

## 22. Current Screen Checkpoint

- Current Completed Implementation Screen: RNT-03 Review Contract
- Next Rentals Screen: RNT-04 Contract Saved and Share
- Jam3ete Implemented Screens: 13 / 13
- Jam3ete Screen Implementation: 100%
- Rentals Implemented Screens: 3 / 9
- Rentals Screen Implementation: 33.3%
- Mobile Implemented Screens: 21 / 39
- Mobile Implementation: 53.8%
- Total Core Implemented Screens: 21 / 46
- Total Core Implementation: 45.7%
- RNT-03 Focused Tests: 19 / 19 passed
- Rentals Regression Tests: 43 / 43 passed
- Full Flutter Tests: 145 / 145 passed
- Flutter Analysis: No issues found
- Current Backend Connection: Mock / API Pending
- Physical Android Runtime Verification: Pending
- Current Technical Blocker: None

Current Rentals status:

- RNT-01 Rentals Home: Implemented.
- RNT-02 Create / Edit Contract Profile: Implemented.
- RNT-03 Review Contract: Implemented.
- Rentals implemented screens: 3 / 9.
- Rentals implementation progress: 33.3%.
- RNT-03 focused tests: 19 / 19 passed.
- Rentals regression tests: 43 / 43 passed.
- Full Flutter regression suite: 145 / 145 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

### RNT-03 Implementation Checkpoint

RNT-03 Review Contract is implemented as the explicit final review and submission boundary for rental contract creation and landlord resubmission.

Implemented behavior:

- Supports Create review at `/rentals/create/review`.
- Supports Returned With Notes edit review at `/rentals/:contractId/edit/review`.
- Consumes the validated RNT-02 draft without duplicating editable form state.
- Presents contract, property, payment, terms, description, and landlord-note information as read-only review content.
- Displays Tenant Return Notes as read-only context during the Returned With Notes flow.
- Preserves the backend revision number for concurrency-safe resubmission.
- Provides local payment and schedule preview information for review purposes only.
- Uses `PREVIEW` for client-side schedule rows and does not present them as persisted backend schedule records.
- Detects upfront-payment remainder cases without inventing an unapproved allocation rule.
- Keeps unresolved payment behavior backend/business-decision pending.
- Does not include Security Deposit, late-fee, penalty, interest, partial-payment, or overpayment behavior.
- Does not generate the Contract Code in Flutter.
- Does not generate the authoritative persisted payment schedule in Flutter.
- Sends initial creation through the approved `POST /api/rentals/contracts` boundary.
- Sends Returned With Notes resubmission through the approved `PATCH /api/rentals/contracts/:contractId/resubmit` boundary.
- Uses an Idempotency-Key for significant create and resubmit mutations.
- Prevents duplicate submission while a mutation is in progress.
- Reuses the same Idempotency-Key when retrying the same unresolved retryable request.
- Preserves the unresolved retry key even if visible failure feedback is cleared before the same payload is retried.
- Detects calendar-month clamping ambiguity and defers those local schedule cases to backend confirmation instead of allowing date drift.
- Keeps the temporary mock backend aligned by refusing to fabricate an authoritative schedule for ambiguous calendar-boundary cases.
- Generates a new Idempotency-Key when the submitted payload changes.
- Handles authentication, authorization, not-found, validation, unavailable, network, server, revision-conflict, state-conflict, and inconsistent-response states.
- Requires authoritative reload when revision or lifecycle-state conflicts are reported.
- Protects navigation while submission is in progress.
- Clears the editable draft only after a confirmed successful mutation.
- Routes successful initial creation to RNT-04 Contract Saved and Share.
- Routes successful resubmission to RNT-07 Contract Details in `WAITING_FOR_TENANT_REVIEW`.
- Keeps all rental, contract, payment, and share data simulated until real NestJS integration.

### RNT-03 Verification

- RNT-03 focused automated tests: 19 / 19 passed.
- Rentals regression tests: 43 / 43 passed.
- Complete Flutter test suite: 145 / 145 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Release APK / physical Android runtime verification: Pending.

The next active Rentals screen is:

**RNT-04 Contract Saved and Share**

RNT-04 must consume the successful backend-authoritative contract creation result already retained by the RNT-03 submission flow.

RNT-04 must not recreate the contract request, generate a new Contract Code, or fabricate share information locally.

The backend-generated Contract Code, application link, authoritative schedule-related values, contract identifier, revision, and share availability remain authoritative.

Unresolved business decisions must remain unresolved and must not be invented by Flutter.