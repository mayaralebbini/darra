# DARRA Project Status

- Last Updated: 2026-08-15 22:13 +03:00
- Project Location: D:\Development\Projects\darra
- Current Branch: main
- Overall Status: Jam3ete mobile implementation complete; Rentals mobile implementation complete; MOB-08 Unified Wallet implemented and fully verified; MOB-09 All Transactions is the next active mobile screen
- Current Mobile Tests: 271 / 271 passed
- Flutter Analysis: No issues found
- Current Jam3ete Progress: 13 / 13 screens implemented (100%)
- Current Rentals Progress: 9 / 9 screens implemented (100%)
- Current Mobile Progress: 28 / 39 screens implemented (71.8%)
- Current Core Progress: 28 / 46 screens implemented (60.9%)
- Jam3ete Runtime QA: Pending final APK / physical Android device verification
- Current Backend Connection: Mock / API Pending
---
## 1. Current Phase

Shared Wallet & Payments Mobile Implementation — MOB-08 Complete

The approved Jam3ete mobile screen implementation is complete, all nine approved Rentals mobile screens are complete, and the shared/account mobile scope has resumed with MOB-08 Unified Wallet.

Implemented:

- ASC-01 through ASC-13.
- DARRA Android launcher icon and native splash foundation.
- Animated Flutter splash experience for MOB-01.
- Rentals routing and API foundation.
- RNT-01 through RNT-09.
- MOB-08 Unified Wallet.
- Unified simulated wallet lifetime summary.
- Dynamic current-month wallet summary.
- Latest-five unified wallet activity.
- Explicit training-only wallet notice.
- Loading, empty, retryable error, authentication-required, and refresh behavior.
- Wallet route integration for MOB-08 and approved placeholder routes for MOB-09, MOB-10, MOB-11, and MOB-16.
- Backend-ready wallet identity boundaries using `transactionId`, optional `paymentId`, and `sourceObjectId`.
- Backend-authoritative wallet-summary validation without deriving authoritative totals from other Flutter feature providers.
- Complete current Flutter regression verification after MOB-08 integration.

Current checkpoint:

- Jam3ete screen implementation: 13 / 13.
- Jam3ete implementation progress: 100%.
- Rentals implemented screens: 9 / 9.
- Rentals implementation progress: 100%.
- Mobile implemented screens: 28 / 39.
- Mobile implementation progress: 71.8%.
- Overall core implemented screens: 28 / 46.
- Overall core implementation progress: 60.9%.
- MOB-08 wallet provider tests: 9 / 9 passed.
- MOB-08 Unified Wallet screen tests: 6 / 6 passed.
- Wallet router regression tests: 5 / 5 passed.
- Full Flutter regression suite: 271 / 271 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warning is informational only.
- Android launcher icon generation: Complete.
- Android native splash generation: Complete.
- Animated MOB-01 implementation: Complete.
- Real NestJS / Dio integration: Pending.
- APK / physical-device visual verification: Pending.

RNT-09 is committed in source control as `fe7fe18 feat(rentals): implement RNT-09 termination review`.

MOB-08 is implemented and fully verified locally. The remaining MOB-08 checkpoint work is documentation synchronization, final Git diff review, and the focused source-control commit.

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

Real NestJS API integration is not part of the current Flutter UI implementation checkpoint.

## 2. Current Objective

Finalize the MOB-08 Unified Wallet documentation and source-control checkpoint, then continue directly with MOB-09 All Transactions while preserving the approved shared wallet architecture.

Approved sequence:

1. Synchronize the Project Status, Screen Tracker, API Contracts, and Changelog with the verified MOB-08 implementation.
2. Record `/wallet` as the implemented MOB-08 route.
3. Record `/wallet/transactions` as the approved MOB-09 route.
4. Record `/wallet/transactions/:transactionId` as the approved MOB-10 route.
5. Record `/wallet/payments/:paymentId` as the approved MOB-11 route.
6. Record `/wallet/card` as the approved MOB-16 route.
7. Preserve the shared DARRA shell; do not introduce a duplicate Wallet header or bottom navigation.
8. Preserve the Unified Wallet as training-only and simulated.
9. Preserve the absence of Add Money, Bank Top-up, real transfers, Security Deposit behavior, and real banking integration.
10. Preserve `Total Added` and `Total Deducted` as the approved lifetime labels.
11. Preserve dynamic current-month summaries for Rental Received, Rental Paid, Jam3ete Payouts, and Jam3ete Contributions.
12. Preserve recent activity as at most five newest-first transaction records on MOB-08.
13. Preserve `transactionId` for MOB-10 navigation.
14. Preserve optional `paymentId` for MOB-11 navigation.
15. Preserve source identity through `sourceObjectId` and `sourceDisplayName`.
16. Preserve backend/provider authority for wallet totals; Flutter validates consistency but does not derive authoritative wallet totals from Jam3ete or Rentals providers.
17. Preserve the reconciliation rule `totalBalance = totalCredited - totalDeducted`.
18. Preserve explicit user-triggered retry and keep Riverpod automatic retry disabled for the MOB-08 provider.
19. Preserve protected-data hiding for authentication and authorization failures.
20. Preserve current MOB-08 provider, screen, router, full-regression, analysis, and diff verification.
21. Review the final MOB-08 Git diff.
22. Create the focused MOB-08 source-control checkpoint and confirm the working tree is clean.
23. Continue with MOB-09 All Transactions.
24. Keep MOB-10, MOB-11, and MOB-16 as approved shared-screen dependencies to be implemented in their own checkpoints.
25. Perform deferred release APK / physical Android runtime QA when appropriate.

Jam3ete runtime QA remains deferred until release-APK verification on a physical Android device.

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

Real NestJS API integration remains a later backend integration phase.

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
- ASC-13 Association Invitations
- DARRA mobile branding foundation
- Rentals routing and API foundation
- RNT-01 through RNT-09

Key completed commits:

- `09974f7 feat: complete ASC-09 members and shares management`
- `a1f2295 feat: complete ASC-10 receiving schedule management`
- `17787d7 feat: complete ASC-11 and ASC-12 association management`
- `a1bee7e feat: complete ASC-13 association invitations`
- `0f9af0d feat: complete DARRA mobile branding foundation`
- `a765f91 feat: establish Rentals routing and API foundation`
- `e80a723 feat: complete RNT-01 rentals home`
- `00127fe feat: complete RNT-02 rental contract profile`
- `d330746 feat(rentals): implement RNT-03 contract review`
- `85d97ae feat(rentals): implement RNT-04 contract saved and share`
- `78a09ae feat(rentals): implement RNT-05 tenant verification`
- `23ab448 feat(rentals): implement RNT-06 tenant contract review`
- `aef6e38 feat(rentals): implement RNT-07 contract details`
- `2fae27b` RNT-07 router integration follow-up
- `15973b4 feat(rentals): implement RNT-08 termination request`
- `fe7fe18 feat(rentals): implement RNT-09 termination review`

MOB-08 Unified Wallet is implemented and verified locally and is pending its focused documentation and source-control checkpoint.

The pending MOB-08 checkpoint includes:

- `mobile_app/lib/core/router/app_routes.dart`
- `mobile_app/lib/core/router/app_router.dart`
- `mobile_app/lib/shared/navigation/darra_app_shell.dart`
- `mobile_app/lib/features/wallet/domain/models/wallet_models.dart`
- `mobile_app/lib/features/wallet/presentation/providers/wallet_provider.dart`
- `mobile_app/lib/features/wallet/presentation/screens/unified_wallet_screen.dart`
- `mobile_app/test/wallet_provider_test.dart`
- `mobile_app/test/unified_wallet_screen_test.dart`
- `mobile_app/test/app_router_wallet_test.dart`
- Project documentation synchronization

Verified current implementation checks before the MOB-08 commit:

- Wallet provider tests: 9 / 9 passed.
- Unified Wallet screen tests: 6 / 6 passed.
- Wallet router regression tests: 5 / 5 passed.
- Complete Flutter regression suite: 271 / 271 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warning is informational only.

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
- MOB-08 Unified Wallet

Temporarily deferred:

- MOB-04 Forgot Password
- MOB-05 Reset Password

Next approved shared/account sequence:

- MOB-09 All Transactions
- MOB-10 Transaction Details
- MOB-11 Payment Details
- MOB-12 Notifications
- MOB-13 Favorites
- MOB-14 Profile
- MOB-15 Edit Profile
- MOB-16 Mock Payment Card
- MOB-17 Settings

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
- RNT-08 Request Contract Termination
- RNT-09 Review Contract Termination

Pending Rentals screens:

- None.

### Progress

- Implemented Jam3ete screens: 13 / 13
- Jam3ete implementation progress: 100%
- Implemented Rentals screens: 9 / 9
- Rentals implementation progress: 100%
- Implemented mobile screens: 28 / 39
- Mobile implementation progress: 71.8%
- Implemented core screens: 28 / 46
- Overall core implementation progress: 60.9%

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

The 100% Jam3ete and 100% Rentals values refer to implementation of the approved mobile screen scopes, not real-backend completion.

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
- Significant mutations require duplicate-submission protection; `Idempotency-Key` is used only where the approved API contract defines it. RNT-09 decisions rely on authoritative atomic current-state validation instead of an invented client idempotency contract.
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

## 12I. RNT-08 - Request Contract Termination

Route:

`/rentals/:contractId/termination/request`

Primary user:

Authenticated landlord or tenant who is allowed by the backend to request termination and who does not already have a pending termination request.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated Request Contract Termination screen.
- Authoritative `contractId` route context.
- Contract name, display ID, role, status, and safe other-party context.
- Backend-authoritative `canRequestTermination`.
- Pending-request duplicate prevention.
- Required meaningful non-whitespace reason.
- Reason normalization before submission.
- Explicit confirmation before submission.
- Duplicate in-flight submission protection.
- `Idempotency-Key` support for the termination-request creation mutation.
- Reuse of the same unresolved Idempotency-Key for the same intentional retry.
- New key generation when the submitted reason changes.
- Successful creation produces a Pending termination request only.
- Contract transitions to `TERMINATION_REQUESTED`, not `TERMINATED`.
- Requester self-review prevention.
- Current-user temporary Rentals-state synchronization after successful mock submission.
- No fabricated other-party Needs Attention state.
- Authentication, authorization, not-found, validation, already-pending, state-conflict, network, unavailable, server, and inconsistent-response handling.
- Safe retry for retryable submission failures.
- Return to RNT-07 after successful request creation.
- Unsaved reason discard confirmation.
- Training-only simulated data.
- No automatic termination, auto-approval, timeout, cancellation, client-selected effective date, fee, penalty, settlement, legal-signature, or digital-signature behavior.

Backend-ready mutation boundary:

- `POST /api/rentals/contracts/:contractId/termination-requests`
- JWT authentication determines the requester.
- Request body contains normalized `reason`.
- Uses `Idempotency-Key`.
- Success returns `requestId`, `PENDING`, `TERMINATION_REQUESTED`, requester role, and request timestamp.

Verification:

- Provider-focused tests: 13 / 13 passed.
- Screen widget tests: 7 / 7 passed.
- Real Rentals router regression at the RNT-08 checkpoint: 2 / 2 passed.
- Focused RNT-08 provider + screen + router regression: 22 / 22 passed.
- Complete Flutter regression at the RNT-08 checkpoint: 231 / 231 passed.
- Flutter static analysis: No issues found.
- Real NestJS / Dio integration: Pending.

## 12J. RNT-09 - Review Contract Termination

Route:

`/rentals/:contractId/termination/:requestId/review`

Primary user:

The authenticated other party reviewing a Pending termination request. The requester cannot decide their own request.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated Review Contract Termination screen.
- DARRA shell and training notice.
- Contract Summary with contract name, display ID, current lifecycle status, current role, and safe other-party context.
- Termination Request card with requester name, requester role, request timestamp, request status, and reason.
- `What Happens Next` guidance.
- Route-level `contractId` and `requestId` validation.
- Authoritative request identity validation before protected details or actions are exposed.
- Pending requester self-review is read-only and exposes no Approve / Reject actions.
- Already Approved and Rejected requests are read-only.
- `APPROVE TERMINATION` action with explicit confirmation.
- Successful approval changes the request to `APPROVED` and the contract to `TERMINATED`.
- Termination `effectiveAt` is server-side approval time; Flutter does not select or submit an effective date.
- `REJECT REQUEST` action with optional rejection note.
- Whitespace-only rejection note is normalized to null.
- Successful rejection changes the request to `REJECTED` and the contract to `TERMINATION_REJECTED`.
- Rejection does not terminate the contract.
- Duplicate in-flight decision protection.
- No RNT-09 `Idempotency-Key` contract is invented.
- Backend atomic Pending-state validation remains authoritative for concurrent decisions.
- `RENTAL_TERMINATION_ALREADY_DECIDED` and `RENTAL_TERMINATION_STATE_CONFLICT` require authoritative reload.
- Decision failure requiring authoritative confirmation exposes status refresh rather than blind direct mutation retry.
- Authentication, authorization, and not-found failures hide protected data.
- Retryable read failures expose safe Retry.
- Inconsistent contract/request/route identity blocks decision actions.
- Successful decisions synchronize the current user's temporary Rentals Home state.
- Successful decisions do not fabricate the other party's Home state.
- Successful decision navigation returns to RNT-07 Contract Details.
- No property-image dependency.
- No payment, fee, penalty, settlement, cancellation, timeout, auto-approval, legal-signature, or digital-signature behavior.
- English-only UI.

Backend-ready read boundaries:

- `GET /api/rentals/contracts/:contractId`
- `GET /api/rentals/contracts/:contractId/termination-request`

Backend-ready decision boundaries:

- `PATCH /api/rental-termination-requests/:requestId/approve`
- `PATCH /api/rental-termination-requests/:requestId/reject`

Important approval rule:

The backend transaction must verify that the request is still `PENDING`, the acting user is the other party and not the requester, and the contract/request state is still eligible. The backend then stores the request as `APPROVED`, stores the contract as `TERMINATED`, and generates `effectiveAt`.

Important rejection rule:

The backend transaction must verify the same current-state and authorization constraints. Rejection stores the request as `REJECTED` and the contract as `TERMINATION_REJECTED`. Future permission to create another termination request is backend-authoritative; Flutter does not locally re-enable it.

Important history rule:

Termination changes do not erase contract history. Future obligations after effective termination are a backend persistence/scheduling responsibility. Flutter does not invent new payment statuses such as `CANCELLED` or `VOIDED`.

Verification:

- RNT-09 provider-focused automated tests: 11 / 11 passed.
- RNT-09 screen widget tests: 8 / 8 passed.
- Real Rentals router regression tests after RNT-09 integration: 3 / 3 passed.
- RNT-09 incremental focused coverage: 20 tests added/preserved across provider, screen, and its router route.
- Complete Flutter regression suite: 251 / 251 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## 12K. MOB-08 - Unified Wallet

Route:

`/wallet`

Primary user:

Authenticated DARRA user viewing the shared simulated financial ledger across Jam3ete and Rentals.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated Unified Wallet dashboard inside the shared DARRA application shell.
- Total Balance presentation using backend/provider-authoritative summary data.
- Lifetime `Total Added`.
- Lifetime `Total Deducted`.
- Dynamic current-month label.
- Current-month Rental Received.
- Current-month Rental Paid.
- Current-month Jam3ete Payouts.
- Current-month Jam3ete Contributions.
- Latest five Recent Activity records.
- Newest-first transaction ordering.
- Transaction title.
- Transaction source module.
- Transaction source display name.
- Credit / debit presentation.
- Transaction timestamp presentation.
- `transactionId` preserved for MOB-10 Transaction Details.
- Optional `paymentId` preserved for MOB-11 Payment Details.
- `sourceObjectId` preserved for future source-object navigation.
- Manage Mock Card navigation boundary to MOB-16.
- `SEE ALL` navigation boundary to MOB-09.
- Loading skeleton.
- Empty recent-activity state.
- Explicit retryable error state.
- Authentication-required protected state.
- Permission / forbidden-safe failure handling.
- Pull-to-refresh.
- Training-mode wallet notice.
- English-only UI.
- Shared application shell and existing Home / Wallet / Alerts / Profile bottom navigation reused without duplication.
- Unsupported Add Money control removed.
- Unsupported Bank Top-up behavior removed.
- Unsupported Security Deposit behavior removed.
- Unsupported `Secured Account` production claim removed.

Approved wallet routes:

- MOB-08: `/wallet`
- MOB-09: `/wallet/transactions`
- MOB-10: `/wallet/transactions/:transactionId`
- MOB-11: `/wallet/payments/:paymentId`
- MOB-16: `/wallet/card`

MOB-09, MOB-10, MOB-11, and MOB-16 currently remain approved placeholders until their own implementation checkpoints.

Backend-ready MOB-08 read boundaries:

- `GET /api/wallet`
- `GET /api/transactions?limit=5`

Important wallet-authority rule:

The Unified Wallet is one simulated ledger projection across Jam3ete and Rentals.

The backend/provider boundary remains authoritative for lifetime and current-month wallet totals.

Flutter does not calculate the authoritative wallet balance by combining Jam3ete and Rentals feature providers.

Flutter validates consistency of the returned wallet projection.

Approved reconciliation rule:

`totalBalance = totalCredited - totalDeducted`

Important transaction rule:

- Transaction amounts are stored as absolute positive amounts.
- Credit or debit direction comes from the transaction type.
- Recent activity contains at most five records on MOB-08.
- Recent activity must be newest first.
- Transaction IDs must be unique.
- Payment identity is optional because not every wallet transaction must represent a payment record.

Important retry rule:

Riverpod automatic retry is disabled for `unifiedWalletProvider`.

Retry is an explicit user action from the UI so failure behavior remains deterministic and testable.

Important training rule:

- No real money is stored.
- No real transfer occurs.
- No real bank account is connected.
- No wallet top-up exists.
- No real payment-card credentials are stored.
- All wallet, payment, balance, and transaction values remain simulated.

Verification:

- Wallet provider-focused tests: 9 / 9 passed.
- Unified Wallet screen widget tests: 6 / 6 passed.
- Real Wallet router regression tests: 5 / 5 passed.
- Complete Flutter regression suite: 271 / 271 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warning only.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## 13. Current Flutter Data Architecture

The current Jam3ete, Rentals, and Unified Wallet implementations use temporary Riverpod providers and simulated backend-ready stores.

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
- Rental contract-details access and permissions.
- Rental payment configuration.
- Rental persisted payment records.
- Rental payment-record status.
- Rental schedule calculation and persistence.
- Rental contract history.
- Rental termination-request ownership and current status.
- Rental termination request creation eligibility.
- Rental termination review eligibility.
- Rental termination decision authorization.
- Rental termination final lifecycle mutation.
- Rental termination effective timestamp.
- Duplicate-submission and concurrency validation.
- Unified Wallet lifetime summary.
- Unified Wallet current-month summary.
- Unified Wallet transaction ordering and identity.
- Unified Wallet object-level authorization and permissions.
- Final data persistence and audit behavior.

RNT-05 uses replaceable loader and mutation executors around a temporary in-memory verification-request store.

RNT-06 uses replaceable review loader, Approve executor, and Return-With-Notes executor boundaries around a temporary in-memory tenant-review store.

RNT-06 consumes a separate authoritative tenant-review domain model rather than the editable RNT-02 draft or the RNT-03 local schedule-preview model.

Processed RNT-06 decisions temporarily synchronize the current tenant's RNT-01 Home store so the contract status and Needs Attention state remain consistent during mock-only development.

That temporary client synchronization does not fabricate the other party's independent Home state.

RNT-07 uses independent replaceable loader boundaries for Contract Details, Latest Payments, and Contract History.

RNT-07 consumes its own contract-details domain projection rather than coupling the screen to the RNT-06 tenant-review model.

During mock-only development, the temporary RNT-07 store reads the current Rentals Home snapshot so verified cross-screen status synchronization is visible without duplicating contract lifecycle state.

RNT-08 uses a dedicated termination-request domain projection, request-creation boundary, duplicate-in-flight protection, and Idempotency-Key behavior defined by its approved API contract.

RNT-09 uses a dedicated termination-review domain projection and separate replaceable boundaries for termination-request loading, approval, and rejection.

RNT-09 combines the RNT-07 contract read with the current termination request, validates the route `requestId` against the returned request, and blocks protected decision actions when the identities are inconsistent.

RNT-09 decisions do not invent a client `Idempotency-Key`; duplicate in-flight protection is local and final concurrency safety is enforced by backend atomic Pending-state validation.

After successful RNT-08 or RNT-09 mock mutations, only the current user's temporary Rentals state is synchronized. The client does not fabricate the other party's independent Home state.

Payments and History can fail independently from the main Contract Details boundary when the failure is safe to present section-locally.

Authentication, authorization, and not-found failures remain protected and hide protected data.

These boundaries are intentionally structured so the mock transport can later be replaced by Dio / NestJS integration without moving backend-authoritative business rules into the screen.

Mock stores must not be treated as the final production data source.


MOB-08 uses a dedicated wallet domain projection in `wallet_models.dart` and a replaceable `WalletLoader` boundary in `wallet_provider.dart`.

The Unified Wallet provider validates currency, lifetime reconciliation, current-month values, recent-transaction count, newest-first ordering, transaction identity, and unique transaction IDs before exposing data to the screen.

Riverpod automatic retry is disabled for the Unified Wallet provider. Network or availability retry is user-triggered from the screen.

The current mock wallet projection is independent from Jam3ete and Rentals presentation providers. This avoids deriving authoritative financial totals in Flutter and preserves a clean replacement boundary for the future NestJS implementation.

MOB-08 preserves `transactionId`, optional `paymentId`, and source-object identity so MOB-09, MOB-10, MOB-11, and source navigation can be implemented without changing the wallet ledger model.

## 14. Planned Backend Endpoints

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

### RNT-08 Request Contract Termination

Approved RNT-08 mutation endpoint:

- `POST /api/rentals/contracts/:contractId/termination-requests`

The request:

- Uses JWT-authenticated user context.
- Contains normalized `reason`.
- Uses `Idempotency-Key`.
- Must reject duplicate or ineligible Pending requests authoritatively.
- Returns the authoritative `requestId`, `PENDING` request status, `TERMINATION_REQUESTED` contract status, requester role, and request timestamp.

### RNT-09 Review Contract Termination

Approved RNT-09 read endpoints:

- `GET /api/rentals/contracts/:contractId`
- `GET /api/rentals/contracts/:contractId/termination-request`

Approved RNT-09 decision endpoints:

- `PATCH /api/rental-termination-requests/:requestId/approve`
- `PATCH /api/rental-termination-requests/:requestId/reject`

Approve has no client-selected effective date. The backend generates `effectiveAt` when the Pending request is authoritatively approved and the contract becomes `TERMINATED`.

Reject may contain an optional normalized note. A successful rejection leaves the contract continuing in `TERMINATION_REJECTED`.

The backend must enforce:

- Object-level authorization.
- Request ownership and party relationship.
- Request still `PENDING`.
- Acting user is not the requester.
- Contract/request lifecycle consistency.
- Atomic decision processing.
- Audit persistence.
- Conflict responses for already-decided or state-conflict races.

No RNT-09-specific `Idempotency-Key` contract is introduced.

### Unified Wallet and Transactions

Approved MOB-08 read endpoints:

- `GET /api/wallet`
- `GET /api/transactions?limit=5`

`GET /api/wallet` returns the authenticated user's backend-authoritative simulated wallet summary, including:

- `currencyCode`
- Lifetime total balance
- Lifetime total credited
- Lifetime total deducted
- Current year and month
- Rental received total
- Rental paid total
- Jam3ete payout total
- Jam3ete contribution total
- Wallet permissions

The backend must return internally consistent totals.

Flutter validates:

`totalBalance = totalCredited - totalDeducted`

but does not derive the authoritative totals from other feature providers.

`GET /api/transactions?limit=5` returns at most five newest-first unified simulated ledger records for MOB-08.

Each wallet transaction preserves:

- `transactionId`
- Optional `paymentId`
- Transaction type
- Title
- `sourceObjectId`
- `sourceDisplayName`
- Absolute positive amount
- `occurredAt`

Current supported MOB-08 transaction types:

- `RENTAL_RECEIVED`
- `RENTAL_PAID`
- `JAM3ETE_PAYOUT`
- `JAM3ETE_CONTRIBUTION`

Detailed contracts for:

- `GET /api/transactions/:transactionId`
- `GET /api/payments/:paymentId`
- Mock Payment Card reads / mutations

remain deferred until MOB-10, MOB-11, and MOB-16 are implemented.

No real banking, transfer, top-up, payment-card processing, or payment mutation is introduced by MOB-08.

## 15. Quality Verification

Latest verified date:

2026-08-15

Current verified state:

- RNT-01 Rentals Home focused tests: 11 / 11 passed.
- RNT-02 Create / Edit Contract Profile focused tests: 13 / 13 passed.
- RNT-03 Review Contract focused tests: 19 / 19 passed.
- RNT-04 Contract Saved and Share focused tests: 6 / 6 passed.
- RNT-05 Tenant Verification provider-focused tests: 5 / 5 passed.
- RNT-05 Tenant Verification screen-focused tests: 8 / 8 passed.
- RNT-06 Tenant Contract Review provider-focused tests: 9 / 9 passed.
- RNT-06 Tenant Contract Review screen-focused tests: 9 / 9 passed.
- RNT-07 Contract Details provider-focused tests: 14 / 14 passed.
- RNT-07 Contract Details screen-focused tests: 13 / 13 passed.
- RNT-08 Request Contract Termination provider-focused tests: 13 / 13 passed.
- RNT-08 Request Contract Termination screen-focused tests: 7 / 7 passed.
- RNT-09 Review Contract Termination provider-focused tests: 11 / 11 passed.
- RNT-09 Review Contract Termination screen-focused tests: 8 / 8 passed.
- Real Rentals router regression tests: 3 / 3 passed.
- MOB-08 Wallet provider-focused tests: 9 / 9 passed.
- MOB-08 Unified Wallet screen-focused tests: 6 / 6 passed.
- Real Wallet router regression tests: 5 / 5 passed.
- Complete Flutter regression suite: 271 / 271 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warning only.

Latest MOB-08 verification:

~~~text
flutter analyze
Analyzing mobile_app...
No issues found! (ran in 25.4s)

flutter test test\wallet_provider_test.dart
00:02 +9: All tests passed!

flutter test test\unified_wallet_screen_test.dart
00:06 +6: All tests passed!

flutter test test\app_router_wallet_test.dart
00:06 +5: All tests passed!

flutter test
01:20 +271: All tests passed!

git diff --check
# No whitespace errors were reported.
# Windows LF/CRLF working-copy warning was informational only.
~~~

Verified MOB-08 edge cases:

- Lifetime totals must reconcile before wallet data is exposed.
- More than five recent activity records are rejected as inconsistent.
- Recent activity must be newest first.
- Duplicate transaction IDs are rejected.
- Transaction amounts are absolute and direction is derived from the transaction type.
- Payment-related transactions preserve `paymentId`.
- Non-payment transaction identity remains available through `transactionId`.
- Loading renders a dedicated wallet loading state.
- Empty activity renders an explicit zero-activity state.
- Retryable network failure exposes explicit Retry and succeeds after a later valid load.
- Authentication-required failure hides protected wallet data and exposes Sign In instead of a normal Retry.
- MOB-08 does not display Bank Top-up or `Secured Account`.
- The monthly cards do not use `Spacer` inside an unbounded vertical scroll layout; the detected render-layout defect was fixed before checkpoint closure.
- The real application router opens MOB-08 inside `DarraAppShell`.
- Approved MOB-09, MOB-10, MOB-11, and MOB-16 routes do not fall through to Page Not Found.
- Router tests override the unrelated delayed Home Summary provider to avoid test-only pending timers without changing production behavior.
- The complete Flutter regression suite remains green after MOB-08 integration.

Historical RNT-09 verification:


~~~text
flutter test test\rental_contract_termination_review_provider_test.dart
# 11 / 11 passed

flutter test test\rental_contract_termination_review_screen_test.dart
00:04 +8: All tests passed!

flutter test test\app_router_rentals_test.dart
00:07 +3: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 13.9s)

flutter test
00:51 +251: All tests passed!

git diff --check
# No whitespace errors were reported.
~~~

Verified RNT-09 edge cases:

- Route `contractId` and `requestId` must match the authoritative response before decision actions are available.
- The termination requester is read-only and cannot decide their own request.
- Pending other-party requests expose Approve and Reject only when authoritative permissions allow them.
- Approval requires confirmation and results in request `APPROVED` plus contract `TERMINATED`.
- `effectiveAt` is backend-generated; Flutter does not submit a date.
- Rejection supports an optional normalized note and results in request `REJECTED` plus contract `TERMINATION_REJECTED`.
- Whitespace-only rejection note is normalized to null.
- Duplicate in-flight decisions are blocked locally.
- No RNT-09 `Idempotency-Key` is invented.
- Already-decided and state-conflict failures force authoritative status reload.
- Protected authentication / authorization / not-found failures hide request data.
- Retryable read failures expose safe Retry.
- Decision failures requiring status confirmation expose Refresh Status rather than blind mutation retry.
- Successful decisions synchronize only the current user's temporary Rentals state.
- RNT-09 does not fabricate other-party state, termination fees, penalties, settlement, cancellation, auto-approval, or legal-signature behavior.
- The real router opens the RNT-09 screen at `/rentals/:contractId/termination/:requestId/review`.
- The complete Flutter regression suite remains green after RNT-09 integration.

Historical RNT-07 verification:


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

The completed mobile scope currently includes:

- Jam3ete: ASC-01 through ASC-13.
- Rentals: RNT-01 through RNT-09.
- Shared / Account: MOB-01, MOB-02, MOB-03, MOB-06, MOB-07, and MOB-08.

Current verified test state:

- MOB-08 wallet provider tests: 9 / 9 passed.
- MOB-08 Unified Wallet screen tests: 6 / 6 passed.
- Wallet router regression tests: 5 / 5 passed.
- Full Flutter tests: 271 / 271 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warning only.

Remaining non-blocking work:

- Synchronize the remaining MOB-08 project documentation files.
- Review and commit the focused MOB-08 source-control checkpoint.
- Continue with MOB-09 All Transactions.
- Complete the remaining shared/account mobile screens.
- Complete real NestJS / Dio integration in the backend phase.
- Complete final release APK / physical Android runtime verification.

iOS compilation and simulator testing require macOS with Xcode and are not part of the current Windows development environment.

## 18. Next Development Phase

### Continue Shared Wallet & Payments Mobile Scope

Current completed module status:

- Jam3ete: 13 / 13 implemented.
- Rentals: 9 / 9 implemented.
- MOB-08 Unified Wallet: Implemented and verified.
- Mobile implemented screens: 28 / 39 (71.8%).
- Total core implemented screens: 28 / 46 (60.9%).
- Full Flutter regression suite: 271 / 271 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

Immediate next actions:

1. Finish synchronization of `03_PROJECT_STATUS.md`, `04_SCREEN_TRACKER.md`, `05_API_CONTRACTS.md`, and `06_CHANGELOG.md` for MOB-08.
2. Review the final MOB-08 Git diff.
3. Create the focused MOB-08 commit.
4. Confirm the working tree is clean.
5. Implement MOB-09 All Transactions.
6. Continue MOB-10 Transaction Details and MOB-11 Payment Details after MOB-09.
7. Continue MOB-12 through MOB-17 in the approved shared/account sequence.
8. Finish MOB-04 and MOB-05 after the shared/account screens, without inventing real OTP/SMS/email recovery behavior before the backend phase.
9. Preserve all unresolved business decisions until explicitly approved.
10. Keep all wallet, rental, payment, card, and Jam3ete financial information simulated until real NestJS integration.
11. Perform deferred APK / physical-device runtime QA when appropriate.

The Jam3ete and Rentals mobile UI phases remain complete.

MOB-08 closes the first implemented Wallet screen; backend integration is not implied by the 28 / 39 mobile screen count.

## 19. Current Documentation Checkpoint

The Jam3ete implementation documentation remains synchronized through ASC-13.

The Rentals implementation documentation remains synchronized through RNT-09, which is committed in source control.

The current completed implementation checkpoint is MOB-08 Unified Wallet.

Current documented state:

- ASC-01 through ASC-13 are implemented.
- Jam3ete mobile screen implementation is 13 / 13 (100%).
- RNT-01 through RNT-09 are implemented.
- Rentals mobile screen implementation is 9 / 9 (100%).
- MOB-08 Unified Wallet is implemented.
- Mobile implemented screens are 28 / 39 (71.8%).
- Overall core implemented screens are 28 / 46 (60.9%).
- MOB-08 wallet provider tests are 9 / 9 passed.
- MOB-08 Unified Wallet screen tests are 6 / 6 passed.
- Wallet router regression tests are 5 / 5 passed.
- Full Flutter regression suite is 271 / 271 passed.
- Flutter static analysis reports no issues.
- `git diff --check` reports no whitespace errors; Windows LF/CRLF conversion warning is informational only.
- Mock-backed mobile screens remain API Pending until real NestJS integration is completed.
- Final release APK / physical Android runtime verification remains pending.
- No active technical blocker exists.

Current documentation objective:

1. Record MOB-08 as implemented.
2. Record `/wallet` as its real route.
3. Record approved MOB-09, MOB-10, MOB-11, and MOB-16 route boundaries.
4. Record the training-only Unified Wallet rules.
5. Record backend/provider authority for wallet totals.
6. Record lifetime reconciliation validation.
7. Record recent transaction identity and newest-first constraints.
8. Record explicit retry behavior and disabled Riverpod automatic retry.
9. Record protected-data failure handling.
10. Record `GET /api/wallet`.
11. Record `GET /api/transactions?limit=5`.
12. Record MOB-08 provider, screen, router, full-regression, analysis, and diff verification.
13. Synchronize Screen Tracker, API Contracts, and Changelog.
14. Review and commit the focused MOB-08 checkpoint.
15. Confirm a clean working tree.
16. Continue with MOB-09 All Transactions.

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

MOB-08 Unified Wallet

### Verified Date

2026-08-15

### Status

Implementation Completed and Automated Tests Passed

### Verification

- MOB-08 wallet domain model complete.
- Dedicated route `/wallet` complete.
- Real router integration complete.
- Shared `DarraAppShell` integration complete.
- Approved MOB-09 `/wallet/transactions` route registered.
- Approved MOB-10 `/wallet/transactions/:transactionId` route registered.
- Approved MOB-11 `/wallet/payments/:paymentId` route registered.
- Approved MOB-16 `/wallet/card` route registered.
- Total Balance complete.
- Total Added complete.
- Total Deducted complete.
- Dynamic current-month summary complete.
- Rental Received complete.
- Rental Paid complete.
- Jam3ete Payouts complete.
- Jam3ete Contributions complete.
- Latest-five Recent Activity complete.
- Newest-first validation complete.
- Unique transaction-ID validation complete.
- Transaction / payment / source identity preservation complete.
- Training-only wallet framing complete.
- Unsupported Add Money and Bank Top-up behavior absent.
- Explicit user retry complete.
- Riverpod automatic retry disabled for the wallet provider.
- Loading state complete.
- Empty state complete.
- Protected authentication-required state complete.
- Pull-to-refresh complete.
- Wallet provider-focused tests: 9 / 9 passed.
- Unified Wallet screen-focused tests: 6 / 6 passed.
- Real Wallet router regression tests: 5 / 5 passed.
- Complete Flutter regression suite: 271 / 271 passed.
- Flutter analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warning only.
- Real NestJS backend implementation remains pending.
- Release APK / physical Android device runtime verification remains pending.
- MOB-08 focused Git commit remains pending until documentation synchronization and final diff review are complete.

## 22. Current Screen Checkpoint

- Current Completed Implementation Screen: MOB-08 Unified Wallet
- Next Active Mobile Screen: MOB-09 All Transactions
- Jam3ete Implemented Screens: 13 / 13
- Jam3ete Screen Implementation: 100%
- Rentals Implemented Screens: 9 / 9
- Rentals Screen Implementation: 100%
- Mobile Implemented Screens: 28 / 39
- Mobile Implementation: 71.8%
- Total Core Implemented Screens: 28 / 46
- Total Core Implementation: 60.9%
- MOB-08 Wallet Provider Tests: 9 / 9 passed
- MOB-08 Unified Wallet Screen Tests: 6 / 6 passed
- Real Wallet Router Regression Tests: 5 / 5 passed
- Full Flutter Tests: 271 / 271 passed
- Flutter Analysis: No issues found
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warning only
- Current Backend Connection: Mock / API Pending
- Physical Android Runtime Verification: Pending
- Current Technical Blocker: None

Current completed module status:

- Jam3ete mobile UI: Complete.
- Rentals mobile UI: Complete.
- MOB-08 Unified Wallet: Implemented and verified.
- MOB-09 All Transactions: Next implementation checkpoint.
- MOB-10 Transaction Details: Pending.
- MOB-11 Payment Details: Pending.
- MOB-12 Notifications: Pending.
- MOB-13 Favorites: Pending.
- MOB-14 Profile: Pending.
- MOB-15 Edit Profile: Pending.
- MOB-16 Mock Payment Card: Pending.
- MOB-17 Settings: Pending.
- MOB-04 Forgot Password: Deferred.
- MOB-05 Reset Password: Deferred.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

The next project step is to finish MOB-08 documentation synchronization and the focused Git checkpoint, then implement MOB-09 All Transactions. Real backend integration remains a separate pending phase.