# DARRA Project Status

- Last Updated: 2026-08-12 09:00 +03:00
- Project Location: D:\Development\Projects\darra
- Current Branch: main
- Overall Status: Jam3ete mobile implementation complete; DARRA mobile branding foundation implemented; Rentals implementation active with RNT-01 through RNT-05 complete
- Current Mobile Tests: 164 / 164 passed
- Flutter Analysis: No issues found
- Current Jam3ete Progress: 13 / 13 screens implemented (100%)
- Current Rentals Progress: 5 / 9 screens implemented (55.6%)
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
- RNT-02 create-mode contract draft flow.
- RNT-02 backend-authoritative edit-load flow for Returned With Notes.
- RNT-01 Returned With Notes navigation to RNT-02 Edit.
- RNT-03 create and resubmit review/submission boundary.
- RNT-03 duplicate-submit and idempotency handling.
- RNT-03 month-end schedule ambiguity protection.
- RNT-03 authoritative-reload handling for revision/lifecycle conflicts.
- RNT-04 consumption of the successful RNT-03 Create result without a second Create request.
- Backend-authoritative Contract Code and application-link display in RNT-04.
- RNT-04 copy, native-share, unavailable-code, recovery, back-navigation, Rentals Home, and Contract Details behavior.
- Idempotency-Key uniqueness hardening for distinct Rental Create / Resubmit requests.
- RNT-05 landlord-side username verification using the authoritative verification-request ID.
- RNT-05 privacy-safe requester and contract-summary loading.
- RNT-05 Approve Username and Reject Username decision flows.
- Optional rejection reason forwarding without inventing a client-side length policy.
- RNT-05 read-only Approved and Rejected states.
- Protected-data hiding for authorization and request-access failures.
- Authoritative request reload after already-processed or lifecycle/state conflicts.
- RNT-01 Needs Attention navigation to RNT-05 using the authoritative `requestId`.
- RNT-05 Contract Details navigation using the authoritative `contractId`.

Current checkpoint:

- Jam3ete screen implementation: 13 / 13.
- Jam3ete implementation progress: 100%.
- Rentals implemented screens: 5 / 9.
- Rentals implementation progress: 55.6%.
- Mobile implemented screens: 23 / 39.
- Mobile implementation progress: 59.0%.
- Overall core implemented screens: 23 / 46.
- Overall core implementation progress: 50.0%.
- RNT-05 provider-focused tests: 5 / 5 passed.
- RNT-05 screen-focused tests: 8 / 8 passed.
- RNT-01 Rentals Home regression / RNT-05 route integration tests: 11 / 11 passed.
- Full Flutter regression suite: 164 / 164 passed.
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

Finalize the RNT-05 Tenant Verification Request documentation and source-control checkpoint, then begin RNT-06 Tenant Contract Review without reopening completed Jam3ete or completed Rentals scope unless a defect is discovered.

Approved sequence:

1. Synchronize the Project Status, Screen Tracker, API Contracts, and Changelog with the verified RNT-05 implementation.
2. Record the landlord-side username-verification boundary and the authoritative `requestId` route.
3. Record the privacy-safe RNT-05 response surface: requester username/basic account details, request status/time, and safe contract summary only.
4. Record that RNT-05 does not perform OTP, SMS, email, national-number, government-identity, legal-signature, or digital-signature verification.
5. Record Approve Username, Reject Username, optional rejection reason, and read-only processed states.
6. Record protected-data hiding for unauthorized / inaccessible requests.
7. Record authoritative reload behavior for already-processed and state-conflict responses.
8. Record that RNT-05 approval makes the contract eligible for the tenant-side RNT-06 review flow but does not navigate the landlord to RNT-06.
9. Record RNT-01 -> RNT-05 navigation and RNT-05 -> RNT-07 Contract Details navigation.
10. Preserve unresolved Contract Code expiry, attempt-limit, regeneration, cancellation, and concurrent-request decisions.
11. Review the complete RNT-05 Git diff.
12. Run `git diff --check`.
13. Preserve the verified `flutter analyze` and `flutter test` results.
14. Create the focused RNT-05 source-control checkpoint.
15. Confirm the working tree is clean.
16. Begin RNT-06 Tenant Contract Review.
17. Continue running Flutter analysis and regression tests after shared-navigation, theme, router, shell, or Rentals-state changes.
18. Build a release APK when runtime QA time is available.
19. Perform final runtime verification on a physical Android device.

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

RNT-05 implementation is verified locally and is pending its focused documentation and source-control checkpoint.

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

Pending Rentals screens:

- RNT-06 Tenant Contract Review
- RNT-07 Contract Details
- RNT-08 Request Contract Termination
- RNT-09 Review Contract Termination

### Progress

- Implemented Jam3ete screens: 13 / 13
- Jam3ete implementation progress: 100%
- Implemented Rentals screens: 5 / 9
- Rentals implementation progress: 55.6%
- Implemented mobile screens: 23 / 39
- Mobile implementation progress: 59.0%
- Implemented core screens: 23 / 46
- Overall core implementation progress: 50.0%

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
- Rental schedule calculation and persistence.
- Rental duplicate-submission protection.
- Concurrency validation.
- Final data persistence and audit behavior.

RNT-05 uses replaceable loader and mutation executors around a temporary in-memory verification-request store.

Those boundaries are intentionally structured so the mock transport can later be replaced by Dio / NestJS integration without moving backend-authoritative business rules into the screen.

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

RNT-06 through RNT-09 API contracts remain documented in `05_API_CONTRACTS.md` and backend implementation remains pending.

## 15. Quality Verification

Latest verified date:

2026-08-12

- RNT-01 Rentals Home focused tests: 11 / 11 passed.
- RNT-02 Create / Edit Contract Profile focused tests: 13 / 13 passed.
- RNT-01 Returned With Notes -> RNT-02 Edit navigation: Passed.
- RNT-03 Review Contract focused tests: 19 / 19 passed.
- RNT-04 Contract Saved and Share focused tests: 6 / 6 passed.
- RNT-05 Tenant Verification provider-focused tests: 5 / 5 passed.
- RNT-05 Tenant Verification screen-focused tests: 8 / 8 passed.
- RNT-05 focused provider + screen tests: 13 / 13 passed.
- RNT-01 Rentals Home regression / RNT-05 route integration tests: 11 / 11 passed.
- Complete Flutter regression suite: 164 / 164 passed.
- Flutter static analysis: No issues found.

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

RNT-05 implementation, routing, privacy-safe data handling, Approve / Reject behavior, processed read-only states, conflict reload behavior, static analysis, focused automated testing, RNT-01 route integration testing, and full Flutter regression verification are complete.

Current verified test state:

- RNT-05 provider-focused tests: 5 / 5 passed.
- RNT-05 screen-focused tests: 8 / 8 passed.
- RNT-05 focused provider + screen tests: 13 / 13 passed.
- RNT-01 Rentals Home regression / RNT-05 route integration tests: 11 / 11 passed.
- Full Flutter tests: 164 / 164 passed.
- Flutter static analysis: No issues found.

Final visual runtime QA for the launcher icon, native splash, animated splash, Jam3ete module, and current Rentals implementation remains pending on a physical Android device using a release APK.

This runtime QA is intentionally deferred and does not block continued Flutter development.

The next active implementation screen is RNT-06 Tenant Contract Review.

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
- Rentals implemented screens: 5 / 9.
- Rentals implementation progress: 55.6%.
- RNT-05 provider-focused tests: 5 / 5 passed.
- RNT-05 screen-focused tests: 8 / 8 passed.
- RNT-05 focused provider + screen tests: 13 / 13 passed.
- RNT-01 Rentals Home regression / RNT-05 route integration tests: 11 / 11 passed.
- Full Flutter regression suite: 164 / 164 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

The next active Rentals screen is:

**RNT-06 Tenant Contract Review**

Before implementing RNT-06:

- Review the approved RNT-06 Screen Details and supplied design.
- Preserve the two-stage tenant-linking workflow already completed through RNT-05.
- RNT-06 is tenant-side and is available only after authoritative landlord approval of the tenant username.
- Load the full contract review from the backend-authoritative tenant-review endpoint / boundary.
- Preserve the tenant's independent decision to approve the contract or return it with notes.
- Do not treat RNT-05 username approval as tenant approval of the rental contract.
- Do not introduce legal-signature or digital-signature behavior.
- Preserve Returned With Notes navigation back into the approved RNT-02 Edit -> RNT-03 Review / Resubmit flow.
- Preserve backend authority for tenant access, contract lifecycle, revision state, review eligibility, duplicate protection, and final mutation consistency.
- Do not invent unresolved Contract Code lifecycle decisions while implementing RNT-06.
- Keep all rental and financial information simulated until real NestJS integration.

## 19. Current Documentation Checkpoint

The Jam3ete implementation documentation remains synchronized through ASC-13.

The DARRA mobile branding foundation and Rentals routing/API foundation remain established.

The current completed implementation checkpoint is RNT-05 Tenant Verification Request.

Current documented state:

- ASC-01 through ASC-13 are implemented.
- Jam3ete mobile screen implementation is 13 / 13 (100%).
- RNT-01 Rentals Home is implemented.
- RNT-02 Create / Edit Contract Profile is implemented.
- RNT-03 Review Contract is implemented.
- RNT-04 Contract Saved and Share is implemented.
- RNT-05 Tenant Verification Request is implemented.
- Rentals mobile screen implementation is 5 / 9 (55.6%).
- Mobile implemented screens are 23 / 39 (59.0%).
- Overall core implemented screens are 23 / 46 (50.0%).
- RNT-05 provider-focused tests are 5 / 5 passed.
- RNT-05 screen-focused tests are 8 / 8 passed.
- RNT-05 focused provider + screen tests are 13 / 13 passed.
- RNT-01 Rentals Home regression / RNT-05 route integration tests are 11 / 11 passed.
- Full Flutter regression suite is 164 / 164 passed.
- Flutter static analysis reports no issues.
- Jam3ete and Rentals screens remain API Pending until real NestJS integration is completed.
- Final release APK / physical Android runtime verification remains pending.
- No active technical blocker exists.

Current documentation objective:

1. Synchronize all RNT-05 documentation with the verified implementation.
2. Record the authoritative `/rentals/verification-requests/:requestId` screen boundary.
3. Record privacy-safe requester and contract-summary fields.
4. Record the absence of Contract Code value, `Verified ID`, real-photo, OTP, SMS, email, government-identity, legal-signature, and digital-signature behavior from RNT-05.
5. Record Approve Username and Reject Username decision flows.
6. Record the optional rejection reason without inventing a client-only maximum length.
7. Record Approved / Rejected read-only states and duplicate-decision prevention.
8. Record protected-data hiding on authorization / request-access failures.
9. Record authoritative reload on already-processed and state-conflict responses.
10. Record RNT-01 -> RNT-05 route integration and RNT-05 -> RNT-07 Contract Details navigation.
11. Record that RNT-05 approval enables later tenant-side RNT-06 review but does not navigate the landlord to RNT-06 or approve the contract on the tenant's behalf.
12. Preserve backend authority and unresolved Contract Code lifecycle decisions.
13. Review the final RNT-05 Git diff.
14. Run `git diff --check`.
15. Create the focused RNT-05 source-control checkpoint.
16. Confirm the working tree is clean.
17. Begin RNT-06 Tenant Contract Review.
18. Perform deferred APK / physical-device runtime QA when appropriate.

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

RNT-05 Tenant Verification Request

### Verified Date

2026-08-12

### Status

Implementation Completed and Automated Tests Passed

### Verification

- RNT-05 domain model complete.
- RNT-05 Riverpod provider and replaceable transport executors complete.
- Temporary in-memory verification-request store complete for training UI development.
- Authoritative route `requestId` loading complete.
- Privacy-safe requester presentation complete.
- Safe contract-summary presentation complete.
- Contract Code value is not displayed on RNT-05.
- `Verified ID` and real-profile-photo dependencies are not used.
- Approve Username confirmation and mutation flow complete.
- Reject Username confirmation, optional reason, and mutation flow complete.
- Approved read-only state complete.
- Rejected read-only state complete.
- Duplicate in-flight decision prevention complete.
- Permission-denied protected-data hiding complete.
- Temporary-unavailable Retry complete.
- Already-processed authoritative reload complete.
- State-conflict authoritative reload complete.
- Inconsistent-response validation complete.
- RNT-01 Tenant Verification action -> RNT-05 route integration complete.
- RNT-05 -> RNT-07 `OPEN CONTRACT` navigation uses the authoritative contract ID.
- RNT-05 does not send the landlord to RNT-06 after approval.
- Approval only verifies / links the intended tenant account; it does not approve the rental contract on the tenant's behalf.
- No OTP, SMS, email, national-number, government-identity, legal-signature, or digital-signature behavior introduced.
- Unresolved Contract Code lifecycle policies remain unresolved.
- RNT-05 provider-focused tests: 5 / 5 passed.
- RNT-05 screen-focused tests: 8 / 8 passed.
- RNT-05 focused provider + screen tests: 13 / 13 passed.
- RNT-01 Rentals Home regression / RNT-05 route integration tests: 11 / 11 passed.
- Complete Flutter regression suite: 164 / 164 passed.
- Flutter analysis: No issues found.
- Real NestJS backend implementation remains pending.
- Release APK / physical Android device runtime verification remains pending.
- RNT-05 focused Git commit remains pending until final documentation and diff review are complete.

## 22. Current Screen Checkpoint

- Current Completed Implementation Screen: RNT-05 Tenant Verification Request
- Next Rentals Screen: RNT-06 Tenant Contract Review
- Jam3ete Implemented Screens: 13 / 13
- Jam3ete Screen Implementation: 100%
- Rentals Implemented Screens: 5 / 9
- Rentals Screen Implementation: 55.6%
- Mobile Implemented Screens: 23 / 39
- Mobile Implementation: 59.0%
- Total Core Implemented Screens: 23 / 46
- Total Core Implementation: 50.0%
- RNT-05 Provider Tests: 5 / 5 passed
- RNT-05 Screen Tests: 8 / 8 passed
- RNT-05 Focused Provider + Screen Tests: 13 / 13 passed
- RNT-01 Rentals Home Regression / RNT-05 Route Integration Tests: 11 / 11 passed
- Full Flutter Tests: 164 / 164 passed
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
- Rentals implemented screens: 5 / 9.
- Rentals implementation progress: 55.6%.
- RNT-05 focused provider + screen tests: 13 / 13 passed.
- RNT-01 Rentals Home regression / RNT-05 route integration tests: 11 / 11 passed.
- Full Flutter regression suite: 164 / 164 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

### RNT-05 Implementation Checkpoint

RNT-05 Tenant Verification Request is implemented as the landlord-side username-verification boundary of the Rentals linking workflow.

Implemented behavior:

- Uses `/rentals/verification-requests/:requestId`.
- Consumes the authoritative verification-request ID from the route.
- Loads privacy-safe request data through a replaceable loader boundary.
- Displays requester full name, username, initials, status, and request timestamp.
- Displays a safe contract summary using contract name, display ID, property name, and authoritative contract ID.
- Does not display the Contract Code value.
- Does not display `Verified ID`.
- Does not depend on a real profile photo.
- Does not implement OTP, SMS, email, national-number, or government-identity verification.
- Uses `APPROVE USERNAME` rather than claiming broad tenant or contract approval.
- Requires explicit approval confirmation.
- Uses `REJECT USERNAME` with explicit confirmation.
- Supports an optional rejection reason.
- Normalizes the optional rejection reason before the mutation boundary.
- Does not invent a rejection-reason maximum length.
- Prevents duplicate in-flight decisions.
- Converts a successful approval to an Approved read-only state.
- Converts a successful rejection to a Rejected read-only state.
- Does not approve the contract on the tenant's behalf.
- Does not use legal-signature or digital-signature wording.
- Hides protected requester / contract data when access is denied.
- Supports explicit Retry for temporary-unavailable loading.
- Reloads the authoritative request after already-processed or state-conflict responses.
- Validates loaded / mutation responses against the current request and expected lifecycle result.
- Routes `OPEN CONTRACT` to RNT-07 using the authoritative `contractId`.
- Returns to Rentals Home on Back.
- RNT-01 Tenant Verification Needs Attention navigation passes the authoritative `requestId`.
- Does not create a direct RNT-04 -> RNT-05 transition.
- Does not navigate the landlord to RNT-06 after approval.
- Preserves all unresolved Contract Code lifecycle decisions.
- Keeps verification and rental data simulated until real NestJS integration.

### RNT-05 Verification

- RNT-05 provider-focused automated tests: 5 / 5 passed.
- RNT-05 screen-focused automated tests: 8 / 8 passed.
- RNT-05 focused provider + screen tests: 13 / 13 passed.
- RNT-01 Rentals Home regression / RNT-05 route integration tests: 11 / 11 passed.
- Complete Flutter test suite: 164 / 164 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Release APK / physical Android runtime verification: Pending.

The next active Rentals screen is:

**RNT-06 Tenant Contract Review**