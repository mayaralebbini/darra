# DARRA Project Status

- Last Updated: 2026-08-17 18:27 +03:00
- Project Location: D:\Development\Projects\darra
- Current Branch: main
- Overall Status: Approved Flutter mobile screen implementation complete at 38 / 38; MOB-13 Favorites remains formally removed from scope; MOB-04 Forgot Password committed as `d023211`; MOB-05 Reset Password committed as `284149d`; real NestJS / Dio integration and release APK / physical Android runtime QA remain pending
- Current Mobile Tests: 442 / 442 passed
- Flutter Analysis: No issues found
- Current Jam3ete Progress: 13 / 13 screens implemented (100%)
- Current Rentals Progress: 9 / 9 screens implemented (100%)
- Current Shared / Account Progress: 16 / 16 screens implemented (100%)
- Current Mobile Progress: 38 / 38 screens implemented (100%)
- Current Core Progress: 38 / 45 screens implemented (84.4%)
- Jam3ete Runtime QA: Pending final APK / physical Android device verification
- Current Backend Connection: Mock / API Pending

---
## 1. Current Phase

Shared / Account Mobile Implementation — MOB-17 Settings Complete Locally

The approved Jam3ete mobile screen implementation is complete, all nine approved Rentals mobile screens are complete, MOB-08 through MOB-12 are implemented, MOB-13 Favorites remains formally removed from the approved training scope, and the Profile/account sequence has now progressed through MOB-17.

Completed shared/account checkpoints after MOB-14:

- MOB-15 Edit Profile implemented, verified, and committed as:
  - `e988525 feat(profile): implement MOB-15 edit profile`
- MOB-16 Manage Mock Payment Card implemented, verified, and committed as:
  - `d18f396 feat(wallet): implement MOB-16 mock payment card`
- MOB-17 Settings implemented and fully verified locally.
- MOB-17 implementation, tests, and synchronized documentation are maintained together as the current focused source-control checkpoint.

MOB-17 current implementation behavior:

- Route: `/profile/settings`.
- Reuses the approved Profile child-route structure and the existing DARRA shell/navigation model.
- Replaces the former Settings placeholder with the real `SettingsScreen`.
- Provides the approved in-app notification preference only.
- Language is displayed as English-only and is not exposed as a language toggle in the first version.
- Terms and Conditions reuses MOB-06 through the Settings read-only source context.
- Logout uses the reusable `DarraLogoutButton`.
- Logout requires confirmation.
- Cancel keeps the user on the current screen.
- Confirmed logout returns to `/login`.
- Real access-token / refresh-token cleanup remains the responsibility of the future Auth/session layer and is not falsely claimed by the current training UI.
- Settings loading, authentication-required, retryable load failure, update failure, permission-disabled preference, optimistic preference update, rollback, and duplicate-action protection are covered.
- Current Settings data is mock-backed and training-only.
- Future Settings state is backend-authoritative through the approved Settings API boundary.

Current checkpoint:

- Jam3ete: 13 / 13 (100%).
- Rentals: 9 / 9 (100%).
- Shared / Account approved scope: 16 screens after removal of MOB-13.
- Shared / Account implemented: 16 / 16 (100%).
- Mobile approved scope: 38 screens.
- Mobile implemented: 38 / 38 (100%).
- Administration approved scope: 7 screens.
- Core approved scope: 45 screens.
- Core implemented: 38 / 45 (84.4%).
- MOB-15 focused tests: 19 / 19 passed.
- MOB-15 checkpoint full regression: 377 / 377 passed.
- MOB-16 focused tests: 33 / 33 passed.
- MOB-16 checkpoint full regression: 398 / 398 passed.
- MOB-17 targeted provider + screen + profile-router tests: 18 / 18 passed.
- Final complete Flutter regression suite after MOB-05: 442 / 442 passed.
- Flutter static analysis after MOB-05: No issues found.
- `git diff --cached --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- APK / physical-device final runtime verification: Pending.

Current focused checkpoint:

- Approved Flutter mobile implementation complete at 38 / 38.
- MOB-04 Forgot Password — implemented and committed as `d023211` committed as `d023211`.
- MOB-05 Reset Password — implemented and committed as `284149d` committed as `284149d`.
- MOB-04 + MOB-05 targeted recovery suite: 27 / 27 passed.
- Final mobile regression suite: 442 / 442 passed.

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

Real NestJS API integration is not part of the current Flutter UI implementation checkpoint.

## 2. Current Objective

Finalize the mobile-completion documentation checkpoint, then build and verify the Android release APK without changing approved product behavior.

Approved sequence:

1. Preserve the formally reduced approved scope after MOB-13 removal:
   - 38 mobile screens.
   - 7 Administration screens.
   - 45 total core screens.
2. Preserve historical references to older 39 / 46 counts as point-in-time history; do not rewrite old milestones.
3. Preserve MOB-14 Profile at `/profile`.
4. Preserve MOB-15 Edit Profile at `/profile/edit`.
5. Preserve MOB-16 Manage Mock Payment Card at `/wallet/card`.
6. Preserve MOB-17 Settings at `/profile/settings`.
7. Preserve the shared DARRA shell and `Home / Wallet / Notifications / Profile` navigation.
8. Preserve backend-authoritative Profile, Mock Payment Card, and Settings boundaries.
9. Keep all profile/card/settings data synthetic or mock until NestJS / Dio integration.
10. Keep Profile and Settings logout behavior training-only until the real Auth/session layer performs secure token cleanup.
11. Preserve the MOB-16 rule of zero or one active mock payment card.
12. Preserve MOB-16 as create / view / remove only; do not introduce edit, PAN, CVV/CVC, PIN, IBAN, bank credentials, payment processing, balance mutation, or financial settlement behavior.
13. Preserve historical payment and transaction records when a mock payment card is removed.
14. Preserve MOB-17 as an English-only Settings surface with the approved in-app notification preference and read-only Terms access.
15. Do not introduce unsupported email/push preference categories, language switching, profile-photo upload, Favorites, Support Center, social profile fields, government ID, or unsupported account metadata.
16. Preserve synchronized documentation across:
   - `03_PROJECT_STATUS.md`
   - `04_SCREEN_TRACKER.md`
   - `05_API_CONTRACTS.md`
   - `06_CHANGELOG.md`
17. Preserve the verified MOB-17 implementation/documentation checkpoint as one focused source-control unit.
18. Preserve MOB-04 Forgot Password as implemented and committed in `d023211`.
19. Preserve MOB-05 Reset Password as implemented and committed in `284149d`.
20. Keep password recovery simulated in the first mobile phase; do not invent real OTP, SMS, email verification, or government-identity recovery behavior before the backend phase.
21. Preserve the final 442 / 442 Flutter regression and clean static-analysis checkpoint.
22. Build the Android release APK and perform deferred physical Android runtime QA when appropriate.

Real NestJS API integration remains a later backend phase.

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

Key completed commits include:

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
- `bf8e3ab feat(wallet): implement MOB-08 unified wallet`
- `6fe5bf9 feat(wallet): implement MOB-09 and MOB-10`
- `4e25d8d feat(mobile): implement MOB-11 and MOB-12`
- `e988525 feat(profile): implement MOB-15 edit profile`
- `d18f396 feat(wallet): implement MOB-16 mock payment card`

Current staged implementation checkpoint:

MOB-17 Settings + reusable logout extraction + Settings router integration + MOB-17 automated tests.

Current staged code/test scope:

- `mobile_app/lib/core/router/app_router.dart`
- `mobile_app/lib/features/profile/domain/models/settings_models.dart`
- `mobile_app/lib/features/profile/presentation/providers/settings_provider.dart`
- `mobile_app/lib/features/profile/presentation/screens/profile_screen.dart`
- `mobile_app/lib/features/profile/presentation/screens/settings_screen.dart`
- `mobile_app/lib/features/profile/presentation/widgets/darra_logout_button.dart`
- `mobile_app/test/app_router_profile_test.dart`
- `mobile_app/test/settings_provider_test.dart`
- `mobile_app/test/settings_screen_test.dart`

Current staged code/test statistics before documentation synchronization:

- 9 staged files.
- 1,483 insertions.
- 69 deletions.
- The large Profile deletion is an intentional extraction of the former private logout widget into reusable `DarraLogoutButton`; behavior was reviewed and preserved.

Verified checks for the current MOB-17 checkpoint:

- Targeted MOB-17 provider + screen + profile-router tests: 18 / 18 passed.
- Complete Flutter regression suite: 415 / 415 passed.
- Flutter static analysis: No issues found (`4.9s`).
- `git diff --cached --check`: No whitespace errors.

MOB-17 implementation and synchronized documentation form one focused source-control checkpoint.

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
- MOB-09 All Transactions
- MOB-10 Transaction Details
- MOB-11 Payment Details
- MOB-12 Notifications
- MOB-14 Profile
- MOB-15 Edit Profile
- MOB-16 Manage Mock Payment Card
- MOB-17 Settings

Removed from approved core scope:

- MOB-13 Favorites — removed by approved scope decision because no approved workflow depends on favorite/bookmark behavior.

Final approved shared/account screens completed:

- MOB-04 Forgot Password — implemented and committed as `d023211`
- MOB-05 Reset Password — implemented and committed as `284149d`

### Implemented Jam3ete Screens

- ASC-01 through ASC-13 are implemented.

### Implemented Rentals Screens

- RNT-01 through RNT-09 are implemented.

Pending Rentals screens:

- None.

### Progress

- Implemented Jam3ete screens: 13 / 13
- Jam3ete implementation progress: 100%
- Implemented Rentals screens: 9 / 9
- Rentals implementation progress: 100%
- Approved Shared / Account screens: 16
- Implemented Shared / Account screens: 16 / 16
- Shared / Account implementation progress: 100%
- Approved mobile screens: 38
- Implemented mobile screens: 38 / 38
- Mobile implementation progress: 100%
- Approved administration screens: 7
- Approved total core screens: 45
- Implemented core screens: 38 / 45
- Overall core implementation progress: 84.4%

Screens using temporary mock providers remain API Pending until NestJS integration is completed.

The implementation percentages refer to the current approved core scope after removal of MOB-13, not real-backend completion.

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
- The RNT-07 payment and transaction identifiers are now supported by the implemented shared MOB-11 Payment Details and MOB-10 Transaction Details routes; no substitute detail screen is introduced in RNT-07.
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

MOB-11 Payment Details and MOB-10 Transaction Details are implemented shared-screen integrations. RNT-07 retains the authoritative identifiers required for those routes and does not duplicate their detail behavior. No PDF schedule export, property-photo requirement, legal-signature behavior, or unapproved financial workflow was introduced.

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

Implemented, automated tests passed, and committed.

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
- `sourceObjectId` preserved for source-object navigation.
- Manage Mock Card navigation boundary to MOB-16.
- `SEE ALL` navigation to MOB-09.
- Loading skeleton.
- Empty recent-activity state.
- Explicit retryable error state.
- Authentication-required protected state.
- Permission / forbidden-safe failure handling.
- Pull-to-refresh.
- Training-mode wallet notice.
- English-only UI.
- Shared application shell and existing Home / Wallet / Notifications / Profile bottom navigation reused without duplication.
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

MOB-09, MOB-10, MOB-11, and MOB-16 are now implemented.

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
- Real Wallet router regression tests at the MOB-08 checkpoint: 5 / 5 passed.
- Complete Flutter regression suite at the MOB-08 checkpoint: 271 / 271 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Source-control commit: `bf8e3ab feat(wallet): implement MOB-08 unified wallet`.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## 12L. MOB-09 - All Transactions

Route:

`/wallet/transactions`

Primary user:

Authenticated DARRA user reviewing the complete simulated unified ledger across Jam3ete and Rentals.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated All Transactions screen inside the shared DARRA application shell.
- No duplicate Wallet header or bottom navigation.
- Full transaction history projection with newest-first ordering.
- Dynamic date grouping using Today, Yesterday, or formatted dates.
- Module filter:
  - All Modules
  - Rentals
  - Jam3ete
- Direction filter:
  - All Directions
  - Added
  - Deducted
- Status filter:
  - All Statuses
  - Completed
  - Pending
  - Failed
- Date-range filter.
- Conditional Jam3ete source filter.
- Conditional Rental Contract source filter.
- Source filters are cleared automatically when the selected module becomes incompatible.
- Active-filter count.
- `CLEAR ALL`.
- Filtered empty state with `CLEAR FILTERS`.
- Unfiltered empty state.
- Explicit 20-record page size.
- Cursor-ready `nextCursor` / `hasMore` pagination model.
- Explicit `LOAD MORE`.
- Pagination failure remains inline and preserves already loaded records.
- Retry of failed pagination.
- Pull-to-refresh with the current filters preserved.
- First-page retry behavior.
- Loading skeleton.
- Protected authentication / authorization handling.
- Transaction-row status badge.
- Transaction amount sign and direction derived from the shared transaction type.
- Transaction-row navigation:
  - If a valid `paymentId` exists, open MOB-11 Payment Details.
  - Otherwise open MOB-10 Transaction Details.
- Backend-authoritative `canOpenSource` governs source navigation.
- Jam3ete source navigation to `/associations/:associationId`.
- Rental source navigation to `/rentals/:contractId`.
- Historical transaction remains visible when source details are unavailable.
- Page storage key and non-auto-disposed provider state support return-navigation continuity.
- Training-mode notice.
- English-only UI.
- Unsupported maintenance transaction invented by the supplied design was not introduced.
- Designer-only duplicate shell elements were removed.
- User-facing `Jam'iya` naming was replaced with approved `Jam3ete`.

Shared wallet-model hardening:

- Added `WalletTransactionStatus`:
  - `COMPLETED`
  - `PENDING`
  - `FAILED`
- Added backend-authoritative `canOpenSource`.
- Added `canOpenSourceDetails`.
- MOB-08 remains compatible through safe defaults and does not need to display transaction status.

Backend-ready MOB-09 boundary:

- `GET /api/transactions`

Approved query behavior includes applicable values for:

- `module`
- `direction`
- `status`
- date range
- source object
- `limit=20`
- cursor

The exact NestJS transport serialization will be finalized in the API Contracts document and backend implementation, while the Flutter domain boundary already preserves these approved filter semantics.

Important pagination rule:

Flutter does not invent authoritative totals or page membership.

The backend is responsible for stable newest-first ordering, cursor validity, object-level authorization, and returning an internally consistent page.

Important source rule:

A selected source must belong to the selected module.

Flutter validates this projection but final source ownership and access remain backend-authoritative.

Important transaction rule:

- Supported transaction types remain:
  - `RENTAL_RECEIVED`
  - `RENTAL_PAID`
  - `JAM3ETE_PAYOUT`
  - `JAM3ETE_CONTRIBUTION`
- Amount is absolute and positive.
- Direction is derived from type.
- Transaction IDs must be unique across loaded pages.
- Combined pages must remain newest first.

Verification:

- MOB-09 provider-focused tests: 7 / 7 passed.
- MOB-09 screen-focused tests: 5 / 5 passed.
- Real Wallet router regression includes the real MOB-09 screen.
- Full Flutter regression suite after MOB-09 + MOB-10 integration: 298 / 298 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## 12M. MOB-10 - Transaction Details

Route:

`/wallet/transactions/:transactionId`

Primary user:

Authenticated DARRA user opening one simulated transaction that the backend authorizes the user to view.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated Transaction Details screen inside the shared DARRA application shell.
- Route-level `transactionId` loading.
- Reuse of the shared `WalletTransactionRecord`; no duplicate authoritative transaction model.
- Dedicated `WalletTransactionDetails` projection with `currencyCode`.
- JOD-only validation for the current training scope.
- Requested route `transactionId` must match the backend-returned `transactionId`.
- Added / Deducted direction presentation.
- Signed JOD amount presentation while storing the underlying amount as absolute positive data.
- Status hero with icon and text:
  - Completed
  - Pending
  - Failed
- Transaction Type.
- Date & Time.
- Source Module.
- Related To source display.
- Transaction ID.
- Copy Transaction ID.
- Exact success message:
  - `Transaction ID copied.`
- Conditional source-navigation action controlled by `canOpenSource`.
- Jam3ete source action opens `/associations/:associationId`.
- Rental source action opens `/rentals/:contractId`.
- Historical source display remains visible when source details are no longer accessible.
- Optional Related Payment section when `paymentId` exists.
- Optional `VIEW PAYMENT DETAILS` navigation to MOB-11.
- `BACK TO WALLET`.
- Loading skeleton.
- Authentication-required state.
- Forbidden state.
- Not-found state.
- Network / unavailable / server / unexpected failure handling.
- Inconsistent-response handling.
- Retry only for retryable failure classes.
- Protected authentication / authorization states do not expose transaction data.
- Riverpod automatic retry disabled.
- Training disclaimer:
  - `This is a simulated transaction and is not financial proof.`
- English-only UI.
- Supplied designer location / `Amman Branch Processing` panel removed.
- Supplied `Download PDF Receipt` action removed.
- No receipt is represented as legal or financial proof.

Backend-ready MOB-10 read boundary:

- `GET /api/transactions/:transactionId`

The backend remains authoritative for:

- Authentication.
- Object-level authorization.
- Transaction ownership.
- Transaction existence.
- Transaction identity.
- Transaction type.
- Transaction status.
- Amount.
- Currency.
- Occurrence timestamp.
- Source identity.
- Source display.
- Source-open permission.
- Optional payment identity.

Important authorization rule:

Knowing or guessing a `transactionId` must never grant access.

The backend must authorize the requested transaction for the authenticated user before returning protected data.

Important identity rule:

Flutter rejects a response when the returned transaction ID does not match the requested route ID.

Important payment rule:

`paymentId` remains optional.

MOB-10 does not fabricate a payment record for a transaction that does not carry an authoritative payment identity.

Important source-history rule:

A historical transaction may remain visible even when its source object is no longer openable.

In that case, Flutter retains the safe returned source display name while removing the source-navigation action.

Verification:

- MOB-10 provider-focused tests: 8 / 8 passed.
- MOB-10 screen-focused tests: 7 / 7 passed.
- MOB-10 focused provider + screen + real wallet-router tests: 20 / 20 passed.
- Real Wallet router opens `WalletTransactionDetailsScreen`.
- Complete Flutter regression suite: 298 / 298 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## 12N. MOB-11 - Payment Details

Route:

`/wallet/payments/:paymentId`

Primary user:

Authenticated DARRA user opening one simulated payment record that the backend authorizes the user to view.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated Payment Details screen inside the shared DARRA application shell.
- Route-level `paymentId` loading.
- Requested `paymentId` and returned identity validation.
- User-facing `paymentNumber` kept separate from internal `paymentId`.
- JOD-only validation for the current training scope.
- Amount, payment status, due date, source, and coverage presentation.
- Rental covered-period and Jam3ete cycle/share coverage.
- Backend-authoritative source-open permission.
- Optional `paidAt`.
- Optional related `transactionId` with MOB-10 navigation.
- Payment ID copy with `Payment ID copied.` feedback.
- Payment-status timeline.
- Supported states: `SCHEDULED`, `DUE`, `PROCESSING`, `PAID`, `FAILED`, `RETRYING`, `OVERDUE`.
- Authentication-required, forbidden, not-found, network, unavailable, server, unknown, and inconsistent-response handling.
- Explicit Retry where appropriate.
- Riverpod automatic retry disabled.
- No `PAY NOW`, no `RETRY PAYMENT`, no partial/overpayment/split payment, no interest, no penalties, no late fees, no real card/bank data, and no PDF receipt.
- Exact training notice: `No real money was processed. This payment record is for training only.`

Temporary integration support:

- `wallet-payment-*` identities resolve through the unified Wallet transaction fixture.
- RNT-07-style `rental-contract-*-payment-*` identities resolve through Rentals payment/detail boundaries.
- Paid RNT-07 records preserve related rental transaction identity.
- MOB-10 was hardened to resolve the related RNT-07 rental transaction identity family.

Backend-ready boundary:

- `GET /api/payments/:paymentId`

The backend remains authoritative for identity, authorization, payment number, amount, currency, status, due date, coverage, source, optional `paidAt`, optional related `transactionId`, and timeline events.

Important timeline rule:

The production Flutter client renders backend-returned payment timeline events and timestamps.

Any timeline constructed by the current mock provider is simulated backend fixture data for UI development only and must not become production Flutter business logic.

Verification:

- Provider-focused tests: 9 / 9 passed.
- Screen-focused tests: 10 / 10 passed.
- Integration tests: 2 / 2 passed.
- Focused Wallet regression: 41 / 41 passed.
- Full Flutter regression after MOB-12 integration: 346 / 346 passed.
- Flutter analysis: No issues found.
- Real NestJS / Dio integration: Pending.

## 12O. MOB-12 - Notifications

Route:

`/notifications`

Primary user:

Authenticated DARRA user reviewing Jam3ete, Rentals, Wallet, Payment, workflow, and system notifications.

Status:

Implemented and automated tests passed.

Implemented:

- Dedicated Notifications screen inside `DarraAppShell`.
- User-facing shell destination renamed from `Alerts` to `Notifications`.
- Temporary `AppRoutes.alerts` compatibility alias points to `/notifications`; new code uses `AppRoutes.notifications`.
- Global unread count.
- Filters: All, Jam3ete, Rentals, Wallet.
- Dynamic date grouping.
- Read / unread visual distinction.
- Mark-one-read and Mark-all-read.
- Backend-authoritative `readAt` and unread count after successful mutations.
- Optimistic read-state updates with rollback on failure.
- Mutation sequencing to prevent refresh/filter/load-more races with in-flight read mutations.
- Shared unread-count provider used by MOB-12, the app bar, and bottom navigation.
- Pull-to-refresh.
- Cursor-ready 20-record pagination and Load More.
- Inline pagination failure without losing loaded records.
- Empty state: `You have no notifications.`
- Mark-all-read feedback: `All notifications marked as read.`
- Unavailable-target feedback: `This notification target is no longer available.`
- Authentication-required, forbidden, retryable connection/unavailable, and protected-data handling.
- Typed notification modules, types, and target hierarchy.
- No arbitrary backend-provided Flutter route string.
- Target mapping includes Jam3ete Details, Association Invitations, Association Join Request, Rental Details, Tenant Verification, Tenant Contract Review, Rental Termination Review, MOB-11 Payment Details, and MOB-10 Transaction Details.
- System notifications may have no target.
- Notification rows do not execute business decisions such as Accept / Reject.
- No designer-only confetti behavior.
- English-only `Jam3ete` naming.
- Synthetic training fixtures only.

Backend-ready boundaries:

- `GET /api/notifications`
- `PATCH /api/notifications/:notificationId/read`
- `PATCH /api/notifications/read-all`

Approved list-query semantics include optional module filter, `limit=20`, and cursor pagination.

The backend remains authoritative for notification ownership, title/message, timestamps, global unread count, target identifiers/availability, target authorization, stable pagination, persistence, and audit behavior.

Important routing rule:

NestJS returns typed target data and identifiers. Flutter maps known target types to `AppRoutes`.

Every destination still performs its own backend object-level authorization.

Verification:

- Provider-focused tests: 11 / 11 passed.
- Focused provider + screen + protected-data + router tests: 27 / 27 passed.
- Main navigation naming regression: 2 / 2 passed.
- Complete Flutter regression suite: 346 / 346 passed.
- Flutter analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF warnings only.
- Real NestJS / Dio integration: Pending.

## 12P. MOB-14 - Profile

Status:

- Design: Approved after product review of the supplied designer reference.
- UI: Implemented.
- Mock provider boundary: Implemented.
- API integration: Pending.
- Automated tests: Passed.
- Route: `/profile`.

Purpose:

MOB-14 is the authenticated user's Account Hub. It presents a concise profile identity and backend-ready cross-module summary without becoming the source of truth for Jam3ete, Rentals, or Wallet business state.

Implemented behavior:

- Uses the shared `DarraAppShell`.
- Root Profile tab has no back button.
- Displays safe initials derived from full name; no external profile image is required.
- Displays full name and username.
- Displays Jam3ete count.
- Displays Rental Contracts count.
- Displays Wallet balance in JOD.
- Wallet summary opens MOB-08 `/wallet`.
- Edit Profile opens MOB-15 `/profile/edit`.
- Manage Mock Payment Card opens MOB-16 `/wallet/card`.
- Settings opens MOB-17 `/profile/settings`.
- Actions respect backend-ready permission flags.
- Favorites is not present because MOB-13 is removed from core scope.
- Support Center is not present because no approved support-center workflow exists.
- Logout requires confirmation and returns to `/login` in the current training build.
- No real session/token cleanup is claimed before the Auth/session layer is implemented.
- Supports loading, pull-to-refresh, retryable infrastructure errors, protected authentication failure, forbidden state, inconsistent-response rejection, and disabled permission states.
- Profile data remains synthetic / simulated until NestJS integration.

Backend-ready read boundary:

- `GET /api/users/me/profile`

The backend remains authoritative for authenticated user identity, profile visibility, summary values, currency, and action permissions.

MOB-14 automated verification:

- Focused provider + screen + real-router tests: 13 / 13 passed.
- Complete Flutter regression suite: 359 / 359 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF warning only.
- Real NestJS / Dio integration: Pending.

## 12Q. MOB-15 - Edit Profile

Route:

`/profile/edit`

Primary user:

Authenticated DARRA user updating approved editable profile information.

Status:

Implemented, verified, and committed.

Source-control checkpoint:

`e988525 feat(profile): implement MOB-15 edit profile`

Approved implementation principles:

- Reuses the existing Profile account context and shared DARRA navigation structure.
- Does not introduce a second account identity model.
- Keeps backend authority over authenticated identity, permissions, uniqueness, validation, and persistence.
- Uses a dedicated backend-ready edit-profile model/provider boundary rather than mutating MOB-14 display state directly inside widgets.
- Preserves safe return to MOB-14 Profile after a successful update.
- Protects against duplicate submission while a save is in progress.
- Supports field validation, retryable update failures, authentication-required state, permission restrictions, inconsistent-response protection, and authoritative post-update state.
- Keeps unsupported profile-photo upload outside the approved first version.
- Favorites, Support Center, social profile fields, government ID, and unsupported account metadata remain excluded.
- Current data and mutations are simulated / mock-backed until NestJS / Dio integration.
- The exact transport-level mutation contract is governed by `05_API_CONTRACTS.md`; this Project Status file must not invent a different endpoint.

Verification:

- MOB-15 focused tests: 19 / 19 passed.
- Complete Flutter regression suite at the MOB-15 checkpoint: 377 / 377 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## 12R. MOB-16 - Manage Mock Payment Card

Route:

`/wallet/card`

Primary user:

Authenticated DARRA user managing the one simulated payment-card profile used only for training flows.

Status:

Implemented, verified, and committed.

Source-control checkpoint:

`d18f396 feat(wallet): implement MOB-16 mock payment card`

Final approved product behavior:

- The training account supports zero or one active mock payment card.
- MOB-16 supports Create, View, and Remove.
- Editing an existing card is not part of the approved first-version behavior.
- Cardholder name is sourced from the authenticated Profile context rather than maintained as an unrelated independent identity.
- No real PAN is stored or requested.
- No CVV/CVC is stored or requested.
- No PIN, IBAN, bank credentials, bank account, payment-gateway, top-up, transfer, settlement, or real financial-processing behavior is introduced.
- Creating or removing the mock card does not change the Unified Wallet balance.
- Removing the mock card does not erase historical payments, transactions, Jam3ete records, or Rental records.
- Backend authority controls whether a mock card already exists and whether removal is still valid.
- Authentication / authorization failures clear protected card data from the current presentation state.
- Already-exists and stale-removal conflicts are handled authoritatively rather than guessed by Flutter.
- Loading, empty, retryable failure, creating, removing, conflict, and protected states are supported.
- Navigation remains source-aware:
  - Wallet -> Mock Payment Card -> Wallet.
  - Profile -> Mock Payment Card -> Profile.
- All card data remains synthetic training data.

Approved backend-ready boundaries:

- `GET /api/users/me/mock-payment-card`
- `POST /api/users/me/mock-payment-card`
- `DELETE /api/users/me/mock-payment-card`

Important backend rules:

- At most one active mock payment card exists for the authenticated account.
- Create must reject an authoritative already-existing-card conflict.
- Remove must revalidate current card state and reject stale removal safely.
- No mock-card mutation may mutate the authoritative Wallet ledger merely because the card profile was created or removed.
- Historical transaction/payment records remain preserved independently from the current mock-card profile.

Verification:

- MOB-16 focused tests: 33 / 33 passed.
- Complete Flutter regression suite at the MOB-16 checkpoint: 398 / 398 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Working tree was clean after commit `d18f396`.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## 12S. MOB-17 - Settings

Route:

`/profile/settings`

Primary user:

Authenticated DARRA user reviewing and updating the approved first-version account settings.

Status:

Implemented and fully verified locally; documentation synchronized; API integration pending.

Implemented:

- Real `SettingsScreen` replaces the former Settings placeholder.
- Approved In-app Notifications preference.
- Backend-ready permission flag controls whether the notification preference can be changed.
- Permission-disabled preference remains visible but disabled with explanatory feedback.
- Optimistic preference update.
- Authoritative successful response replaces local state.
- Failed update restores the previous authoritative value.
- Duplicate/in-flight update actions are prevented.
- Language is displayed as `English`.
- No Arabic toggle or multi-language switching is introduced in the first version.
- No unapproved Email Alerts setting.
- No unapproved Push Notifications setting.
- Terms and Conditions action reuses MOB-06 using the Settings read-only source context.
- Terms navigation preserves:
  - `source=settings`
  - `section=terms`
- Shared `DarraLogoutButton` is reused by MOB-14 Profile and MOB-17 Settings.
- Logout requires confirmation.
- Cancel keeps the user on Settings.
- Confirmed logout returns to `/login`.
- Current logout behavior does not falsely claim JWT/access-token/refresh-token cleanup.
- Real secure session cleanup remains a future Auth/session-layer responsibility.
- Loading state.
- Authentication-required protected state.
- Retryable load failure with explicit Try Again.
- Retry recovery.
- Update/network failure with rollback.
- Inconsistent/unsupported data protection through the provider/model boundary.
- English-only UI.
- Training-only data.

Approved backend-ready boundaries:

- `GET /api/users/me/settings`
- `PATCH /api/users/me/settings`

The backend remains authoritative for:

- Authenticated account identity.
- Current settings values.
- Permission to change the in-app notification preference.
- Final persisted notification preference.
- Validation.
- Authentication / authorization.
- Audit behavior when implemented.

Important scope rule:

MOB-17 does not create unsupported settings categories merely to fill the screen. The approved first version remains intentionally small.

Important logout architecture rule:

The reusable UI component currently performs confirmation and navigation only.

When real authentication integration begins, token/session cleanup must be performed through the centralized Auth/session layer before navigation to Login. Secure token cleanup must not be implemented as ad-hoc logic inside individual Profile or Settings widgets.

Verification:

- Targeted Settings provider + Settings screen + Profile router tests: 18 / 18 passed.
- Full Flutter regression suite after MOB-17: 415 / 415 passed.
- Flutter static analysis: No issues found (`4.9s`).
- `git diff --cached --check`: No whitespace errors.
- Settings route integration verified.
- Profile logout extraction reviewed; former behavior was preserved in reusable `DarraLogoutButton`.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## 13. Current Flutter Data Architecture

The current Jam3ete, Rentals, Unified Wallet, All Transactions, Transaction Details, Payment Details, Notifications, Profile, Edit Profile, Mock Payment Card, and Settings implementations use temporary Riverpod providers and simulated backend-ready stores / loaders.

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
- Wallet transaction status.
- Wallet transaction object-level authorization.
- Wallet transaction filter results.
- Wallet pagination/cursor correctness.
- Wallet source-object authorization.
- Wallet source-open permission.
- Optional payment identity.
- Authenticated profile-edit validation and persistence.
- Mock payment-card existence and lifecycle.
- Mock payment-card create/remove conflicts.
- Settings values and settings-update permissions.
- In-app notification preference persistence.
- Secure logout/session invalidation when the real Auth layer is connected.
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

### Profile and Account Architecture

MOB-14 Profile remains the backend-authoritative account summary boundary.

MOB-15 Edit Profile uses a dedicated edit-profile state/mutation boundary and does not mutate unrelated feature providers to create authoritative account state.

MOB-16 Manage Mock Payment Card uses a dedicated mock-card boundary with zero-or-one active-card semantics. The mock card is a training profile object only and is not the authoritative Wallet balance or transaction ledger.

MOB-17 Settings uses:

- `settings_models.dart`
- `settings_provider.dart`
- `settings_screen.dart`
- Reusable `darra_logout_button.dart`

The Settings provider separates load and update executors so the temporary mock transport can later be replaced by Dio / NestJS integration.

Notification-preference updates may be presented optimistically, but a failed mutation restores the prior authoritative value.

The reusable logout button is presentation/navigation infrastructure only. Real token clearing and server/client session invalidation belong in the centralized Auth/session layer when backend integration begins.

### Wallet Architecture

MOB-08 uses a dedicated wallet domain projection in `wallet_models.dart` and a replaceable `WalletLoader` boundary in `wallet_provider.dart`.

The Unified Wallet provider validates currency, lifetime reconciliation, current-month values, recent-transaction count, newest-first ordering, transaction identity, and unique transaction IDs before exposing data to the screen.

Riverpod automatic retry is disabled for the Unified Wallet provider. Network or availability retry is user-triggered from the screen.

The current mock wallet projection is independent from Jam3ete and Rentals presentation providers. This avoids deriving authoritative financial totals in Flutter and preserves a clean replacement boundary for the future NestJS implementation.

MOB-08 preserves `transactionId`, optional `paymentId`, and source-object identity for downstream shared Wallet screens.

MOB-09 extends the shared wallet transaction model with `WalletTransactionStatus` and backend-authoritative `canOpenSource`.

MOB-09 uses:

- `wallet_transactions_models.dart`
- `wallet_transactions_provider.dart`
- `wallet_transactions_screen.dart`

The MOB-09 provider has separate replaceable boundaries for:

- Transaction pages.
- Source-filter options.

The provider validates:

- Filter consistency.
- Source/module consistency.
- Page size.
- Newest-first ordering.
- Unique transaction IDs.
- Cursor state.
- Cross-page unique identity.
- Cross-page newest-first ordering.

First-page loading, refresh, and load-more failures remain separate concerns.

A pagination failure does not discard already loaded records.

MOB-10 uses:

- `wallet_transaction_details_models.dart`
- `wallet_transaction_details_provider.dart`
- `wallet_transaction_details_screen.dart`

The MOB-10 provider loads by route `transactionId`, validates JOD currency for the current training scope, validates the returned record, and requires the returned transaction ID to match the requested route ID.

MOB-10 reuses `WalletTransactionRecord` rather than duplicating authoritative transaction fields.

The temporary MOB-09 and MOB-10 loaders use deterministic synthetic data shaped for later Dio / NestJS replacement.

These boundaries are intentionally structured so the mock transport can later be replaced by Dio / NestJS integration without moving backend-authoritative business rules into the screen.


### Payment Details Architecture

MOB-11 uses a dedicated payment-details domain projection, replaceable payment loader, and shared route integration.

The provider preserves `paymentId`, `paymentNumber`, source identity, source-open permission, amount, currency, status, due date, coverage, optional `paidAt`, optional `transactionId`, and timeline data.

The real backend remains authoritative for every persisted payment field and timeline event. Synthetic timeline construction in the current mock provider is fixture-generation behavior only.

### Notifications Architecture

MOB-12 uses dedicated notification domain models, one shared unread-count provider, a replaceable Notifications page loader, and replaceable mark-one-read / mark-all-read mutation boundaries.

The provider validates identity, safe content, read timestamps, typed targets, newest-first ordering, unique IDs, cursor consistency, and cross-page ordering.

Successful mutation responses are authoritative for final `readAt` and global unread count. Failed optimistic mutations roll back.

Notifications use typed target data rather than backend-provided Flutter route strings. Every target destination performs its own backend object-level authorization.

The backend remains authoritative for the global unread count; Flutter must not infer the real total only from loaded pages.

Mock stores and mock loaders must not be treated as the final production data source.

## 14. Planned Backend Endpoints

### Authenticated User Profile

Approved MOB-14 read boundary:

- `GET /api/users/me/profile`

The MOB-14 response is backend-authoritative for:

- `userId`
- `fullName`
- `username`
- `summary.jam3eteCount`
- `summary.rentalContractsCount`
- `summary.walletBalance`
- `summary.currencyCode`
- `permissions.canEditProfile`
- `permissions.canManageMockCard`
- `permissions.canOpenSettings`

Current training currency is `JOD`.

Flutter may derive safe display initials from `fullName`; initials are presentation data and are not required to be persisted.

Authentication or authorization failure must not expose protected profile information.

MOB-15 Edit Profile uses the authenticated Profile/account boundary and a dedicated update abstraction. The exact REST mutation path and payload must remain synchronized with `05_API_CONTRACTS.md`; this Project Status file does not redefine or invent a competing endpoint.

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

RNT-07 itself does not define the shared Payment Details or Transaction Details read contracts; those belong to the implemented MOB-11 / MOB-10 shared modules. RNT-07 also does not define a PDF schedule-export endpoint or termination mutation endpoint.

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
- Transaction status
- Title
- `sourceObjectId`
- `sourceDisplayName`
- Backend-authoritative source-open permission
- Absolute positive amount
- `occurredAt`

Supported transaction types:

- `RENTAL_RECEIVED`
- `RENTAL_PAID`
- `JAM3ETE_PAYOUT`
- `JAM3ETE_CONTRIBUTION`

Supported transaction statuses:

- `COMPLETED`
- `PENDING`
- `FAILED`

Approved MOB-09 read boundary:

- `GET /api/transactions`

MOB-09 query semantics support:

- Module filter.
- Direction filter.
- Status filter.
- Date range.
- Optional source object filter.
- `limit=20`.
- Cursor pagination.

The backend must:

- Authorize the authenticated user's ledger.
- Apply filters authoritatively.
- Keep newest-first ordering stable.
- Return only authorized source context.
- Return a valid cursor only when more results exist.
- Prevent duplicate transaction identities across a cursor sequence.
- Return internally consistent transaction records.

Approved MOB-10 read endpoint:

- `GET /api/transactions/:transactionId`

The MOB-10 response must provide the authenticated user's authorized transaction detail including:

- `transactionId`
- Optional `paymentId`
- Transaction type
- Transaction status
- Title
- Source module
- `sourceObjectId`
- `sourceDisplayName`
- `canOpenSource`
- Absolute positive amount
- `currencyCode`
- `occurredAt`

The backend must enforce object-level authorization before returning any protected transaction detail.

The returned `transactionId` must match the requested route ID.

The current mobile scope accepts `JOD`.

MOB-10 does not create, mutate, settle, reverse, or download a real financial transaction.

### Payment Details

Approved MOB-11 read endpoint:

- `GET /api/payments/:paymentId`

The response must preserve backend-authoritative payment identity, user-facing payment number, source context, amount, currency, status, due date, coverage, optional `paidAt`, optional related `transactionId`, and payment timeline events.

The returned payment identity must match the requested route identity.

The current training scope accepts `JOD` and supports `SCHEDULED`, `DUE`, `PROCESSING`, `PAID`, `FAILED`, `RETRYING`, and `OVERDUE`.

The backend returns authoritative timeline timestamps. Flutter does not reconstruct production payment history from due dates or local assumptions.

### Notifications

Approved MOB-12 endpoints:

- `GET /api/notifications`
- `PATCH /api/notifications/:notificationId/read`
- `PATCH /api/notifications/read-all`

Approved list query semantics include optional module filter, `limit=20`, and cursor pagination.

List and mutation responses expose the authenticated user's global unread count.

Read mutations return authoritative `readAt`.

Notification targets are typed data with identifiers and availability metadata; the backend must not return arbitrary Flutter route strings.

Every target endpoint remains responsible for its own authenticated object-level authorization.

### Mock Payment Card

Approved MOB-16 endpoints:

- `GET /api/users/me/mock-payment-card`
- `POST /api/users/me/mock-payment-card`
- `DELETE /api/users/me/mock-payment-card`

The backend must enforce:

- Authenticated-object access.
- Zero or one active mock payment card per account.
- Synthetic/mock data only.
- Authoritative already-exists conflict handling.
- Authoritative stale-removal/current-state validation.
- Historical payment and transaction preservation after card removal.
- No Wallet balance mutation merely from card create/remove.
- No real PAN, CVV/CVC, PIN, IBAN, bank credentials, payment-gateway, transfer, top-up, settlement, or real payment behavior.

### Settings

Approved MOB-17 endpoints:

- `GET /api/users/me/settings`
- `PATCH /api/users/me/settings`

The Settings response/mutation remains backend-authoritative for:

- In-app notification preference.
- Permission to update that preference.
- Validation and persistence.
- Authentication and object-level authorization.
- Audit behavior when backend audit scope is implemented.

The first mobile version remains English-only. No language-switch mutation is approved.

Terms are reused through MOB-06 and are not duplicated as a separate Settings legal-content endpoint.

Logout/session invalidation belongs to the Auth/session layer and is not represented as a fake Settings-only token-clearing API.

No real banking, transfer, top-up, payment-card processing, financial receipt, or real payment mutation is introduced by MOB-08 through MOB-12.

## 15. Quality Verification

Latest verified date:

2026-08-17

Current verified state:

- MOB-15 focused tests: 19 / 19 passed.
- MOB-15 checkpoint full Flutter regression: 377 / 377 passed.
- MOB-16 focused tests: 33 / 33 passed.
- MOB-16 checkpoint full Flutter regression: 398 / 398 passed.
- MOB-17 targeted Settings provider + screen + Profile router tests: 18 / 18 passed.
- Final complete Flutter regression suite after MOB-05: 442 / 442 passed.
- Flutter static analysis: No issues found.
- Latest full-project analysis:
  - `No issues found! (ran in 4.9s)`
- `git diff --cached --check`: No whitespace errors.
- Current staged MOB-17 diff review confirmed the Profile logout extraction is reusable behavior, not a deleted feature.
- Real NestJS / Dio integration: Pending.
- Final APK / physical Android runtime verification: Pending.

Latest MOB-17 verification:

~~~text
dart format <MOB-17 files and related router/profile tests>
Formatted 9 files.

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 4.9s)

flutter test test\settings_provider_test.dart test\settings_screen_test.dart test\app_router_profile_test.dart
00:04 +18: All tests passed!

flutter test
00:57 +415: All tests passed!

git diff --cached --check
# No whitespace errors were reported.
~~~

Verified MOB-17 edge cases:

- Approved settings only are rendered.
- In-app Notifications is present.
- Language is shown as English.
- Change Password is not invented inside MOB-17.
- Email Alerts and Push Notifications are not invented.
- Arabic language switching is not introduced.
- Notification preference can update successfully.
- Permission-disabled notification preference cannot be changed.
- Failed updates restore the previous authoritative value.
- Authentication-required state hides protected Settings content.
- Terms opens MOB-06 using the Settings read-only source context.
- Logout Cancel keeps the user on Settings.
- Confirmed Logout returns to Login.
- Retryable initial load failure can recover through explicit Try Again.
- Settings route opens the real `SettingsScreen` rather than the former placeholder.
- The real Profile router does not fall through to Page Not Found.
- The complete Flutter regression suite remains green after Settings integration.

MOB-16 checkpoint retained:

- Focused tests: 33 / 33 passed.
- Full Flutter regression: 398 / 398 passed.
- Flutter analysis: No issues found.
- Source-control commit: `d18f396 feat(wallet): implement MOB-16 mock payment card`.

MOB-15 checkpoint retained:

- Focused tests: 19 / 19 passed.
- Full Flutter regression: 377 / 377 passed.
- Flutter analysis: No issues found.
- Source-control commit: `e988525 feat(profile): implement MOB-15 edit profile`.

Historical MOB-11 + MOB-12 checkpoint retained below.

MOB-11 + MOB-12 verification at that checkpoint:

~~~text
flutter analyze
Analyzing mobile_app...
No issues found! (ran in 16.6s)

flutter test
01:24 +346: All tests passed!

git diff --check
# No whitespace errors were reported.
# Windows LF/CRLF working-copy warnings were informational only.
~~~

Verified MOB-11 edge cases:

- Requested and returned payment identities must match.
- Unsupported currency is rejected for the current JOD-only scope.
- Rental-period and Jam3ete-cycle coverage remain distinct typed contexts.
- `paidAt` is optional and only valid for a `PAID` record.
- Source navigation remains backend-authoritative.
- Related transaction navigation is conditional on an authoritative `transactionId`.
- RNT-07 rental payment and related transaction identity families resolve through the shared MOB-11 / MOB-10 boundaries.
- No payment mutation, partial payment, overpayment, split payment, penalty, late fee, real card data, or PDF receipt behavior is introduced.
- Production payment timeline timestamps remain backend-authoritative.

Verified MOB-12 edge cases:

- Initial load synchronizes the shared unread badge.
- Filtered pages preserve the backend global unread count.
- Cursor pages remain newest first and reject duplicate IDs.
- Refresh failure can preserve current items.
- Mark-one-read uses backend-authoritative `readAt` / unread count after success and rolls back on failure.
- Mark-all-read uses the backend timestamp for previously unread records and rolls back on failure.
- Refresh/filter/load-more cannot race an active read mutation.
- Empty, network, authentication, unavailable-target, and normal-content states are covered.
- Notification rows contain no designer-only inline Accept mutation.
- `/notifications` opens the real MOB-12 screen in `DarraAppShell`.
- User-facing `Alerts` naming is removed from the shell.
- Payment targets open the approved MOB-11 route.
- Unavailable targets do not navigate.

Historical MOB-09 + MOB-10 checkpoint retained below.

Latest MOB-09 + MOB-10 verification:

~~~text
flutter test test\wallet_transaction_details_provider_test.dart test\wallet_transaction_details_screen_test.dart test\app_router_wallet_test.dart
00:12 +20: All tests passed!

flutter analyze
Analyzing mobile_app...
No issues found! (ran in 7.4s)

flutter test
01:15 +298: All tests passed!

git diff --check
# No whitespace errors were reported.
~~~

Verified MOB-09 edge cases:

- Filter options and first page load together through replaceable backend-ready loader boundaries.
- Module, direction, status, date-range, and conditional source filters are represented explicitly.
- A selected source cannot remain attached to an incompatible module.
- Date range rejects `From > To`.
- A page cannot exceed 20 records.
- `hasMore=true` requires a non-empty next cursor and at least one returned record.
- Final pages do not retain an active next cursor.
- Every transaction must have valid identity and a positive finite absolute amount.
- Each page must be newest first.
- Transaction IDs must be unique.
- Combined loaded pages must remain newest first and unique.
- Pagination failure preserves already loaded records.
- Refresh failure may preserve existing visible records while surfacing the failure.
- Inconsistent filter options are rejected.
- Duplicate IDs across cursor pages are rejected.
- Jam3ete selection exposes a Jam3ete source filter.
- Filtered empty state offers Clear Filters.
- Payment-backed transaction rows route to MOB-11.
- Non-payment transaction rows route to MOB-10.
- Real application routing opens MOB-09 inside `DarraAppShell`.
- Designer duplicate header/navigation, hard-coded October dates, unsupported Maintenance transaction, and `Jam'iya` naming were not introduced.

Verified MOB-10 edge cases:

- Route `transactionId` is trimmed before loading.
- Empty route IDs are rejected before a valid detail is exposed.
- Backend not-found remains a dedicated 404-style state.
- Backend forbidden remains a protected state.
- Returned transaction ID must match the requested ID.
- Unsupported currency is rejected as inconsistent for the current JOD-only training scope.
- Unexpected loader exceptions become an Unknown transaction-details failure.
- Full transaction details render Added/Deducted amount, type, status, date/time, module, source, transaction ID, and optional payment relation.
- Source and payment actions are conditional.
- When source navigation is not allowed, the source display remains visible but the action is absent.
- Network failure exposes explicit Retry.
- Not-found and forbidden states do not expose protected transaction content.
- Authentication-required state exposes Sign In.
- Payment action routes to the approved MOB-11 path.
- Source action routes to the approved Rental / Jam3ete details path.
- The screen contains no PDF Receipt action and no `Amman Branch Processing` location panel.
- The exact training disclaimer states that the transaction is simulated and is not financial proof.
- The real application router opens MOB-10 inside `DarraAppShell`.
- The complete Flutter regression suite remains green after MOB-09 and MOB-10 integration.

Latest MOB-08 verification retained:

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
~~~

Verified MOB-08 edge cases remain preserved:

- Lifetime totals must reconcile before wallet data is exposed.
- More than five recent activity records are rejected as inconsistent.
- Recent activity must be newest first.
- Duplicate transaction IDs are rejected.
- Transaction amounts are absolute and direction is derived from the transaction type.
- Payment-related transactions preserve `paymentId`.
- Non-payment transaction identity remains available through `transactionId`.
- Loading renders a dedicated wallet loading state.
- Empty activity renders an explicit zero-activity state.
- Retryable network failure exposes explicit Retry.
- Authentication-required failure hides protected wallet data.
- MOB-08 does not display Bank Top-up or `Secured Account`.
- The complete Flutter regression suite remains green after downstream MOB-09 and MOB-10 integration.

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
      |
      | REST / JSON
      v
NestJS Backend
      |
      v
Prisma ORM
      |
      v
PostgreSQL

Next.js Administration Portal
      |
      +---- REST / JSON ----> NestJS Backend
~~~

Client applications never communicate directly with PostgreSQL.

---
## 17. Current Blockers

No active technical blocker.

Completed mobile scope:

- Jam3ete: ASC-01 through ASC-13.
- Rentals: RNT-01 through RNT-09.
- Shared / Account implemented:
  - MOB-01
  - MOB-02
  - MOB-03
  - MOB-06
  - MOB-07
  - MOB-08
  - MOB-09
  - MOB-10
  - MOB-11
  - MOB-12
  - MOB-14
  - MOB-15
  - MOB-16
  - MOB-17
- MOB-13 Favorites: removed from approved core scope.

Current verified test state:

- MOB-15 focused tests: 19 / 19 passed.
- MOB-16 focused tests: 33 / 33 passed.
- MOB-17 targeted tests: 18 / 18 passed.
- Full Flutter tests: 442 / 442 passed.
- Flutter static analysis: No issues found (`4.9s`).
- `git diff --cached --check`: No whitespace errors.

Remaining non-blocking mobile work:

- Synchronize the final mobile-completion project documentation.
- Preserve the clean MOB-04 and MOB-05 source-control checkpoints.
- MOB-04 Forgot Password is complete and committed as `d023211`.
- MOB-05 Reset Password is complete and committed as `284149d`.
- Final mobile-wide regression and static analysis are complete.
- Complete real NestJS / Dio integration in the backend phase.
- Complete final release APK / physical Android runtime verification.

iOS compilation and simulator testing require macOS with Xcode and are not part of the current Windows development environment.

## 18. Next Development Phase

### Mobile Release Checkpoint

Current completed status:

- Jam3ete: 13 / 13 implemented.
- Rentals: 9 / 9 implemented.
- MOB-08 Unified Wallet: Implemented, verified, and committed.
- MOB-09 + MOB-10: Implemented, verified, and committed as `6fe5bf9`.
- MOB-11 + MOB-12: Implemented, verified, protected-data hardened where applicable, and committed as `4e25d8d`.
- MOB-13 Favorites: Removed from approved scope.
- MOB-14 Profile: Implemented and verified.
- MOB-15 Edit Profile: Implemented, verified, and committed as `e988525`.
- MOB-16 Manage Mock Payment Card: Implemented, verified, and committed as `d18f396`.
- MOB-17 Settings: Implemented and fully verified locally; documentation synchronized in the current focused checkpoint.
- Shared / Account implemented screens: 16 / 16 (100%).
- Mobile implemented screens: 38 / 38 (100%).
- Total core implemented screens: 38 / 45 (84.4%).
- Full Flutter regression suite: 442 / 442 passed.
- Flutter static analysis: No issues found.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

Immediate next actions:

1. Preserve the completed 38 / 38 mobile implementation checkpoint.
2. Preserve MOB-04 commit `d023211`.
3. Preserve MOB-05 commit `284149d`.
4. Keep recovery simulated and privacy-safe until the real backend recovery design is implemented.
5. Preserve the clean final Flutter analysis and 442 / 442 regression result.
6. Preserve unresolved business decisions until explicitly approved.
7. Keep all financial/card/profile/settings data simulated until real NestJS integration.
8. Build the Android release APK and perform deferred physical-device runtime QA when appropriate.

The Jam3ete and Rentals mobile UI phases remain complete.

The Profile/account sequence MOB-14 through MOB-17 is implemented.

Backend integration is not implied by the 38 / 38 mobile implementation count.

## 19. Current Documentation Checkpoint

The Jam3ete implementation documentation remains synchronized through ASC-13.

The Rentals implementation documentation remains synchronized through RNT-09.

MOB-08 through MOB-12 are committed and documented.

MOB-13 remains formally removed from the approved core scope.

MOB-14 Profile is implemented and forms the account hub for the Profile child sequence.

MOB-15 Edit Profile is implemented, verified, and committed as:

`e988525 feat(profile): implement MOB-15 edit profile`

MOB-16 Manage Mock Payment Card is implemented, verified, and committed as:

`d18f396 feat(wallet): implement MOB-16 mock payment card`

MOB-17 Settings is implemented and fully verified locally. Its implementation, tests, and project documentation are synchronized in the current focused checkpoint.

Current synchronized state across the project documents:

- Jam3ete: 13 / 13 (100%).
- Rentals: 9 / 9 (100%).
- MOB-13 Favorites: removed from approved core scope.
- MOB-14 Profile: implemented at `/profile`.
- MOB-15 Edit Profile: implemented at `/profile/edit`.
- MOB-16 Manage Mock Payment Card: implemented at `/wallet/card`.
- MOB-17 Settings: implemented at `/profile/settings`.
- Shared / Account: 16 / 16 (100%).
- Mobile: 38 / 38 (100%).
- Core: 38 / 45 (84.4%).
- MOB-15 focused tests: 19 / 19 passed.
- MOB-16 focused tests: 33 / 33 passed.
- MOB-17 targeted tests: 18 / 18 passed.
- Full Flutter regression: 442 / 442 passed.
- Flutter analysis: No issues found.
- `git diff --cached --check`: No whitespace errors.
- Mock-backed mobile screens remain API Pending.
- Final release APK / physical Android runtime verification remains pending.
- No active technical blocker exists.

Current documentation state:

1. MOB-15 is recorded as implemented / API Pending.
2. MOB-16 is recorded as implemented / API Pending.
3. MOB-17 is recorded as implemented / API Pending.
4. MOB-15 commit `e988525` is preserved.
5. MOB-16 commit `d18f396` is preserved.
6. MOB-17 implementation, tests, and documentation are preserved as one focused source-control checkpoint.
7. MOB-16 backend-ready `GET / POST / DELETE /api/users/me/mock-payment-card` boundaries are recorded.
8. MOB-17 backend-ready `GET / PATCH /api/users/me/settings` boundaries are recorded.
9. MOB-17 English-only and read-only Terms decisions are preserved.
10. Centralized future Auth/session cleanup remains explicit rather than being falsely claimed inside the current widget.
11. MOB-17 targeted tests (18 / 18) remain preserved as history; final Flutter regression is 442 / 442.
12. MOB-04 Forgot Password is implemented and committed as `d023211`.
13. MOB-05 Reset Password is implemented and committed as `284149d`; no approved mobile implementation screen remains.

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
16. Run the complete Flutter regression suite before declaring the screen technically complete.

Documentation and Git workflow:

17. Closely related screens may be grouped into a small checkpoint, normally about two screens, to reduce documentation overhead.
18. Do not let a checkpoint become so large that Git diff review or regression isolation becomes difficult.
19. Before the checkpoint commit, synchronize Project Status, Screen Tracker, API Contracts, Changelog, and Decision Log when product scope or approved behavior changes.
20. Review `git diff`, `git diff --check`, and `git status`.
21. Create one focused Git commit for the checkpoint.
22. Confirm the working tree is clean before starting the next checkpoint.

Do not move unresolved business decisions into hidden client-side behavior.

Do not allow Flutter or Next.js to communicate directly with PostgreSQL.

NestJS remains the authoritative business layer when backend integration begins.

## 21. Previous Verified Milestone — MOB-17

### Milestone

MOB-17 Settings — Final Profile/Account Sequence Screen Before Deferred Password Recovery

### Verified Date

2026-08-17

### Status

Historical MOB-17 checkpoint preserved below; superseded by the MOB-04 / MOB-05 mobile-completion milestone in Section 23

### Verification

- MOB-15 Edit Profile is implemented and committed as `e988525 feat(profile): implement MOB-15 edit profile`.
- MOB-16 Manage Mock Payment Card is implemented and committed as `d18f396 feat(wallet): implement MOB-16 mock payment card`.
- MOB-17 route `/profile/settings` now opens the real Settings screen instead of the former placeholder.
- Approved Settings surface contains In-app Notifications, English language display, Terms and Conditions, and Logout.
- No Change Password row is duplicated inside MOB-17 because password recovery/change remains a separate account/auth concern.
- No Email Alerts or Push Notifications settings were invented.
- No Arabic language toggle was introduced.
- In-app notification preference update supports permission gating, optimistic feedback, authoritative success, rollback on failure, and duplicate-action prevention.
- Terms and Conditions opens MOB-06 in Settings read-only context.
- Reusable `DarraLogoutButton` is shared between Profile and Settings.
- Logout requires confirmation.
- Cancel preserves the current screen.
- Confirmed logout returns to Login.
- Real access/refresh-token cleanup remains pending the centralized Auth/session layer.
- Profile route `/profile`, Edit Profile `/profile/edit`, Mock Payment Card `/wallet/card`, and Settings `/profile/settings` remain interconnected.
- Targeted MOB-17 provider + screen + Profile router tests: 18 / 18 passed.
- Complete Flutter regression suite: 415 / 415 passed.
- Flutter analysis: No issues found (`4.9s`).
- `git diff --cached --check`: No whitespace errors.
- Historical approved mobile implementation count at this MOB-17 checkpoint: 36 / 38.
- At this historical MOB-17 checkpoint, MOB-04 Forgot Password and MOB-05 Reset Password remained.
- Real NestJS backend implementation remains pending.
- Release APK / physical Android device runtime verification remains pending.
- MOB-17 implementation and documentation are maintained as one focused source-control checkpoint.

## 22. Current Screen Checkpoint

- Current Completed Implementation Screen: MOB-05 Reset Password
- Removed Core Screen: MOB-13 Favorites
- Next Active Mobile Screen: None — approved mobile implementation complete
- Final Remaining Mobile Screen After MOB-04: None
- Jam3ete Implemented Screens: 13 / 13
- Jam3ete Screen Implementation: 100%
- Rentals Implemented Screens: 9 / 9
- Rentals Screen Implementation: 100%
- Shared / Account Approved Screens: 16
- Shared / Account Implemented Screens: 16 / 16
- Shared / Account Implementation: 100%
- Mobile Approved Screens: 38
- Mobile Implemented Screens: 38 / 38
- Mobile Implementation: 100%
- Administration Approved Screens: 7
- Total Core Approved Screens: 45
- Total Core Implemented Screens: 38 / 45
- Total Core Implementation: 84.4%
- MOB-15 Focused Tests: 19 / 19 passed
- MOB-16 Focused Tests: 33 / 33 passed
- MOB-17 Targeted Tests: 18 / 18 passed
- Full Flutter Tests: 442 / 442 passed
- Flutter Analysis: No issues found
- `git diff --cached --check`: No whitespace errors
- Current Backend Connection: Mock / API Pending
- Physical Android Runtime Verification: Pending
- Current Technical Blocker: None

Current completed module status:

- Jam3ete mobile UI: Complete.
- Rentals mobile UI: Complete.
- MOB-08 Unified Wallet: Implemented, verified, and committed.
- MOB-09 All Transactions + MOB-10 Transaction Details: Implemented, verified, and committed.
- MOB-11 Payment Details + MOB-12 Notifications: Implemented, verified, and committed as `4e25d8d`.
- MOB-13 Favorites: Removed from approved scope.
- MOB-14 Profile: Implemented and fully verified.
- MOB-15 Edit Profile: Implemented, verified, and committed as `e988525`.
- MOB-16 Manage Mock Payment Card: Implemented, verified, and committed as `d18f396`.
- MOB-17 Settings: Implemented and fully verified locally; documentation synchronized; API integration pending.
- MOB-04 Forgot Password — implemented and committed as `d023211`: Next.
- MOB-05 Reset Password — implemented and committed as `284149d`: Final remaining approved mobile screen after MOB-04.
- Real NestJS API integration: Pending.
- Runtime APK / physical-device verification: Pending.

The next project step is to finalize mobile-completion documentation, build the Android release APK, and perform runtime QA while keeping real backend integration as a separate pending phase.

Real backend integration remains a separate pending phase.

## 23. Latest Verified Milestone — Flutter Mobile Scope Complete

### Milestone

MOB-05 Reset Password — Approved Flutter Mobile Screen Scope Complete

### Verified Date

2026-08-17

### Status

MOB-05 Implemented and Committed; Approved Flutter Mobile Screen Implementation Complete at 38 / 38

### MOB-04 Forgot Password

- Route: `/forgot-password`.
- Implemented with privacy-safe mock recovery behavior.
- Does not expose whether an account exists.
- Does not claim real SMS, email, OTP, or government-identity recovery.
- Uses an opaque synthetic training recovery context for transition to MOB-05.
- Full Flutter regression after MOB-04: 427 / 427 passed.
- Commit: `d023211 feat(auth): implement MOB-04 forgot password`.

### MOB-05 Reset Password

- Route: `/reset-password`.
- Requires a valid recovery context before the reset form is available.
- Supports new-password / confirmation validation, live training password-requirement feedback, show/hide controls, loading, duplicate-submit prevention, retryable failure handling, expired-context handling, and safe return to Login.
- Successful training reset clears the recovery context and returns to Login.
- Flutter does not claim real password persistence, old-password invalidation, or secure token/session invalidation before NestJS Authentication exists.
- MOB-04 + MOB-05 targeted recovery tests: 27 / 27 passed.
- Commit: `284149d feat(auth): implement MOB-05 reset password`.

### Final Mobile Verification

- Jam3ete: 13 / 13 (100%).
- Rentals: 9 / 9 (100%).
- Shared / Account: 16 / 16 (100%).
- Approved Mobile: 38 / 38 (100%).
- MOB-13 Favorites remains formally removed from approved scope.
- Total Core: 38 / 45 (84.4%).
- Final complete Flutter regression: 442 / 442 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: clean before the MOB-05 commit.
- `git diff --cached --check`: clean before the MOB-05 commit.
- Working tree after MOB-05 commit: clean.
- No approved Flutter mobile implementation screen remains pending.

### Pending After Mobile Completion

- Final documentation synchronization.
- Android release APK build and artifact verification.
- Android emulator / physical-device runtime QA.
- Real NestJS / Dio integration.
- Administration Portal implementation for the approved 7-screen administration scope.

A successful APK build validates packaging/build readiness only. It does not imply real backend connectivity, production security completion, or Administration Portal completion.