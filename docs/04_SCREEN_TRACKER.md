# DARRA Screen Tracker

- Last Updated: 2026-08-16 23:18 +03:00
- Total Mobile Screens: 39
- Total Administration Screens: 7
- Total Core Screens: 46
- Current Screen Group: Group 4 - Shared / Account Mobile Screens — Wallet & Payments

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
| MOB-08 | Unified Wallet | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-09 | All Transactions | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-10 | Transaction Details | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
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
| RNT-03 | Review Contract | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| RNT-04 | Contract Saved and Share | Approved | Yes | Create Result + Mock Share Executor | Pending | Yes | API Pending |
| RNT-05 | Tenant Verification Request | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| RNT-06 | Tenant Contract Review | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| RNT-07 | Contract Details | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| RNT-08 | Request Contract Termination | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| RNT-09 | Review Contract Termination | Approved | Yes | Mock Provider | Pending | Yes | API Pending |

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

- Group Name: Group 4 - Shared / Account Mobile Screens — Wallet & Payments
- Status: MOB-08 through MOB-10 Implemented and Verified; API Integration Pending
- Start Date: 2026-08-15
- Latest Verified Date: 2026-08-16
- Current Completed Implementation Screen: MOB-10 Transaction Details
- Next Active Mobile Screen: MOB-11 Payment Details
- Jam3ete Implementation Status: 13 / 13 screens implemented (100%)
- Rentals Implementation Status: 9 / 9 screens implemented (100%)
- Mobile Implemented Screens: 30 / 39
- Mobile Implementation Progress: 76.9%
- Total Core Implemented Screens: 30 / 46
- Total Core Implementation Progress: 65.2%
- MOB-08 Wallet Provider Tests: 9 / 9 passed
- MOB-08 Unified Wallet Screen Tests: 6 / 6 passed
- MOB-09 All Transactions Provider Tests: 7 / 7 passed
- MOB-09 All Transactions Screen Tests: 5 / 5 passed
- MOB-10 Transaction Details Provider Tests: 8 / 8 passed
- MOB-10 Transaction Details Screen Tests: 7 / 7 passed
- Wallet Router Regression Tests: 5 / 5 passed
- Current Full Flutter Regression Suite: 298 / 298 passed
- Flutter Static Analysis: No issues found
- Real NestJS / Dio Integration: Pending
- Release APK / Physical Android Runtime Verification: Pending

## Implemented MOB-08 Behavior

MOB-08 Unified Wallet is the read-only shared simulated wallet dashboard for Jam3ete and Rentals financial activity.

Route:

- `/wallet`

Implemented behavior:

- Reuses the shared `DarraAppShell`; no duplicate Wallet-specific application header or bottom navigation is introduced.
- Keeps the existing shared bottom navigation model with Wallet as the active destination.
- Displays the authoritative simulated Total Balance.
- Displays lifetime `Total Added`.
- Displays lifetime `Total Deducted`.
- Displays a dynamic current-month summary rather than a hardcoded calendar month.
- Displays current-month `Rental Received`.
- Displays current-month `Rental Paid`.
- Displays current-month `Jam3ete Payouts`.
- Displays current-month `Jam3ete Contributions`.
- Displays the latest five wallet transactions, newest first.
- Preserves `transactionId` for MOB-10 Transaction Details navigation.
- Preserves optional `paymentId` for MOB-11 Payment Details navigation.
- Uses source identity so wallet rows remain traceable to their Jam3ete or Rentals origin.
- Supports loading state.
- Supports zero / empty wallet activity state.
- Supports retryable network / availability failure states.
- Supports authentication-required protected state without exposing wallet data.
- Uses explicit user-triggered Retry rather than hidden automatic Riverpod retries.
- Supports pull-to-refresh.
- Displays a clear training / simulated-wallet notice.
- Exposes `Manage Mock Card` only through the approved mock-card permission boundary.
- Does not provide Add Money or Bank Top-up.
- Does not claim that the account is a secured bank account.
- Does not introduce Security Deposit behavior.
- Does not store or transfer real money.
- Does not introduce real banking integration.
- Does not store real payment-card credentials.
- Keeps all wallet, payment, balance, and transaction data synthetic or simulated.

Wallet consistency rules:

- The provider/backend boundary supplies authoritative wallet totals.
- Flutter does not calculate the authoritative wallet balance by aggregating independent Jam3ete or Rentals providers.
- Flutter validates response consistency before rendering.
- `totalBalance = totalCredited - totalDeducted`.
- Recent transaction identifiers must be unique.
- Recent activity must be newest first.
- MOB-08 accepts at most five recent transaction records.
- Current training currency is `JOD`.

Approved / registered shared Wallet routes:

- MOB-08 Unified Wallet: `/wallet`
- MOB-09 All Transactions: `/wallet/transactions`
- MOB-10 Transaction Details: `/wallet/transactions/:transactionId`
- MOB-11 Payment Details: `/wallet/payments/:paymentId`
- MOB-16 Manage Mock Payment Card: `/wallet/card`

MOB-09 All Transactions and MOB-10 Transaction Details are implemented. MOB-11 Payment Details and MOB-16 Manage Mock Payment Card remain registered pending destinations.

MOB-08 backend-ready read boundaries:

- `GET /api/wallet`
- `GET /api/transactions?limit=5`

MOB-08 automated verification:

- Wallet provider tests: 9 / 9 passed.
- Unified Wallet screen tests: 6 / 6 passed.
- Wallet router regression tests: 5 / 5 passed.
- Complete Flutter regression after MOB-08: 271 / 271 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; the Windows LF/CRLF warning for `app_routes.dart` is informational only.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.


## Implemented MOB-09 Behavior

MOB-09 All Transactions is the complete unified simulated wallet-history screen across Jam3ete and Rentals.

Route:

- `/wallet/transactions`

Implemented behavior:

- Reuses the shared `DarraAppShell`; no duplicate application header or bottom navigation is introduced.
- Loads the authenticated user's unified transaction history through a replaceable backend-ready provider boundary.
- Displays transaction records newest first.
- Groups visible transactions by transaction date using dynamic Today / Yesterday / formatted-date labels.
- Preserves transaction title, source module, source display name, amount, direction, status, timestamp, transaction identity, optional payment identity, and source-object identity.
- Supports the approved transaction types:
  - `RENTAL_RECEIVED`
  - `RENTAL_PAID`
  - `JAM3ETE_PAYOUT`
  - `JAM3ETE_CONTRIBUTION`
- Uses `Added` / `Deducted` as the user-facing direction language while preserving `CREDIT` / `DEBIT` at the API boundary.
- Supports transaction statuses:
  - `COMPLETED`
  - `PENDING`
  - `FAILED`
- Provides module filtering for All Modules, Rentals, and Jam3ete.
- Provides direction filtering for All Directions, Added, and Deducted.
- Provides status filtering for All Statuses, Completed, Pending, and Failed.
- Provides date-range filtering.
- Validates that the From date is not after the To date.
- Shows a conditional source filter:
  - Jam3ete selection when the Jam3ete module is active.
  - Rental Contract selection when the Rentals module is active.
- Clears an incompatible source filter automatically when the selected module changes.
- Provides `CLEAR ALL` and an active-filter count.
- Uses explicit 20-record cursor pagination for MOB-09.
- Provides explicit `LOAD MORE`.
- Keeps existing loaded rows visible when loading a later page fails.
- Provides an inline retry boundary for pagination failures.
- Supports pull-to-refresh using the current filters.
- Preserves current filter state during refresh and navigation lifetime.
- Uses a stable page-storage key so normal back navigation can preserve list scroll state while the screen remains in the shell branch.
- Supports loading, zero-history, filtered-empty, retryable error, authentication-required, forbidden, and inconsistent-response states.
- Hides protected transaction data for authentication / authorization failures.
- Disables Riverpod automatic retry; retry remains explicit and user-triggered.
- Navigates a payment-backed transaction to MOB-11 using authoritative `paymentId`.
- Navigates a non-payment transaction to MOB-10 using authoritative `transactionId`.
- Supports source-object navigation only when backend-authoritative `canOpenSource` allows it.
- Keeps a historical transaction visible even when its source object is no longer openable.
- Uses `Jam3ete` as the user-facing module name; no `Jam'iya` / `Jam'iyat` wording is introduced.
- Does not introduce Bank Top-up, Add Money, Security Deposit, repair/maintenance wallet types, or other unsupported transaction categories.
- Displays a training notice explaining that wallet activity is simulated.

Backend-ready MOB-09 read boundary:

- `GET /api/transactions`

Approved query capabilities for the MOB-09 boundary:

- `module`
- `direction`
- `status`
- `sourceObjectId`
- `from`
- `to`
- `cursor`
- `limit=20`

The backend remains authoritative for object-level authorization, filter application, ordering, cursor validity, source permissions, transaction identity, payment identity, status, amount, and occurrence timestamp.

MOB-09 automated verification:

- Provider tests: 7 / 7 passed.
- Screen widget tests: 5 / 5 passed.
- Real Wallet router suite includes the implemented MOB-09 route.
- Focused MOB-09 provider + screen + Wallet router checkpoint: 17 / 17 passed.
- Full Flutter regression remains green at the combined MOB-09 / MOB-10 checkpoint.
- Real NestJS / Dio integration: Pending.

## Implemented MOB-10 Behavior

MOB-10 Transaction Details is the protected read-only detail screen for one authoritative unified-wallet transaction.

Route:

- `/wallet/transactions/:transactionId`

Implemented behavior:

- Reuses the shared `DarraAppShell`; no duplicate transaction header or bottom navigation is introduced.
- Loads the transaction using the authoritative route `transactionId`.
- Trims and validates the route identifier before loading.
- Requires the backend-returned `transactionId` to match the requested identifier.
- Rejects inconsistent currency or transaction identity before exposing the response.
- Uses current training currency `JOD`.
- Reuses the shared `WalletTransactionRecord` rather than creating conflicting transaction semantics.
- Displays `Added` or `Deducted` from the authoritative transaction type/direction model.
- Displays signed presentation using an absolute positive stored amount.
- Displays transaction title.
- Displays transaction status with text and icon.
- Displays transaction type.
- Displays date and time.
- Displays source module as `Jam3ete` or `Rentals`.
- Displays the historical source display name.
- Opens the source object only when backend-authoritative `canOpenSource` is true.
- Keeps the source name visible with an unavailable explanation when source details cannot be opened.
- Displays optional Related Payment information only when authoritative `paymentId` is present.
- Opens MOB-11 through `/wallet/payments/:paymentId` when a related payment exists.
- Displays the backend-authoritative Transaction ID without inventing a client reference format.
- Supports copying the Transaction ID.
- Uses exact success feedback: `Transaction ID copied.`
- Provides `BACK TO WALLET`.
- Supports loading skeleton.
- Supports 401 authentication-required state with Sign In.
- Supports 403 forbidden state without protected transaction-data exposure.
- Supports 404 not-found state.
- Supports network, unavailable, server, unknown, and inconsistent-response handling.
- Retry is explicit for retryable read failures.
- Riverpod automatic retry is disabled.
- Does not display the unapproved design-only `Amman Branch Processing` / map context.
- Does not provide `Download PDF Receipt`.
- Does not represent the screen as financial proof.
- Displays the exact training disclaimer: `This is a simulated transaction and is not financial proof.`

Backend-ready MOB-10 read boundary:

- `GET /api/transactions/:transactionId`

The backend remains authoritative for:

- Authentication.
- Object ownership and authorization.
- Transaction existence.
- Transaction identity.
- Transaction type and status.
- Amount and currency.
- Occurrence timestamp.
- Source identity and source-open permission.
- Optional related-payment identity.

MOB-10 automated verification:

- Provider tests: 8 / 8 passed.
- Screen widget tests: 7 / 7 passed.
- Real Wallet router regression confirms `/wallet/transactions/:transactionId` opens the implemented MOB-10 screen.
- Focused MOB-10 provider + screen + Wallet router checkpoint: 20 / 20 passed.
- Full Flutter regression at the combined MOB-09 / MOB-10 checkpoint: 298 / 298 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.

## Previous Completed Work Group - Rentals

- Group Name: Group 3 - Rentals Mobile Module
- Status: RNT-01 through RNT-09 Implemented; Rentals UI Scope Complete; API Integration Pending
- Implemented Rentals Screens: 9 / 9
- Rentals Implementation Progress: 100%
- Final Rentals Implementation Screen: RNT-09 Review Contract Termination

Implemented Rentals screens:

- RNT-01 Rentals Home
- RNT-02 Create / Edit Contract Profile
- RNT-03 Review Contract
- RNT-04 Contract Saved and Share
- RNT-05 Tenant Verification Request
- RNT-06 Tenant Contract Review
- RNT-07 Contract Details
- RNT-08 Request Contract Termination
- RNT-09 Review Contract Termination

Remaining Rentals screens:

None in the approved 9-screen Rentals mobile scope.

---

## Completed Rentals Workflow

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
- RNT-06 is available only to the authenticated tenant linked through the authoritative RNT-05 approval flow.
- RNT-06 loads the latest backend-authoritative contract revision and uses the returned `revisionNumber` for tenant decisions.
- The RNT-06 persisted payment schedule is backend-authoritative and is not recomputed from the landlord draft.
- Tenant Approve / Return With Notes decisions are revision-safe and backend-authoritative.
- RNT-07 is the implemented backend-authoritative contract workspace at `/rentals/:contractId`.
- RNT-07 uses backend-returned role, lifecycle status, revision, relationship data, permissions, payment data, schedule data, history, and termination state.
- RNT-07 preserves `APPROVED` as distinct from `READY_TO_START` and `ACTIVE`.
- RNT-07 latest payments means the latest six payment records, newest first, not the latest six months.
- RNT-07 Latest Payments rows satisfy PAY-013 by displaying payment number, covered period, due date, amount, status, and mock payment date/time when available.
- RNT-07 supports `SCHEDULED`, `DUE`, `PROCESSING`, `PAID`, `FAILED`, `RETRYING`, and `OVERDUE` payment states.
- MOB-10 Transaction Details is now implemented as the shared transaction-detail destination. MOB-11 Payment Details remains the pending shared payment-detail integration.
- RNT-07 does not fabricate persisted payment records before agreement.
- RNT-07 payment and history sections may fail independently when protected access remains valid.
- Authentication, authorization, and not-found failures hide protected RNT-07 contract data.
- RNT-07 only exposes termination entry actions when backend-returned permissions allow them; the actual mutation remains in RNT-08 / RNT-09.
- RNT-08 is the implemented requester-side termination-request screen at `/rentals/:contractId/termination/request`.
- RNT-08 creates only a `PENDING` termination request and keeps the contract in `TERMINATION_REQUESTED`; request creation alone never terminates the contract.
- RNT-09 is the implemented other-party review screen at `/rentals/:contractId/termination/:requestId/review`.
- RNT-09 verifies the route `requestId` against the authoritative termination request before showing protected decision content or enabling a mutation.
- The termination requester cannot approve or reject their own request.
- RNT-09 Approve returns `APPROVED` + `TERMINATED`; `effectiveAt` is backend-generated and is not selected by Flutter.
- RNT-09 Reject returns `REJECTED` + `TERMINATION_REJECTED`; Flutter does not locally re-enable future termination permission.
- RNT-09 has no invented client-side `Idempotency-Key`; duplicate in-flight decisions are blocked locally while final concurrency safety remains backend-authoritative.
- Already-decided and state-conflict outcomes require authoritative reload rather than a locally guessed result.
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

## Implemented RNT-03 Behavior

RNT-03 Review Contract is the explicit review and final submission boundary for the Rentals contract workflow.

Supported modes:

- Initial Create review at `/rentals/create/review`.
- Returned With Notes resubmission review at `/rentals/:contractId/edit/review`.

Implemented behavior:

- Consumes the validated draft prepared by RNT-02.
- Does not maintain a second editable copy of the contract.
- Displays contract information as read-only review content.
- Displays contract description.
- Displays terms.
- Displays landlord notes.
- Displays the complete approved property summary.
- Displays monthly rent and payment frequency.
- Displays calculated scheduled-payment preview.
- Displays upfront-payment information.
- Displays full months covered by the upfront amount.
- Displays upfront remainder information.
- Displays first-deduction preview when the approved rules allow it.
- Displays a client-side payment schedule preview.
- Uses `PREVIEW` for local schedule rows and does not present them as persisted backend schedule records.
- Shows the first three schedule records initially.
- Supports expanding the full local schedule preview without creating another screen.
- Detects an upfront-payment remainder without inventing an allocation rule.
- Keeps unresolved remainder behavior backend/business-decision pending.
- Does not support partial payment.
- Does not support overpayment.
- Does not support payment splitting.
- Does not introduce Security Deposit.
- Does not introduce late fees, penalties, or interest.
- Does not generate a Contract Code in Flutter.
- Does not fabricate the backend-authoritative schedule.
- Keeps landlord identity session-derived.
- Does not expose or select tenant identity during initial creation.
- Shows Tenant Return Notes as read-only context during Returned With Notes resubmission.
- Preserves the latest backend revision number for concurrency-safe resubmission.
- Rejects missing or mismatched review context safely.
- Prevents duplicate submission while a mutation is in progress.
- Uses an Idempotency-Key for Create and Resubmit mutations.
- Reuses the same Idempotency-Key when retrying the same unresolved retryable request.
- Preserves that unresolved Idempotency-Key even if visible failure feedback is cleared before the identical payload is retried.
- Detects calendar-month clamping ambiguity and defers those local schedule cases to backend confirmation instead of allowing month-end date drift.
- Keeps the temporary mock backend aligned by refusing to fabricate an authoritative schedule for ambiguous calendar-boundary cases.
- Uses a new Idempotency-Key when the submitted payload changes.
- Handles authentication, authorization, not-found, validation, unavailable, network, server, revision-conflict, state-conflict, and inconsistent-response conditions.
- Requires authoritative reload when revision or lifecycle-state conflicts occur.
- Prevents navigation while a mutation is in progress.
- Clears the editable draft only after confirmed successful submission.
- Routes successful initial creation to RNT-04 Contract Saved and Share.
- Routes successful Returned With Notes resubmission to RNT-07 Contract Details.
- Successful resubmission expects backend status `WAITING_FOR_TENANT_REVIEW`.
- Keeps all rental data simulated until real NestJS integration.

RNT-03 Create API boundary:

- `POST /api/rentals/contracts`

RNT-03 Returned With Notes Resubmit API boundary:

- `PATCH /api/rentals/contracts/:contractId/resubmit`

RNT-03 focused automated tests:

- 19 / 19 passed.

Rentals regression after RNT-03:

- 43 / 43 passed.

Complete Flutter regression after RNT-03:

- 145 / 145 passed.

Flutter static analysis:

- No issues found.

---


## Implemented RNT-04 Behavior

RNT-04 Contract Saved and Share is the successful initial-contract-creation result screen.

Route:

- `/rentals/create/success`

Implemented behavior:

- Consumes the successful `RentalContractCreateResult` retained by the RNT-03 submission provider.
- Does not submit `POST /api/rentals/contracts` again.
- Does not recreate the RNT-02 draft.
- Does not generate a Contract Code in Flutter.
- Does not generate or fabricate the application link in Flutter.
- Displays the backend-returned contract name.
- Displays the backend-returned display ID.
- Displays backend-returned lifecycle status `DRAFT`.
- Displays the backend-returned Contract Code.
- Displays the backend-returned application link.
- Supports copying the Contract Code.
- Supports copying the application link.
- Supports native platform sharing.
- Uses replaceable clipboard and native-share executors for deterministic automated testing.
- Displays `Contract Code copied.` after successful Contract Code copying.
- Displays `Application link copied.` after successful application-link copying.
- Explains that tenant verification is still required.
- Does not claim that sharing completes tenant approval or contract agreement.
- Does not use digital-signature or legal-signature wording.
- Disables Contract Code copying when the backend marks the code unavailable.
- Displays the approved unavailable-code recovery message.
- Does not introduce Contract Code regeneration.
- Does not invent Contract Code expiry, attempt-limit, cancellation, or concurrent-request behavior.
- Safely handles direct access when no successful RNT-03 Create result exists.
- Does not fabricate a contract, Contract Code, or link during missing-result recovery.
- Prevents system back from reopening the already-consumed RNT-03 Create flow.
- Routes recovery and deliberate Home exit to RNT-01 Rentals Home.
- Routes View Contract using the authoritative `contractId`.
- The View Contract route opens the implemented RNT-07 Contract Details screen.
- Clears consumed RNT-04 transient success/share state when deliberately leaving the screen.
- Does not directly open or create RNT-05 Tenant Verification Request.
- Keeps all contract, payment, Contract Code, and share data simulated until NestJS integration.

Important RNT-04 workflow rule:

~~~text
RNT-03 Review Contract
        |
        | POST /api/rentals/contracts
        v
Successful Create Result
        |
        v
RNT-04 Contract Saved and Share
        |
        +-- Rentals Home
        |
        +-- View Contract -> RNT-07 route
~~~

RNT-05 begins later only after a tenant submits the Contract Code and the backend creates a landlord-verification request.

Important privacy rule:

Receiving or entering a Contract Code does not expose protected contract details.

The landlord must first approve the username associated with the tenant-link request before the tenant can review the contract.

RNT-04 focused automated tests:

- 6 / 6 passed.

RNT-03 regression verification after Idempotency-Key hardening:

- 19 / 19 passed.

Complete Flutter regression after RNT-04:

- 151 / 151 passed.

Flutter static analysis:

- No issues found.

---


## Implemented RNT-05 Behavior

RNT-05 Tenant Verification Request is the landlord-side first-stage tenant-account verification screen.

Route:

- `/rentals/verification-requests/:requestId`

Primary user:

- Authenticated landlord who owns the contract linked to the verification request.

Implemented behavior:

- Loads the verification request using the authoritative `requestId` from the route.
- Uses a dedicated Rental tenant-verification domain model and Riverpod provider boundary.
- Uses a temporary mock store that can later be replaced by Dio / NestJS integration without rewriting the screen.
- Displays only privacy-safe first-stage verification data.
- Displays requester full name.
- Displays requester username prominently.
- Displays requester initials using a generated initials avatar.
- Does not depend on or display a real profile photo.
- Does not display `Verified ID`.
- Does not introduce national-number or government-identity verification.
- Does not introduce OTP, SMS, or email verification.
- Displays request status.
- Displays request timestamp.
- Displays a safe landlord-side contract summary using:
  - Contract name.
  - Contract display ID.
  - Property name.
- Does not display the Contract Code value on RNT-05.
- Does not expose rent, payment schedule, terms, upfront-payment details, or other unnecessary contract details in the verification request.
- Provides `OPEN CONTRACT` navigation using the authoritative `contractId`.
- Uses the approved confirmation text before username approval.
- Uses `APPROVE USERNAME` instead of language that implies final tenant contract acceptance.
- Supports explicit username rejection.
- Supports an optional rejection reason.
- Normalizes the optional rejection reason before sending the mutation.
- Does not invent a rejection-reason maximum length.
- Prevents duplicate Approve / Reject actions while a decision mutation is in progress.
- Becomes read-only after the request is approved.
- Becomes read-only after the request is rejected.
- Removes decision actions after the authoritative request is processed.
- Keeps the landlord on RNT-05 after Approve / Reject and displays the processed state.
- Does not navigate the landlord directly to RNT-06.
- Preserves RNT-06 as the tenant-side full contract review screen.
- Clearly states that username approval does not approve the contract on the tenant's behalf.
- Supports loading state.
- Supports temporary unavailable state with Retry.
- Supports not-found state.
- Supports authorization failure without exposing protected request data.
- Supports session/authentication failure.
- Supports inconsistent-response protection.
- Supports stale / already-processed request handling.
- Reloads backend-authoritative request state after `already processed` or lifecycle-state conflict responses.
- Keeps Contract Code expiry, maximum attempts, cancellation, regeneration, and concurrent-request behavior unresolved.
- Keeps all tenant-linking and rental data simulated until real NestJS integration.

Important RNT-05 workflow rule:

~~~text
Tenant submits Contract Code
        |
        v
Backend creates Verification Request
        |
        v
RNT-05 Landlord Tenant Verification
        |
        +-- Approve Username
        |       |
        |       +-- Request -> APPROVED
        |       +-- Tenant is linked
        |       +-- Contract -> WAITING_FOR_TENANT_REVIEW
        |       +-- Tenant may later open RNT-06
        |
        +-- Reject Username
                |
                +-- Request -> REJECTED
                +-- Tenant is not linked
                +-- No contract access is granted from this request
~~~

RNT-04 does not directly open RNT-05.

RNT-05 begins only after a tenant submits a Contract Code and the backend creates a landlord verification request.

RNT-05 does not directly open RNT-06 for the landlord.

The tenant reaches RNT-06 later from the tenant-side Rentals Home / attention flow after successful landlord username approval.

RNT-05 backend-ready API boundaries:

- `GET /api/rentals/link-requests/:requestId`
- `PATCH /api/rentals/link-requests/:requestId/approve`
- `PATCH /api/rentals/link-requests/:requestId/reject`

Approve rules preserved in Flutter architecture:

- Request ownership remains backend-authoritative.
- Latest persisted request must still be actionable.
- Tenant linking remains backend-authoritative.
- Contract transition to `WAITING_FOR_TENANT_REVIEW` remains backend-authoritative.
- Flutter does not independently link the tenant or change the persisted contract lifecycle.

Reject rules preserved in Flutter architecture:

- Rejection reason remains optional.
- Tenant is not linked after rejection.
- Contract access is not granted from the rejected request.
- Flutter does not invent Contract Code reuse or regeneration behavior after rejection.

Conflict handling:

- `already processed` and lifecycle-state conflict failures trigger an authoritative request reload.
- Flutter renders the latest backend state instead of guessing which decision won.
- A processed request is displayed read-only.

RNT-05 automated verification:

- Provider tests: 5 / 5 passed.
- Screen widget tests: 8 / 8 passed.
- Focused RNT-05 total: 13 / 13 passed.
- RNT-01 Rentals Home integration tests: 11 / 11 passed.
- RNT-01 Tenant Verification action passes `rental-link-request-001` through the approved RNT-05 route in the current training mock.
- Complete Flutter regression after RNT-05: 164 / 164 passed.
- Flutter static analysis: No issues found.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

---

## Implemented RNT-06 Behavior

RNT-06 Tenant Contract Review is the tenant-side authoritative contract-revision review screen after successful RNT-05 username verification.

Route:

- `/rentals/:contractId/tenant-review`

Primary user:

- Authenticated tenant whose account was successfully linked to the contract through the authoritative RNT-05 approval flow.

Implemented behavior:

- Loads the latest backend-authoritative tenant review using the route `contractId`.
- Uses a dedicated tenant-review domain model and Riverpod provider boundary.
- Uses a temporary mock store with replaceable load, Approve, and Return With Notes executors so Dio / NestJS can replace the transport later without rewriting the screen.
- Displays the current contract status and authoritative `revisionNumber`.
- Displays `Pending Tenant Review` for an actionable review.
- Displays safe landlord identity.
- Displays complete contract information for the latest review revision.
- Displays the complete property snapshot returned for the current revision.
- Displays simulated monthly rent, payment frequency, scheduled payment amount, and upfront-payment result.
- Displays the backend-authoritative persisted payment schedule.
- Shows the first three schedule rows initially and supports expanding the full returned schedule without recalculating it.
- Does not use the RNT-03 local schedule preview as authoritative RNT-06 data.
- Displays contract terms and landlord notes.
- Displays prior revision history without duplicating the current revision.
- Preserves previous tenant Return With Notes text in revision history.
- Provides `APPROVE CONTRACT`.
- Uses the exact approval confirmation: `Approve this contract and its simulated payment schedule?`
- Submits the exact displayed `revisionNumber` when approving.
- Successful approval changes the review to `APPROVED` and read-only.
- Successful approval opens RNT-07 Contract Details using the authoritative contract ID.
- Flutter does not locally promote `APPROVED` to `READY_TO_START` or `ACTIVE`.
- Provides `RETURN WITH NOTES`.
- Requires non-whitespace Return With Notes text.
- Normalizes Return With Notes text before the mutation boundary.
- Does not invent a Flutter-only maximum note length.
- Successful return changes the review to `RETURNED_WITH_NOTES` and read-only.
- Successful return navigates the tenant back to RNT-01 Rentals Home.
- A later landlord resubmission must create a newer revision before the tenant can decide again.
- Provides read-only Approved and Returned With Notes processed states.
- Prevents a second local decision while an Approve or Return mutation is already in progress.
- Reloads authoritative state after already-processed review responses.
- Reloads the newer authoritative review after `RENTAL_REVISION_CONFLICT`.
- Displays the exact revision-conflict message: `A newer contract revision is available. Review the latest version.`
- Reloads authoritative state after contract lifecycle/state conflicts.
- Handles `AUTHENTICATION_REQUIRED` with a protected-data-safe `Session Required` state.
- Hides protected contract data for authentication, authorization, and not-found failures.
- Does not expose a normal Retry action for an expired authentication session.
- Supports retryable unavailable / network / server failures where appropriate.
- Validates route identity, revision, lifecycle status, landlord identity, dates, amounts, property data, schedule structure, revision history, and processed permissions before accepting loaded data.
- Temporarily synchronizes the current tenant's RNT-01 Home store after processed RNT-06 decisions.
- Removes completed Tenant Contract Review attention and disables `canReviewContract` in the tenant Home store.
- Does not fabricate landlord edit permission or landlord-only Returned With Notes attention inside the tenant's local Home state.
- RNT-01 Contract Review navigation opens the implemented RNT-06 route.
- Uses shared `RentalPropertyType` and `RentalPaymentFrequency` types extracted into `rental_contract_types.dart`.
- Keeps `rental_contract_draft.dart` compatibility by re-exporting the shared rental types.
- Does not introduce a property photo requirement.
- Does not introduce `PREMIUM UNIT`.
- Does not introduce Security Deposit.
- Does not introduce Grace Period.
- Does not introduce legal-signature or digital-signature framing.
- Keeps all rental and financial information simulated until real NestJS integration.

RNT-06 backend-ready API boundaries:

- `GET /api/rentals/contracts/:contractId/review`
- `PATCH /api/rentals/contracts/:contractId/approve`
- `PATCH /api/rentals/contracts/:contractId/return`

Important RNT-06 rules:

- Contract Code knowledge alone never grants access to the full tenant contract review.
- Object-level access remains backend-authoritative and requires the linked authenticated tenant.
- Approve and Return With Notes apply only to the exact latest revision being reviewed.
- Revision or lifecycle conflicts require an authoritative reload instead of client-side state guessing.
- The persisted RNT-06 schedule is backend-authoritative; Flutter may only collapse or expand it for presentation.
- A non-zero upfront remainder remains an open business decision and is not allocated by Flutter.
- Automatic `APPROVED -> READY_TO_START -> ACTIVE` behavior remains unresolved and is not fabricated by Flutter.
- The tenant client does not fabricate the landlord's separate Home / Needs Attention state after Return With Notes.
- Flutter blocks duplicate local in-flight decisions, but no RNT-06-specific `Idempotency-Key` contract is invented because the approved API contract does not define one.

RNT-06 automated verification:

- Provider tests: 9 / 9 passed.
- Screen widget tests: 9 / 9 passed.
- Focused RNT-06 provider + screen total: 18 / 18 passed.
- RNT-01 / RNT-05 Provider / RNT-06 focused cross-regression tests: 34 / 34 passed.
- Complete Flutter regression after RNT-06: 182 / 182 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warnings only.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

---


## Implemented RNT-07 Behavior

RNT-07 Contract Details is the backend-authoritative contract workspace for an authenticated landlord or tenant with object-level access to the rental contract.

Route:

- `/rentals/:contractId`

Primary users:

- Authenticated landlord with access to the contract.
- Authenticated linked tenant with access to the contract.

Implemented behavior:

- Replaces the former Contract Details placeholder route with the real RNT-07 screen.
- Loads the contract by the authoritative route `contractId`.
- Uses a dedicated RNT-07 contract-details domain projection rather than reusing the RNT-06 tenant-review model.
- Uses three independent replaceable Riverpod loader boundaries:
  - Contract Details.
  - Latest Payments.
  - Contract History.
- Keeps the main Contract Details boundary authoritative for protected contract access.
- Allows Latest Payments and Contract History to fail independently when the failure is safe to show section-locally.
- Escalates authentication, authorization, or not-found supplemental failures to the protected full-screen state.
- Displays contract name, display ID, backend-authoritative lifecycle status, current role, and revision number.
- Preserves `APPROVED` exactly as returned and does not locally promote it to `READY_TO_START` or `ACTIVE`.
- Displays landlord and tenant party information when the current backend-authoritative relationship allows it.
- Displays complete contract and property information.
- Displays monthly rent, payment frequency, scheduled payment amount, upfront-payment result, coverage, remainder information, and first-deduction information only when returned by the authoritative data boundary.
- Does not fabricate persisted payment data before agreement.
- Displays Latest 6 Payments as the latest six payment records, newest first.
- Each Latest Payments row displays the backend-authoritative user-facing payment number, covered period, due date, amount, status, and mock payment date/time when available.
- `paymentNumber` is user-facing and distinct from internal `paymentId`.
- Optional `paidAt` is not fabricated from the due/scheduled date and is accepted only for a `PAID` record when available.
- Supports payment statuses:
  - `SCHEDULED`
  - `DUE`
  - `PROCESSING`
  - `PAID`
  - `FAILED`
  - `RETRYING`
  - `OVERDUE`
- Displays `No payment records are available yet.` when no persisted payment rows exist.
- Keeps MOB-10 Transaction Details as the implemented shared transaction-detail destination and MOB-11 Payment Details as the remaining pending payment-detail integration; RNT-07 does not invent substitute shared-screen APIs.
- Displays the backend-authoritative payment schedule.
- Shows the first three schedule rows initially and supports expanding the full returned schedule without recalculating it.
- Does not introduce a calendar-month grid as the persisted schedule representation.
- Does not introduce a PDF schedule-download endpoint or action.
- Displays Terms and Notes.
- Displays Review & Contract History.
- Displays a historical read-only presentation for Terminated and Expired contracts.
- Uses backend-returned permissions to decide whether Edit, Request Termination, or Review Termination actions are available.
- `canRequestTermination` with no pending request routes to RNT-08.
- `canReviewTermination` with a pending request from the other party routes to RNT-09.
- The requester of a pending termination cannot review their own request.
- A pending termination request does not mean the contract is terminated.
- RNT-07 does not execute the termination mutation itself.
- Keeps RNT-08 and RNT-09 as dedicated workflow boundaries.
- Uses training-only synthetic rental and payment data until real NestJS integration.
- Does not introduce a property-photo dependency.
- Does not introduce legal-signature or digital-signature behavior.
- Does not invent unresolved upfront-remainder, automatic activation / renewal, or Contract Code lifecycle rules.

RNT-07 backend-ready read boundaries:

- `GET /api/rentals/contracts/:contractId`
- `GET /api/rentals/contracts/:contractId/payments?limit=6`
- `GET /api/rentals/contracts/:contractId/history`

Important RNT-07 rules:

- Backend status, revision, role, party relationship, permissions, payment state, schedule data, history, and termination eligibility remain authoritative.
- Pre-agreement contracts must not receive fabricated persisted payment records or schedule truth.
- The latest-payments list is record-based, not month-based.
- PAY-013 fields are required for each Latest Payments row: payment number, covered period, due date, amount, status, and mock payment date when available.
- `DUE` represents a scheduled due date that has arrived; it is distinct from `OVERDUE`.
- MOB-10 transaction navigation is now an implemented shared-screen dependency; MOB-11 payment navigation remains pending.
- Section-scoped payment/history failures must not expose protected data.
- Termination actions are entry points only; RNT-08 / RNT-09 remain responsible for the dedicated termination workflow.
- Open business decisions remain open and are not converted into permanent Flutter behavior.

RNT-07 automated verification:

- Provider tests: 14 / 14 passed.
- Screen widget tests: 13 / 13 passed.
- Focused RNT-07 provider + screen total: 27 / 27 passed.
- Complete Flutter regression after RNT-07: 209 / 209 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF working-copy warnings only.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

---

## Implemented RNT-09 Behavior

RNT-09 Review Contract Termination is the other-party decision screen for a pending termination request.

Route:

- `/rentals/:contractId/termination/:requestId/review`

Primary user:

- Authenticated landlord or tenant who is the other party to the contract and is authorized by the backend to review the pending request.

Implemented behavior:

- Replaces the former RNT-09 placeholder with the real Review Contract Termination screen.
- Loads the authoritative contract context using the route `contractId`.
- Loads the current termination request through the contract-scoped termination-request read boundary.
- Verifies that the returned termination `requestId` exactly matches the route `requestId` before displaying protected review content or enabling a mutation.
- Displays a concise Contract Summary and Termination Request card rather than duplicating full RNT-07 content.
- Displays requester full name, requester role, request timestamp, request status, and termination reason.
- Prevents the requester from reviewing their own request.
- Shows requester-side direct access as read-only with no Approve / Reject actions.
- Shows already Approved and already Rejected requests as read-only.
- Provides `APPROVE TERMINATION` with explicit confirmation.
- Successful approval changes the request to `APPROVED` and contract to `TERMINATED`.
- `effectiveAt` is backend-generated and is not selected or submitted by Flutter.
- Provides `REJECT REQUEST`.
- Supports an optional rejection note and normalizes whitespace-only input to `null`.
- Does not invent a Flutter-only rejection-note maximum length.
- Successful rejection changes the request to `REJECTED` and contract to `TERMINATION_REJECTED`.
- Flutter does not locally re-enable `canRequestTermination` after rejection.
- Prevents duplicate local decisions while Approve / Reject is already in progress.
- `RENTAL_TERMINATION_ALREADY_DECIDED` and `RENTAL_TERMINATION_STATE_CONFLICT` require authoritative reload.
- Authentication, authorization, and not-found failures hide protected request and contract content.
- Retryable read failures expose explicit retry.
- Decision conflicts expose `Refresh Status` rather than directly repeating a mutation.
- Successful decisions synchronize only the current user's temporary Rentals state and remove the matching termination attention item.
- Flutter does not fabricate the other party's separate local Home state.
- Successful decisions return to RNT-07 Contract Details.
- Uses training-only synthetic data and English-only UI.
- Does not introduce property images, Security Deposit, Grace Period, fees, penalties, settlement, payment cancellation statuses, automatic approval, timeout, legal signature, or digital signature behavior.

RNT-09 backend-ready boundaries:

- `GET /api/rentals/contracts/:contractId`
- `GET /api/rentals/contracts/:contractId/termination-request`
- `PATCH /api/rental-termination-requests/:requestId/approve`
- `PATCH /api/rental-termination-requests/:requestId/reject`

Important RNT-09 rules:

- The route contains both `contractId` and `requestId`, while the termination read remains contract-scoped; the client verifies returned request identity before rendering actionable protected content.
- Approve is valid only while the request remains `PENDING`, the actor is the other party, and backend permissions allow the decision.
- Successful Approve returns request status `APPROVED`, contract status `TERMINATED`, and backend-generated `effectiveAt`.
- Flutter never sends or selects `effectiveAt`.
- Successful Reject returns request status `REJECTED` and contract status `TERMINATION_REJECTED`.
- RNT-09 does not define an `Idempotency-Key` requirement because the approved decision API contract does not define one.
- Backend atomic state validation remains responsible for concurrent / stale decision protection.
- A pending termination request is not the same as a terminated contract.
- No termination cancellation, timeout, automatic approval, fee, penalty, settlement, or legal-signature behavior is invented.

RNT-09 automated verification:

- Provider tests: 11 / 11 passed.
- Screen widget tests: 8 / 8 passed.
- Focused RNT-09 provider + screen tests: 19 / 19 passed.
- Current real Rentals router regression suite: 3 / 3 passed.
- Complete Flutter regression after RNT-09: 251 / 251 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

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

## Unified Wallet (MOB-08)

- `GET /api/wallet`
- `GET /api/transactions?limit=5`
- Authenticated-user context.
- Backend-authoritative wallet totals.
- Current training currency `JOD`.
- Lifetime total balance, total credited, and total deducted values.
- Current-month Rental Received, Rental Paid, Jam3ete Payouts, and Jam3ete Contributions.
- Recent transactions ordered newest first.
- At most five recent records for MOB-08.
- Unique authoritative `transactionId` per wallet record.
- Optional `paymentId` when a wallet activity row is associated with a payment record.
- Source identity for the originating Jam3ete or Rentals object.
- Backend/provider response must reconcile `totalBalance = totalCredited - totalDeducted`.
- Flutter validates response consistency but does not derive authoritative wallet totals from other feature providers.
- Authentication and authorization failures must not expose protected wallet data.
- No real money transfer, bank top-up, banking integration, or real card-storage behavior.

MOB-08 currently uses a replaceable mock loader/provider boundary. Real NestJS / Dio integration remains pending.


## All Transactions (MOB-09)

- `GET /api/transactions`
- Authenticated-user context.
- Object-level authorization for the returned unified ledger records.
- Newest-first ordering.
- Cursor pagination.
- MOB-09 page size: `limit=20`.
- Optional module filter.
- Optional credit / debit direction filter.
- Optional transaction-status filter.
- Optional source-object filter.
- Optional inclusive date-range filter.
- Stable authoritative `transactionId`.
- Optional authoritative `paymentId`.
- Authoritative source module, source identifier, source display name, and `canOpenSource`.
- Absolute positive amount with direction represented separately.
- Supported transaction statuses: `COMPLETED`, `PENDING`, `FAILED`.
- Cursor validity, duplicate prevention, ordering, and final filter semantics remain backend-authoritative.
- Authentication / authorization failures must not expose transaction history.

MOB-09 currently uses replaceable mock filter-options and page-loader boundaries. Real NestJS / Dio integration remains pending.

## Transaction Details (MOB-10)

- `GET /api/transactions/:transactionId`
- Authenticated-user context.
- Object-level transaction authorization.
- Requested and returned transaction identity must match.
- Backend-authoritative transaction type, status, amount, currency, and occurrence timestamp.
- Current training currency: `JOD`.
- Backend-authoritative source identity and source-open permission.
- Optional related `paymentId`.
- 401 authentication-required handling.
- 403 forbidden handling without protected-data exposure.
- 404 transaction-not-found handling.
- Network / server / unavailable failures support explicit user retry.
- No receipt-PDF endpoint is introduced by MOB-10.
- No processing-branch or location field is required by MOB-10.

MOB-10 currently uses a replaceable mock details-loader boundary. Real NestJS / Dio integration remains pending.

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

## RNT-04 Contract Saved and Share

RNT-04 does not introduce a second contract-creation endpoint.

It consumes the successful response returned by:

- `POST /api/rentals/contracts`

The successful Create response must provide the backend-authoritative values required by RNT-04, including:

- Contract identifier.
- Display identifier.
- Contract name.
- Lifecycle status.
- Revision number.
- Monthly rent.
- Payment frequency.
- Scheduled-payment amount.
- Start and end dates.
- Upfront-payment result.
- Authoritative payment schedule.
- Contract Code.
- Contract Code availability.
- Application share link.
- Creation timestamp.

RNT-04 clipboard and native-share actions are client-device actions and do not create an additional backend mutation.

Opening RNT-04 without an available successful Create result must not trigger another `POST /api/rentals/contracts`.

RNT-04 must not generate replacement Contract Code or share-link values locally.

## RNT-05 Tenant Verification Request

- `GET /api/rentals/link-requests/:requestId`
- `PATCH /api/rentals/link-requests/:requestId/approve`
- `PATCH /api/rentals/link-requests/:requestId/reject`
- Authenticated landlord context.
- Object-level request and contract ownership authorization.
- Privacy-safe requester data.
- Backend-authoritative request status and permissions.
- Backend-authoritative tenant linking after approval.
- Backend-authoritative transition to `WAITING_FOR_TENANT_REVIEW` after approval.
- Optional rejection reason.
- Processed-request conflict protection.
- Lifecycle-state conflict protection.
- Authoritative reload after stale / already-processed decision conflicts.
- No Flutter-generated identity verification.
- No OTP, SMS, email, national-number, or government-identity verification.
- No Flutter-generated Contract Code lifecycle policy.

## RNT-06 Tenant Contract Review

- `GET /api/rentals/contracts/:contractId/review`
- `PATCH /api/rentals/contracts/:contractId/approve`
- `PATCH /api/rentals/contracts/:contractId/return`
- Authenticated linked-tenant context.
- Object-level contract authorization.
- Latest backend-authoritative review revision.
- Exact `revisionNumber` matching for Approve and Return With Notes.
- Backend-authoritative contract, landlord, property, payment, schedule, terms, notes, and revision-history data.
- Backend-authoritative decision permissions.
- Processed-review conflict protection.
- Revision-conflict protection.
- Lifecycle/state-conflict protection.
- Authoritative reload after stale / already-processed / revision / lifecycle conflicts.
- `AUTHENTICATION_REQUIRED` handling without protected-data exposure.
- No Flutter-generated persisted schedule.
- No Flutter-generated automatic activation transition.
- No RNT-06-specific `Idempotency-Key` contract beyond the approved API boundary.

## RNT-07 Contract Details

- `GET /api/rentals/contracts/:contractId`
- `GET /api/rentals/contracts/:contractId/payments?limit=6`
- `GET /api/rentals/contracts/:contractId/history`
- Authenticated landlord / linked-tenant context.
- Object-level contract authorization.
- Backend-authoritative contract role and lifecycle status.
- Backend-authoritative revision and party relationship data.
- Backend-authoritative action permissions.
- Backend-authoritative payment records and ordering.
- Latest Payments limited to at most six records, newest first.
- Backend-authoritative user-facing payment number, covered period, due date, amount, status, and optional mock payment timestamp for PAY-013.
- Related transaction identifier is retained for the implemented MOB-10 transaction-detail integration.
- Backend-authoritative persisted schedule data.
- Backend-authoritative review / lifecycle history.
- Backend-authoritative termination summary and eligibility.
- Protected authentication, authorization, and not-found failures must not expose contract data.
- Payment and history section failures may remain independent only when access to the protected contract is still valid.
- MOB-10 Transaction Details is now implemented as the shared transaction-detail boundary. MOB-11 Payment Details remains a pending shared-screen dependency. No RNT-07-specific payment-detail mutation, PDF export, or termination mutation endpoint is introduced.

The RNT-08 backend contract is implemented through a temporary replaceable Flutter provider boundary; real NestJS / Dio integration remains pending.

RNT-09 backend-ready dependencies:

- `GET /api/rentals/contracts/:contractId/termination-request`
- `PATCH /api/rental-termination-requests/:requestId/approve`
- `PATCH /api/rental-termination-requests/:requestId/reject`
- Authenticated other-party context.
- Route/request identity consistency.
- Requester self-review prevention.
- Backend-authoritative `PENDING` state validation before either decision.
- Approve result: request `APPROVED`, contract `TERMINATED`, backend-generated `effectiveAt`.
- Reject result: request `REJECTED`, contract `TERMINATION_REJECTED`.
- Optional rejection note.
- Atomic already-decided / concurrent conflict protection.
- No RNT-09-specific `Idempotency-Key` requirement in the approved API contract.
- Protected failure handling without contract/request data exposure.


The RNT-09 backend contract is represented through temporary replaceable Flutter read / approve / reject provider boundaries; real NestJS / Dio integration remains pending.



RNT-01 through RNT-09 Flutter screen implementation is complete, while real NestJS / Dio integration remains pending.
RNT-03 models the approved Create and Resubmit API boundaries through temporary Riverpod mutation providers and simulated backend responses.

RNT-04 consumes the successful Create result through temporary Riverpod state and uses replaceable clipboard and native-sharing executors.

RNT-05 uses dedicated tenant-verification models, a Riverpod provider boundary, and a temporary mock store with replaceable load / approve / reject executors.

RNT-06 uses dedicated tenant-review models, a Riverpod provider boundary, and a temporary mock store with replaceable load / approve / return executors.

RNT-07 uses dedicated contract-details models, independent Riverpod loaders for Contract Details / Latest Payments / Contract History, and a temporary mock store that consumes the current Rentals Home snapshot for mock-only cross-screen lifecycle consistency.

RNT-08 uses dedicated termination-request models, a backend-ready Riverpod context loader and mutation executor, retry-safe Idempotency-Key handling, temporary mock submission behavior, requester-side Rentals Home synchronization, and protected failure handling.

RNT-09 uses dedicated termination-review models, replaceable read / approve / reject provider boundaries, strict route/request identity validation, temporary mock decision behavior, current-user Rentals Home synchronization, and protected failure handling.

The current Flutter implementation continues to use temporary Riverpod providers and mock responses until NestJS integration is completed.

Backend persistence, permissions, revisions, lifecycle transitions, Contract Code generation, authoritative share-link generation, authoritative schedule calculation, and final business validation remain backend-authoritative.

---

# 8. Verification

Latest verification on 2026-08-16:

- `flutter analyze`: No issues found.
- MOB-08 Wallet provider tests: 9 / 9 passed.
- MOB-08 Unified Wallet screen tests: 6 / 6 passed.
- MOB-09 All Transactions provider tests: 7 / 7 passed.
- MOB-09 All Transactions screen tests: 5 / 5 passed.
- MOB-09 focused provider + screen + Wallet router checkpoint: 17 / 17 passed.
- MOB-10 Transaction Details provider tests: 8 / 8 passed.
- MOB-10 Transaction Details screen tests: 7 / 7 passed.
- MOB-10 focused provider + screen + Wallet router checkpoint: 20 / 20 passed.
- Wallet router regression tests: 5 / 5 passed.
- RNT-01 Rentals Home focused tests: 11 / 11 passed.
- RNT-02 Create / Edit Contract Profile focused tests: 13 / 13 passed.
- RNT-03 Review Contract focused tests: 19 / 19 passed.
- RNT-04 Contract Saved and Share focused tests: 6 / 6 passed.
- RNT-05 Tenant Verification provider tests: 5 / 5 passed.
- RNT-05 Tenant Verification screen tests: 8 / 8 passed.
- RNT-05 focused total: 13 / 13 passed.
- RNT-01 Returned With Notes -> RNT-02 Edit navigation test: Passed.
- RNT-06 Tenant Contract Review provider tests: 9 / 9 passed.
- RNT-06 Tenant Contract Review screen tests: 9 / 9 passed.
- RNT-06 focused provider + screen total: 18 / 18 passed.
- RNT-01 / RNT-05 Provider / RNT-06 focused cross-regression tests: 34 / 34 passed.
- RNT-07 Contract Details provider tests: 14 / 14 passed.
- RNT-07 Contract Details screen tests: 13 / 13 passed.
- RNT-07 focused provider + screen total: 27 / 27 passed.
- RNT-08 Request Contract Termination provider tests: 13 / 13 passed.
- RNT-08 Request Contract Termination screen tests: 7 / 7 passed.
- RNT-08 checkpoint real-router regression tests: 2 / 2 passed.
- RNT-08 focused provider + screen + router total: 22 / 22 passed.
- RNT-09 Review Contract Termination provider tests: 11 / 11 passed.
- RNT-09 Review Contract Termination screen tests: 8 / 8 passed.
- RNT-09 focused provider + screen total: 19 / 19 passed.
- Current real Rentals router regression tests: 3 / 3 passed.
- Complete Flutter regression suite: 298 / 298 passed.
- RNT-01 routing to RNT-05, RNT-06, RNT-07, and RNT-09 remains covered by automated tests.
- RNT-02 Create and Edit navigation into RNT-03 remains covered by automated tests.
- RNT-03 Create submission behavior remains covered by automated tests.
- RNT-03 Resubmit request boundaries remain covered by automated tests.
- RNT-03 local schedule-preview behavior remains covered by automated tests.
- RNT-03 upfront-remainder protection remains covered by automated tests.
- RNT-03 duplicate-submit protection remains covered by automated tests.
- RNT-03 unresolved-request Idempotency-Key reuse remains covered by automated tests.
- RNT-03 retry after `clearFeedback()` preserves the unresolved Idempotency-Key.
- RNT-03 month-end calendar-boundary protection remains covered by automated tests.
- RNT-03 training-mock month-end authoritative-schedule refusal remains covered by automated tests.
- Distinct RNT-03 Create / Resubmit submissions receive a new Idempotency-Key.
- Distinct new submissions are protected against same-test-clock-microsecond key collisions.
- Retrying the same unresolved intentional submission continues to reuse its original pending Idempotency-Key.
- RNT-03 revision and lifecycle conflict behavior remains covered by automated tests.
- RNT-04 authoritative Create-result consumption is covered by automated tests.
- RNT-04 does not repeat the Create mutation.
- RNT-04 Contract Code copying is covered by automated tests.
- RNT-04 application-link copying is covered by automated tests.
- RNT-04 native-sharing payload behavior is covered by automated tests.
- RNT-04 Contract Code unavailable behavior is covered by automated tests.
- RNT-04 missing-result safe recovery is covered by automated tests.
- RNT-05 pending-request loading is covered by automated tests.
- RNT-05 safe requester and contract-summary rendering is covered by automated tests.
- RNT-05 excludes Verified ID, real-profile-photo dependency, and Contract Code display.
- RNT-05 username approval confirmation is covered by automated tests.
- RNT-05 optional rejection-reason forwarding is covered by automated tests.
- RNT-05 processed read-only state is covered by automated tests.
- RNT-05 authorization failure hides protected request information.
- RNT-05 temporary-unavailable Retry is covered by automated tests.
- RNT-05 Open Contract navigation uses the authoritative `contractId`.
- RNT-05 already-processed decision handling reloads authoritative request state.
- RNT-01 -> RNT-05 route integration remains covered by the 11 / 11 Rentals Home tests.
- RNT-06 latest-review loading is covered by automated tests.
- RNT-06 complete authoritative review rendering is covered by automated tests.
- RNT-06 first-three / full authoritative schedule presentation is covered by automated tests.
- RNT-06 Approve confirmation, exact revision submission, read-only transition, Home synchronization, and RNT-07 navigation are covered by automated tests.
- RNT-06 Return With Notes required-input normalization, read-only transition, tenant Home synchronization, and Rentals Home navigation are covered by automated tests.
- RNT-06 Return With Notes does not fabricate landlord edit permission or landlord-only attention in the tenant Home store.
- RNT-06 revision-conflict handling reloads the newer authoritative revision and preserves the exact approved conflict message.
- RNT-06 already-processed and lifecycle/state conflict handling reloads authoritative state.
- RNT-06 permission-denied loading hides protected contract information.
- RNT-06 `AUTHENTICATION_REQUIRED` loading hides protected contract information, displays `Session Required`, and does not expose a normal Retry action.
- RNT-06 duplicate in-flight decision protection is covered by automated tests.
- RNT-01 -> RNT-06 route integration opens the real implemented tenant review screen.
- RNT-07 preserves the RNT-06 `APPROVED` status without locally forcing `ACTIVE`.
- RNT-07 pre-agreement contracts do not receive fabricated persisted payment records.
- RNT-07 latest-payments validation enforces at most six records in newest-first order.
- RNT-07 PAY-013 rendering is covered for payment number, covered period, due date, amount, status, and `paidAt` when available.
- RNT-07 rejects a blank user-facing `paymentNumber` as inconsistent.
- RNT-07 supports `DUE` and verifies that `DUE` does not fabricate a paid timestamp.
- RNT-07 rejects `paidAt` on non-`PAID` records and accepts the optional timestamp for `PAID` records.
- RNT-07 independent payment-section failure handling is covered by automated tests.
- RNT-07 independent history-section failure handling is covered by automated tests.
- RNT-07 authentication, permission-denied, and not-found states hide protected contract data.
- RNT-07 termination-requester self-review prevention is covered by automated tests.
- RNT-07 RNT-08 and RNT-09 action routing is covered by automated tests.
- RNT-07 terminated historical read-only behavior is covered by automated tests.
- RNT-07 router integration replaces only the former `/rentals/:contractId` placeholder while preserving existing child routes.
- RNT-08 loads the termination-request context using the authoritative `contractId`.
- RNT-08 enforces backend-authoritative `canRequestTermination` and existing-pending-request state.
- RNT-08 requires a meaningful non-whitespace reason and normalizes it before submission.
- RNT-08 requires confirmation before creating the request.
- RNT-08 prevents duplicate in-flight termination-request submissions.
- RNT-08 creates a new Idempotency-Key for a distinct intentional submission and reuses the same key for retrying the same unresolved request.
- RNT-08 success keeps the request `PENDING` and the contract `TERMINATION_REQUESTED`; it does not mark the contract terminated.
- RNT-08 synchronizes only the current requester's local Rentals state and does not fabricate the other party's Needs Attention state.
- RNT-08 handles protected authentication, authorization, and not-found failures without exposing contract data.
- RNT-08 handles already-pending and state-conflict outcomes without fabricating lifecycle truth.
- RNT-08 successful submission returns to RNT-07 Contract Details.
- The real app router opens the implemented RNT-08 screen at `/rentals/:contractId/termination/request`.
- RNT-09 pending-review loading, route/request mismatch protection, requester read-only behavior, Approve, Reject, normalized optional rejection note, protected failures, retryable reads, and conflict refresh behavior are covered by automated tests.
- The real app router opens the implemented RNT-09 screen at `/rentals/:contractId/termination/:requestId/review`.
- Contract Code duplicate-submit protection from RNT-01 remains covered by automated tests.
- Contract Code retry Idempotency-Key reuse from RNT-01 remains covered by automated tests.
- Final release APK / physical Android device runtime verification remains pending.
- Real NestJS API integration remains pending.

Latest verified commands:

~~~text
flutter test test\wallet_transactions_provider_test.dart test\wallet_transactions_screen_test.dart test\app_router_wallet_test.dart
00:11 +17: All tests passed!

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

Historical RNT-03 checkpoint verification:

~~~text
RNT-03 focused tests:
19 / 19 passed.

Rentals regression after RNT-03:
43 / 43 passed.

Complete Flutter regression after RNT-03:
145 / 145 passed.
~~~

---

# 9. Deferred Authentication Screens

- MOB-04 Forgot Password
- MOB-05 Reset Password

These screens remain deferred until the authentication backend and account-recovery workflow are reviewed.

---
# 10. Latest Implemented Shared / Account Screens

## MOB-09 - All Transactions

Status:

- Design: Approved.
- UI: Implemented.
- Mock provider boundary: Implemented.
- API integration: Pending.
- Automated tests: Passed.
- Route: `/wallet/transactions`.

Current implementation:

- Unified Jam3ete + Rentals transaction history.
- Newest-first date grouping.
- Module, Direction, Status, Date Range, and conditional source filters.
- Clear All.
- 20-record cursor pagination.
- Load More and pagination retry.
- Pull-to-refresh with current filters.
- Loading, empty, filtered-empty, retryable, protected, and inconsistent-response states.
- Transaction status badges.
- Payment-backed row navigation to MOB-11.
- Non-payment row navigation to MOB-10.
- Backend-authoritative source navigation permission.
- Training-only simulated ledger notice.
- No unsupported wallet transaction categories.

Backend-ready read:

- `GET /api/transactions`

Current MOB-09 verification:

- Provider tests: 7 / 7 passed.
- Screen tests: 5 / 5 passed.
- Focused provider + screen + Wallet router checkpoint: 17 / 17 passed.
- Real NestJS / Dio integration: Pending.

## MOB-10 - Transaction Details

Status:

- Design: Approved.
- UI: Implemented.
- Mock provider boundary: Implemented.
- API integration: Pending.
- Automated tests: Passed.
- Route: `/wallet/transactions/:transactionId`.

Current implementation:

- Protected transaction-detail load by authoritative `transactionId`.
- Requested / returned transaction identity validation.
- Added / Deducted direction presentation.
- JOD amount presentation.
- Completed / Pending / Failed status.
- Transaction type.
- Date and time.
- Jam3ete / Rentals source module.
- Related source display and permission-aware navigation.
- Optional related payment and MOB-11 navigation.
- Transaction ID copy.
- Loading skeleton.
- Authentication-required, forbidden, not-found, retryable, and inconsistent-response states.
- Back to Wallet.
- Exact simulated-transaction financial-proof disclaimer.
- No location / branch-processing content.
- No PDF receipt action.

Backend-ready read:

- `GET /api/transactions/:transactionId`

Current MOB-10 verification:

- Provider tests: 8 / 8 passed.
- Screen tests: 7 / 7 passed.
- Focused provider + screen + Wallet router checkpoint: 20 / 20 passed.
- Full Flutter regression suite: 298 / 298 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.

Current implementation progress:

- Jam3ete: 13 / 13 (100%).
- Rentals: 9 / 9 (100%).
- Mobile implemented screens: 30 / 39 (76.9%).
- Total core implemented screens: 30 / 46 (65.2%).
- Next active mobile screen: MOB-11 Payment Details.

## Previous Completed Rentals Milestone - RNT-09 Review Contract Termination

RNT-01 through RNT-09 are implemented for the approved Rentals mobile screen scope.

Current Rentals group:

- Implemented: 9 / 9
- Rentals screen implementation progress: 100%
- RNT-01 API integration: Pending
- RNT-02 API integration: Pending
- RNT-03 API integration: Pending
- RNT-04 API integration: Pending
- RNT-05 API integration: Pending
- RNT-06 API integration: Pending
- RNT-07 API integration: Pending
- RNT-08 API integration: Pending
- RNT-09 API integration: Pending
- RNT-09 Provider tests: 11 / 11 passed
- RNT-09 Screen tests: 8 / 8 passed
- RNT-09 focused provider + screen tests: 19 / 19 passed
- Current real Rentals router regression tests: 3 / 3 passed
- Full Flutter regression suite: 251 / 251 passed
- Flutter analysis: No issues found
- `git diff --check`: No whitespace errors
- Final release APK / physical-device runtime verification: Pending
- Real NestJS / Dio integration: Pending

There is no remaining screen in the approved 9-screen Rentals mobile scope.

RNT-09 is the implemented other-party termination-review boundary reached from RNT-07 when a pending request exists and backend-authoritative permissions allow the current user to review it.

Implemented route:

- `/rentals/:contractId/termination/:requestId/review`

Implemented sequence:

~~~text
RNT-07 Contract Details
        |
        +-- REQUEST TERMINATION
        |       |
        |       v
        |    RNT-08 Request Contract Termination
        |       |
        |       v
        |    PENDING / TERMINATION_REQUESTED
        |
        +-- Other Party Review
                |
                v
        RNT-09 Review Contract Termination
                |
                +-- APPROVE
                |      +-- Request -> APPROVED
                |      +-- Contract -> TERMINATED
                |      +-- effectiveAt -> backend generated
                |      +-- Return -> RNT-07 read-only history
                |
                +-- REJECT
                       +-- Request -> REJECTED
                       +-- Contract -> TERMINATION_REJECTED
                       +-- Return -> RNT-07
~~~

Implemented RNT-09 behavior:

- Loads authoritative contract context and the current contract-scoped termination request.
- Verifies route `requestId` against the authoritative returned request before rendering actionable protected content.
- Displays concise contract and termination-request information.
- Prevents requester self-review.
- Provides confirmed Approve and Reject decisions only when backend-authoritative permissions allow them.
- Approve returns `APPROVED` + `TERMINATED` with backend-generated `effectiveAt`.
- Reject returns `REJECTED` + `TERMINATION_REJECTED`.
- Supports a normalized optional rejection note.
- Prevents duplicate local in-flight decisions.
- Does not invent an RNT-09 `Idempotency-Key`.
- Requires authoritative reload after already-decided / state-conflict outcomes.
- Hides protected data for authentication, authorization, and not-found failures.
- Supports retryable reads and `Refresh Status` for decision conflicts.
- Synchronizes only the current user's temporary Rentals state.
- Returns successful decisions to RNT-07.
- Keeps terminated contracts historical and read-only.
- Keeps all data training-only and simulated.
- Does not invent fees, penalties, settlement, payment-cancellation statuses, automatic approval, timeout, effective-date input, legal signature, or digital signature behavior.

RNT-09 backend-ready boundaries:

- `GET /api/rentals/contracts/:contractId`
- `GET /api/rentals/contracts/:contractId/termination-request`
- `PATCH /api/rental-termination-requests/:requestId/approve`
- `PATCH /api/rental-termination-requests/:requestId/reject`

RNT-09 automated verification:

- Provider tests: 11 / 11 passed.
- Screen widget tests: 8 / 8 passed.
- Focused provider + screen total: 19 / 19 passed.
- Current real Rentals router regression tests: 3 / 3 passed.
- Complete Flutter regression suite: 251 / 251 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Release APK / physical Android runtime verification: Pending.
- Real NestJS / Dio integration: Pending.

## Rentals Mobile Scope Completion

The approved Rentals mobile screen scope is now implemented:

- RNT-01 Rentals Home
- RNT-02 Create / Edit Contract Profile
- RNT-03 Review Contract
- RNT-04 Contract Saved and Share
- RNT-05 Tenant Verification Request
- RNT-06 Tenant Contract Review
- RNT-07 Contract Details
- RNT-08 Request Contract Termination
- RNT-09 Review Contract Termination

Screen implementation progress:

- Rentals: 9 / 9 (100%)
- Jam3ete: 13 / 13 (100%)
- Mobile implemented screens: 27 / 39 (69.2%)
- Total core implemented screens: 27 / 46 (58.7%)

The Rentals screens remain `API Pending` until real NestJS / Dio integration is completed.

Final physical Android runtime verification also remains pending.

## Current Next Screen

MOB-11 Payment Details is the next active shared/account mobile implementation screen.

MOB-11 will consume the authoritative `paymentId` already preserved by RNT-07, MOB-08, MOB-09, and MOB-10. It must remain training-only, backend-authoritative, and consistent with the existing shared Wallet / Payments navigation and failure-handling architecture.