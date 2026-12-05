# DARRA Screen Tracker

- Last Updated: 2026-08-17 18:27 +03:00
- Total Mobile Screens: 38
- Total Administration Screens: 7
- Total Core Screens: 45
- Current Screen Group: Group 4 - Shared / Account Mobile Screens — Profile & Account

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
| Removed from Scope | Formally removed by an approved product decision and excluded from current screen totals. |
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
| MOB-04 | Forgot Password | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-05 | Reset Password | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-06 | Terms and Conditions | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-07 | Main Module Selection | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-08 | Unified Wallet | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-09 | All Transactions | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-10 | Transaction Details | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-11 | Payment Details | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-12 | Notifications | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-13 | Favorites | Removed | No | No | Not Applicable | Not Applicable | Removed from Scope |
| MOB-14 | Profile | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-15 | Edit Profile | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-16 | Manage Mock Payment Card | Approved | Yes | Mock Provider | Pending | Yes | API Pending |
| MOB-17 | Settings | Approved | Yes | Mock Provider | Pending | Yes | API Pending |

MOB-13 is retained in the tracker for historical traceability only and is excluded from the approved 38-screen Mobile total and 45-screen Core total.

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
| MOB-13 | Favorites | Removed from Core Scope (DEC-032) |

They must not be implemented unless a new approved decision is added to the Decision Log.

---

# 6. Current Work Group

- Group Name: Group 4 - Shared / Account Mobile Screens — Profile & Account
- Status: MOB-15 Edit Profile and MOB-16 Manage Mock Payment Card committed; MOB-17 Settings implemented and fully verified locally; real API integration pending
- Start Date: 2026-08-15
- Latest Verified Date: 2026-08-17
- Current Completed Implementation Screen: MOB-17 Settings
- Removed Core Screen: MOB-13 Favorites
- Next Active Mobile Screen: None — approved mobile implementation complete
- Final Remaining Mobile Screen After MOB-04: None
- Jam3ete Implementation Status: 13 / 13 screens implemented (100%)
- Rentals Implementation Status: 9 / 9 screens implemented (100%)
- Shared / Account Approved Screens: 16
- Shared / Account Implemented Screens: 16 / 16
- Shared / Account Implementation Progress: 100%
- Mobile Approved Screens: 38
- Mobile Implemented Screens: 38 / 38
- Mobile Implementation Progress: 100%
- Administration Approved Screens: 7
- Total Core Approved Screens: 45
- Total Core Implemented Screens: 38 / 45
- Total Core Implementation Progress: 84.4%
- MOB-15 Focused Tests: 19 / 19 passed
- MOB-15 Checkpoint Full Regression: 377 / 377 passed
- MOB-16 Focused Tests: 33 / 33 passed
- MOB-16 Checkpoint Full Regression: 398 / 398 passed
- MOB-17 Targeted Settings Provider + Screen + Profile Router Tests: 18 / 18 passed
- Current Full Flutter Regression Suite: 442 / 442 passed
- Flutter Static Analysis: No issues found (`4.9s`)
- `git diff --cached --check`: No whitespace errors
- MOB-15 Source-Control Checkpoint: committed as `e988525 feat(profile): implement MOB-15 edit profile`
- MOB-16 Source-Control Checkpoint: committed as `d18f396 feat(wallet): implement MOB-16 mock payment card`
- Current Source-Control Checkpoint: MOB-17 Settings implementation/tests/documentation synchronized as one focused checkpoint
- Real NestJS / Dio Integration: Pending
- Release APK / Physical Android Runtime Verification: Pending

MOB-15, MOB-16, and MOB-17 are implementation-complete but remain `API Pending` under the tracker completion rules because the real NestJS API is not connected and final runtime verification is still pending.

## Implemented MOB-08 Behavior

MOB-08 Unified Wallet is the read-only shared simulated wallet dashboard for Jam3ete and Rentals financial activity.

Route:

- `/wallet`

Implemented behavior:

- Reuses the shared `DarraAppShell`; no duplicate Wallet-specific application header or bottom navigation is introduced.
- Keeps the existing shared bottom navigation model with Wallet as the active destination; the shared destinations are Home, Wallet, Notifications, and Profile.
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

MOB-09 All Transactions, MOB-10 Transaction Details, MOB-11 Payment Details, and MOB-16 Manage Mock Payment Card are now implemented. MOB-16 remains API Pending until real NestJS / Dio integration.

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


## Implemented MOB-11 Behavior

MOB-11 Payment Details is the protected read-only detail screen for one simulated payment record shared across Rentals and Jam3ete.

Route:

- `/wallet/payments/:paymentId`

Implemented behavior:

- Reuses the shared `DarraAppShell`; no duplicate payment-specific application shell is introduced.
- Loads payment details using the authoritative route `paymentId`.
- Trims and validates the requested identifier.
- Requires the returned payment identity to match the requested route identity.
- Uses a dedicated payment-details domain projection while preserving transaction and source identifiers needed by other implemented screens.
- Displays the user-facing backend-authoritative Payment Number separately from the internal `paymentId`.
- Displays the simulated payment amount in `JOD`.
- Supports payment statuses:
  - `SCHEDULED`
  - `DUE`
  - `PROCESSING`
  - `PAID`
  - `FAILED`
  - `RETRYING`
  - `OVERDUE`
- Displays Due Date.
- Displays Rental covered-period context when the payment belongs to Rentals.
- Displays Jam3ete cycle/share context when the payment belongs to Jam3ete.
- Displays source module and safe related-object display.
- Displays optional `paidAt` only when provided for a successful simulated payment.
- Displays optional related `transactionId`.
- Opens MOB-10 Transaction Details when an authorized related transaction is available.
- Opens the related Rentals or Jam3ete source only when the returned source-open permission allows it.
- Displays Payment ID.
- Supports copying the Payment ID.
- Displays a payment status timeline.
- Uses backend-authoritative timeline events in the final API contract; the current mock provider may construct synthetic events only as simulated backend fixture data for training.
- Supports loading, authentication-required, forbidden, not-found, network, unavailable, server, unknown, and inconsistent-response states.
- Hides protected payment data for authentication and authorization failures.
- Keeps retry explicit and user-triggered.
- Does not provide `PAY NOW`.
- Does not provide a client-side payment retry mutation.
- Does not support partial payment, overpayment, payment splitting, interest, penalties, or late fees.
- Does not display or store real card, bank, PIN, CVV/CVC, or account credentials.
- Does not provide a PDF receipt or represent the screen as financial proof.
- Displays the training notice: `No real money was processed. This payment record is for training only.`
- Keeps all payment data simulated until real NestJS integration.

Cross-screen integration:

- RNT-07 payment identifiers now open the implemented MOB-11 route.
- MOB-09 payment-backed transaction rows open MOB-11.
- MOB-10 related-payment actions open MOB-11.
- MOB-11 related-transaction actions open MOB-10.
- The MOB-10 loader was hardened so Rentals transaction identifiers emitted by RNT-07 can resolve consistently during mock-only development.

Backend-ready MOB-11 read boundary:

- `GET /api/payments/:paymentId`

The backend remains authoritative for:

- Authentication.
- Object-level authorization.
- Payment ownership.
- Payment identity.
- User-facing payment number.
- Source identity and source-open permission.
- Amount and currency.
- Payment status.
- Due date.
- Rental-period or Jam3ete-cycle/share coverage.
- Optional successful simulated payment timestamp.
- Optional related transaction identity.
- Payment timeline events.

MOB-11 automated verification:

- Provider tests: 9 / 9 passed.
- Screen widget tests: 10 / 10 passed.
- Payment / Transaction integration tests: 2 / 2 passed.
- Focused MOB-11 Wallet regression: 41 / 41 passed.
- Full Flutter regression after MOB-12 integration: 346 / 346 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows line-ending warnings only.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## Implemented MOB-12 Behavior

MOB-12 Notifications is the authenticated shared inbox for Jam3ete, Rentals, Wallet, and safe system updates.

Protected-data hardening is verified: authentication or authorization failure clears protected notification rows and the shared unread badge, and a failed unread-mark mutation cannot continue into the target route.

Official route:

- `/notifications`

Compatibility note:

- `AppRoutes.alerts` remains only as a temporary internal compatibility alias to `AppRoutes.notifications`.
- User-facing navigation uses `Notifications`; `Alerts` is no longer the approved user-facing label.

Implemented behavior:

- Reuses the shared `DarraAppShell`.
- Keeps Notifications as shared shell branch index 2.
- Renames the bottom-navigation destination from `Alerts` to `Notifications`.
- Uses one shared unread-count provider for the Notifications screen, header badge, and bottom-navigation badge.
- Synchronizes the initial unread snapshot from Home summary data, then accepts authoritative unread totals from Notifications responses.
- Displays the Inbox heading and current global unread-notification count.
- Provides filters:
  - All
  - Jam3ete
  - Rentals
  - Wallet
- Uses backend-ready global unread count semantics even when the visible list is filtered.
- Groups notifications dynamically by Today, Yesterday, or formatted date.
- Displays read / unread presentation and unread indicator.
- Supports pull-to-refresh.
- Supports cursor-ready pagination with a 20-record page size and explicit `Load More`.
- Keeps pagination failure inline without discarding already loaded notifications.
- Supports `Mark all read`.
- Supports marking an unread notification read when it is opened.
- Uses optimistic read-state updates with rollback when a mutation fails.
- Uses backend-authoritative `readAt` and `unreadCount` after a successful mutation.
- Serializes read mutations so refresh/filter/pagination state cannot race against an in-flight read mutation.
- Displays exact successful Mark All feedback: `All notifications marked as read.`
- Uses the approved empty-state text: `You have no notifications.`
- Supports loading, network, unavailable, authentication-required, forbidden, server, inconsistent-response, and unknown failures.
- Hides protected notification content when authentication or authorization requires it.
- Uses typed notification targets instead of accepting arbitrary Flutter route strings from the backend.
- Performs target-to-route mapping inside Flutter using the approved `AppRoutes`.
- Requires target availability before navigation.
- Displays `This notification target is no longer available.` when a target can no longer be opened.
- A notification does not execute an underlying business decision directly.
- The designer-only inline `Accept` invitation action was removed; the notification deep-links to the owning business workflow.
- Designer-only confetti behavior was not introduced.
- Uses approved `Jam3ete` naming instead of `Jam'iya`.
- Keeps all notification records and related financial values simulated during the current mobile phase.

Implemented typed targets include:

- Association Details.
- Association Invitations.
- Association Join Request.
- Rental Details.
- Rental Verification Request.
- Rental Tenant Review.
- Rental Termination Review.
- Payment Details -> MOB-11.
- Transaction Details -> MOB-10.

Important authorization rule:

A notification target identifier does not grant access by itself.

The backend must authorize the notification and target relationship, and the destination endpoint must independently enforce its own object-level authorization.

Backend-ready MOB-12 boundaries:

- `GET /api/notifications`
- `PATCH /api/notifications/:notificationId/read`
- `PATCH /api/notifications/read-all`

Approved list semantics include:

- Optional module filter.
- `limit=20`.
- Cursor pagination.
- Newest-first ordering.
- Global authoritative unread count.
- Typed target metadata rather than a client route string.

Read-mutation responses must return the authoritative unread total so Flutter does not derive the global badge count from only the currently loaded page.

MOB-12 automated verification:

- Provider tests: 11 / 11 passed.
- Screen widget tests: 9 / 9 passed.
- Real Notifications router test: 1 / 1 passed.
- Focused provider + screen + protected-data + router verification: 27 / 27 passed.
- Main-module navigation regression updated to expect `Notifications`.
- Complete Flutter regression suite: 346 / 346 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warnings are informational only.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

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
- MOB-10 Transaction Details and MOB-11 Payment Details are now implemented as the shared transaction and payment-detail destinations.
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
- Keeps MOB-10 Transaction Details and MOB-11 Payment Details as the implemented shared transaction/payment detail destinations; RNT-07 does not invent substitute shared-screen APIs.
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
- MOB-10 transaction navigation and MOB-11 payment navigation are implemented shared-screen dependencies.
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


## Payment Details (MOB-11)

- `GET /api/payments/:paymentId`
- Authenticated-user context.
- Object-level payment authorization.
- Requested and returned payment identity must match.
- Backend-authoritative user-facing `paymentNumber`.
- Backend-authoritative source module and source object identity.
- Backend-authoritative source-open permission.
- Current training currency: `JOD`.
- Positive finite simulated amount.
- Backend-authoritative payment status.
- Backend-authoritative due date.
- Rental coverage uses an authoritative covered period.
- Jam3ete coverage uses authoritative cycle/share context.
- Optional `paidAt` is returned only when valid for the authoritative payment state.
- Optional related `transactionId`.
- Backend-authoritative status timeline.
- Authentication / authorization failures must not expose protected payment data.
- No payment mutation, settlement, real card processing, PDF receipt, partial payment, overpayment, payment splitting, interest, penalty, or late-fee behavior is introduced by MOB-11.

The current MOB-11 mock loader may construct synthetic payment/timeline fixture data for training, but Flutter must not generate the authoritative production payment lifecycle when Dio / NestJS integration begins.

## Notifications (MOB-12)

- `GET /api/notifications`
- `PATCH /api/notifications/:notificationId/read`
- `PATCH /api/notifications/read-all`
- Authenticated-user notification ownership.
- Newest-first notification ordering.
- Optional module filter.
- `limit=20`.
- Cursor pagination.
- Backend-authoritative global unread count.
- Backend-authoritative `readAt`.
- Read-one and read-all responses return the updated global unread total.
- Typed notification target metadata.
- No raw Flutter route string is accepted as the authoritative target contract.
- Target availability is backend-authoritative.
- Target object access must still be re-authorized by the destination API.
- Mark-read mutations must be safe against stale/duplicate client activity.
- Authentication / authorization failures must not expose protected notification content.
- Notification delivery does not replace the business workflow of the target screen.
- The current mobile mock uses optimistic read-state updates with rollback, while the successful final state always adopts backend-authoritative read timestamps and unread totals.

## Profile (MOB-14)

- `GET /api/users/me/profile`
- Authenticated-user context only.
- No user ID is accepted from Flutter to choose another profile.
- Backend-authoritative identity and summary values.
- Backend-authoritative JOD currency for the current training scope.
- Backend-authoritative action permissions:
  - `canEditProfile`
  - `canManageMockCard`
  - `canOpenSettings`
- Authentication and authorization failures must not expose protected profile data.
- Flutter must reject inconsistent identity/currency/count responses before rendering.
- Flutter may derive display initials from `fullName`.
- Profile summary values must not be calculated by aggregating independent feature providers.
- Real NestJS / Dio integration: Pending.

## Edit Profile (MOB-15)

- Authenticated-user context only.
- Backend-authoritative editable-field permissions, validation, uniqueness, persistence, and returned profile state.
- Duplicate save protection while a profile update is in progress.
- Authentication and authorization failures must not expose protected profile data.
- Inconsistent update responses must not be accepted as authoritative client state.
- Successful updates must preserve the authenticated account identity and return the user safely to MOB-14.
- Unsupported profile-photo upload, social-profile fields, government ID, Favorites, Support Center, and unapproved account metadata remain outside scope.
- The exact transport-level mutation path and payload are governed by `05_API_CONTRACTS.md`; this tracker intentionally does not invent a second endpoint contract.
- Real NestJS / Dio integration: Pending.

## Manage Mock Payment Card (MOB-16)

- `GET /api/users/me/mock-payment-card`
- `POST /api/users/me/mock-payment-card`
- `DELETE /api/users/me/mock-payment-card`
- Authenticated-user context only.
- Zero-or-one active mock payment-card profile.
- Create, View, and Remove are supported in the approved first version.
- Editing an existing mock card is not supported.
- Backend authority controls existing-card state, create conflicts, removal eligibility, and final persisted state.
- Creating or removing the mock card must not change the Unified Wallet ledger or historical transactions/payments.
- No real PAN, CVV/CVC, PIN, IBAN, bank credentials, top-up, transfer, settlement, or real payment processing is supported.
- Authentication / authorization failures must not expose protected card data.
- Real NestJS / Dio integration: Pending.

## Settings (MOB-17)

- `GET /api/users/me/settings`
- `PATCH /api/users/me/settings`
- Authenticated-user context only.
- Backend-authoritative current settings values.
- Backend-authoritative permission to change the In-app Notifications preference.
- Successful mutations return authoritative persisted preference state.
- Failed optimistic updates must restore the previous authoritative value.
- Duplicate / in-flight update actions are prevented locally while backend validation remains authoritative.
- Language remains English-only in the approved first version and is not exposed as a language toggle.
- Terms and Conditions reuses MOB-06 in read-only Settings context.
- Logout confirmation is shared between MOB-14 and MOB-17 through `DarraLogoutButton`.
- Real JWT/access-token/refresh-token cleanup belongs to the centralized future Auth/session layer and must not be implemented as ad-hoc widget logic.
- Real NestJS / Dio integration: Pending.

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
- MOB-10 Transaction Details and MOB-11 Payment Details are implemented shared read-only detail boundaries. No RNT-07-specific payment-detail mutation, PDF export, or termination mutation endpoint is introduced.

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

Latest verification on 2026-08-17:

- MOB-15 focused tests: 19 / 19 passed.
- MOB-15 checkpoint full regression: 377 / 377 passed.
- MOB-16 focused tests: 33 / 33 passed.
- MOB-16 checkpoint full regression: 398 / 398 passed.
- MOB-17 targeted Settings provider + Settings screen + Profile router tests: 18 / 18 passed.
- Complete Flutter regression suite after MOB-17: 415 / 415 passed.
- `flutter analyze`: No issues found.
- Verified latest full-project static-analysis result: `No issues found! (ran in 4.9s)`.
- `git diff --cached --check`: No whitespace errors.
- MOB-15 route `/profile/edit` resolves to the implemented Edit Profile screen.
- MOB-16 route `/wallet/card` resolves to the implemented Manage Mock Payment Card screen.
- MOB-17 route `/profile/settings` resolves to the implemented Settings screen.
- MOB-17 no longer renders the former `The Settings screen is pending implementation.` placeholder.
- MOB-17 renders the approved `In-app Notifications` preference.
- Terms from MOB-17 opens MOB-06 using `source=settings` and `section=terms`.
- Logout cancellation keeps the user on Settings.
- Confirmed logout returns to Login.
- Profile and Settings reuse the shared `DarraLogoutButton`.
- Current training logout does not claim secure access-token / refresh-token cleanup.
- Authentication-required Settings state hides protected settings content.
- Retryable Settings load failure can recover through explicit Try Again.
- Failed Settings preference update rolls back to the previous authoritative value.
- Permission-disabled notification preference is visible but non-actionable.
- MOB-13 has no route and remains removed from approved core scope.
- Real NestJS API integration remains pending.
- Final release APK / physical Android device runtime verification remains pending.

Current scope verification:

- Jam3ete: 13 / 13 implemented.
- Rentals: 9 / 9 implemented.
- Shared / Account: 14 / 16 implemented (87.5%).
- Mobile: 36 / 38 implemented (94.7%).
- Core: 36 / 45 implemented (80.0%).
- MOB-13 Favorites is excluded from current totals.
- Final remaining approved mobile screens: MOB-04 Forgot Password and MOB-05 Reset Password.

Previous verified checkpoints remain preserved in historical sections below and in `06_CHANGELOG.md`.

# 9. Remaining Authentication Screens

- MOB-04 Forgot Password
- MOB-05 Reset Password

These two screens were intentionally deferred while the shared Profile / Account sequence was completed. After MOB-17, they are the final two approved mobile screens that remain unimplemented.

They must preserve the training scope:

- No claim that a real SMS or email was sent before the real recovery backend exists.
- No OTP, government identity, or production verification workflow may be invented.
- Recovery state, authorization, validation, and final password persistence remain backend-authoritative.
- The first implementation may use a mock recovery context only where the approved authentication specification allows it.

# 10. Latest Implemented Shared / Account Screens

## MOB-11 - Payment Details

Status:

- Design: Approved from product requirements and the established DARRA Wallet design system.
- UI: Implemented.
- Mock provider boundary: Implemented.
- API integration: Pending.
- Automated tests: Passed.
- Route: `/wallet/payments/:paymentId`.

Current implementation:

- Protected read-only payment detail by authoritative `paymentId`.
- User-facing payment number.
- JOD amount.
- Seven supported payment lifecycle states.
- Due date.
- Rental covered period or Jam3ete cycle/share coverage.
- Source module and permission-aware related-object navigation.
- Optional successful simulated payment timestamp.
- Optional related transaction and MOB-10 navigation.
- Payment status timeline.
- Payment ID copy.
- Loading, authentication, forbidden, not-found, network, unavailable, server, unknown, and inconsistent-response states.
- Exact training-only framing.
- No real payment action, payment retry mutation, partial payment, overpayment, penalty, late fee, PDF receipt, or card/bank credential behavior.

Backend-ready read:

- `GET /api/payments/:paymentId`

Current MOB-11 verification:

- Provider tests: 9 / 9 passed.
- Screen tests: 10 / 10 passed.
- Payment / Transaction integration tests: 2 / 2 passed.
- Focused Wallet regression: 41 / 41 passed.
- Real NestJS / Dio integration: Pending.

## MOB-12 - Notifications

Status:

- Design: Approved after reviewing the supplied designer reference and applying DARRA product/navigation/backend rules.
- UI: Implemented.
- Mock provider boundary: Implemented.
- API integration: Pending.
- Automated tests: Passed.
- Route: `/notifications`.

Current implementation:

- Shared Notifications inbox inside `DarraAppShell`.
- Shared unread-count state for screen, app bar, and bottom navigation.
- User-facing navigation label `Notifications`.
- All / Jam3ete / Rentals / Wallet filters.
- Dynamic date grouping.
- Read / unread presentation.
- Pull-to-refresh.
- 20-record cursor-ready pagination.
- Mark One Read.
- Mark All Read.
- Optimistic mutation with rollback.
- Backend-authoritative successful `readAt` and global unread count.
- Loading, empty, retryable, protected, and inconsistent-response handling.
- Typed target architecture.
- Deep links to implemented Jam3ete, Rentals, MOB-10, and MOB-11 destinations.
- Unavailable-target safety.
- No inline business-decision action such as invitation Accept.
- No designer confetti.
- No arbitrary route string supplied by the backend.

Backend-ready boundaries:

- `GET /api/notifications`
- `PATCH /api/notifications/:notificationId/read`
- `PATCH /api/notifications/read-all`

Current MOB-12 verification:

- Provider tests: 11 / 11 passed.
- Screen tests: 9 / 9 passed.
- Real router test: 1 / 1 passed.
- Focused provider + screen + protected-data + router total: 27 / 27 passed.
- Complete Flutter regression suite: 346 / 346 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors; Windows LF/CRLF conversion warnings only.
- Real NestJS / Dio integration: Pending.

Current implementation progress:

- Jam3ete: 13 / 13 (100%).
- Rentals: 9 / 9 (100%).
- Shared / Account approved screens: 16.
- Shared / Account implemented screens: 14 / 16 (87.5%).
- Mobile implemented screens: 36 / 38 (94.7%).
- Total core implemented screens: 36 / 45 (80.0%).
- MOB-13 Favorites: Removed from approved scope.
- MOB-15 Edit Profile: Implemented, verified, and committed as `e988525`.
- MOB-16 Manage Mock Payment Card: Implemented, verified, and committed as `d18f396`.
- Current checkpoint: MOB-17 Settings implemented and fully verified locally; documentation synchronized in the current focused checkpoint.
- Historical next active mobile screen at that checkpoint: MOB-04 Forgot Password.
- Historical final remaining screen after MOB-04 at that checkpoint: MOB-05 Reset Password.

## MOB-14 - Profile

Status:

- Design: Approved after product review.
- UI: Implemented.
- Mock Data: Mock Provider.
- API: Pending.
- Tested: Yes.
- Tracker Status: API Pending.
- Route: `/profile`.

Approved and implemented behavior:

- MOB-14 is the authenticated user's Account Hub.
- Reuses the shared `DarraAppShell`.
- Profile is a root bottom-navigation destination and does not show a back button.
- Displays safe initials, full name, and username.
- No external profile image or profile-photo upload is included.
- Displays three summary values:
  - Jam3ete count.
  - Rental Contracts count.
  - Wallet balance in JOD.
- Jam3ete and Contracts summary values are informational.
- Wallet summary is actionable and opens MOB-08 `/wallet`.
- Edit Profile opens MOB-15 `/profile/edit`.
- Manage Mock Payment Card opens MOB-16 `/wallet/card`.
- Settings opens MOB-17 `/profile/settings`.
- Edit Profile, Mock Card, and Settings actions are permission-driven.
- Favorites is absent because MOB-13 is removed from approved scope.
- Support Center is absent because no approved support workflow exists.
- Logout requires explicit confirmation.
- Current training logout returns to `/login`.
- No secure-session or JWT cleanup is claimed before the Auth/session layer exists.
- Supports loading skeleton.
- Supports pull-to-refresh.
- Supports retryable network/service failures.
- Authentication failure hides protected profile content and offers Sign In.
- Forbidden failure hides protected profile content.
- Structurally inconsistent profile responses are rejected.
- Current simulated response uses `JOD`.
- Flutter derives display initials from the returned full name.
- Profile summary values come from the Profile provider/backend boundary rather than aggregating independent Jam3ete, Rentals, and Wallet providers.

Backend-ready read boundary:

- `GET /api/users/me/profile`

Backend-authoritative fields / responsibilities:

- Authenticated user identity.
- Full name.
- Username.
- Jam3ete count.
- Rental Contracts count.
- Wallet balance.
- Currency.
- `canEditProfile`.
- `canManageMockCard`.
- `canOpenSettings`.
- Authentication and authorization.

MOB-14 automated verification:

- Focused provider + screen + real-router tests: 13 / 13 passed.
- Full Flutter regression after MOB-14: 359 / 359 passed.
- Flutter static analysis: No issues found (`11.5s`).
- `git diff --check`: No whitespace errors; LF/CRLF warning only.
- Real NestJS / Dio integration: Pending.

Current approved scope after DEC-032:

- Shared / Account: 16 approved screens.
- Mobile: 38 approved screens.
- Administration: 7 approved screens.
- Total Core: 45 approved screens.

## MOB-15 - Edit Profile

Status:

- Design: Approved after product review.
- UI: Implemented.
- Mock provider / mutation boundary: Implemented.
- API integration: Pending.
- Automated tests: Passed.
- Route: `/profile/edit`.
- Source-control checkpoint: `e988525 feat(profile): implement MOB-15 edit profile`.

Approved and implemented behavior:

- Reuses the authenticated Profile account context and the shared DARRA navigation structure.
- Keeps the backend authoritative for authenticated identity, field permissions, uniqueness, validation, persistence, and the final returned profile state.
- Uses a dedicated backend-ready Edit Profile state/mutation boundary rather than mutating MOB-14 presentation state directly.
- Prevents duplicate save submission while an update is in progress.
- Supports field validation, retryable failures, authentication-required handling, permission restrictions, and inconsistent-response protection.
- Returns safely to MOB-14 Profile after a successful authoritative update.
- Does not introduce profile-photo upload.
- Does not reintroduce Favorites or Support Center.
- Does not introduce social-profile fields, government identity, or unsupported account metadata.
- Current profile-edit data and mutations remain synthetic / simulated until NestJS integration.

API contract note:

- The exact transport-level Edit Profile mutation contract is governed by `05_API_CONTRACTS.md`.
- This Screen Tracker does not create a second or conflicting endpoint definition.

MOB-15 automated verification:

- Focused tests: 19 / 19 passed.
- Complete Flutter regression at the MOB-15 checkpoint: 377 / 377 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## MOB-16 - Manage Mock Payment Card

Status:

- Design: Approved after product review.
- UI: Implemented.
- Mock provider / mutation boundary: Implemented.
- API integration: Pending.
- Automated tests: Passed.
- Route: `/wallet/card`.
- Source-control checkpoint: `d18f396 feat(wallet): implement MOB-16 mock payment card`.

Approved and implemented behavior:

- Supports zero or one active mock payment-card profile per authenticated training account.
- Supports Create, View, and Remove.
- Editing an existing mock card is not part of the approved first-version behavior.
- Cardholder identity remains tied to the authenticated Profile context.
- No real PAN is stored or requested.
- No CVV/CVC or PIN is stored or requested.
- No IBAN, bank account, bank credentials, payment gateway, top-up, transfer, settlement, or real payment-processing behavior is introduced.
- Creating or removing the mock card does not mutate the Unified Wallet balance.
- Removing the mock card does not erase historical transactions, payments, Jam3ete records, or Rental records.
- Backend authority controls existing-card state, create conflicts, removal eligibility, and final persistence.
- Authentication / authorization failures do not expose protected card data.
- Conflict handling uses authoritative state rather than client guessing.
- Navigation remains source-aware between Wallet / Profile and MOB-16.
- All mock-card data remains synthetic training data.

Backend-ready boundaries:

- `GET /api/users/me/mock-payment-card`
- `POST /api/users/me/mock-payment-card`
- `DELETE /api/users/me/mock-payment-card`

MOB-16 automated verification:

- Focused tests: 33 / 33 passed.
- Complete Flutter regression at the MOB-16 checkpoint: 398 / 398 passed.
- Flutter static analysis: No issues found.
- `git diff --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

## MOB-17 - Settings

Status:

- Design: Approved after product review.
- UI: Implemented.
- Mock provider / mutation boundary: Implemented.
- API integration: Pending.
- Automated tests: Passed.
- Route: `/profile/settings`.
- Source-control state: implementation, tests, and documentation synchronized in the current focused checkpoint.

Approved and implemented behavior:

- Replaces the former Settings placeholder with the real `SettingsScreen`.
- Provides the approved In-app Notifications preference.
- Backend-ready permission state controls whether the preference can be changed.
- Permission-disabled preference remains visible but disabled with explanatory feedback.
- Uses optimistic preference update only as presentation behavior.
- A successful mutation adopts the authoritative returned value.
- A failed mutation restores the previous authoritative value.
- Duplicate / in-flight preference updates are prevented.
- Displays Language as `English`.
- Does not add an Arabic toggle or multi-language switching in the first version.
- Does not add unapproved Email Alerts or Push Notifications settings.
- Terms and Conditions reuses MOB-06 in read-only Settings context.
- Terms navigation preserves `source=settings` and `section=terms`.
- Profile and Settings reuse the shared `DarraLogoutButton`.
- Logout requires confirmation.
- Cancel keeps the user on Settings.
- Confirmed logout returns to `/login`.
- Current training logout does not claim JWT/access-token/refresh-token cleanup.
- Real token/session invalidation belongs to the centralized future Auth/session layer.
- Supports loading, authentication-required protected state, retryable load failure, explicit Try Again, update failure rollback, permission-disabled state, and inconsistent-response protection.
- English-only UI.
- Training-only data.

Backend-ready boundaries:

- `GET /api/users/me/settings`
- `PATCH /api/users/me/settings`

MOB-17 automated verification:

- Targeted Settings provider + Settings screen + Profile router tests: 18 / 18 passed.
- Complete Flutter regression after MOB-17: 415 / 415 passed.
- Flutter static analysis: No issues found (`4.9s`).
- `git diff --cached --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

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

> Historical checkpoint: the implementation counts in this subsection reflect the project state at the Rentals-completion milestone. Current approved totals and progress are maintained in Sections 1, 6, 8, and 10.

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

## Previous Next-Screen Checkpoint — Before MOB-04 / MOB-05

At this preserved historical checkpoint, MOB-04 Forgot Password was the next active shared/account mobile implementation screen.

The Profile / Account sequence through MOB-17 is now implementation-complete:

- MOB-14 Profile: Implemented and API Pending.
- MOB-15 Edit Profile: Implemented, verified, and committed as `e988525`.
- MOB-16 Manage Mock Payment Card: Implemented, verified, and committed as `d18f396`.
- MOB-17 Settings: Implemented and fully verified locally; documentation synchronized in the current focused checkpoint.

Only the following approved mobile screens remain:

1. MOB-04 Forgot Password.
2. MOB-05 Reset Password.

MOB-04 and MOB-05 must preserve:

- Existing Login and authentication navigation.
- English-only UI.
- Training-only recovery behavior until the real backend exists.
- Privacy-safe account lookup behavior.
- No claim that a real SMS or email was sent.
- No real OTP, government identity, or external verification workflow unless separately approved.
- Backend-authoritative recovery context, validation, password persistence, and session rules.
- Compatibility with the approved Auth API contract in `05_API_CONTRACTS.md`.

Current implementation totals:

- Jam3ete: 13 / 13 (100%).
- Rentals: 9 / 9 (100%).
- Shared / Account: 14 / 16 (87.5%).
- Mobile: 36 / 38 (94.7%).
- Core: 36 / 45 (80.0%).
- Current full Flutter regression: 415 / 415 passed.
- Flutter analysis: No issues found.
- Real NestJS / Dio integration: Pending.
- Final release APK / physical Android runtime verification: Pending.

Real backend integration remains a separate pending phase.

## Current Mobile Completion Checkpoint

No approved Flutter mobile implementation screen remains.

### MOB-04 Forgot Password

- Design: Approved after behavioral/privacy review.
- UI: Implemented.
- Mock Data: Mock Provider.
- API: Pending.
- Tested: Yes.
- Tracker Status: API Pending.
- Route: `/forgot-password`.
- Commit: `d023211 feat(auth): implement MOB-04 forgot password`.
- Full regression checkpoint after MOB-04: 427 / 427 passed.

### MOB-05 Reset Password

- Design: Approved after behavioral/security-claim review.
- UI: Implemented.
- Mock Data: Mock Provider.
- API: Pending.
- Tested: Yes.
- Tracker Status: API Pending.
- Route: `/reset-password`.
- Commit: `284149d feat(auth): implement MOB-05 reset password`.
- MOB-04 + MOB-05 targeted recovery suite: 27 / 27 passed.
- Final complete Flutter regression: 442 / 442 passed.

### Final Totals

- Jam3ete: 13 / 13 (100%).
- Rentals: 9 / 9 (100%).
- Shared / Account: 16 / 16 (100%).
- Mobile: 38 / 38 (100%).
- Administration: 0 / 7 in the current Flutter mobile implementation phase.
- Core: 38 / 45 (84.4%).
- Flutter analysis: No issues found.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.

Recovery remains training-only until the real Authentication backend is implemented. No real SMS, email, OTP, government-identity recovery, password persistence, or session/token invalidation is claimed by the current Flutter mock flow.
---

## Rental Categories Update (December 2026)

Rental categories (Residential, Commercial, Vehicles, Machinery & equipment) and DAY / WEEK / MONTH pricing were added to the existing Rentals screens without changing their layout or navigation. Local only; not yet deployed.

| Screen | Change |
|---|---|
| RNT-01 Rentals Home | Add Contract opens a "What are you renting?" bottom sheet; category chip on contract cards; category filter chips when the user has more than one category. |
| RNT-02 Create / Edit Contract Profile | Category row with Change (create only; locked after the first revision); security deposit; section titles, location label and detail fields follow the category; pricing-unit selector; Rental terms section for vehicles and machinery. |
| RNT-03 Review Contract | Category chip and fields; unit-aware schedule labels; security deposit. |
| RNT-04 Contract Saved and Share | Category chip in the summary. |
| RNT-05 Tenant Verification Request | Category chip and asset name. |
| RNT-06 Tenant Contract Review | Category fields; vehicle approval requires the driving-license confirmation checkbox (not needed to return with notes). |
| RNT-07 Contract Details | Category chip; category-specific metric boxes; pricing unit, unit price, billing and deposit; unit-aware schedule and payment labels. |
| RNT-08 / RNT-09 Termination | No change. |
| OPT-ADM-01 Rental Contracts Management | Category filter and Category column; price shown with its pricing unit. |
| OPT-ADM-02 Rental Contract Details | Category, subtype, pricing unit, unit price, billing, deposit and labeled category attributes. |
