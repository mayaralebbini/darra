# ASC-04 — Join by Code

## 1. Screen Information

| Item | Value |
|---|---|
| Screen ID | ASC-04 |
| Screen Name | Join by Code |
| User-Facing Module | Jam3ete |
| Internal Module | Associations |
| Platform | Flutter Mobile Application |
| Route | `/associations/join-code` |
| Authentication | Required |
| Implementation Status | Implemented |
| Backend Status | Mock implementation — API pending |

---

## 2. Purpose

The Join by Code screen allows an authenticated user to validate a private Jam3ete code.

After successful validation, the user can review a limited preview of the matched private Jam3ete and then navigate to the full Jam3ete Details screen before submitting a join request.

This screen does not directly create membership or submit a join request.

---

## 3. Entry Points

The user can open this screen from:

- Jam3ete Home.
- The **Join by Code** quick action.
- Internal navigation to `/associations/join-code`.

---

## 4. Main User Flow

```text
ASC-01 — Jam3ete Home
        ↓
ASC-04 — Join by Code
        ↓ Validate Code
Private Jam3ete Preview
        ↓ View Jam3ete Details
ASC-03 — Jam3ete Details
        ↓
Select Shares and Request to Join
```

---

## 5. Main Components

The screen contains:

1. Introductory hero section.
2. Private Jam3ete code description.
3. Six-character code input.
4. Clear-code button.
5. Validate Code button.
6. Code rules notice.
7. Validation loading state.
8. Validation result message.
9. Verified Jam3ete preview card.
10. View Jam3ete Details button.

---

## 6. Design Decisions

The original design concept was retained, but the following project-level adjustments were applied:

- `Jam3ete` is used instead of `Associations` or `Jam'iya`.
- The screen uses the existing `DarraAppShell`.
- Duplicate designer header components were not implemented.
- Duplicate bottom navigation components were not implemented inside the screen.
- The existing application shell remains responsible for shared navigation.
- The preview is hidden before successful validation.
- A blurred or partially visible preview is not displayed before validation.
- Validation does not automatically create membership.
- Validation does not automatically submit a join request.
- The full private Jam3ete details are displayed through the existing ASC-03 screen.
- A separate duplicate private-details screen was not created.

---

## 7. Code Rules

The Join by Code field follows these rules:

- The code must contain exactly six characters.
- Only English letters and numbers are accepted.
- Lowercase letters are automatically converted to uppercase.
- Leading and trailing spaces are removed during normalization.
- Special characters are not accepted.
- The Validate Code button remains disabled until the code format is complete.
- Codes are intended to be single-use.
- Code validity, expiration, and usage will be controlled by the backend.
- Validating a code does not consume it.
- The code is consumed only after the backend successfully creates the related join request.

---

## 8. Screen States

### 8.1 Initial State

Displayed when the screen first opens.

Behavior:

- Code input is empty.
- Validate Code button is disabled.
- No validation feedback is displayed.
- No Jam3ete preview is displayed.

---

### 8.2 Typing State

Displayed while the user enters the code.

Behavior:

- Only letters and numbers are accepted.
- Letters are converted to uppercase.
- Input is limited to six characters.
- Previous validation results are cleared when the code changes.
- Validate Code becomes enabled only when the format is valid.

---

### 8.3 Incomplete Code State

Displayed when the entered code is incomplete or incorrectly formatted.

Message:

```text
Enter a valid 6-character Jam3ete code.
```

Behavior:

- The user remains on the same screen.
- The input receives focus.
- Validation is not sent to the provider or future API.

---

### 8.4 Validating State

Displayed after the user presses Validate Code.

Behavior:

- Keyboard is dismissed.
- Code input is temporarily disabled.
- Validate button displays a loading indicator.
- Previous validation results are cleared.
- Duplicate validation requests are prevented.

Button text:

```text
Validating Code...
```

---

### 8.5 Valid Code State

Displayed when the code matches an available private Jam3ete.

Behavior:

- Code Verified status is displayed.
- A limited private Jam3ete preview is displayed.
- The user can select View Jam3ete Details.
- The user is not yet a member.
- The code has not yet been consumed.

Success message:

```text
Code verified. Review the Jam3ete details before continuing.
```

---

### 8.6 Invalid Code State

Displayed when the format is correct but no matching code exists.

Title:

```text
Invalid Code
```

Message:

```text
This code is invalid. Check the code and try again.
```

Behavior:

- User remains on ASC-04.
- No preview is displayed.
- User can edit and validate another code.

---

### 8.7 Expired Code State

Displayed when the code previously existed but is no longer valid.

Title:

```text
Code Expired
```

Message:

```text
This code has expired. Ask the Jam3ete owner for a new code.
```

Behavior:

- No preview is displayed.
- User cannot continue with the expired code.

---

### 8.8 Already Used Code State

Displayed when the single-use code has already been consumed.

Title:

```text
Code Already Used
```

Message:

```text
This code has already been used and cannot be used again.
```

Behavior:

- No preview is displayed.
- User cannot continue with the used code.

---

### 8.9 API or Network Error State

Displayed when validation cannot be completed.

Title:

```text
Validation Unavailable
```

Message:

```text
Unable to validate the code right now. Please try again.
```

Available action:

```text
Try Again
```

Behavior:

- User remains on the same screen.
- The entered code is preserved.
- User can retry validation.

---

## 9. Verified Preview Information

After successful validation, the preview displays:

- Private Jam3ete label.
- Jam3ete name.
- Owner name.
- Monthly contribution per share.
- Filled shares.
- Total shares.
- Available shares.
- Expected start month.
- Code Verified status.
- Training notice.
- View Jam3ete Details button.

The preview does not expose all private Jam3ete information.

Complete information remains available through ASC-03.

---

## 10. Navigation

### 10.1 Back Navigation

The user can return to the previous Jam3ete screen using the application shell navigation.

### 10.2 Successful Code Validation

After successful validation, the user presses:

```text
View Jam3ete Details
```

The application navigates to:

```text
/associations/:associationId
```

Current mock route:

```text
/associations/private-code-association-001
```

Destination:

```text
ASC-03 — Jam3ete Details
```

### 10.3 Join Request Submission

ASC-04 does not submit the join request.

The user must:

1. Validate the code.
2. Open ASC-03.
3. Review the full Jam3ete details.
4. Select the required number of shares.
5. Submit the join request.
6. Wait for owner approval.

---

## 11. Current Mock Codes

| Code | Validation Result |
|---|---|
| `JAM123` | Valid private Jam3ete |
| `EXP123` | Expired code |
| `USED01` | Already-used code |
| `ERR500` | Simulated API error |
| Any other valid-format code | Invalid code |

These codes are temporary development and testing values only.

They will be removed or replaced after backend integration.

---

## 12. Mock Jam3ete Record

The valid code `JAM123` is currently connected to:

| Field | Value |
|---|---|
| Association ID | `private-code-association-001` |
| Name | Private Growth Circle |
| Owner | Rana Khalil |
| Visibility | Private |
| Relationship | Guest |
| Monthly Contribution | 120 JOD |
| Total Shares | 10 |
| Filled Shares | 6 |
| Available Shares | 4 |
| Status | Open for Joining |

The same mock record is used by ASC-04 and ASC-03 to prevent data inconsistency.

The private record does not appear in ASC-02 Public Jam3ete.

---

## 13. Current Flutter Architecture

```text
JoinByCodeScreen
        ↓
joinByCodeValidationProvider
        ↓
Temporary Mock Validation
        ↓
JoinCodeValidationResult
        ↓
JoinCodePreviewCard
        ↓
ASC-03 Jam3ete Details
```

Future architecture:

```text
Flutter Screen
        ↓
Riverpod Provider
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

## 14. Future Backend API

### Validate Join Code

```http
POST /api/associations/join-codes/validate
```

Request body:

```json
{
  "code": "JAM123"
}
```

Suggested successful response:

```json
{
  "success": true,
  "code": "JOIN_CODE_VALID",
  "message": "The Jam3ete code is valid.",
  "data": {
    "codeStatus": "VALID",
    "associationId": "private-code-association-001",
    "name": "Private Growth Circle",
    "ownerName": "Rana Khalil",
    "monthlyContribution": 120,
    "totalShares": 10,
    "filledShares": 6,
    "availableShares": 4,
    "startDate": "2026-10-01"
  }
}
```

Suggested validation statuses:

```text
VALID
INVALID
EXPIRED
ALREADY_USED
```

---

## 15. Backend Responsibilities

The NestJS backend will remain authoritative for:

- Code existence.
- Code validity.
- Code expiration.
- Code usage status.
- Code-to-Jam3ete relationship.
- Jam3ete availability.
- Remaining shares.
- User eligibility.
- Existing membership checks.
- Existing pending-request checks.
- Join-request creation.
- Code consumption.
- Concurrency protection.
- Audit information.

Flutter must not independently decide whether a code is still valid.

---

## 16. Security and Business Rules

- Private Jam3ete details must not be available without a valid code, invitation, membership, ownership, or authorized request context.
- The validation response must return only limited preview information.
- The backend must not trust client-side code normalization alone.
- Validation and join-request creation must be separate operations.
- A code must not be consumed during preview validation.
- Code consumption and join-request creation should occur inside one backend transaction.
- Repeated requests must not create duplicate join requests.
- A user already associated with the Jam3ete must not create another request.
- A full or closed Jam3ete must not accept a new join request.
- Training data only is used in the current implementation.

---

## 17. Implemented Files

### New Files

- `mobile_app/lib/features/associations/domain/models/join_by_code_models.dart`
- `mobile_app/lib/features/associations/presentation/providers/join_by_code_provider.dart`
- `mobile_app/lib/features/associations/presentation/screens/join_by_code_screen.dart`
- `mobile_app/lib/features/associations/presentation/widgets/join_code_preview_card.dart`
- `mobile_app/test/join_by_code_screen_test.dart`

### Modified Files

- `mobile_app/lib/features/associations/data/mock/association_mock_catalog.dart`
- `mobile_app/lib/core/router/app_router.dart`

---

## 18. Automated Tests

ASC-04 includes tests for:

1. Valid code and successful preview.
2. Invalid code.
3. Expired code.
4. Already-used code.
5. Simulated API error.

Verification result:

```text
ASC-04 tests: 5 passed
Full Flutter test suite: 24 passed
flutter analyze: No issues found
```

---

## 19. Acceptance Criteria

ASC-04 is accepted when:

- The user can open `/associations/join-code`.
- The screen uses the shared DARRA application shell.
- Only letters and numbers can be entered.
- Input is limited to six characters.
- Letters are normalized to uppercase.
- Validation is disabled for incomplete codes.
- Loading state is displayed during validation.
- Valid codes display the correct preview.
- Invalid codes display the correct message.
- Expired codes display the correct message.
- Used codes display the correct message.
- API errors allow retrying.
- Private Jam3ete records do not appear in the public directory.
- View Jam3ete Details opens ASC-03 with the correct ID.
- Validation does not create membership.
- Validation does not consume the code.
- All Flutter tests pass.
- Flutter Analyze reports no issues.

---

## 20. Final Status

```text
ASC-04 — Join by Code
Implementation: Completed
Router Integration: Completed
Mock Data Integration: Completed
ASC-03 Navigation: Completed
Widget Tests: 5/5 Passed
Full Test Suite: 24/24 Passed
Flutter Analyze: Passed
Backend API: Pending
Documentation: Completed
```