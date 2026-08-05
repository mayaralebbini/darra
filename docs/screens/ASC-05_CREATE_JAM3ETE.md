# ASC-05 — Create Jam3ete

## 1. Screen Information

| Item | Value |
|---|---|
| Screen ID | ASC-05 |
| Screen Name | Create Jam3ete |
| User-Facing Module | Jam3ete |
| Internal Module | Associations |
| Platform | Flutter Mobile Application |
| Main Route | `/associations/create` |
| Review Route | `/associations/create/review` |
| Primary User | Jam3ete Owner |
| Authentication | Required |
| Implementation Status | Implemented |
| Backend Status | Local draft only — API pending |

---

## 2. Purpose

The Create Jam3ete screen allows an authenticated user to configure a new Jam3ete before reviewing and confirming its creation.

The screen collects:

- Basic Jam3ete information.
- Visibility type.
- Financial configuration.
- Share and cycle configuration.
- Planned start date.
- Owner receiving turn.
- Description.
- Membership conditions.

ASC-05 does not create the Jam3ete directly.

The entered data is stored temporarily in a Riverpod creation draft and then passed to ASC-06 Review Jam3ete.

---

## 3. Official Workflow

```text
ASC-01 — Jam3ete Home
        ↓ Create Jam3ete
ASC-05 — Create Jam3ete
        ↓ Review Jam3ete
ASC-06 — Review Jam3ete
        ↓ Confirm Creation
ASC-07 — Jam3ete Created and Share
        ↓
ASC-08 — Jam3ete Management
```

---

## 4. Entry Points

The user can open ASC-05 from:

- ASC-01 Jam3ete Home.
- The Create Jam3ete quick action.
- Internal navigation to `/associations/create`.

---

## 5. Main Screen Sections

The screen contains the following sections:

1. Introductory hero.
2. Basic Information.
3. Financial Configuration.
4. Schedule Configuration.
5. Description and Conditions.
6. Training-mode notice.
7. Review Jam3ete action.

---

## 6. Design Decisions

The original design was used as a visual reference, but the following product and technical decisions were applied:

- `Jam3ete` is used as the user-facing term.
- `Association` remains valid for internal code, database, and API naming.
- The shared `DarraAppShell` is used.
- Duplicate designer headers are not implemented.
- Duplicate bottom navigation is not implemented inside the screen.
- The form is divided into clear business sections.
- Description and Conditions are stored as separate fields.
- Preferred Receiving Turn was renamed to Owner Receiving Turn.
- The owner must select a specific receiving turn.
- The `Any Turn` option is not supported.
- Monthly Cycles is calculated from Total Shares.
- Monthly Contribution per Share is calculated automatically.
- Review Jam3ete does not create the database record.
- Final creation must occur from ASC-06.
- Entered data is preserved when returning from ASC-06.
- Unsaved data is protected with a discard-confirmation dialog.

---

## 7. Form Fields

### 7.1 Jam3ete Name

| Property | Value |
|---|---|
| Required | Yes |
| Minimum Length | 3 characters |
| Maximum Length | 60 characters |
| Input Type | Text |
| Capitalization | Words |

Purpose:

Identifies the Jam3ete in listings, details, requests, invitations, and management screens.

Example:

```text
Future Builders
```

Validation messages:

```text
Enter a Jam3ete name.
```

```text
The Jam3ete name must contain at least 3 characters.
```

```text
The Jam3ete name must not exceed 60 characters.
```

---

### 7.2 Jam3ete Type

Available values:

```text
Public
Private
```

#### Public

Description:

```text
Appears in the Public Jam3ete directory. Joining still requires your approval.
```

Rules:

- Appears in ASC-02 Public Jam3ete.
- Users can discover and review it.
- Joining still requires owner approval.
- Public visibility does not create automatic membership.

#### Private

Description:

```text
Hidden from the public directory. Members access it using a private code or invitation.
```

Rules:

- Does not appear in ASC-02.
- Can be accessed using a valid private code.
- Can be accessed through an invitation.
- Joining still requires the approved workflow.

Default value:

```text
Public
```

---

### 7.3 Monthly Receiving Amount

| Property | Value |
|---|---|
| Required | Yes |
| Currency | JOD |
| Minimum | Greater than zero |
| Current Maximum | 1,000,000 JOD |
| Decimal Places | Up to 2 |
| Default Value | Empty |

Purpose:

Represents the full amount received by one scheduled share during each monthly cycle.

Validation messages:

```text
Enter the monthly receiving amount.
```

```text
The monthly receiving amount must be greater than zero.
```

```text
The monthly receiving amount is too large.
```

The current amount is training data only.

---

### 7.4 Total Shares

| Property | Value |
|---|---|
| Required | Yes |
| Minimum | 2 |
| Maximum | 50 |
| Default | 10 |
| Control | Increment and decrement buttons |

Rules:

- Each share represents one receiving turn.
- A user may later hold more than one share if permitted by the workflow.
- Available capacity is calculated by the backend after creation.
- The owner occupies the selected owner receiving turn.

Validation message:

```text
Total shares must be between 2 and 50.
```

---

### 7.5 Monthly Cycles

| Property | Value |
|---|---|
| Editable | No |
| Calculation | Equal to Total Shares |

Business formula:

```text
Monthly Cycles = Total Shares
```

Example:

```text
10 shares = 10 monthly cycles
```

Reason:

Each share corresponds to one receiving turn during the full Jam3ete schedule.

---

### 7.6 Monthly Contribution per Share

| Property | Value |
|---|---|
| Editable | No |
| Calculation | Automatic |
| Currency | JOD |

Formula:

```text
Monthly Contribution per Share
= Monthly Receiving Amount ÷ Total Shares
```

Example:

```text
500 JOD ÷ 10 shares = 50 JOD
```

This calculation is a client-side preview only.

The NestJS backend must recalculate and validate the amount during final creation.

---

### 7.7 Start Date

| Property | Value |
|---|---|
| Required | Yes |
| Input Type | Date Picker |
| Minimum Date | Tomorrow |
| Maximum Date | Five-year selection window |

Rules:

- The date must be in the future.
- The date can be cleared and selected again.
- Creation does not immediately activate the Jam3ete.
- The Jam3ete must satisfy all readiness conditions before activation.
- Reaching the planned date does not automatically activate an incomplete group.

Validation messages:

```text
Select a start date.
```

```text
The start date must be in the future.
```

---

### 7.8 Owner Receiving Turn

| Property | Value |
|---|---|
| Required | Yes |
| Minimum | Turn 1 |
| Maximum | Equal to Total Shares |
| Default | Turn 1 |
| Control | Dynamic dropdown |

Example options for 10 shares:

```text
Turn 1
Turn 2
Turn 3
...
Turn 10
```

Rules:

- This field selects the owner’s receiving turn only.
- Applicants do not select their own receiving turns.
- Other receiving turns are assigned later by the owner.
- Reducing Total Shares automatically adjusts an invalid owner turn.
- The owner turn must remain within the current share capacity.

Validation message:

```text
Select an available owner receiving turn.
```

---

### 7.9 Description

| Property | Value |
|---|---|
| Required | Yes |
| Minimum Length | 10 characters |
| Maximum Length | 300 characters |
| Input Type | Multiline text |

Purpose:

Explains the purpose, goal, or general idea of the Jam3ete.

Example:

```text
A private savings group for future education and family goals.
```

Validation messages:

```text
Enter a short Jam3ete description.
```

```text
The description must contain at least 10 characters.
```

```text
The description must not exceed 300 characters.
```

---

### 7.10 Conditions

| Property | Value |
|---|---|
| Required | Yes |
| Minimum Length | 10 characters |
| Maximum Length | 500 characters |
| Input Type | Multiline text |

Purpose:

Defines the membership, commitment, schedule, and group rules.

Example:

```text
Members must follow the agreed monthly schedule and owner instructions.
```

Validation messages:

```text
Enter the Jam3ete conditions.
```

```text
The conditions must contain at least 10 characters.
```

```text
The conditions must not exceed 500 characters.
```

---

## 8. Initial State

When ASC-05 opens for the first time:

```text
Jam3ete Name: Empty
Type: Public
Monthly Receiving Amount: Empty
Total Shares: 10
Monthly Cycles: 10
Start Date: Empty
Owner Receiving Turn: Turn 1
Description: Empty
Conditions: Empty
```

The contribution card displays:

```text
Enter an amount to calculate
```

---

## 9. Editing State

While the user edits the form:

- Riverpod updates the creation draft immediately.
- Financial calculations update automatically.
- Monthly Cycles updates with Total Shares.
- Owner Receiving Turn remains within the available range.
- Validation can run after user interaction.
- Returning from ASC-06 restores the current values.

---

## 10. Validation State

When Review Jam3ete is pressed:

- All form fields are validated.
- The draft is validated as a complete business object.
- Invalid fields display individual messages.
- A general SnackBar is displayed.

General message:

```text
Review the highlighted fields before continuing.
```

The user remains on ASC-05 until all required information is valid.

---

## 11. Review-Ready State

The draft is review-ready when:

- The name is valid.
- The receiving amount is valid.
- Total Shares is within the allowed range.
- The start date is in the future.
- Owner Receiving Turn is valid.
- Description is valid.
- Conditions are valid.

After successful validation:

```text
ASC-05
→ /associations/create/review
→ ASC-06
```

No backend creation request is sent from ASC-05.

---

## 12. Draft Preservation

The draft is managed through:

```text
jam3eteCreationDraftProvider
```

The provider stores:

- Name.
- Type.
- Monthly receiving amount.
- Total shares.
- Start date.
- Owner receiving turn.
- Description.
- Conditions.

The current implementation preserves the draft during the active Flutter application session.

It does not yet persist the draft across:

- Application termination.
- Sign-out.
- Device restart.
- User changes.

Persistent draft storage can be considered later only if approved.

---

## 13. Back and Discard Behavior

When the user attempts to leave after entering information, the screen displays:

```text
Discard creation draft?
```

Message:

```text
Your entered Jam3ete information will be lost.
```

Available actions:

```text
Keep Editing
Discard Draft
```

### Keep Editing

- Closes the dialog.
- Preserves all entered information.
- Keeps the user on ASC-05.

### Discard Draft

- Resets the Riverpod draft.
- Removes all entered information.
- Returns to the previous screen.

If no user input exists, the user can return without confirmation.

---

## 14. Training Mode

The screen displays:

```text
Training mode: all financial activity and future deductions are simulated.
```

Rules:

- No real money is collected.
- No real financial account is connected.
- No real card information is requested.
- No CVV, CVC, or PIN is stored.
- All displayed calculations are training simulations.

---

## 15. Navigation

### Enter Screen

```text
ASC-01 Jam3ete Home
→ /associations/create
→ ASC-05 Create Jam3ete
```

### Continue to Review

```text
ASC-05 Create Jam3ete
→ /associations/create/review
→ ASC-06 Review Jam3ete
```

### Return from Review

```text
ASC-06 Review Jam3ete
→ Back
→ ASC-05 with preserved draft
```

### Cancel Creation

```text
ASC-05
→ Discard confirmation
→ Reset draft
→ Previous Jam3ete screen
```

---

## 16. Current Flutter Architecture

```text
CreateJam3eteScreen
        ↓
jam3eteCreationDraftProvider
        ↓
Jam3eteCreationDraft
        ↓
Local Validation and Calculation
        ↓
ASC-06 Review Jam3ete
```

Implemented architecture:

```text
Presentation Screen
        ↓
Riverpod Notifier
        ↓
Domain Draft Model
```

Future architecture:

```text
ASC-06 Confirm Creation
        ↓
Association Repository
        ↓
Dio HTTP Client
        ↓
NestJS REST API
        ↓
Prisma ORM
        ↓
PostgreSQL
```

---

## 17. Future Create API

Expected creation operation:

```http
POST /api/associations
```

Suggested request body:

```json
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
```

The request must be sent only from ASC-06 after explicit confirmation.

Suggested successful response:

```json
{
  "success": true,
  "code": "ASSOCIATION_CREATED",
  "message": "The Jam3ete was created successfully.",
  "data": {
    "associationId": "association-generated-id",
    "status": "OPEN_FOR_JOINING",
    "visibility": "PRIVATE",
    "totalShares": 10,
    "filledShares": 1,
    "availableShares": 9
  }
}
```

For a private Jam3ete, the response may also prepare access-code or invitation information for ASC-07.

---

## 18. Backend Responsibilities

The NestJS backend remains authoritative for:

- Name validation and duplication rules.
- Supported visibility values.
- Financial limits.
- Monetary precision.
- Monthly contribution calculation.
- Total-share limits.
- Start-date validation.
- Owner receiving-turn validation.
- Owner membership creation.
- Initial filled-share calculation.
- Jam3ete lifecycle status.
- Public-directory eligibility.
- Private-code generation.
- Database transaction integrity.
- Audit records.
- Notifications.
- Duplicate submission prevention.

Flutter calculations and validation improve user experience but must not replace backend validation.

---

## 19. Suggested Backend Transaction

Final creation should occur in one database transaction:

```text
1. Validate authenticated user
2. Validate creation request
3. Create Association record
4. Create owner membership
5. Reserve owner share and receiving turn
6. Create schedule structure
7. Generate private access data when required
8. Create audit record
9. Commit transaction
```

If any step fails, the full transaction must be rolled back.

---

## 20. Implemented Files

### New Files

- `mobile_app/lib/features/associations/domain/models/jam3ete_creation_models.dart`
- `mobile_app/lib/features/associations/presentation/providers/jam3ete_creation_draft_provider.dart`
- `mobile_app/lib/features/associations/presentation/screens/create_jam3ete_screen.dart`
- `mobile_app/lib/features/associations/presentation/widgets/jam3ete_type_selector.dart`
- `mobile_app/lib/features/associations/presentation/widgets/share_count_selector.dart`
- `mobile_app/lib/features/associations/presentation/widgets/contribution_summary_card.dart`
- `mobile_app/test/create_jam3ete_screen_test.dart`

### Modified Files

- `mobile_app/lib/core/router/app_router.dart`

---

## 21. Reusable Components

### Jam3eteTypeSelector

Responsibilities:

- Public and Private selection.
- Selected-state styling.
- Dynamic type description.
- Accessibility semantics.

### ShareCountSelector

Responsibilities:

- Increment Total Shares.
- Decrement Total Shares.
- Enforce minimum and maximum.
- Display Monthly Cycles.
- Explain the share-to-cycle relationship.

### ContributionSummaryCard

Responsibilities:

- Display Monthly Contribution per Share.
- Display the financial calculation.
- Display Monthly Receiving Amount.
- Display shares and cycles.
- Show the backend-validation notice.

---

## 22. Automated Tests

ASC-05 includes five widget tests:

1. Displays approved initial values.
2. Updates contribution when amount or shares change.
3. Switches between Public and Private types.
4. Blocks review for an incomplete draft.
5. Preserves a valid draft and opens ASC-06.

Verification result:

```text
ASC-05 tests: 5 passed
Full Flutter suite: 29 passed
flutter analyze: No issues found
```

---

## 23. Acceptance Criteria

ASC-05 is accepted when:

- The user can open `/associations/create`.
- The screen uses the shared DARRA shell.
- All approved fields are displayed.
- Jam3ete terminology is used consistently.
- Public and Private descriptions are correct.
- Total Shares remains between 2 and 50.
- Monthly Cycles always equals Total Shares.
- Contribution updates when amount or shares change.
- The start date must be in the future.
- Owner Receiving Turn remains within the share range.
- Description and Conditions are separate.
- Required fields display appropriate validation messages.
- Review is blocked for invalid data.
- A valid draft opens `/associations/create/review`.
- Review does not create a Jam3ete.
- The draft is preserved when returning from ASC-06.
- Leaving an edited draft requires confirmation.
- Discard Draft resets the draft.
- Training-mode information is displayed.
- All ASC-05 tests pass.
- The complete Flutter test suite passes.
- Flutter Analyze reports no issues.

---

## 24. Final Status

```text
ASC-05 — Create Jam3ete
Implementation: Completed
Form Validation: Completed
Draft Provider: Completed
Financial Calculation: Completed
Share and Cycle Logic: Completed
Owner Turn Logic: Completed
Discard Protection: Completed
Router Integration: Completed
ASC-06 Review Route: Placeholder Ready
ASC-05 Widget Tests: 5/5 Passed
Full Test Suite: 29/29 Passed
Flutter Analyze: Passed
Backend API: Pending
Documentation: Completed
```