# ASC-06 — Review Jam3ete

## 1. Screen Information

| Field | Value |
|---|---|
| Screen ID | ASC-06 |
| Screen Name | Review Jam3ete |
| Module | Jam3ete |
| Platform | Mobile Application |
| Route | `/associations/create/review` |
| Previous Screen | ASC-05 — Create Jam3ete |
| Next Screen | ASC-07 — Jam3ete Created & Share |
| User Role | USER |
| Implementation Status | Completed |
| Backend Integration | Pending |
| Current Data Source | Riverpod Draft Provider and Mock Creation Executor |

---

## 2. Purpose

The Review Jam3ete screen allows the owner to review all information entered in ASC-05 before creating the Jam3ete.

This screen is for review only.

The user cannot edit fields directly inside this screen. Selecting **Edit** returns the user to ASC-05 while preserving all entered information.

The Jam3ete is created only after the user selects **Confirm & Create** and the creation request succeeds.

---

## 3. Navigation Flow

    ASC-05 — Create Jam3ete
              ↓
    ASC-06 — Review Jam3ete
              ↓ Confirm & Create
    POST /api/associations
              ↓ Success
    ASC-07 — Jam3ete Created & Share

### Back or Edit

Destination:

`/associations/create`

Behavior:

- Returns the user to ASC-05.
- Preserves the complete creation draft.
- Clears any previous creation error.
- Allows the user to update the information and return to review.

### Confirm & Create

Behavior:

- Validates the creation draft again.
- Starts the Jam3ete creation request.
- Prevents duplicate submissions.
- Navigates to `/associations/create/success` after successful creation.
- Passes the created Jam3ete result to ASC-07.

---

## 4. Displayed Information

The screen displays the following information from `jam3eteCreationDraftProvider`:

1. Jam3ete Name
2. Visibility Type
3. Monthly Receiving Amount
4. Monthly Contribution per Share
5. Total Shares
6. Monthly Cycles
7. Start Date
8. Owner Receiving Turn
9. Description
10. Conditions

---

## 5. Header Section

The header displays:

- `READY FOR REVIEW`
- Jam3ete name
- Visibility badge
- Visibility explanation
- A notice that the Jam3ete has not been created yet

Displayed notice:

> Review all information carefully. Nothing has been created yet.

### Public Jam3ete

Badge:

`PUBLIC`

Description:

> Visible in the Public Jam3ete directory.

### Private Jam3ete

Badge:

`PRIVATE`

Description:

> Accessible using a private code or invitation.

---

## 6. Monthly Contribution Calculation

The monthly contribution per share is calculated as:

    Monthly Contribution per Share
    =
    Monthly Receiving Amount ÷ Total Shares

Example:

    500 JOD ÷ 10 shares = 50 JOD

The mobile application displays the calculation for review purposes.

The backend remains responsible for validating all financial calculations before creating the Jam3ete.

---

## 7. Jam3ete Details

The details section displays:

| Field | Example |
|---|---|
| Receiving Amount | 500 JOD |
| Total Shares | 10 shares |
| Monthly Cycles | 10 months |
| Start Date | September 5, 2026 |
| Owner Receiving Turn | Turn 3 |

### Monthly Cycles

The number of monthly cycles is equal to the number of shares.

Example:

    10 shares = 10 monthly cycles

### Owner Receiving Turn

The owner must have a specific receiving turn.

Examples:

- Turn 1
- Turn 2
- Turn 3

The screen does not use labels such as:

- Any Turn
- Early
- Late
- Month 1

---

## 8. Description and Conditions

Description and Conditions are displayed as separate sections.

### Description

Displays the general purpose and information about the Jam3ete.

Example:

> A private savings group for future goals.

### Conditions

Displays the rules agreed upon by the owner.

Example:

> Members must follow the agreed monthly schedule.

When either value is empty, the screen displays:

`Not provided`

---

## 9. Training Mode Notice

The screen displays the following notice:

> Training mode — all financial activity is simulated. The backend will validate every value before final creation.

The application does not process:

- Real payments
- Real banking information
- Real card information
- Financial transfers
- Real financial accounts

---

## 10. Main Actions

### Edit

Button key:

`edit_jam3ete_draft_button`

Behavior:

- Returns to ASC-05.
- Preserves the complete draft.
- Clears the current creation error.
- Is disabled while creation is in progress.

### Confirm & Create

Button key:

`confirm_create_jam3ete_button`

Behavior:

1. Validates the draft.
2. Prevents duplicate submission.
3. Changes the submission state to Creating.
4. Disables Edit and Confirm actions.
5. Displays `Creating Jam3ete...`.
6. Executes the creation provider.
7. Navigates to ASC-07 after success.
8. Displays an error card after failure.

---

## 11. Submission States

### Idle

- The review information is displayed.
- Edit is enabled.
- Confirm & Create is enabled.

### Creating

- A progress indicator is displayed.
- The button text changes to `Creating Jam3ete...`.
- Edit is disabled.
- Confirm & Create is disabled.
- Repeated submissions are blocked.
- Normal back navigation is blocked until the request finishes.

### Success

- The returned `Jam3eteCreationResult` is saved in the provider state.
- The user is redirected to `/associations/create/success`.
- No success overlay is displayed inside ASC-06.

### Failure

- The complete draft remains saved.
- An error card is displayed.
- The user can return to edit the draft.
- Retry is displayed only for retryable errors.

---

## 12. Draft States

### Valid Draft

When the draft is valid:

- The full review screen is displayed.
- Edit and Confirm & Create are available.

### Missing Draft

Title:

`Creation Draft Not Found`

Message:

> Return to Create Jam3ete and complete the creation form before opening the review screen.

Action:

`Start Creation`

Destination:

`/associations/create`

### Invalid Draft

Title:

`Draft Needs Attention`

Message:

> Some creation information is missing or no longer valid. Return to the form and review the required fields.

Action:

`Edit Draft`

Destination:

`/associations/create`

---

## 13. Creation Errors

### Invalid Draft

Title:

`Draft Needs Attention`

Behavior:

- Retry is not available.
- Edit Draft is available.

### Conflict

Title:

`Creation Could Not Be Completed`

Behavior:

- Retry is not available.
- Edit Draft is available.

### Network Error

Title:

`Connection Problem`

Behavior:

- Edit Draft is available.
- Try Again is available.
- The draft remains saved.

### Server Error

Title:

`Unable to Create Jam3ete`

Behavior:

- Edit Draft is available.
- Try Again is available.
- The draft remains saved.

### Unexpected Error

Title:

`Unable to Create Jam3ete`

Behavior:

- Edit Draft is available.
- Try Again is available.
- The draft remains saved.

---

## 14. Creation Error Card

File:

`jam3ete_creation_error_card.dart`

Responsibilities:

- Displays the error title.
- Displays the error message.
- Displays Edit Draft.
- Displays Try Again for retryable errors only.

Widget key:

`jam3ete_creation_error_card`

Retry button key:

`retry_jam3ete_creation_button`

Edit button key:

`edit_creation_draft_after_error_button`

---

## 15. Creation Provider

Provider:

`jam3eteCreationProvider`

Notifier:

`Jam3eteCreationNotifier`

State:

`Jam3eteCreationSubmissionState`

Supported statuses:

- `idle`
- `creating`
- `success`
- `failure`

Responsibilities:

- Validates the draft.
- Prevents duplicate requests.
- Executes the creation operation.
- Stores the success result.
- Stores creation failures.
- Allows resetting the creation state.
- Allows clearing failure state before editing.

---

## 16. Creation Executor

Provider:

`jam3eteCreationExecutorProvider`

Current implementation:

`Mock Creation Executor`

Current flow:

    ReviewJam3eteScreen
            ↓
    Jam3eteCreationNotifier
            ↓
    Mock Creation Executor

Future backend flow:

    ReviewJam3eteScreen
            ↓
    Jam3eteCreationNotifier
            ↓
    Association Repository
            ↓
    Dio
            ↓
    NestJS REST API
            ↓
    Prisma
            ↓
    PostgreSQL

The executor abstraction allows the mock implementation to be replaced later without changing the Review screen.

---

## 17. Creation Result

The successful creation result contains:

- Association ID
- Jam3ete Name
- Visibility Type
- Lifecycle Status
- Monthly Receiving Amount
- Monthly Contribution per Share
- Total Shares
- Monthly Cycles
- Filled Shares
- Available Shares
- Owner Receiving Turn
- Start Date
- Creation Date
- Private access availability for private Jam3ete

### Initial Filled Shares

The mock result uses:

`filledShares = 1`

This represents the owner's share.

Available shares are calculated as:

    Available Shares = Total Shares - Filled Shares

Example:

    Total Shares = 10
    Filled Shares = 1
    Available Shares = 9

---

## 18. Private Access Result

For a private Jam3ete, the creation result may indicate that the following features are available:

- Private join code
- Invitations

The actual join code will be generated and returned by the backend in the final implementation.

Public Jam3ete does not require private access information.

---

## 19. Planned Backend API

### Endpoint

`POST /api/associations`

### Request Body

Example:

    {
      "name": "Future Builders",
      "visibility": "PRIVATE",
      "monthlyReceivingAmount": 500,
      "totalShares": 10,
      "startDate": "2026-09-05",
      "ownerReceivingTurn": 3,
      "description": "A private savings group for future goals.",
      "conditions": "Members must follow the agreed monthly schedule."
    }

### Values Sent by Flutter

Flutter sends:

- Name
- Visibility
- Monthly Receiving Amount
- Total Shares
- Start Date
- Owner Receiving Turn
- Description
- Conditions

### Values Controlled by the Backend

The backend calculates or assigns:

- Association ID
- Owner ID
- Lifecycle Status
- Monthly Cycles
- Monthly Contribution per Share
- Filled Shares
- Available Shares
- Created Date
- Private Join Code
- Invitation availability

---

## 20. Duplicate Submission Protection

The mobile application protects against duplicate submissions by:

- Disabling Confirm & Create while submitting.
- Disabling Edit while submitting.
- Ignoring another provider request while the current request is running.
- Blocking normal back navigation during submission.

The future backend must also provide duplicate-request protection using an idempotency key or an equivalent server-side mechanism.

---

## 21. Components

### Jam3ete Review Header

File:

`jam3ete_review_header.dart`

Responsibilities:

- Displays Ready for Review.
- Displays the Jam3ete name.
- Displays Public or Private.
- Displays the visibility explanation.
- Displays the not-created-yet notice.

### Jam3ete Review Details

File:

`jam3ete_review_details.dart`

Responsibilities:

- Displays the contribution calculation.
- Displays receiving amount.
- Displays total shares.
- Displays monthly cycles.
- Displays start date.
- Displays owner receiving turn.
- Displays description.
- Displays conditions.
- Displays the training-mode notice.

### Jam3ete Creation Error Card

File:

`jam3ete_creation_error_card.dart`

Responsibilities:

- Displays creation errors.
- Provides Edit Draft.
- Provides Try Again for retryable errors.

---

## 22. Implementation Files

### Domain Models

`lib/features/associations/domain/models/jam3ete_creation_result_models.dart`

### Providers

`lib/features/associations/presentation/providers/jam3ete_creation_provider.dart`

### Screen

`lib/features/associations/presentation/screens/review_jam3ete_screen.dart`

### Widgets

`lib/features/associations/presentation/widgets/jam3ete_review_header.dart`

`lib/features/associations/presentation/widgets/jam3ete_review_details.dart`

`lib/features/associations/presentation/widgets/jam3ete_creation_error_card.dart`

### Tests

`test/review_jam3ete_screen_test.dart`

### Router

`lib/core/router/app_router.dart`

---

## 23. Routes

Review route:

`/associations/create/review`

Success route:

`/associations/create/success`

The success route currently displays an ASC-07 placeholder until the Jam3ete Created & Share screen is implemented.

---

## 24. Tests

ASC-06 includes six widget tests.

### Test 1

Displays the complete approved creation draft.

Verifies:

- Screen exists.
- Ready for Review is displayed.
- Jam3ete name is displayed.
- Private visibility is displayed.
- Monthly contribution is correct.
- Receiving amount is correct.
- Total shares are correct.
- Owner receiving turn is correct.
- Description is displayed.
- Conditions are displayed.
- Confirm & Create is displayed.

### Test 2

Handles a missing creation draft.

Verifies:

- Creation Draft Not Found is displayed.
- Start Creation is displayed.
- Confirm & Create is hidden.
- Start Creation navigates to ASC-05.

### Test 3

Handles an incomplete creation draft.

Verifies:

- Draft Needs Attention is displayed.
- Edit Draft is displayed.
- Confirm & Create is hidden.
- The draft remains invalid.

### Test 4

Preserves the draft when selecting Edit.

Verifies:

- Navigation returns to ASC-05.
- Name is preserved.
- Visibility is preserved.
- Owner receiving turn is preserved.
- Monthly receiving amount is preserved.
- The draft remains valid.

### Test 5

Displays a retryable creation error.

Verifies:

- Connection Problem is displayed.
- The creation error card is displayed.
- Try Again is displayed.
- The main Confirm & Create button is hidden.
- The draft remains saved.

### Test 6

Displays loading and navigates after success.

Verifies:

- The executor is called once.
- Creating Jam3ete is displayed.
- Confirm & Create is disabled.
- ASC-07 is opened after success.
- The association ID is passed to ASC-07.
- The provider state becomes Success.

---

## 25. Verification Results

| Verification | Result |
|---|---|
| ASC-06 Widget Tests | 6/6 Passed |
| Complete Flutter Tests | 35/35 Passed |
| Flutter Analyze | No Issues Found |
| Router Integration | Completed |
| Backend API Integration | Pending |

---

## 26. Final Decisions

- The uploaded design is used as a visual reference and is not copied literally.
- The visible product term is `Jam3ete`.
- Internal code and API terminology may use `Association`.
- ASC-06 is a review-only screen.
- Fields cannot be edited directly inside ASC-06.
- Editing is performed through ASC-05.
- The complete draft is preserved when returning to ASC-05.
- The complete draft is preserved after creation errors.
- Successful creation navigates to ASC-07.
- No success overlay is displayed inside ASC-06.
- Smart Contract wording is not used.
- Owner Receiving Turn is displayed as a numbered turn.
- All financial activity is simulated.
- The backend remains authoritative for creation and financial calculations.