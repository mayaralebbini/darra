# DARRA Project Status

- Last Updated: 2026-08-13 00:15 +03:00
- Project Location: D:\Development\Projects\darra
- Current Branch: main
- Overall Status: Jam3ete mobile implementation complete; DARRA mobile branding foundation implemented; Rentals implementation active with RNT-01 through RNT-07 implemented; RNT-07 documentation and focused source-control checkpoint pending
- Current Mobile Tests: 209 / 209 passed
- Flutter Analysis: No issues found
- Current Jam3ete Progress: 13 / 13 screens implemented (100%)
- Current Rentals Progress: 7 / 9 screens implemented (77.8%)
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
- RNT-04 Contract Saved and Share.
- RNT-05 Tenant Verification Request.
- RNT-06 Tenant Contract Review.
- RNT-07 Contract Details.
- RNT-07 backend-authoritative contract-details route at `/rentals/:contractId`.
- RNT-07 independent contract, latest-payments, and history loading boundaries.
- RNT-07 role-aware and lifecycle-aware presentation based on backend-returned status and permissions.
- RNT-07 complete parties, contract, property, payment-configuration, latest-six-payments, full-schedule, terms, notes, history, and termination-action surface.
- RNT-07 preserves `APPROVED` as distinct from `ACTIVE` and does not invent automatic lifecycle promotion.
- RNT-07 does not fabricate persisted payment data before contract agreement.
- RNT-07 latest-payments presentation is the latest six records, newest first, not a six-month calendar.
- RNT-07 Latest Payments rows now satisfy PAY-013 by displaying the backend-authoritative user-facing payment number, covered period, due date, amount, status, and mock payment date/time when available.
- RNT-07 distinguishes internal `paymentId` from user-facing `paymentNumber`; optional `paidAt` is accepted only for `PAID` records when available.
- RNT-07 supports the `DUE` payment state in addition to the previously implemented payment states.
- RNT-07 full payment schedule remains authoritative backend data and is not recalculated by Flutter.
- RNT-07 termination request and review actions remain delegated to RNT-08 and RNT-09.
- RNT-07 requester-side pending termination state prevents self-review and duplicate termination requests.
- RNT-07 terminated and expired contracts are presented as historical read-only records.
- RNT-07 protected authentication, authorization, and not-found failures hide contract data.
- RNT-07 payment and history failures remain section-scoped when safe to do so, with explicit Retry.
- RNT-07 supplemental protected failures escalate to the protected full-screen state.
- RNT-07 screen integration replaced the former Contract Details router placeholder without changing RNT-02, RNT-03, RNT-06, RNT-08, or RNT-09 child routes.
- Existing RNT-01 through RNT-06 behavior remains preserved.
- Shared rental property-type and payment-frequency enums remain centralized in `rental_contract_types.dart`.

Current checkpoint:

- Jam3ete screen implementation: 13 / 13.
- Jam3ete implementation progress: 100%.
- Rentals implemented screens: 7 / 9.
- Rentals implementation progress: 77.8%.
- Mobile implemented screens: 25 / 39.
- Mobile implementation progress: 64.1%.
- Overall core implemented screens: 25 / 46.
- Overall core implementation progress: 54.3%.
- RNT-07 provider-focused tests: 14 / 14 passed.
- RNT-07 screen-focused tests: 13 / 13 passed.
- RNT-07 focused provider + screen tests: 27 / 27 passed.
- Full Flutter regression suite: 209 / 209 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF working-copy warnings only.
- Android launcher icon generation: Complete.
- Android native splash generation: Complete.
- Animated MOB-01 implementation: Complete.
- Real NestJS / Dio integration: Pending.
- APK / physical-device visual verification: Pending.

Jam3ete runtime QA is intentionally deferred until a release APK is installed on a physical Android device.

This deferred runtime verification does not block development of the Rentals module.

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

Real NestJS API integration is not part of the current Flutter UI implementation checkpoint.

## 2. Current Objective

Finalize the RNT-07 Contract Details documentation and source-control checkpoint, then begin RNT-08 Request Contract Termination without reopening completed Jam3ete or completed Rentals scope unless a defect is discovered.

Approved sequence:

1. Synchronize the Project Status, Screen Tracker, API Contracts, and Changelog with the verified RNT-07 implementation.
2. Record `/rentals/:contractId` as the implemented backend-authoritative Contract Details route.
3. Record the three independent RNT-07 read boundaries:
   - `GET /api/rentals/contracts/:contractId`
   - `GET /api/rentals/contracts/:contractId/payments?limit=6`
   - `GET /api/rentals/contracts/:contractId/history`
4. Record that RNT-07 uses backend-returned role, lifecycle status, revision, relationship data, permissions, payment data, schedule data, and termination state.
5. Record that `APPROVED` remains distinct from `READY_TO_START` and `ACTIVE`; Flutter does not invent lifecycle promotion.
6. Record that pre-agreement contracts do not receive fabricated persisted payment data.
7. Record Latest 6 Payments as the latest six payment records, newest first, with supported display statuses `SCHEDULED`, `DUE`, `PROCESSING`, `PAID`, `FAILED`, `RETRYING`, and `OVERDUE`.
8. Record that the Full Payment Schedule is authoritative backend data, initially compacted to the first three rows with a same-screen full-schedule toggle.
9. Record that Payment-row navigation to MOB-11 Payment Details and related-transaction navigation to MOB-10 Transaction Details are approved workflow requirements but remain deferred cross-screen integrations until those shared screens are implemented; RNT-07 does not invent replacement routes or APIs. PDF schedule export remains unapproved.
10. Record Review & Contract History as an independent backend-loaded section.
11. Record full-screen protected failure handling for authentication, authorization, and not-found conditions.
12. Record section-scoped Retry behavior for safe Payments and History loading failures.
13. Record termination permissions:
    - `canRequestTermination` with no pending request -> RNT-08.
    - `canReviewTermination` for the other party's pending request -> RNT-09.
    - The requester cannot review their own pending request.
14. Record that `TERMINATION_REQUESTED` does not mean the contract is terminated.
15. Record terminated and expired contracts as historical read-only records.
16. Preserve RNT-08 and RNT-09 as dedicated termination screens.
17. Preserve unresolved upfront-remainder, automatic activation/renewal, and Contract Code lifecycle decisions.
18. Preserve the verified RNT-07 provider tests, screen tests, full Flutter regression suite, static analysis, and `git diff --check`.
19. Review the complete RNT-07 Git diff.
20. Create the focused RNT-07 source-control checkpoint and confirm the working tree is clean.
21. Begin RNT-08 Request Contract Termination.
22. Continue running Flutter analysis and regression tests after shared-navigation, theme, router, shell, or Rentals-state changes.
23. Build a release APK and perform final physical Android runtime verification when runtime QA time is available.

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

RNT-03 implementation and documentation are committed in:

`d330746 feat(rentals): implement RNT-03 contract review`

RNT-04 implementation and documentation are committed in:

`85d97ae feat(rentals): implement RNT-04 contract saved and share`

RNT-05 implementation and documentation are committed in:

`78a09ae feat(rentals): implement RNT-05 tenant verification`

RNT-06 implementation and documentation are committed in:

`23ab448 feat(rentals): implement RNT-06 tenant contract review`

RNT-07 implementation is verified locally and is pending its focused documentation and source-control checkpoint.

The pending RNT-07 checkpoint includes:

- `rental_contract_details_models.dart`
- `rental_contract_details_provider.dart`
- `rental_contract_details_screen.dart`
- RNT-07 provider automated tests
- RNT-07 screen automated tests
- Project documentation synchronization

`app_router.dart` is unchanged against HEAD after index refresh and is not part of the pending RNT-07 commit; the existing `/rentals/:contractId` route integration remains verified.

Verified current implementation checks before documentation:

- RNT-07 provider tests: 14 / 14 passed.
- RNT-07 screen tests: 13 / 13 passed.
- RNT-07 focused tests: 27 / 27 passed.
- Complete Flutter regression suite: 209 / 209 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF working-copy warnings only.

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
- RNT-04 Contract Saved and Share
- RNT-05 Tenant Verification Request
- RNT-06 Tenant Contract Review
- RNT-07 Contract Details

Pending Rentals screens:

- RNT-08 Request Contract Termination
- RNT-09 Review Contract Termination

### Progress

- Implemented Jam3ete screens: 13 / 13
- Jam3ete implementation progress: 100%
- Implemented Rentals screens: 7 / 9
- Rentals implementation progress: 77.8%
- Implemented mobile screens: 25 / 39
- Mobile implementation progress: 64.1%
- Implemented core screens: 25 / 46
- Overall core implementation progress: 54.3%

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


## 12E. RNT-04 - Contract Saved and Share

Route:

`/rentals/create/success`

Primary user:

Landlord after successful initial contract creation.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated successful initial-Create confirmation screen.
- Consumes the successful `RentalContractCreateResult` retained by the RNT-03 submission provider.
- Does not repeat `POST /api/rentals/contracts`.
- Does not recreate or reconstruct the submitted contract draft.
- Displays the backend-returned contract name.
- Displays the backend-returned display ID.
- Displays the backend-returned `DRAFT` lifecycle status.
- Displays the backend-returned Contract Code.
- Displays the backend-returned application link.
- Copy Contract Code action.
- Copy Application Link action.
- Native platform sharing.
- Replaceable clipboard executor for automated testing.
- Replaceable native-share executor for automated testing.
- Exact successful copy feedback:
  - `Contract Code copied.`
  - `Application link copied.`
- Tenant-verification guidance without claiming that the tenant can already see protected contract details.
- No legal or digital-signature wording.
- Contract Code unavailable state.
- Contract Code copy action disabled when the backend marks the code unavailable.
- No client-side Contract Code regeneration.
- No client-side Contract Code expiry, attempt-limit, cancellation, or concurrent-request policy.
- Safe recovery state when RNT-04 is opened without a successful Create result.
- Safe recovery does not create a contract, Contract Code, or application link.
- System-back protection prevents returning to RNT-03 after successful creation.
- Back recovery returns to Rentals Home.
- `VIEW CONTRACT` navigation to RNT-07 using the authoritative `contractId`.
- `GO TO RENTALS HOME` navigation to RNT-01.
- Successful Create result is cleared only when the user deliberately leaves RNT-04.
- Share-state feedback is cleared when leaving RNT-04.
- Shared DARRA application shell remains responsible for the page title and primary application navigation.
- English-only UI.
- Training-mode financial disclaimer.

Important workflow rule:

RNT-04 is a success-consumption screen, not another mutation screen.

The approved flow remains:

~~~text
RNT-02 Create Contract
        |
        v
RNT-03 Review Contract
        |
        | POST /api/rentals/contracts
        v
Successful RentalContractCreateResult
        |
        v
RNT-04 Contract Saved and Share
        |
        +-- View Contract -> RNT-07
        |
        +-- Rentals Home -> RNT-01
~~~

RNT-04 does not directly open RNT-05.

RNT-05 occurs later only after a tenant uses the Contract Code and the backend creates a Tenant Verification Request.

Important privacy rule:

The tenant must not see protected contract details merely by receiving or entering the Contract Code.

The landlord must first approve the username associated with the tenant-link request.

Important backend-authority rule:

The following RNT-04 values come from the successful contract-creation result and are not generated by Flutter:

- `contractId`
- `displayId`
- `contractName`
- `status`
- `revisionNumber`
- Contract Code
- Contract Code availability
- Application link
- Authoritative upfront result
- Authoritative payment schedule

Important open-decision rule:

Contract Code expiry, maximum attempts, cancellation, regeneration, and concurrent pending-request behavior remain unresolved and are not implemented as permanent Flutter behavior.

Regression hardening completed during RNT-04:

Distinct Create / Resubmit mutations now include an in-memory sequence component in addition to the timestamp when generating a new `Idempotency-Key`.

This ensures two distinct payloads cannot accidentally receive the same new key when executed within the same test-clock microsecond.

Retrying the same unresolved intentional mutation still reuses the original pending `Idempotency-Key`.

Verification:

- RNT-04 focused tests: 6 / 6 passed.
- RNT-03 focused regression tests after Idempotency-Key hardening: 19 / 19 passed.
- Complete Flutter regression suite: 151 / 151 passed.
- Flutter static analysis: No issues found.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android device runtime verification: Pending.

## 12F. RNT-05 - Tenant Verification Request

Route:

`/rentals/verification-requests/:requestId`

Primary user:

Landlord reviewing a tenant-link request created after an authenticated user submits a valid Contract Code.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated landlord-side Tenant Verification Request screen.
- Loads the verification request using the authoritative route `requestId`.
- Privacy-safe requester account presentation using:
  - Requester full name.
  - Requester username.
  - Requester initials.
  - Request status.
  - Request timestamp.
- No real profile-photo dependency.
- No `Verified ID` presentation.
- No Contract Code value display on RNT-05.
- No national-number, government-identity, OTP, SMS, or email-verification behavior.
- Safe contract summary using the authoritative:
  - `contractId`
  - `contractDisplayId`
  - `contractName`
  - `propertyName`
- No rent amount, payment schedule, terms, upfront-payment details, or other unnecessary contract-detail expansion inside the verification decision card.
- `OPEN CONTRACT` navigation to RNT-07 using the authoritative `contractId`.
- `APPROVE USERNAME` action.
- Explicit approval confirmation:
  - `Confirm that @username is the intended tenant?`
- `REJECT USERNAME` action.
- Explicit rejection confirmation:
  - `Reject this username request?`
- Optional rejection reason.
- Rejection reason normalization before mutation.
- No invented client-side rejection-reason maximum length.
- Duplicate decision protection while a mutation is in progress.
- Approve and Reject actions become unavailable after the request is processed.
- Approved read-only state.
- Rejected read-only state.
- Approval feedback explaining that the contract is ready for tenant review.
- Rejection feedback explaining that the username was not linked.
- Approval does not approve the rental contract on the tenant's behalf.
- No legal-signature or digital-signature wording.
- Permission-denied state hides requester and contract data.
- Not-found and authentication/access failures do not expose protected request data.
- Temporary-unavailable state with explicit Retry.
- Already-processed decision response triggers authoritative request reload.
- State-conflict response triggers authoritative request reload.
- Latest backend-authoritative request state replaces stale client state after conflict reload.
- Inconsistent response protection for request identity, contract identity, requester identity, request status, and expected contract lifecycle result.
- RNT-01 `TENANT VERIFICATION` Needs Attention action routes to RNT-05 using the request's authoritative `requestId`.
- Back behavior returns to Rentals Home.
- Training-mode notice.
- English-only UI.

Approved workflow:

~~~text
Tenant submits Contract Code in RNT-01
        |
        v
Backend creates Tenant Verification Request
        |
        v
Landlord sees Needs Attention / notification
        |
        v
RNT-05 Tenant Verification Request
        |
        +-- Approve Username
        |       |
        |       +-- Request -> APPROVED
        |       +-- Tenant account linked
        |       +-- Contract -> WAITING_FOR_TENANT_REVIEW
        |       +-- Tenant may later open RNT-06
        |
        +-- Reject Username
                |
                +-- Request -> REJECTED
                +-- Tenant account not linked
                +-- No contract access from this request
~~~

Important workflow rule:

RNT-05 does not occur directly after RNT-04.

RNT-04 only shares the backend-returned Contract Code / application link.

RNT-05 exists only after the tenant-side code submission creates a verification request.

Important approval rule:

Approving the username confirms only that the requesting account is the intended tenant account.

It does not approve the rental contract on the tenant's behalf.

The landlord remains on RNT-05 in an Approved read-only state.

The tenant-side contract review occurs later through RNT-06.

Important rejection rule:

Rejecting the username does not link the account and does not grant contract access.

The optional rejection reason is forwarded to the mutation boundary without inventing a Flutter-only field policy.

Contract Code reuse, regeneration, cancellation, expiry, attempt limits, and concurrent pending-request rules after rejection remain unresolved and are not fabricated by Flutter.

Important backend-authority rule:

The backend remains authoritative for:

- Request ownership.
- Object-level authorization.
- Current request status.
- Whether Approve / Reject is still allowed.
- Tenant-account linking.
- Contract lifecycle transition.
- Duplicate / stale decision protection.
- Contract Code validity and future lifecycle policy.
- Final persistence and audit behavior.

Flutter prevents a second in-flight decision locally, but no new RNT-05 `Idempotency-Key` contract was invented.

The approved backend contract instead relies on authoritative current-state validation and processed/conflict responses for stale or duplicate decisions.

Verification:

- RNT-05 provider-focused tests: 5 / 5 passed.
- RNT-05 screen-focused tests: 8 / 8 passed.
- RNT-01 Rentals Home regression / RNT-05 route integration tests: 11 / 11 passed.
- RNT-05 focused provider + screen tests: 13 / 13 passed.
- Complete Flutter regression suite: 164 / 164 passed.
- Flutter static analysis: No issues found.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android device runtime verification: Pending.

## 12G. RNT-06 - Tenant Contract Review

Route:

`/rentals/:contractId/tenant-review`

Primary user:

Successfully linked tenant whose username was approved by the landlord in RNT-05.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated tenant-side Contract Review screen.
- Loads the latest backend-authoritative tenant review by `contractId`.
- Uses the displayed backend-authoritative `revisionNumber` for tenant decisions.
- Displays `Pending Tenant Review` and the current revision number for actionable reviews.
- Displays safe landlord identity.
- Displays complete contract information for the current revision.
- Displays the complete material property snapshot from the current revision.
- Displays simulated monthly rent, payment frequency, scheduled payment amount, and upfront-payment result.
- Displays the backend-authoritative persisted payment schedule.
- Shows the first three schedule rows with an optional `VIEW FULL SCHEDULE` presentation action.
- Does not reuse the RNT-03 local `RentalSchedulePreview` as authoritative RNT-06 data.
- Displays contract terms and landlord notes.
- Displays prior tenant-review revision history.
- Preserves prior tenant Return-With-Notes text in revision history.
- Does not duplicate the current revision inside prior revision history.
- `APPROVE CONTRACT` action.
- Exact approval confirmation:
  - `Approve this contract and its simulated payment schedule?`
- Approval submits the exact displayed `revisionNumber`.
- Successful approval changes the current review to `APPROVED` and read-only.
- Successful approval opens RNT-07 Contract Details.
- Flutter does not locally promote `APPROVED` to `READY_TO_START` or `ACTIVE`.
- `RETURN WITH NOTES` action.
- Return-With-Notes input is required and must contain non-whitespace text.
- Return-With-Notes value is normalized before the mutation boundary.
- No unapproved Flutter-only maximum note length is introduced.
- Successful return changes the current review to `RETURNED_WITH_NOTES` and read-only.
- Successful return takes the tenant back to Rentals Home.
- A later landlord resubmission must create a newer revision before the tenant can decide again.
- Approved processed read-only state with `OPEN CONTRACT`.
- Returned With Notes processed read-only state while waiting for a newer landlord revision.
- Duplicate local decision prevention while Approve or Return is in progress.
- Authoritative reload after `RENTAL_REVIEW_ALREADY_PROCESSED`.
- Authoritative reload after `RENTAL_REVISION_CONFLICT`.
- Authoritative reload after `RENTAL_CONTRACT_STATE_CONFLICT`.
- Exact revision-conflict message:
  - `A newer contract revision is available. Review the latest version.`
- Authentication-required state using `AUTHENTICATION_REQUIRED`.
- Permission-denied state.
- Not-found state.
- Temporary-unavailable / network / server / unexpected failure handling.
- Authentication, authorization, and not-found failures hide protected contract data.
- Authentication-required state does not expose a normal Retry action for an expired session.
- Inconsistent-response protection for route identity, lifecycle status, revision, landlord identity, dates, amounts, property data, schedule structure, revision history, and processed permissions.
- Temporary RNT-01 synchronization after successful or authoritatively reloaded processed decisions.
- Tenant Home synchronization sets `canReviewContract` to false and removes the completed Tenant Contract Review attention item.
- Returning with notes does not fabricate landlord edit permission or landlord-only Returned With Notes attention inside the tenant's local Home store.
- RNT-01 Contract Review action opens the implemented RNT-06 route using `rental-contract-002` in the temporary training catalogue.
- English-only UI.
- Training-mode notice.
- No property-photo requirement.
- No `PREMIUM UNIT` field.
- No Security Deposit field.
- No Grace Period field.
- No legal-signature or digital-signature framing.

Approved backend boundaries:

- `GET /api/rentals/contracts/:contractId/review`
- `PATCH /api/rentals/contracts/:contractId/approve`
- `PATCH /api/rentals/contracts/:contractId/return`

Important access rule:

Contract Code knowledge alone never grants access to RNT-06.

The user must be the authenticated tenant linked through the authoritative RNT-05 verification workflow.

Important revision rule:

Approve and Return With Notes apply only to the exact latest revision being reviewed.

If the backend reports a revision or lifecycle conflict, Flutter reloads the authoritative review rather than guessing the final state.

Important schedule rule:

The RNT-06 schedule is backend-authoritative persisted data.

Flutter may collapse or expand rows for presentation, but does not recalculate or modify the returned sequence, periods, scheduled dates, amounts, or statuses.

Important upfront rule:

A non-zero upfront remainder remains an open business decision.

RNT-06 displays the backend result and does not invent a remainder-allocation policy.

Important cross-user state rule:

The temporary tenant-side RNT-01 store is synchronized only for the current tenant view.

Flutter does not pretend to mutate the landlord's separate Home state from the tenant client after Return With Notes; the landlord's Returned With Notes attention must come from the landlord's authoritative backend response.

Important duplicate-protection rule:

Flutter prevents a second in-flight RNT-06 decision locally.

No RNT-06-specific `Idempotency-Key` contract is introduced because the approved API contract does not define one.

The backend remains authoritative for latest-state validation, revision matching, transaction boundaries, audit state, and processed-review conflict protection.

Shared model hardening completed during RNT-06:

- `RentalPropertyType` and `RentalPaymentFrequency` were extracted into `rental_contract_types.dart` for reuse outside the editable RNT-02 draft.
- `rental_contract_draft.dart` re-exports the shared types to preserve compatibility with existing RNT-02 / RNT-03 code.
- `RentalPropertyType.fromApiValue(...)` and `RentalPaymentFrequency.fromMonths(...)` support backend-ready mapping without duplicating domain enums.

Verification:

- RNT-06 provider-focused tests: 9 / 9 passed.
- RNT-06 screen-focused tests: 9 / 9 passed.
- RNT-06 focused provider + screen tests: 18 / 18 passed.
- RNT-01 / RNT-05 Provider / RNT-06 focused cross-regression tests: 34 / 34 passed.
- Complete Flutter regression suite: 182 / 182 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warnings only for existing working-copy line-ending configuration.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android device runtime verification: Pending.

## 12H. RNT-07 - Contract Details

Route:

`/rentals/:contractId`

Primary user:

Authenticated landlord or tenant who is authorized by the backend to access the contract.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated backend-authoritative Contract Details screen.
- Loads contract details using the authoritative route `contractId`.
- Displays backend-returned contract name, display ID, lifecycle status, current role, and revision number.
- Preserves `APPROVED` as distinct from `READY_TO_START` and `ACTIVE`.
- Does not invent automatic lifecycle promotion.
- Displays safe landlord and tenant party information when available to the current authorized user.
- Displays the current user's role.
- Displays the material contract-information snapshot.
- Displays the complete property snapshot required by the approved Rentals scope.
- No property-photo dependency.
- No hero property-image requirement.
- Displays payment configuration when authoritative persisted payment data is available.
- Displays monthly rent, payment frequency, scheduled payment amount, upfront result, full-month coverage, remainder, and first deduction date when returned by the backend boundary.
- Does not fabricate persisted payment configuration before contract agreement.
- Displays Latest 6 Payments as the latest six payment records, newest first.
- Latest 6 Payments means six records, not six calendar months.
- Each Latest Payments row displays the user-facing payment number, covered period, due date, amount, status, and mock payment date/time when available.
- `paymentNumber` is backend-authoritative and user-facing; `paymentId` remains the internal record identifier.
- `paidAt` is optional and is not fabricated from the due/scheduled date; when present it is valid only for a `PAID` record.
- Supported payment display statuses:
  - `SCHEDULED`
  - `DUE`
  - `PROCESSING`
  - `PAID`
  - `FAILED`
  - `RETRYING`
  - `OVERDUE`
- Empty latest-payments text:
  - `No payment records are available yet.`
- Payment-row navigation to MOB-11 and related-transaction navigation to MOB-10 remain deferred cross-screen integrations until those shared screens are implemented; no substitute route is invented in RNT-07.
- Displays the backend-authoritative Full Payment Schedule.
- Initially presents the first three schedule rows with an optional same-screen full-schedule toggle.
- Does not recalculate, reorder, or fabricate the authoritative payment schedule.
- No PDF schedule-download action.
- Displays Terms & Notes.
- Displays Review & Contract History from an independent backend boundary.
- Contract history is newest first in the temporary implementation fixture.
- Main contract details have an independent loading / failure boundary.
- Latest Payments have an independent loading / failure / Retry boundary.
- Contract History has an independent loading / failure / Retry boundary.
- Authentication-required, permission-denied, and not-found failures hide protected contract data.
- Protected failures returned by supplemental Payments or History loading escalate to the protected full-screen state rather than leaving previously loaded protected data visible.
- Network, unavailable, server, and unexpected retryable failures expose Retry where applicable.
- Backend-returned permissions control visible contract actions.
- Edit action remains available only when `canEdit` is returned.
- Request Termination opens RNT-08 only when `canRequestTermination` is true and no termination request is already pending.
- Review Termination opens RNT-09 only when `canReviewTermination` is true for a pending request created by the other party.
- The termination requester cannot review their own pending request.
- A requester with a pending termination sees the pending state without a duplicate Request Termination action.
- `TERMINATION_REQUESTED` does not mean the contract is terminated.
- Terminated and expired contracts are historical read-only records.
- Training-mode notice.
- English-only UI.

Independent backend-ready read boundaries:

- `GET /api/rentals/contracts/:contractId`
- `GET /api/rentals/contracts/:contractId/payments?limit=6`
- `GET /api/rentals/contracts/:contractId/history`

Important backend-authority rule:

The backend remains authoritative for:

- Object-level authorization.
- Contract role.
- Contract lifecycle status.
- Current revision.
- Party relationship.
- Contract permissions.
- Payment configuration.
- Persisted payment records.
- User-facing payment number / reference.
- Payment due date and optional successful simulated payment timestamp.
- Payment-record status.
- Full payment schedule.
- Contract history.
- Termination request state.
- Termination action eligibility.

Flutter does not infer permanent action permission from lifecycle labels alone.

Important lifecycle rule:

`APPROVED` is displayed exactly as returned.

Flutter does not automatically convert `APPROVED` into `READY_TO_START` or `ACTIVE`.

The automatic lifecycle-transition policy remains unresolved until explicitly defined by the backend contract.

Important payment rule:

RNT-07 displays persisted payment information only when the backend boundary provides authoritative payment data.

The client does not synthesize persisted payment records or a persisted payment schedule before agreement.

Partial payment, overpayment, payment splitting, interest, penalties, and late fees remain unsupported.

Important termination rule:

RNT-07 is the contract workspace and action-entry point only.

RNT-08 remains the dedicated Request Contract Termination screen.

RNT-09 remains the dedicated Review Contract Termination screen.

RNT-07 does not implement the termination mutation itself.

Important scope rule:

MOB-11 Payment Details and MOB-10 Transaction Details remain required shared-screen integrations but are deferred until those screens are implemented. RNT-07 retains the identifiers needed for that future navigation and does not invent substitute routes or APIs. No PDF schedule export, property-photo requirement, legal-signature behavior, or unapproved financial workflow was introduced.

Implementation architecture:

- Shared rental types reused from `rental_contract_types.dart`.
- Dedicated RNT-07 domain projection in `rental_contract_details_models.dart`.
- Separate RNT-07 provider boundaries for Contract Details, Latest Payments, and Contract History.
- Temporary RNT-07 mock store consumes the current Rentals Home snapshot so the verified RNT-06 status synchronization is reflected in RNT-07 during mock-only development.
- The RNT-07 screen does not depend on the RNT-06 tenant-review model.
- RNT-07 routing replaces only the former `/rentals/:contractId` placeholder.
- Existing RNT-02 Edit, RNT-03 Edit Review, RNT-06 Tenant Review, RNT-08, and RNT-09 child routes remain preserved.

Verification:

- RNT-07 provider-focused tests: 14 / 14 passed.
- RNT-07 screen-focused tests: 13 / 13 passed.
- RNT-07 focused provider + screen tests: 27 / 27 passed.
- Complete Flutter regression suite: 209 / 209 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF working-copy warnings only.
- Router integration verified without altering the existing child-route structure.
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
- Rental tenant-verification request ownership and current status.
- Rental tenant-account linking.
- Rental tenant-review eligibility.
- Rental tenant-review revision state.
- Rental tenant-review decision permissions.
- Rental contract-details access.
- Rental contract-details permissions.
- Rental payment configuration.
- Rental persisted payment records.
- Rental payment-record status.
- Rental schedule calculation and persistence.
- Rental contract history.
- Rental termination request state.
- Rental termination action eligibility.
- Rental duplicate-submission protection.
- Concurrency validation.
- Final data persistence and audit behavior.

RNT-05 uses replaceable loader and mutation executors around a temporary in-memory verification-request store.

RNT-06 uses replaceable review loader, Approve executor, and Return-With-Notes executor boundaries around a temporary in-memory tenant-review store.

RNT-06 consumes a separate authoritative tenant-review domain model rather than the editable RNT-02 draft or the RNT-03 local schedule-preview model.

Processed RNT-06 decisions temporarily synchronize the current tenant's RNT-01 Home store so the contract status and Needs Attention state remain consistent during mock-only development.

That temporary client synchronization does not fabricate the other party's independent Home state.

RNT-07 uses three independent replaceable loader boundaries:

- Contract Details.
- Latest Payments.
- Contract History.

RNT-07 consumes its own contract-details domain projection rather than coupling the screen to the RNT-06 tenant-review model.

During mock-only development, the temporary RNT-07 store reads the current Rentals Home snapshot so verified RNT-06 status synchronization is visible in RNT-07 without duplicating contract lifecycle state.

Payments and History can fail independently from the main Contract Details boundary when the failure is safe to present section-locally.

Authentication, authorization, and not-found failures remain protected and hide contract data.

These boundaries are intentionally structured so the mock transport can later be replaced by Dio / NestJS integration without moving backend-authoritative business rules into the screen.

Mock stores must not be treated as the final production data source.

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

### RNT-05 Tenant Verification Request

Approved RNT-05 endpoints include:

- `GET /api/rentals/link-requests/:requestId`
- `PATCH /api/rentals/link-requests/:requestId/approve`
- `PATCH /api/rentals/link-requests/:requestId/reject`

The RNT-05 GET response is privacy-safe and contains only the requester account context and safe contract summary required for the landlord's username decision.

Approve must remain backend-authoritative for:

- Request ownership.
- Object-level authorization.
- Latest request status.
- Tenant-account linking.
- Contract transition to `WAITING_FOR_TENANT_REVIEW`.
- Duplicate / stale decision protection.
- Persistence and audit behavior.

Reject must not link the tenant account.

An optional rejection reason is supported.

Flutter does not invent an RNT-05-specific `Idempotency-Key` contract where the approved API contract does not define one.

Already-processed and lifecycle/state-conflict responses require authoritative reload rather than a locally fabricated final state.

### RNT-06 Tenant Contract Review

Approved RNT-06 endpoints include:

- `GET /api/rentals/contracts/:contractId/review`
- `PATCH /api/rentals/contracts/:contractId/approve`
- `PATCH /api/rentals/contracts/:contractId/return`

The RNT-06 GET response returns the latest backend-authoritative tenant-review revision to the successfully linked tenant, including the contract, property snapshot, authoritative schedule, revision history, and current permissions.

Approve and Return With Notes must submit the exact displayed `revisionNumber`.

The backend must enforce linked-tenant object authorization, latest-state validation, latest-revision matching, processed-review conflict protection, persistence, transaction boundaries, and audit behavior.

`AUTHENTICATION_REQUIRED`, `RENTAL_REVIEW_FORBIDDEN`, not-found, temporary-unavailable, already-processed, revision-conflict, and contract-state-conflict responses remain part of the approved RNT-06 boundary.

No RNT-06-specific `Idempotency-Key` contract has been introduced.

### RNT-07 Contract Details

Approved RNT-07 read endpoints include:

- `GET /api/rentals/contracts/:contractId`
- `GET /api/rentals/contracts/:contractId/payments?limit=6`
- `GET /api/rentals/contracts/:contractId/history`

The main Contract Details response remains backend-authoritative for contract identity, role, status, revision, parties, contract information, property information, payment configuration, full schedule, current termination summary, and current permissions.

The Latest Payments response returns at most six latest payment records ordered newest first. Each record must provide a backend-authoritative user-facing payment number, covered period, due date, amount, status, and optional mock payment timestamp when available.

The History response returns the contract's review and lifecycle history required by the RNT-07 presentation.

Authentication, authorization, object-level access, current permissions, payment-state correctness, schedule persistence, history integrity, and termination eligibility remain backend responsibilities.

RNT-07 itself does not define the shared Payment Details or Transaction Details read contracts; those belong to MOB-11 / MOB-10 and remain pending shared-module contracts. RNT-07 also does not define a PDF schedule-export endpoint or termination mutation endpoint.

RNT-08 and RNT-09 API contracts remain documented in `05_API_CONTRACTS.md` and backend implementation remains pending.

## 15. Quality Verification

Latest verified date:

2026-08-13

- RNT-01 Rentals Home focused tests: 11 / 11 passed.
- RNT-02 Create / Edit Contract Profile focused tests: 13 / 13 passed.
- RNT-01 Returned With Notes -> RNT-02 Edit navigation: Passed.
- RNT-03 Review Contract focused tests: 19 / 19 passed.
- RNT-04 Contract Saved and Share focused tests: 6 / 6 passed.
- RNT-05 Tenant Verification provider-focused tests: 5 / 5 passed.
- RNT-05 Tenant Verification screen-focused tests: 8 / 8 passed.
- RNT-05 focused provider + screen tests: 13 / 13 passed.
- RNT-06 Tenant Contract Review provider-focused tests: 9 / 9 passed.
- RNT-06 Tenant Contract Review screen-focused tests: 9 / 9 passed.
- RNT-06 focused provider + screen tests: 18 / 18 passed.
- RNT-07 Contract Details provider-focused tests: 14 / 14 passed.
- RNT-07 Contract Details screen-focused tests: 13 / 13 passed.
- RNT-07 focused provider + screen tests: 27 / 27 passed.
- Complete Flutter regression suite: 209 / 209 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF working-copy warnings only.

Latest RNT-07 verification:

~~~text
flutter test test/rental_contract_details_provider_test.dart test/rental_contract_details_screen_test.dart
01:26 +27: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 71.6s)

flutter test
00:52 +209: All tests passed!

git diff --check
# Windows LF/CRLF working-copy warnings were informational only.
# No whitespace errors were reported.
~~~

Verified RNT-07 edge cases:

- RNT-07 preserves the synchronized RNT-06 `APPROVED` status and does not locally promote it to `ACTIVE`.
- Pre-agreement contracts do not receive fabricated persisted payment configuration.
- Latest Payments returns at most six records and keeps newest-first ordering.
- Every Latest Payments row requires a non-empty user-facing `paymentNumber`.
- PAY-013 UI coverage verifies payment number, covered period, due date, amount, status, and `paidAt` when available.
- `DUE` is supported as the state for an arrived scheduled due date.
- A non-`PAID` payment carrying `paidAt` is rejected as inconsistent; a `PAID` record may carry the optional timestamp.
- `APPROVED` mock payment records remain `SCHEDULED` until an authoritative lifecycle/payment state supports another status.
- Payments failure remains section-scoped when safe and does not discard successful main Contract Details data.
- History failure remains section-scoped when safe and does not discard successful main Contract Details data.
- Contract history is presented newest first in the temporary fixture and includes safe contract-created, tenant-linked, and tenant-review events.
- Authentication-required loading hides protected contract data and exposes no normal Retry action.
- Permission-denied and not-found loading hide protected contract data.
- Supplemental protected failures are escalated to the protected screen state.
- More than six Latest Payment records from the boundary are rejected as inconsistent.
- Blank route contract IDs are rejected before a backend loader call.
- Full Payment Schedule can expand from the compact first-three-row view without recalculation.
- The termination requester cannot review their own pending request.
- RNT-08 and RNT-09 navigation actions remain separate from RNT-07.
- Terminated contracts are historical read-only.
- The former RNT-07 router placeholder was replaced by the real screen while preserving all existing contract child routes.
- The complete Flutter regression suite remains green after RNT-07 router integration.

Historical RNT-03 edge-case verification retained from the RNT-03 checkpoint:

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

Historical RNT-04 verification retained from the RNT-04 checkpoint:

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

Latest RNT-05 verification:

~~~text
flutter test test\rental_tenant_verification_provider_test.dart
00:09 +5: All tests passed!

flutter test test\rental_tenant_verification_screen_test.dart
00:06 +8: All tests passed!

flutter analyze lib\core\router\app_router.dart lib\features\rentals\presentation\screens\rental_tenant_verification_screen.dart
Analyzing 2 items...
No issues found! (ran in 19.5s)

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

Verified RNT-05 edge cases:

- Pending verification request loads using the authoritative `requestId`.
- RNT-05 renders only the approved privacy-safe requester and contract-summary fields.
- Contract Code value, `Verified ID`, and real-profile-photo dependency are absent.
- Approve requires explicit username confirmation.
- A successful Approve decision becomes read-only and cannot be submitted again.
- Reject supports an optional reason and forwards its normalized value.
- A successful Reject decision becomes read-only and cannot be submitted again.
- Permission-denied loading hides requester and contract data.
- Temporary-unavailable loading supports explicit Retry.
- Already-processed decision responses trigger an authoritative request reload.
- RNT-01 Tenant Verification action routes with `rental-link-request-001`.
- RNT-05 `OPEN CONTRACT` navigation uses the authoritative `contractId`.
- RNT-05 does not navigate the landlord to RNT-06 after Approve.
- Flutter does not invent OTP, SMS, email, government-identity, legal-signature, or digital-signature behavior.

Latest RNT-06 verification:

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

Verified RNT-06 edge cases:

- Pending tenant review loads using the authoritative contract ID and revision number.
- RNT-06 displays the approved complete contract, property, payment, schedule, terms, notes, and revision-history surface.
- Property Photo, `PREMIUM UNIT`, Security Deposit, Grace Period, and Arabic UI text are absent.
- The schedule initially presents the first three authoritative rows and can expand the full returned schedule without recalculation.
- Approve requires the exact confirmation and submits the displayed revision number.
- Successful Approve becomes read-only, synchronizes the tenant Home state, removes Contract Review attention, and opens RNT-07.
- Return With Notes requires non-whitespace text, normalizes the note, becomes read-only, synchronizes the tenant Home state, and returns to Rentals Home.
- Return With Notes does not fabricate landlord edit permission or landlord-only Returned With Notes attention in the tenant's local Home store.
- A revision conflict reloads the newer authoritative revision and displays the exact stale-revision message.
- Already-processed and contract-state conflicts reload authoritative read-only state.
- Permission-denied loading hides protected contract data.
- Expired-session `AUTHENTICATION_REQUIRED` loading hides protected contract data, displays `Session Required`, and does not expose a normal Retry action.
- Duplicate in-flight tenant decisions are blocked locally.
- RNT-01 Contract Review navigation opens the implemented RNT-06 screen.
- The complete Flutter regression suite remains green after RNT-06 integration.

Previously verified Rentals edge cases remain preserved:

- Distinct Create / Resubmit submissions receive unique newly generated Idempotency-Keys even when created within the same test-clock microsecond.
- Retrying the same unresolved intentional mutation continues to reuse its original pending Idempotency-Key.
- RNT-04 does not repeat the successful RNT-03 Create mutation.
- RNT-04 uses the backend-returned Contract Code and application link without locally generating replacements.
- RNT-04 safely recovers when its successful Create result is unavailable.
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

The completed Rentals implementation currently includes:

- RNT-01 Rentals Home.
- RNT-02 Create / Edit Contract Profile.
- RNT-03 Review Contract.
- RNT-04 Contract Saved and Share.
- RNT-05 Tenant Verification Request.
- RNT-06 Tenant Contract Review.
- RNT-07 Contract Details.

RNT-07 implementation, routing, backend-authoritative read boundaries, PAY-013 payment-row presentation, payment/history separation, protected-data handling, permission-driven contract actions, termination navigation readiness, static analysis, focused automated testing, and full Flutter regression verification are complete for the current screen scope. MOB-11 Payment Details and MOB-10 Transaction Details remain deferred shared-screen integration dependencies.

Current verified test state:

- RNT-07 provider-focused tests: 14 / 14 passed.
- RNT-07 screen-focused tests: 13 / 13 passed.
- RNT-07 focused provider + screen tests: 27 / 27 passed.
- Full Flutter tests: 209 / 209 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF working-copy warnings only.

Final visual runtime QA for the launcher icon, native splash, animated splash, Jam3ete module, and current Rentals implementation remains pending on a physical Android device using a release APK.

This runtime QA is intentionally deferred and does not block continued Flutter development.

The next active implementation screen is RNT-08 Request Contract Termination.

Real NestJS API integration remains pending and will be handled in the backend integration phase.

iOS compilation and simulator testing require macOS with Xcode and are not part of the current Windows development environment.

## 18. Next Development Phase

### Continue Rentals Mobile Module

Current Rentals status:

- RNT-01 Rentals Home: Implemented.
- RNT-02 Create / Edit Contract Profile: Implemented.
- RNT-03 Review Contract: Implemented.
- RNT-04 Contract Saved and Share: Implemented.
- RNT-05 Tenant Verification Request: Implemented.
- RNT-06 Tenant Contract Review: Implemented.
- RNT-07 Contract Details: Implemented.
- Rentals implemented screens: 7 / 9.
- Rentals implementation progress: 77.8%.
- RNT-07 provider-focused tests: 14 / 14 passed.
- RNT-07 screen-focused tests: 13 / 13 passed.
- RNT-07 focused provider + screen tests: 27 / 27 passed.
- Full Flutter regression suite: 209 / 209 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

The next active Rentals screen is:

**RNT-08 Request Contract Termination**

Before implementing RNT-08:

- Review the approved RNT-08 Screen Details and supplied design.
- Preserve RNT-07 as the backend-authoritative contract workspace and action-entry point.
- Enter RNT-08 only when the backend-returned RNT-07 permissions allow `canRequestTermination`.
- Do not allow a duplicate termination request when a pending request already exists.
- Preserve the rule that a termination request alone does not terminate the contract.
- Preserve RNT-09 as the other party's dedicated termination-review screen.
- Preserve backend authority for request ownership, current request status, object-level authorization, eligibility, concurrency, and final contract lifecycle mutation.
- Do not invent termination cancellation, expiry, auto-approval, fee, penalty, or financial-settlement behavior unless explicitly defined in the approved contract.
- Preserve unresolved upfront-remainder, automatic activation/renewal, and Contract Code lifecycle rules.
- Keep all rental and financial information simulated until real NestJS integration.

## 19. Current Documentation Checkpoint

The Jam3ete implementation documentation remains synchronized through ASC-13.

The DARRA mobile branding foundation and Rentals routing/API foundation remain established.

The current completed implementation checkpoint is RNT-07 Contract Details.

Current documented state:

- ASC-01 through ASC-13 are implemented.
- Jam3ete mobile screen implementation is 13 / 13 (100%).
- RNT-01 Rentals Home is implemented.
- RNT-02 Create / Edit Contract Profile is implemented.
- RNT-03 Review Contract is implemented.
- RNT-04 Contract Saved and Share is implemented.
- RNT-05 Tenant Verification Request is implemented.
- RNT-06 Tenant Contract Review is implemented.
- RNT-07 Contract Details is implemented.
- Rentals mobile screen implementation is 7 / 9 (77.8%).
- Mobile implemented screens are 25 / 39 (64.1%).
- Overall core implemented screens are 25 / 46 (54.3%).
- RNT-07 provider-focused tests are 14 / 14 passed.
- RNT-07 screen-focused tests are 13 / 13 passed.
- RNT-07 focused provider + screen tests are 27 / 27 passed.
- Full Flutter regression suite is 209 / 209 passed.
- Flutter static analysis reports no issues.
- `git diff --check` reports no whitespace errors.
- Jam3ete and Rentals screens remain API Pending until real NestJS integration is completed.
- Final release APK / physical Android runtime verification remains pending.
- No active technical blocker exists.

Current documentation objective:

1. Synchronize all RNT-07 documentation with the verified implementation.
2. Record `/rentals/:contractId` as the implemented Contract Details route.
3. Record the independent Contract Details, Latest Payments, and Contract History API boundaries.
4. Record role-aware and lifecycle-aware backend-authoritative status and permissions.
5. Record that `APPROVED` remains distinct from `ACTIVE`.
6. Record pre-agreement protection against fabricated persisted payment data.
7. Record Latest 6 Payments as latest six records, newest first.
8. Record supported payment presentation states.
9. Record authoritative Full Payment Schedule presentation and same-screen expansion.
10. Record MOB-11 Payment Details and MOB-10 Transaction Details as deferred cross-screen integrations required by the approved workflow, while keeping PDF schedule export unapproved.
11. Record independent Payments and History failure / Retry behavior.
12. Record protected-data hiding for authentication, authorization, and not-found failures.
13. Record RNT-08 and RNT-09 termination navigation rules and self-review prevention.
14. Record terminated and expired contract historical read-only behavior.
15. Preserve unresolved upfront-remainder, automatic activation/renewal, and Contract Code lifecycle decisions.
16. Review the final RNT-07 Git diff.
17. Create the focused RNT-07 source-control checkpoint.
18. Confirm the working tree is clean.
19. Begin RNT-08 Request Contract Termination.
20. Perform deferred APK / physical-device runtime QA when appropriate.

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

RNT-07 Contract Details

### Verified Date

2026-08-13

### Status

Implementation Completed and Automated Tests Passed

### Verification

- RNT-07 contract-details domain model complete.
- RNT-07 independent Contract Details, Latest Payments, and Contract History provider boundaries complete.
- Temporary RNT-07 mock store complete for training UI development.
- Authoritative route `contractId` loading complete.
- Backend-authoritative status, role, revision, party, permission, payment, schedule, history, and termination-state presentation complete.
- `APPROVED` remains distinct from `ACTIVE`.
- Pre-agreement persisted-payment fabrication protection complete.
- Parties section complete.
- Contract & Property section complete.
- Payment Configuration section complete.
- Latest 6 Payments section complete.
- Latest Payments newest-first validation complete.
- Supported payment status presentation complete, including `DUE`.
- Latest Payments empty state complete.
- Full Payment Schedule compact / expanded presentation complete.
- Authoritative schedule no-recalculation rule preserved.
- Terms & Notes presentation complete.
- Review & Contract History presentation complete.
- Payments section independent failure / Retry handling complete.
- History section independent failure / Retry handling complete.
- Authentication-required protected-data hiding complete.
- Permission-denied protected-data hiding complete.
- Not-found protected-data hiding complete.
- Supplemental protected-failure escalation complete.
- Request Termination navigation readiness complete.
- Review Termination navigation readiness complete.
- Pending requester self-review prevention complete.
- Duplicate termination-request action prevention while pending complete.
- Historical terminated / expired read-only behavior complete.
- MOB-11 Payment Details and MOB-10 Transaction Details navigation remain deferred cross-screen integrations; RNT-07 does not invent substitute routes while those shared screens are pending.
- No PDF schedule-export action introduced.
- No property-photo requirement introduced.
- No unapproved payment or legal-signature workflow introduced.
- RNT-07 router integration complete.
- Existing RNT-02 Edit, RNT-03 Edit Review, RNT-06 Tenant Review, RNT-08, and RNT-09 child routes preserved.
- RNT-07 provider-focused tests: 14 / 14 passed.
- RNT-07 screen-focused tests: 13 / 13 passed.
- RNT-07 focused provider + screen tests: 27 / 27 passed.
- Complete Flutter regression suite: 209 / 209 passed.
- Flutter analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF working-copy warnings only.
- Real NestJS backend implementation remains pending.
- Release APK / physical Android device runtime verification remains pending.
- RNT-07 focused Git commit remains pending until final documentation and diff review are complete.

## 22. Current Screen Checkpoint

- Current Completed Implementation Screen: RNT-08 Request Contract Termination
- Next Rentals Screen: RNT-09 Review Contract Termination
- Jam3ete Implemented Screens: 13 / 13
- Jam3ete Screen Implementation: 100%
- Rentals Implemented Screens: 8 / 9
- Rentals Screen Implementation: 88.9%
- Mobile Implemented Screens: 26 / 39
- Mobile Implementation: 66.7%
- Total Core Implemented Screens: 26 / 46
- Total Core Implementation: 56.5%
- RNT-08 Provider Tests: 13 / 13 passed
- RNT-08 Screen Tests: 7 / 7 passed
- RNT-08 Real Router Regression Tests: 2 / 2 passed
- RNT-08 Focused Tests: 22 / 22 passed
- Full Flutter Tests: 231 / 231 passed
- Flutter Analysis: No issues found
- Current Backend Connection: Mock / API Pending
- Physical Android Runtime Verification: Pending


- Current Technical Blocker: None

Current Rentals status:

- RNT-01 Rentals Home: Implemented.
- RNT-02 Create / Edit Contract Profile: Implemented.
- RNT-03 Review Contract: Implemented.
- RNT-04 Contract Saved and Share: Implemented.
- RNT-05 Tenant Verification Request: Implemented.
- RNT-06 Tenant Contract Review: Implemented.
- RNT-07 Contract Details: Implemented.
- RNT-08 Request Contract Termination: Implemented.
- Rentals implemented screens: 8 / 9.
- Rentals implementation progress: 88.9%.
- RNT-08 provider-focused tests: 13 / 13 passed.
- RNT-08 screen-focused tests: 7 / 7 passed.
- RNT-08 real-router regression tests: 2 / 2 passed.
- RNT-08 focused provider + screen + router tests: 22 / 22 passed.
- Full Flutter regression suite: 231 / 231 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

### RNT-07 Implementation Checkpoint

RNT-07 Contract Details is implemented as the backend-authoritative contract workspace for an authenticated landlord or tenant with object-level access to the contract.

Implemented behavior:

- Uses `/rentals/:contractId`.
- Consumes the authoritative contract ID from the route.
- Loads the main contract through a replaceable Contract Details loader boundary.
- Loads Latest Payments through an independent loader boundary.
- Loads Contract History through an independent loader boundary.
- Displays backend-authoritative contract name, display ID, role, status, and revision number.
- Preserves `APPROVED` without locally converting it to `ACTIVE`.
- Displays landlord and tenant party information when available.
- Displays contract and property information.
- Displays persisted payment configuration only when authoritative data is available.
- Does not fabricate persisted payment data before agreement.
- Displays the latest six payment records rather than a six-month calendar.
- Keeps Latest Payments newest first.
- Supports `SCHEDULED`, `DUE`, `PROCESSING`, `PAID`, `FAILED`, `RETRYING`, and `OVERDUE` payment presentation states.
- Displays `No payment records are available yet.` when no latest payment records are returned.
- Displays the authoritative full payment schedule.
- Shows the first three schedule rows first and can expand the full schedule on the same screen.
- Does not recalculate authoritative schedule rows.
- Displays terms, notes, and review / contract history.
- Keeps safe Payments and History failures section-scoped with Retry.
- Hides protected contract data for authentication, authorization, and not-found failures.
- Escalates supplemental protected failures to the protected full-screen state.
- Opens RNT-08 only when backend permissions allow a new termination request.
- Opens RNT-09 only when backend permissions allow the current user to review the other party's pending termination request.
- Prevents the termination requester from reviewing their own request.
- Does not treat a pending termination request as a terminated contract.
- Presents terminated and expired contracts as historical read-only.
- Keeps MOB-11 Payment Details and MOB-10 Transaction Details navigation as deferred shared-screen integrations until those screens are implemented; no substitute route is introduced.
- Does not introduce PDF schedule export.
- Does not introduce a property-photo dependency.
- Does not invent unresolved automatic activation, upfront-remainder, or Contract Code lifecycle rules.
- Keeps contract and financial data simulated until real NestJS integration.

### RNT-07 Verification

- RNT-07 provider-focused automated tests: 14 / 14 passed.
- RNT-07 screen-focused automated tests: 13 / 13 passed.
- RNT-07 focused provider + screen tests: 27 / 27 passed.
- Complete Flutter test suite: 209 / 209 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF working-copy warnings only.
- Real NestJS API integration: Pending.
- Release APK / physical Android runtime verification: Pending.


### RNT-08 Implementation Checkpoint

RNT-08 Request Contract Termination is implemented as the dedicated termination-request workflow entered from RNT-07 only when backend-authoritative permissions allow the current user to create a new request.

Implemented behavior:

- Uses `/rentals/:contractId/termination/request`.
- Replaces the former RNT-08 placeholder route with the real Request Contract Termination screen.
- Loads the authoritative contract context using the route `contractId`.
- Displays the contract name, display ID, current user role, contract status, and other party when available.
- Uses backend-authoritative `canRequestTermination` and pending-termination state.
- Prevents creation when an authoritative pending termination request already exists.
- Requires a meaningful non-whitespace termination reason.
- Normalizes the reason before submission.
- Requires explicit confirmation before sending the request.
- Prevents duplicate in-flight submissions.
- Uses an `Idempotency-Key` for the termination-request mutation.
- Reuses the same Idempotency-Key when retrying the same unresolved intentional request.
- Generates a new Idempotency-Key when the user deliberately submits a different reason.
- Creates a Pending termination request only.
- Treats `TERMINATION_REQUESTED` as a pending contract state, not as a terminated contract.
- Does not allow the requester to review their own request.
- Leaves the other party's Approve / Reject decision to RNT-09.
- Synchronizes the current user's temporary Rentals state after successful mock submission.
- Does not fabricate a Needs Attention item for the other party inside the requester's local mock state.
- Handles authentication, authorization, not-found, validation, already-pending, state-conflict, network, unavailable, server, and inconsistent-response failures.
- Supports safe retry for retryable submission failures.
- Returns to RNT-07 Contract Details after successful request creation.
- Warns before discarding an entered but unsent reason.
- Keeps the workflow explicitly training-only and simulated.
- Does not introduce automatic termination, auto-approval, timeout, cancellation, effective-date, fee, penalty, settlement, legal-signature, or digital-signature behavior.
- Keeps all final lifecycle and permission decisions backend-authoritative.

RNT-08 backend-ready mutation boundary:

- `POST /api/rentals/contracts/:contractId/termination-requests`
- Authenticated JWT context determines the requesting user.
- Request body contains the normalized termination `reason`.
- The request uses `Idempotency-Key`.
- Successful creation returns a termination `requestId`, `PENDING` request status, `TERMINATION_REQUESTED` contract status, requester role, and request timestamp.
- Real NestJS / Dio integration remains pending.

### RNT-08 Verification

- RNT-08 provider-focused automated tests: 13 / 13 passed.
- RNT-08 screen widget tests: 7 / 7 passed.
- Real Rentals router regression tests: 2 / 2 passed.
- RNT-08 focused provider + screen + router regression: 22 / 22 passed.
- Complete Flutter regression suite: 231 / 231 passed.
- Flutter static analysis: No issues found.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

The next active Rentals screen is:

**RNT-09 Review Contract Termination**