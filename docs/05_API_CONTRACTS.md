# DARRA API Contracts

- Last Updated: 2026-08-17 18:27 +03:00
- Status: Draft Contracts Updated Through MOB-05 Mobile Completion; Real NestJS / Dio Binding Remains Pending
- Backend: NestJS REST API
- Consumers:
  - Flutter Mobile Application
  - Next.js Administration Portal

---

## 1. Purpose

This document defines the official API contracts used between:

- Flutter Mobile Application and NestJS
- Next.js Administration Portal and NestJS
- NestJS controllers, services, and repositories

No screen may assume an undocumented API path, request field, response field, validation rule, permission, or status transition.

The NestJS backend is the authoritative source for business rules, permissions, calculations, lifecycle transitions, and persisted data.

---

## 2. General API Rules

- Base API path: `/api`
- Data format: JSON
- Authentication: JWT Bearer Token
- Supported roles:
  - `USER`
  - `ADMIN`
- Protected endpoints require a valid access token.
- The backend validates role permissions and object-level access.
- The backend must not trust client-calculated values.
- Duplicate submissions must be prevented.
- Dates and timestamps use ISO 8601 format.
- Monetary values use JOD.
- All financial activity is simulated in the current training project.
- Flutter and Next.js must access PostgreSQL only through the NestJS REST API.
- Prisma is the only approved application data-access layer for PostgreSQL.
- Sensitive internal errors must not be exposed to API consumers.
- Backend responses are authoritative even when Flutter currently displays simulated mock data.
- Mutation endpoints must validate the latest persisted state before changing data.
- UI-disabled actions are not a replacement for backend permission or lifecycle validation.

---

## 3. Standard Success Response

Successful responses use the following structure:

```json
{
  "success": true,
  "code": "OPERATION_COMPLETED",
  "message": "Operation completed successfully.",
  "data": {}
}
```

### Success Response Fields

| Field | Type | Description |
|---|---|---|
| `success` | Boolean | Always `true` for successful responses |
| `code` | String | Stable machine-readable result code |
| `message` | String | User-readable result message |
| `data` | Object, Array, or Null | Returned response data |

---

## 4. Standard Error Response

Error responses use the following structure:

```json
{
  "success": false,
  "code": "ERROR_CODE",
  "message": "Readable error message.",
  "errors": []
}
```

### Error Response Fields

| Field | Type | Description |
|---|---|---|
| `success` | Boolean | Always `false` for failed responses |
| `code` | String | Stable machine-readable error code |
| `message` | String | Safe user-readable error message |
| `errors` | Array | Optional validation or field-level errors |

### Validation Error Example

```json
{
  "success": false,
  "code": "VALIDATION_FAILED",
  "message": "One or more fields are invalid.",
  "errors": [
    {
      "field": "startDate",
      "message": "The start date must be in the future."
    }
  ]
}
```

---

## 5. HTTP Status Codes

| Status | Usage |
|---|---|
| `200 OK` | Successful request |
| `201 Created` | Resource created successfully |
| `400 Bad Request` | Invalid request structure or values |
| `401 Unauthorized` | Authentication is required or expired |
| `403 Forbidden` | User is not authorized to perform the operation |
| `404 Not Found` | Requested resource does not exist |
| `409 Conflict` | Duplicate or conflicting operation |
| `422 Unprocessable Entity` | Business or field validation failed |
| `429 Too Many Requests` | Request limit exceeded |
| `500 Internal Server Error` | Unexpected backend failure |
| `503 Service Unavailable` | Requested service is temporarily unavailable |

---

## 6. API Modules

## 6.1 Authentication

Status: Not defined yet.

Planned endpoints:

- Register
- Login
- Refresh Token
- Logout
- Forgot Password
- Reset Password
- Change Password
- Terms Acceptance
- Session Validation

---

## 6.2 Users and Profile

Status: MOB-14 Profile read contract is approved. MOB-15 Edit Profile is implemented and verified, but its exact transport-level mutation contract remains pending source-level/backend binding and must not be inferred here. MOB-17 Settings backend-ready endpoint boundaries are approved. Flutter implementations use temporary mock/provider boundaries. Real NestJS / Dio integration remains pending.

### MOB-14 Read Authenticated User Profile

```http
GET /api/users/me/profile
```

Purpose:

Returns the protected Profile Account Hub projection for the authenticated user.

Flutter must not send a target user ID to select another user's profile.

The backend determines the user from the authenticated session.

#### Successful Response

```json
{
  "success": true,
  "code": "PROFILE_RETRIEVED",
  "message": "Profile retrieved successfully.",
  "data": {
    "userId": "user-001",
    "fullName": "Rana Khalil",
    "username": "ranakh",
    "summary": {
      "jam3eteCount": 3,
      "rentalContractsCount": 1,
      "walletBalance": 1200.00,
      "currencyCode": "JOD"
    },
    "permissions": {
      "canEditProfile": true,
      "canManageMockCard": true,
      "canOpenSettings": true
    }
  }
}
```

#### Returned Fields

| Field | Type | Required | Meaning |
|---|---|---|---|
| `userId` | String | Yes | Backend-authoritative authenticated-user identifier |
| `fullName` | String | Yes | Safe user-facing full name |
| `username` | String | Yes | Safe user-facing username without a required leading `@` |
| `summary.jam3eteCount` | Integer | Yes | Non-negative count used by MOB-14 |
| `summary.rentalContractsCount` | Integer | Yes | Non-negative count used by MOB-14 |
| `summary.walletBalance` | Number | Yes | Backend-authoritative simulated Wallet balance |
| `summary.currencyCode` | String | Yes | Current training scope requires `JOD` |
| `permissions.canEditProfile` | Boolean | Yes | Allows navigation to MOB-15 Edit Profile |
| `permissions.canManageMockCard` | Boolean | Yes | Allows navigation to MOB-16 Manage Mock Payment Card |
| `permissions.canOpenSettings` | Boolean | Yes | Allows navigation to MOB-17 Settings |

#### Profile Read Rules

- A valid authenticated session is required.
- The backend determines which user profile is returned.
- Flutter must not derive authoritative profile counts or Wallet balance by aggregating independent Jam3ete, Rentals, or Wallet providers.
- `jam3eteCount` and `rentalContractsCount` must be non-negative integers.
- `walletBalance` must be a finite numeric value.
- Current MOB-14 training currency is `JOD`.
- `fullName`, `username`, and `userId` must be non-empty.
- Username must not contain whitespace.
- Flutter may normalize an optional leading `@` for display.
- Flutter derives safe display initials from `fullName`; initials do not need to be persisted or returned by this endpoint.
- No profile-photo URL is required by MOB-14.
- No profile-photo upload endpoint is approved by MOB-14.
- No Favorites relation is returned because MOB-13 Favorites is removed from the approved core scope.
- No Support Center relation is returned because no approved support workflow exists.
- Summary counts are informational on MOB-14.
- Wallet summary navigation opens MOB-08.
- Edit Profile, Mock Card, and Settings navigation must still respect the returned permission flags.
- Knowing a `userId` does not grant access to another user's profile.
- Authentication or authorization failure must not leave stale protected profile content visible.
- Structurally inconsistent successful responses must be rejected before rendering.

#### Expected Responses

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `200 OK` | `PROFILE_RETRIEVED` | Profile projection returned successfully |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `PROFILE_FORBIDDEN` | Authenticated user cannot access this profile projection |
| `503 Service Unavailable` | `PROFILE_UNAVAILABLE` | Profile projection cannot currently be loaded |
| `500 Internal Server Error` | Stable server code | Unexpected profile-read failure |

### MOB-14 Logout Boundary

MOB-14 currently shows a confirmation dialog and navigates to `/login` in the training Flutter build.

This is not the final backend logout contract.

Secure access-token / refresh-token invalidation, secure-storage cleanup, session revocation, and refresh-token rotation rules remain part of the future Authentication implementation under section 6.1.

MOB-14 must not claim that secure logout has occurred before that Auth/session layer exists.

### MOB-15 Edit Profile

MOB-15 route:

```text
/profile/edit
```

Implementation status:

- Flutter UI is implemented and verified.
- A dedicated edit-profile state / mutation abstraction exists.
- Duplicate in-flight save protection is implemented.
- Validation, retryable update failure, authentication-required handling, permission restrictions, inconsistent-response protection, and safe return to MOB-14 are implemented.
- Real NestJS / Dio integration remains pending.
- Source-control checkpoint: `e988525 feat(profile): implement MOB-15 edit profile`.

#### Transport Contract Approval State

The exact transport-level MOB-15 mutation contract is **not finalized in the verified documentation available at this checkpoint**.

This document therefore does not invent or freeze:

- The HTTP method.
- The REST path.
- The final request DTO field names.
- Field-specific length or regex rules.
- Optimistic-concurrency fields.
- Stable backend error-code names.
- The exact successful response payload shape.

Those details must be synchronized from the committed MOB-15 Flutter implementation and the NestJS DTO/service design when backend binding begins.

#### Approved Backend Responsibilities

Regardless of the final transport shape, the backend remains authoritative for:

- Authenticated-user identity.
- Object-level authorization.
- Which Profile fields are editable.
- Field normalization and validation.
- Username or other uniqueness rules where applicable.
- Persistence.
- Final returned Profile state.
- Conflict handling.
- Audit behavior when implemented.

Flutter must not submit a target user ID to edit another user's Profile.

Flutter-side disabled controls or duplicate-save prevention are not a substitute for backend authorization or validation.

#### Approved Scope Exclusions

MOB-15 must not introduce unsupported:

- Profile-photo upload.
- Favorites.
- Support Center.
- Social-profile fields.
- Government identity fields.
- Real card or banking data.
- Unrelated Wallet, Jam3ete, Rentals, role, permission, or account-status mutations.

The exact transport contract must be finalized from source-level evidence before NestJS implementation; it must not be guessed from MOB-14 or from this documentation layer.

---

### MOB-17 Settings

MOB-17 route:

```text
/profile/settings
```

The approved first-version Settings surface contains only:

- In-app Notifications preference.
- Language display fixed to English.
- Terms and Conditions navigation to MOB-06 in read-only Settings context.
- Logout UI that delegates secure session cleanup to the centralized future Authentication/session layer.

MOB-17 does not add a Change Password row, Email Alerts, a separate Push Notifications setting, an Arabic toggle, multi-language switching, 2FA, or an independent legal-content backend.

#### Approved Backend-Ready Boundaries

```http
GET /api/users/me/settings
PATCH /api/users/me/settings
```

The backend identifies the account from the authenticated session. Flutter must not submit a target user ID.

#### Read Rules

The GET boundary must provide the authoritative Settings state required by the implemented screen, including:

- The current in-app notification preference.
- Whether the authenticated user may update that preference.
- The first-version English-only language state required by the UI.

Authentication or authorization failure must not expose protected Settings data.

Terms and Conditions content is not duplicated into this endpoint; MOB-17 reuses MOB-06.

#### Update Rules

The PATCH boundary changes **only the approved In-app Notifications preference**.

It must not be used to mutate:

- Language.
- Email Alerts.
- Push-notification channel categories.
- SMS preferences.
- Password or authentication settings.
- Legal-content state.

The backend must recheck update permission at mutation time and return authoritative persisted Settings state after success.

Flutter may present an optimistic toggle, but a failed update restores the prior authoritative value.

Flutter blocks duplicate in-flight updates locally; backend validation remains mandatory.

No Settings-specific `Idempotency-Key` requirement is approved.

#### Transport-Schema Note

The exact DTO property names, complete success JSON envelope, and stable HTTP/error-code table must be kept synchronized with the implemented `settings_models.dart` / `settings_provider.dart` boundary and the future NestJS DTO/service implementation.

They are intentionally not expanded here beyond the approved endpoint and behavior boundary unless confirmed from source-level implementation evidence.

### MOB-17 Logout Boundary

MOB-17 reuses the same confirmation behavior as MOB-14 and returns to `/login` in the current training Flutter build.

This UI navigation is not the final secure logout contract.

Access-token / refresh-token invalidation, refresh-token rotation/revocation, secure-storage cleanup, and centralized session state remain governed by the future Authentication implementation under section 6.1. They must not be implemented as ad-hoc Settings widget behavior.

## 6.3 Associations

Status: Draft contracts approved for the current Jam3ete mobile implementation. Backend implementation is pending.

User-facing terminology uses `Jam3ete`.

Internal API paths, database models, Prisma models, and backend classes may use `Association`.

---

### Public Jam3ete Directory

```http
GET /api/associations?visibility=PUBLIC
```

Returns public Jam3ete summaries.

### Returned Summary Fields

- `id`
- `name`
- `ownerName`
- `visibility`
- `status`
- `monthlyContribution`
- `startDate`
- `totalShares`
- `filledShares`
- `availableShares`

### Expected Responses

- `200 OK`: Public Jam3ete records returned successfully.
- `401 Unauthorized`: Authentication is required.
- `403 Forbidden`: User cannot access the directory.
- `500 Internal Server Error`: Directory records could not be loaded.

The backend must return Public Jam3ete records only.

Private Jam3ete records must never appear in this endpoint.

---

### Jam3ete Details

```http
GET /api/associations/:associationId
```

Returns:

- Jam3ete details
- Owner information
- Current-user relationship
- Current-user membership information
- Pending join-request information
- Invitation information
- Backend-calculated permissions

### Expected Permission Fields

- `canRequestToJoin`
- `canCancelJoinRequest`
- `canOpenManagement`
- `canAcceptInvitation`
- `canRejectInvitation`

The backend must calculate permissions from the authenticated user, Jam3ete status, capacity, membership, invitations, and pending requests.

The mobile application must not calculate authoritative permissions.

---

### Validate Join Code

```http
POST /api/associations/join-codes/validate
```

Validates a six-character private Jam3ete code and returns limited preview information.

### Request Body

```json
{
  "code": "JAM123"
}
```

The backend must normalize and validate the submitted code.

Client-side uppercase conversion is a user-interface convenience only and must not be trusted as backend validation.

### Successful Response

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

### Supported Code Statuses

- `VALID`
- `INVALID`
- `EXPIRED`
- `ALREADY_USED`

### Expected Responses

- `200 OK`: Validation completed. Preview data is included when valid.
- `400 Bad Request`: Missing code or invalid code format.
- `401 Unauthorized`: Authentication is required.
- `403 Forbidden`: User is not permitted to validate the code.
- `404 Not Found`: Code does not exist.
- `409 Conflict`: Code is expired, already used, or cannot be used.
- `429 Too Many Requests`: Too many validation attempts.
- `500 Internal Server Error`: Validation could not be completed.

### Validation Rules

Validating a code:

- Does not create membership.
- Does not create a join request.
- Does not consume the code.
- Returns limited private Jam3ete preview information only.

The code must be consumed only when the backend successfully creates the related join request.

Join-request creation and code consumption must occur inside one database transaction.

---

### Create Jam3ete

```http
POST /api/associations
```

Creates a new Jam3ete after the owner reviews and confirms the creation draft in ASC-06.

The creation request must not be sent directly from ASC-05.

ASC-05 collects and validates the draft.

ASC-06 performs the explicit final submission.

#### Request Headers

```http
Authorization: Bearer <access-token>
Idempotency-Key: <unique-request-identifier>
Content-Type: application/json
```

#### Idempotency Rules

- The client generates a unique idempotency key for each intentional creation request.
- Retrying the same unresolved request must reuse the same idempotency key.
- The backend must not create a second Jam3ete for the same idempotency key.
- The backend should return the original creation result when the same completed request is retried.
- A separate intentional creation request must use a new idempotency key.
- Mobile-side button disabling is not a replacement for backend idempotency protection.

#### Request Body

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

#### Request Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `name` | String | Yes | Jam3ete name |
| `visibility` | String | Yes | `PUBLIC` or `PRIVATE` |
| `monthlyReceivingAmount` | Number | Yes | Monthly amount received by the scheduled member |
| `totalShares` | Integer | Yes | Total number of shares and monthly cycles |
| `startDate` | String | Yes | Future date in ISO 8601 format |
| `ownerReceivingTurn` | Integer | Yes | Owner’s reserved receiving turn |
| `description` | String | Yes | Jam3ete description |
| `conditions` | String | Yes | Jam3ete conditions and rules |

#### Supported Visibility Values

- `PUBLIC`
- `PRIVATE`

#### Business Rules

- The authenticated user becomes the Jam3ete owner.
- The authenticated user must not submit an owner ID in the request.
- Total Shares must be between 2 and 50.
- Monthly Cycles always equals Total Shares.
- Monthly Contribution per Share is calculated by the backend.
- Monthly Contribution per Share equals Monthly Receiving Amount divided by Total Shares.
- The backend controls monetary precision and rounding.
- The start date must be in the future.
- Owner Receiving Turn must be between 1 and Total Shares.
- The owner’s receiving turn must be reserved during creation.
- Applicants and invited members do not select their receiving turns.
- Description and Conditions are stored separately.
- Public Jam3ete groups may appear in the public directory.
- Private Jam3ete groups must not appear in the public directory.
- Private access information is generated by the backend.
- The client must not submit lifecycle status.
- The client must not submit filled or available shares.
- The client must not submit monthly cycles.
- The client must not submit monthly contribution per share.
- All financial activity is simulated in the current training project.

#### Successful Response

##### Private Jam3ete

```json
{
  "success": true,
  "code": "ASSOCIATION_CREATED",
  "message": "The Jam3ete was created successfully.",
  "data": {
    "associationId": "association-generated-id",
    "displayId": "DR-9921",
    "name": "Future Builders",
    "visibility": "PRIVATE",
    "status": "OPEN_FOR_JOINING",
    "monthlyReceivingAmount": 500,
    "monthlyContributionPerShare": 50,
    "totalShares": 10,
    "monthlyCycles": 10,
    "filledShares": 1,
    "availableShares": 9,
    "ownerReceivingTurn": 3,
    "startDate": "2026-09-05",
    "createdAt": "2026-08-06T07:15:00Z",
    "privateAccess": {
      "joinCode": "DRX9B2",
      "joinCodeAvailable": true,
      "invitationsAvailable": true
    }
  }
}
```

##### Public Jam3ete

```json
{
  "success": true,
  "code": "ASSOCIATION_CREATED",
  "message": "The Jam3ete was created successfully.",
  "data": {
    "associationId": "association-generated-id",
    "displayId": "DR-9922",
    "name": "Community Circle",
    "visibility": "PUBLIC",
    "status": "OPEN_FOR_JOINING",
    "monthlyReceivingAmount": 400,
    "monthlyContributionPerShare": 40,
    "totalShares": 10,
    "monthlyCycles": 10,
    "filledShares": 1,
    "availableShares": 9,
    "ownerReceivingTurn": 1,
    "startDate": "2026-10-05",
    "createdAt": "2026-08-06T07:15:00Z",
    "privateAccess": null
  }
}
```

#### Private Access Rules

- `privateAccess` must be returned only for a Private Jam3ete.
- `privateAccess` must be `null` or omitted for a Public Jam3ete.
- `joinCode` must contain exactly six English letters or numbers.
- The backend must normalize the Join Code to uppercase.
- The backend must generate the Join Code.
- Flutter must never generate, calculate, or fabricate a Join Code.
- A Private Join Code must never be returned for a Public Jam3ete.
- `joinCodeAvailable` indicates whether the Join Code may currently be displayed and copied.
- `invitationsAvailable` indicates whether invitation sharing is currently permitted.
- When `joinCodeAvailable` is `false`, the mobile application must disable Copy Code.
- When `invitationsAvailable` is `false`, the mobile application must disable invitation sharing.
- ASC-07 uses the returned `privateAccess` information immediately after successful creation.
- Join Code validation, expiration, usage, and consumption remain controlled by the backend.

#### Successful Response Fields

| Field | Controlled By |
|---|---|
| `associationId` | Backend |
| `displayId` | Backend |
| `name` | Validated by backend |
| `visibility` | Validated by backend |
| `status` | Backend |
| `monthlyReceivingAmount` | Validated by backend |
| `monthlyContributionPerShare` | Calculated by backend |
| `totalShares` | Validated by backend |
| `monthlyCycles` | Calculated by backend |
| `filledShares` | Calculated by backend |
| `availableShares` | Calculated by backend |
| `ownerReceivingTurn` | Reserved by backend |
| `startDate` | Validated by backend |
| `createdAt` | Backend |
| `privateAccess` | Backend |
| `privateAccess.joinCode` | Generated by backend |
| `privateAccess.joinCodeAvailable` | Backend |
| `privateAccess.invitationsAvailable` | Backend |

#### Expected Responses

- `201 Created`: Jam3ete created successfully.
- `400 Bad Request`: Missing fields, invalid values, invalid share count, invalid owner turn, or invalid start date.
- `401 Unauthorized`: Authentication is required or expired.
- `403 Forbidden`: User is not permitted to create a Jam3ete.
- `409 Conflict`: Duplicate submission or conflicting creation request.
- `422 Unprocessable Entity`: Business validation failed.
- `500 Internal Server Error`: Jam3ete creation failed.

#### Mobile Failure Mapping

| Condition | API Result | Mobile Handling | Retry |
|---|---|---|---|
| Missing or invalid request data | `400 Bad Request` | `invalidDraft` | No |
| Business validation failure | `422 Unprocessable Entity` | `invalidDraft` | No |
| Duplicate or conflicting request | `409 Conflict` | `conflict` | No |
| Authentication expired | `401 Unauthorized` | Global authentication handling | After login or token refresh |
| Permission denied | `403 Forbidden` | Global authorization handling | No |
| No connection or request timeout | No HTTP response | `network` | Yes |
| Backend creation failure | `500 Internal Server Error` | `server` | Yes |
| Unknown or invalid response | Other | `unexpected` | Yes |

Error responses must:

- Use the standard error envelope.
- Include a stable machine-readable error code.
- Avoid exposing database or server internals.
- Return field-level validation errors when applicable.

#### Database Transaction

The backend must create the following inside one database transaction:

1. Association record.
2. Owner membership.
3. Owner share.
4. Owner receiving-turn reservation.
5. Initial schedule structure.
6. Private access information when required.
7. Audit record.

If any step fails, the entire transaction must be rolled back.

No partial Jam3ete creation is allowed.

#### Backend Authority

The backend is the source of truth for:

- Authentication
- Owner identity
- Permissions
- Input validation
- Financial precision
- Monthly contribution calculation
- Monthly cycle calculation
- Capacity
- Lifecycle status
- Owner membership
- Owner share
- Receiving-turn reservation
- Filled shares
- Available shares
- Private-code generation
- Audit information
- Database transaction integrity
- Duplicate-submission protection


---
### Get Jam3ete Management

Status: Contract approved. Backend implementation pending.

```http
GET /api/associations/:associationId/management
```

#### Authentication and Authorization

- A valid JWT Bearer token is required.
- The authenticated user must be the Jam3ete owner.
- An approved member is not authorized to access owner-management data.
- The backend must verify ownership using the authenticated user identity.
- Flutter must not determine owner authorization from locally stored relationship data only.

#### Path Parameters

| Parameter | Type | Required | Description |
|---|---|---|---|
| `associationId` | String | Yes | Internal identifier of the requested Jam3ete. |

#### Success Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "ASSOCIATION_MANAGEMENT_LOADED",
  "message": "Jam3ete management data loaded successfully.",
  "data": {
    "associationId": "owner-association-001",
    "displayId": "DR-9921",
    "name": "Family Circle",
    "visibility": "PRIVATE",
    "status": "OPEN_FOR_JOINING",
    "totalShares": 10,
    "filledShares": 7,
    "availableShares": 3,
    "activeMembersCount": 5,
    "pendingJoinRequestsCount": 3,
    "startDate": "2026-10-05",
    "receivingDay": 5,
    "privateAccess": {
      "joinCodeAvailable": true,
      "invitationsAvailable": true
    },
    "permissions": {
      "canManage": true,
      "canManageMembers": true,
      "canManageSchedule": true,
      "canReviewJoinRequests": true,
      "canInviteMembers": true
    },
    "insight": {
      "type": "PENDING_JOIN_REQUESTS",
      "title": "3 join requests need your review",
      "message": "Review them before the planned start date to keep your Jam3ete on schedule."
    }
  }
}
```

#### Visibility Values

Supported values:

- `PUBLIC`
- `PRIVATE`

For a Public Jam3ete, `privateAccess` must be `null`:

```json
{
  "privateAccess": null
}
```

A Public Jam3ete must not return or require a Private Join Code.

#### Lifecycle Status Values

Supported values:

- `DRAFT`
- `OPEN_FOR_JOINING`
- `FULL`
- `READY_TO_START`
- `ACTIVE`
- `SUSPENDED`
- `CANCELLED`
- `COMPLETED`

Flutter displays the returned lifecycle status but must not independently determine or update it.

#### Permission Rules

`canManage` is the primary permission gate.

If `canManage` is `false`, no child management action may be opened, even if another individual permission is returned as `true`.

| Permission | Purpose |
|---|---|
| `canManage` | Access the Jam3ete owner-management hub. |
| `canManageMembers` | Open Members & Shares management. |
| `canManageSchedule` | Open and manage the receiving schedule. |
| `canReviewJoinRequests` | Open and review pending join requests. |
| `canInviteMembers` | Open member invitation and sharing actions. |

A successful owner response should normally return:

```json
{
  "canManage": true
}
```

Flutter must still handle `canManage: false` defensively in case of stale or inconsistent API data.

#### Private Access Rules

`privateAccess` is returned only for a Private Jam3ete.

```json
{
  "privateAccess": {
    "joinCodeAvailable": true,
    "invitationsAvailable": true
  }
}
```

The management response indicates availability only.

The Private Join Code value must not be generated by Flutter.

The detailed Join Code and invitation-management contract is defined under ASC-12 Invite Members in this document.

Private invitation actions are available only when:

- `permissions.canManage` is `true`.
- `permissions.canInviteMembers` is `true`.
- `privateAccess.joinCodeAvailable` is `true`.
- `privateAccess.invitationsAvailable` is `true`.

#### Management Insight

The backend returns one prioritized management insight.

Supported types:

- `NONE`
- `PENDING_JOIN_REQUESTS`
- `AVAILABLE_SHARES`
- `READY_TO_START`
- `ACTIVE_CYCLE`

Example with no visible insight:

```json
{
  "insight": {
    "type": "NONE",
    "title": "",
    "message": ""
  }
}
```

The backend determines the insight type and business priority.

Flutter displays the returned insight but must not independently choose between pending requests, available shares, schedule readiness, or an active cycle.

#### Data Rules

- `displayId` is generated by the backend.
- `displayId` must not be generated by Flutter.
- All share and member counts must be zero or greater.
- `filledShares` must not exceed `totalShares`.
- `availableShares` is returned by the backend and is authoritative.
- Flutter may calculate share progress for display only.
- `activeMembersCount` represents approved active members.
- `pendingJoinRequestsCount` includes only currently reviewable pending requests.
- `startDate` uses the ISO 8601 date format.
- `receivingDay` must follow the approved backend scheduling policy.
- The response must not contain real payment-card information.
- The response must not expose database or internal server details.

#### Expected Error Responses

| HTTP Status | Stable Code | Flutter Failure |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session handling |
| `403 Forbidden` | `ASSOCIATION_MANAGEMENT_FORBIDDEN` | `permissionDenied` |
| `404 Not Found` | `ASSOCIATION_NOT_FOUND` | `notFound` |
| `409 Conflict` | `ASSOCIATION_MANAGEMENT_DISABLED` | `managementDisabled` |
| `503 Service Unavailable` | `ASSOCIATION_MANAGEMENT_UNAVAILABLE` | `unavailable` |
| Other server failure | Stable server code | `unknown` |

Example permission-denied response:

```json
{
  "success": false,
  "code": "ASSOCIATION_MANAGEMENT_FORBIDDEN",
  "message": "Only the Jam3ete owner can access this management area.",
  "errors": []
}
```

Example temporary-unavailable response:

```json
{
  "success": false,
  "code": "ASSOCIATION_MANAGEMENT_UNAVAILABLE",
  "message": "Management data is temporarily unavailable.",
  "errors": []
}
```

#### Refresh and Retry Behavior

- The endpoint is read-only and idempotent.
- Pull-to-refresh requests the latest authoritative management data.
- Temporary failures may be retried manually.
- Permission-denied, not-found, and management-disabled failures are not automatically retryable.
- Flutter controls retry explicitly for this screen.
- Automatic Riverpod retry is disabled for the management provider.

#### Backend Authority

The NestJS backend is the source of truth for:

- Owner authorization
- Primary and individual management permissions
- Jam3ete display identifier
- Visibility
- Lifecycle status
- Total, filled, and available shares
- Active-member count
- Pending join-request count
- Planned start date
- Receiving day
- Private-access availability
- Invitation availability
- Management-insight priority
- Audit and security rules

All current Flutter management data remains simulated until this endpoint is implemented.

---


### Get Members & Shares Management

Status: Contract approved for ASC-09. Backend implementation pending.

```http
GET /api/associations/:associationId/management/members
```

Returns the approved-member directory and authoritative member/share management state used by ASC-09.

#### Authentication and Authorization

- A valid JWT Bearer token is required.
- The authenticated user must be authorized to manage the requested Jam3ete.
- `canManage` is the primary permission gate.
- `canManageMembers` is required for Members & Shares management.
- `canManageMembers: true` must never override `canManage: false`.
- The backend must verify owner authorization from the authenticated identity.
- Flutter must not infer authorization from local relationship information only.

#### Path Parameters

| Parameter | Type | Required | Description |
|---|---|---|---|
| `associationId` | String | Yes | Internal identifier of the requested Jam3ete. |

#### Success Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "ASSOCIATION_MEMBERS_LOADED",
  "message": "Jam3ete members loaded successfully.",
  "data": {
    "associationId": "owner-association-001",
    "displayId": "DR-9921",
    "status": "OPEN_FOR_JOINING",
    "totalMembers": 5,
    "totalShares": 10,
    "filledShares": 7,
    "availableShares": 3,
    "permissions": {
      "canManage": true,
      "canManageMembers": true,
      "canInviteMembers": true
    },
    "members": [
      {
        "memberId": "member-owner-001",
        "fullName": "Current User",
        "avatarUrl": null,
        "initials": "CU",
        "role": "OWNER",
        "sharesCount": 1,
        "receivingTurns": [1],
        "contributionStatus": "NOT_STARTED",
        "permissions": {
          "canAdjustShares": true,
          "canAssignTurns": true,
          "canRemoveMember": false
        }
      },
      {
        "memberId": "member-omar-001",
        "fullName": "Omar Al-Zoubi",
        "avatarUrl": null,
        "initials": "OA",
        "role": "MEMBER",
        "sharesCount": 2,
        "receivingTurns": [2, 6],
        "contributionStatus": "NOT_STARTED",
        "permissions": {
          "canAdjustShares": true,
          "canAssignTurns": true,
          "canRemoveMember": true
        }
      },
      {
        "memberId": "member-rana-001",
        "fullName": "Rana Khalil",
        "avatarUrl": null,
        "initials": "RK",
        "role": "MEMBER",
        "sharesCount": 1,
        "receivingTurns": [3],
        "contributionStatus": "NOT_STARTED",
        "permissions": {
          "canAdjustShares": true,
          "canAssignTurns": true,
          "canRemoveMember": true
        }
      },
      {
        "memberId": "member-sami-001",
        "fullName": "Sami Jaber",
        "avatarUrl": null,
        "initials": "SJ",
        "role": "MEMBER",
        "sharesCount": 2,
        "receivingTurns": [4],
        "contributionStatus": "NOT_STARTED",
        "permissions": {
          "canAdjustShares": true,
          "canAssignTurns": true,
          "canRemoveMember": true
        }
      },
      {
        "memberId": "member-lina-001",
        "fullName": "Lina Haddad",
        "avatarUrl": null,
        "initials": "LH",
        "role": "MEMBER",
        "sharesCount": 1,
        "receivingTurns": [],
        "contributionStatus": "NOT_STARTED",
        "permissions": {
          "canAdjustShares": true,
          "canAssignTurns": true,
          "canRemoveMember": true
        }
      }
    ]
  }
}
```

#### Returned Top-Level Fields

| Field | Type | Description |
|---|---|---|
| `associationId` | String | Internal Jam3ete identifier |
| `displayId` | String | Backend-generated user-facing identifier |
| `status` | String | Current Jam3ete lifecycle status |
| `totalMembers` | Integer | Number of approved members, including the owner |
| `totalShares` | Integer | Total Jam3ete share capacity |
| `filledShares` | Integer | Shares currently assigned to approved members |
| `availableShares` | Integer | Shares still available |
| `permissions` | Object | Backend-calculated ASC-09 permissions |
| `members` | Array | Approved-member directory |

#### Member Fields

| Field | Type | Description |
|---|---|---|
| `memberId` | String | Internal membership/member identifier |
| `fullName` | String | Safe member display name |
| `avatarUrl` | String or Null | Optional safe avatar URL |
| `initials` | String | Safe fallback initials |
| `role` | String | `OWNER` or `MEMBER` |
| `sharesCount` | Integer | Number of shares currently owned |
| `receivingTurns` | Integer Array | Receiving turns currently assigned to the member |
| `contributionStatus` | String | Backend-provided contribution state |
| `permissions` | Object | Backend-calculated member-specific actions |

#### Supported Member Roles

- `OWNER`
- `MEMBER`

No additional member role may be introduced without updating this contract.

#### Supported Contribution Statuses

- `NOT_STARTED`
- `DUE`
- `PAID`
- `OVERDUE`
- `COMPLETED`

ASC-09 displays the returned contribution state.

Flutter must not derive authoritative contribution status from locally calculated dates or payment values.

#### Member Action Permissions

| Permission | Purpose |
|---|---|
| `canAdjustShares` | Allows the owner to change the member's share count |
| `canAssignTurns` | Allows navigation into receiving-schedule assignment |
| `canRemoveMember` | Allows the member to be removed from the Jam3ete |

The backend may return different action permissions for different members.

The owner must always return:

```json
{
  "canRemoveMember": false
}
```

Flutter must still enforce a defensive owner-removal block even if inconsistent API data is returned.

#### Receiving-Turn Rules

- Each share requires exactly one receiving turn.
- A member with one share requires one receiving turn.
- A member with multiple shares requires the same number of receiving turns as their `sharesCount`.
- `receivingTurns.length == sharesCount` means the member is fully scheduled.
- `receivingTurns.length > 0 && receivingTurns.length < sharesCount` means the member is partially scheduled.
- `receivingTurns.length == 0` means the member is unassigned.
- `receivingTurns.length` must never exceed `sharesCount`.
- The same receiving turn must not be assigned to multiple shares.
- Receiving-turn mutation is not performed by this endpoint.
- Receiving-turn mutation contracts are defined as part of ASC-10 Receiving Schedule.
- ASC-09 may pass a selected `memberId` to ASC-10 for focused editing.

#### Member Directory Rules

- Only approved members are returned.
- The owner is included in the approved-member directory.
- Pending join requests are not returned as members.
- Rejected requests are not returned as members.
- Cancelled requests are not returned as members.
- Invitations that have not become memberships are not returned as members.
- Fake online-presence data must not be returned.
- `avatarUrl` is optional.
- Initials may be returned for display fallback.
- Member ordering returned by the API does not prevent Flutter from applying supported local display sorting.

#### Supported Flutter Sorting

ASC-09 supports display sorting by:

- Receiving Turn
- Member Name
- Share Count

When sorting by receiving turn, members without assigned receiving turns are displayed last.

Sorting is presentation behavior only and does not change authoritative backend data.

#### Data Consistency Rules

The following must always be true:

```text
filledShares <= totalShares
availableShares = totalShares - filledShares
totalMembers = members.length
```

For every returned member:

```text
sharesCount >= 1
receivingTurns.length <= sharesCount
```

The owner must have at least one share.

The backend must not return:

- Negative share counts.
- Duplicate member identifiers.
- Duplicate receiving-turn assignments.
- Receiving turns outside the valid schedule range.
- An owner with zero shares.
- Multiple owners unless the project rules are formally changed.

If Flutter receives structurally inconsistent data, ASC-09 may display its dedicated inconsistent-data state rather than continuing with unsafe management actions.

#### Lifecycle Rules

ASC-09 is editable only when the current lifecycle allows member configuration.

Current Flutter rules make the screen read-only for:

- `ACTIVE`
- `SUSPENDED`
- `CANCELLED`
- `COMPLETED`

The backend remains authoritative.

The backend must reject mutation requests that are not permitted for the current lifecycle even if a stale Flutter screen still displays an enabled action.

#### Expected Error Responses

| HTTP Status | Stable Code | Flutter Failure |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session handling |
| `403 Forbidden` | `ASSOCIATION_MEMBERS_FORBIDDEN` | `permissionDenied` |
| `404 Not Found` | `ASSOCIATION_NOT_FOUND` | Not-found or recovery handling |
| `409 Conflict` | `ASSOCIATION_MEMBERS_DISABLED` | Management unavailable for current state |
| `503 Service Unavailable` | `ASSOCIATION_MEMBERS_UNAVAILABLE` | `unavailable` |
| Other server failure | Stable server code | `unknown` |

Example permission response:

```json
{
  "success": false,
  "code": "ASSOCIATION_MEMBERS_FORBIDDEN",
  "message": "You are not authorized to manage members for this Jam3ete.",
  "errors": []
}
```

Example unavailable response:

```json
{
  "success": false,
  "code": "ASSOCIATION_MEMBERS_UNAVAILABLE",
  "message": "Member information is temporarily unavailable.",
  "errors": []
}
```

#### Refresh and Retry Behavior

- This endpoint is read-only and idempotent.
- Pull-to-refresh requests the latest authoritative member and share state.
- Retryable temporary failures may be retried manually.
- Authorization failures must not be treated as temporary errors.
- Flutter controls screen retry behavior explicitly.
- Automatic Riverpod retry may remain disabled where explicit retry behavior is required.

#### Backend Authority

The backend is authoritative for:

- Jam3ete ownership.
- `canManage`.
- `canManageMembers`.
- `canInviteMembers`.
- Approved membership.
- Member roles.
- Member-specific action permissions.
- Member share ownership.
- Total shares.
- Filled shares.
- Available shares.
- Receiving-turn assignments.
- Contribution statuses.
- Lifecycle restrictions.
- Owner minimum-share rule.
- Owner-removal protection.
- Transaction consistency.

---

### Update Member Shares

Status: Contract approved for ASC-09. Backend implementation pending.

```http
PATCH /api/associations/:associationId/members/:memberId/shares
```

Changes the number of shares assigned to one approved Jam3ete member.

#### Authentication and Authorization

- A valid JWT Bearer token is required.
- The authenticated user must have `canManage: true`.
- The authenticated user must have `canManageMembers: true`.
- The targeted member must belong to the specified Jam3ete.
- The backend must verify current lifecycle eligibility.
- Flutter-side permission checks are defensive UI behavior only.

#### Path Parameters

| Parameter | Type | Required | Description |
|---|---|---|---|
| `associationId` | String | Yes | Internal Jam3ete identifier |
| `memberId` | String | Yes | Approved member identifier |

#### Request Body

```json
{
  "sharesCount": 2
}
```

#### Request Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `sharesCount` | Integer | Yes | New total share count for the selected member |

#### Validation Rules

- `sharesCount` must be an integer.
- `sharesCount` must be at least `1`.
- The owner must never be reduced below one share.
- Increasing a member's share count must not exceed total Jam3ete capacity.
- The backend must calculate the resulting filled and available shares.
- Flutter must not submit the resulting `filledShares`.
- Flutter must not submit the resulting `availableShares`.
- The member must still exist and be approved when the update is processed.
- The association must still permit member changes.
- The update must not create an invalid receiving schedule.

#### Receiving-Turn Reconciliation

If the new share count is lower than the number of currently assigned receiving turns:

- The backend must not silently leave excess receiving turns assigned.
- Receiving-turn reconciliation must occur atomically according to the final ASC-10 scheduling rules.
- Until ASC-10 backend rules are finalized, the backend implementation must not make an ambiguous destructive schedule change.

If the new share count is higher:

- The additional shares may remain temporarily without receiving turns.
- The member is considered partially scheduled until the missing turns are assigned through ASC-10.
- Jam3ete schedule completion must not be reported while required turns remain unassigned.

#### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "ASSOCIATION_MEMBER_SHARES_UPDATED",
  "message": "Member shares updated successfully.",
  "data": {
    "associationId": "owner-association-001",
    "member": {
      "memberId": "member-rana-001",
      "fullName": "Rana Khalil",
      "role": "MEMBER",
      "sharesCount": 2,
      "receivingTurns": [3],
      "contributionStatus": "NOT_STARTED",
      "permissions": {
        "canAdjustShares": true,
        "canAssignTurns": true,
        "canRemoveMember": true
      }
    },
    "totalMembers": 5,
    "totalShares": 10,
    "filledShares": 8,
    "availableShares": 2
  }
}
```

The returned counts are authoritative and should be used to refresh the ASC-09 state.

#### Expected Error Responses

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_MEMBER_SHARE_COUNT` | Invalid request structure or share count |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session is missing or expired |
| `403 Forbidden` | `MEMBER_SHARE_UPDATE_FORBIDDEN` | User cannot modify the selected member |
| `404 Not Found` | `ASSOCIATION_MEMBER_NOT_FOUND` | Jam3ete or member does not exist |
| `409 Conflict` | `MEMBER_SHARE_UPDATE_CONFLICT` | Current state changed or update conflicts with schedule/capacity |
| `422 Unprocessable Entity` | `INSUFFICIENT_SHARE_CAPACITY` | Requested shares exceed available capacity |
| `422 Unprocessable Entity` | `OWNER_MINIMUM_SHARE_REQUIRED` | Owner would be reduced below one share |
| `422 Unprocessable Entity` | `ASSOCIATION_LIFECYCLE_READ_ONLY` | Lifecycle does not allow member changes |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

#### Concurrency Rules

The backend must calculate capacity using the latest persisted association and membership state.

Two concurrent share updates must not allow:

```text
filledShares > totalShares
```

The backend should use an appropriate transaction or concurrency-control strategy.

Flutter's current local mock update does not replace backend concurrency protection.

#### Database Transaction

A successful share update should atomically persist:

1. Updated member share ownership.
2. Updated association share totals if stored.
3. Required schedule reconciliation.
4. Audit information.

If any required part fails, the operation must roll back.

#### Backend Authority

The backend controls:

- Permission.
- Lifecycle eligibility.
- Current member existence.
- New share count validity.
- Capacity validation.
- Owner minimum share.
- Schedule consistency.
- Filled-share total.
- Available-share total.
- Audit information.
- Transaction integrity.

---

### Remove Jam3ete Member

Status: Contract approved for ASC-09. Backend implementation pending.

```http
DELETE /api/associations/:associationId/members/:memberId
```

Removes one approved non-owner member from the Jam3ete.

#### Authentication and Authorization

- A valid JWT Bearer token is required.
- The authenticated user must have `canManage: true`.
- The authenticated user must have `canManageMembers: true`.
- The targeted member must belong to the Jam3ete.
- The targeted member must not be the Jam3ete owner.
- The backend must validate the current lifecycle.
- UI confirmation does not replace backend authorization.

#### Path Parameters

| Parameter | Type | Required | Description |
|---|---|---|---|
| `associationId` | String | Yes | Internal Jam3ete identifier |
| `memberId` | String | Yes | Approved non-owner member to remove |

#### Request Body

No request body is required.

#### Business Rules

- The owner can never be removed using this endpoint.
- Only an approved member may be removed.
- Removing a nonexistent member must not fabricate success.
- The backend must validate whether the current Jam3ete lifecycle permits member removal.
- The member's owned shares are released back to available capacity.
- Any receiving turns owned by the removed member must be released or reconciled atomically.
- Removed membership must no longer appear in the approved-member directory.
- Pending join requests are not handled by this endpoint.
- Invitation cancellation is not handled by this endpoint.
- Historical financial or audit records must not be physically destroyed merely because membership is removed.
- The exact persistence strategy may use status/soft-delete behavior rather than destructive database deletion.

#### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "ASSOCIATION_MEMBER_REMOVED",
  "message": "Member removed successfully.",
  "data": {
    "associationId": "owner-association-001",
    "removedMemberId": "member-lina-001",
    "releasedShares": 1,
    "releasedReceivingTurns": [],
    "totalMembers": 4,
    "totalShares": 10,
    "filledShares": 6,
    "availableShares": 4
  }
}
```

#### Returned Fields

| Field | Type | Description |
|---|---|---|
| `associationId` | String | Jam3ete identifier |
| `removedMemberId` | String | Removed member identifier |
| `releasedShares` | Integer | Shares returned to available capacity |
| `releasedReceivingTurns` | Integer Array | Receiving turns released by the removal |
| `totalMembers` | Integer | Updated approved-member count |
| `totalShares` | Integer | Total Jam3ete shares |
| `filledShares` | Integer | Updated filled-share count |
| `availableShares` | Integer | Updated available capacity |

#### Expected Error Responses

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session is missing or expired |
| `403 Forbidden` | `MEMBER_REMOVAL_FORBIDDEN` | User cannot remove this member |
| `403 Forbidden` | `OWNER_REMOVAL_FORBIDDEN` | Targeted member is the owner |
| `404 Not Found` | `ASSOCIATION_MEMBER_NOT_FOUND` | Jam3ete or member does not exist |
| `409 Conflict` | `MEMBER_REMOVAL_CONFLICT` | Current state changed or removal conflicts with another operation |
| `422 Unprocessable Entity` | `ASSOCIATION_LIFECYCLE_READ_ONLY` | Lifecycle does not allow member removal |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

Example owner-removal response:

```json
{
  "success": false,
  "code": "OWNER_REMOVAL_FORBIDDEN",
  "message": "The Jam3ete owner cannot be removed.",
  "errors": []
}
```

#### Database Transaction

Member removal must be processed atomically.

The backend transaction should include:

1. Validate current association lifecycle.
2. Validate authenticated-owner permission.
3. Validate target membership.
4. Reject owner removal.
5. Release member shares.
6. Release or reconcile receiving-turn assignments.
7. Update membership state.
8. Recalculate authoritative totals.
9. Create an audit record.

If any required step fails, the operation must roll back.

The API must not leave:

- Removed members with active shares.
- Removed members with active receiving turns.
- Incorrect filled-share totals.
- Incorrect available-share totals.
- Broken schedule assignments.

#### Backend Authority

The backend controls:

- Authorization.
- Member identity.
- Owner protection.
- Lifecycle eligibility.
- Membership state.
- Released shares.
- Released receiving turns.
- Updated counts.
- Audit history.
- Transaction integrity.

---

### ASC-09 Flutter Failure Mapping

The current ASC-09 Flutter implementation separates load failures from mutation failures.

#### Load Failure Mapping

| Backend Condition | Flutter Handling |
|---|---|
| Authentication expired | Global session handling |
| Management permission denied | Permission state |
| Temporary service failure | Retryable unavailable state |
| Structurally inconsistent response | Inconsistent-data state |
| Unknown backend failure | Unknown-error state |

#### Member Action Failure Mapping

| Backend Condition | Flutter Handling |
|---|---|
| Permission denied | Forbidden action feedback |
| Insufficient capacity | Capacity validation feedback |
| Member no longer exists | Conflict/reload feedback |
| Lifecycle became read-only | Conflict or forbidden feedback |
| Owner-removal attempt | Forbidden action feedback |
| Invalid share count | Validation feedback |
| Temporary backend failure | Action failure feedback |
| Unexpected response | Unknown action failure |

After mutation conflicts caused by stale client data, Flutter should refresh ASC-09 from the authoritative GET endpoint.

---

### ASC-09 and ASC-10 Contract Boundary

ASC-09 owns:

- Reading approved members.
- Displaying share ownership.
- Adjusting member share count.
- Removing non-owner approved members.
- Displaying receiving-turn completeness.
- Navigating to ASC-10 for schedule editing.

ASC-10 owns:

- Reading the full receiving schedule.
- Assigning receiving turns.
- Editing receiving turns.
- Detecting duplicate receiving turns.
- Validating complete schedule coverage.
- Resolving schedule conflicts.
- Determining schedule readiness rules.

ASC-09 must not introduce temporary schedule-mutation API paths before the ASC-10 contract is reviewed and approved.

---

### ASC-10 Receiving Schedule

Status: Contract approved for ASC-10. Backend implementation pending.

ASC-10 is the owner management surface for assigning one receiving turn to every approved Jam3ete share.

The mobile route is:

```text
/associations/:associationId/manage/schedule
```

The optional `memberId` query parameter is presentation-only and may be used by Flutter to focus a selected member. It does not change backend authorization or schedule ownership.

#### Read Receiving Schedule

```http
GET /api/associations/:associationId/management/schedule
```

Returns the authoritative receiving schedule, approved member assignment capacity, lifecycle state, permissions, and version used for concurrency control.

##### Authentication and Authorization

- A valid JWT Bearer token is required.
- The authenticated user must have `canManage: true`.
- The authenticated user must have `canManageSchedule: true`.
- ASC-10 is an owner-management screen.
- `canManageSchedule` must never override `canManage: false`.
- Backend authorization is required even when Flutter already hides the route.

##### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "ASSOCIATION_SCHEDULE_RETRIEVED",
  "message": "Receiving schedule retrieved successfully.",
  "data": {
    "associationId": "owner-association-001",
    "displayId": "DR-9921",
    "status": "OPEN_FOR_JOINING",
    "totalShares": 10,
    "startDate": "2026-10-05",
    "receivingDay": 5,
    "version": 1,
    "permissions": {
      "canManage": true,
      "canManageSchedule": true
    },
    "turns": [
      {
        "turnNumber": 1,
        "scheduledDate": "2026-10-05",
        "assignmentState": "OWNER_RESERVED",
        "timelineState": "UPCOMING",
        "memberId": "member-owner-001",
        "memberName": "Current User",
        "memberInitials": "CU",
        "memberAvatarUrl": null,
        "memberRole": "OWNER"
      },
      {
        "turnNumber": 5,
        "scheduledDate": "2027-02-05",
        "assignmentState": "UNASSIGNED",
        "timelineState": "UPCOMING",
        "memberId": null,
        "memberName": null,
        "memberInitials": null,
        "memberAvatarUrl": null,
        "memberRole": null
      }
    ],
    "members": [
      {
        "memberId": "member-sami-001",
        "fullName": "Sami Jaber",
        "initials": "SJ",
        "avatarUrl": null,
        "role": "MEMBER",
        "sharesCount": 2,
        "assignedTurnsCount": 1
      }
    ]
  }
}
```

##### Supported Assignment States

- `OWNER_RESERVED`
- `ASSIGNED`
- `UNASSIGNED`

##### Supported Timeline States

- `UPCOMING`
- `CURRENT`
- `COMPLETED`

##### Read Rules

- The number of returned turns must equal `totalShares`.
- Valid turn numbers are `1..totalShares`.
- Every turn number must appear exactly once.
- Every assigned member must be an approved Jam3ete member.
- A member may appear on multiple turns only up to their `sharesCount`.
- The owner reserved turn must exist and must remain assigned to the owner.
- `scheduledDate` is backend authoritative.
- Flutter must not invent authoritative schedule dates after NestJS integration.
- `timelineState` is backend authoritative after integration.
- Payment status is not part of ASC-10.
- No real payment, payout, transfer, card, or settlement data is returned by this contract.

##### Expected Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session is missing or expired |
| `403 Forbidden` | `ASSOCIATION_SCHEDULE_FORBIDDEN` | User cannot manage this schedule |
| `404 Not Found` | `ASSOCIATION_NOT_FOUND` | Jam3ete does not exist |
| `409 Conflict` | `ASSOCIATION_SCHEDULE_DISABLED` | Schedule management is unavailable for the current state |
| `409 Conflict` | `ASSOCIATION_SCHEDULE_INCONSISTENT` | Persisted schedule/member data is structurally inconsistent |
| `503 Service Unavailable` | `ASSOCIATION_SCHEDULE_UNAVAILABLE` | Temporary backend failure |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---

#### Save Receiving Schedule

```http
PUT /api/associations/:associationId/management/schedule
```

Replaces the editable receiving-turn assignment set as one atomic schedule update.

##### Request Body

```json
{
  "version": 1,
  "assignments": [
    {
      "turnNumber": 1,
      "memberId": "member-owner-001"
    },
    {
      "turnNumber": 2,
      "memberId": "member-omar-001"
    },
    {
      "turnNumber": 5,
      "memberId": null
    }
  ]
}
```

##### Request Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `version` | Integer | Yes | Version returned by the latest authoritative schedule read/save |
| `assignments` | Array | Yes | Complete receiving-turn assignment set |
| `assignments[].turnNumber` | Integer | Yes | Turn number in `1..totalShares` |
| `assignments[].memberId` | String or Null | Yes | Approved member assignment or `null` for an unassigned editable turn |

##### Save Rules

- The request represents the complete schedule assignment set, not a single-row patch.
- The backend must process the update atomically.
- Partial schedules are allowed before Jam3ete start.
- A partial schedule may contain editable turns with `memberId: null`.
- The owner reserved turn cannot be changed, cleared, moved, or assigned to another member.
- Every turn number must appear exactly once.
- Duplicate turn numbers are invalid.
- Out-of-range turn numbers are invalid.
- Unknown or non-approved member identifiers are invalid.
- A member's assigned-turn count must not exceed their `sharesCount`.
- Schedule completion requires:
  - assigned-turn count equals `totalShares`;
  - every approved member has exactly one receiving turn per owned share;
  - no turn is duplicated or out of range;
  - the owner reserved turn remains valid.
- Flutter may display schedule completeness, but Flutter must not activate or advance the Jam3ete lifecycle.
- The backend remains authoritative for lifecycle readiness and transitions.
- `ACTIVE`, `SUSPENDED`, `CANCELLED`, and `COMPLETED` schedules are read-only.
- A stale `version` must fail with `409 Conflict`.
- The backend must not silently overwrite a newer receiving schedule.
- The response must return the new authoritative version and schedule state.

##### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "ASSOCIATION_SCHEDULE_UPDATED",
  "message": "Receiving schedule saved successfully.",
  "data": {
    "associationId": "owner-association-001",
    "version": 2
  }
}
```

The final backend implementation may return the complete updated schedule in `data`; if it does, Flutter should replace its local schedule with that authoritative response.

##### Expected Save Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_ASSOCIATION_SCHEDULE` | Invalid request structure |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session is missing or expired |
| `403 Forbidden` | `ASSOCIATION_SCHEDULE_UPDATE_FORBIDDEN` | User cannot modify the schedule |
| `404 Not Found` | `ASSOCIATION_NOT_FOUND` | Jam3ete does not exist |
| `409 Conflict` | `ASSOCIATION_SCHEDULE_VERSION_CONFLICT` | Client version is stale |
| `409 Conflict` | `ASSOCIATION_SCHEDULE_STATE_CONFLICT` | Latest member/share state conflicts with the submitted schedule |
| `422 Unprocessable Entity` | `OWNER_RESERVED_TURN_REQUIRED` | Reserved owner turn was changed or removed |
| `422 Unprocessable Entity` | `MEMBER_TURN_CAPACITY_EXCEEDED` | Member received more turns than owned shares |
| `422 Unprocessable Entity` | `ASSOCIATION_LIFECYCLE_READ_ONLY` | Lifecycle does not allow schedule changes |
| `503 Service Unavailable` | `ASSOCIATION_SCHEDULE_UNAVAILABLE` | Temporary backend failure |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

##### Concurrency and Transaction Rules

The backend must validate the latest persisted:

1. Jam3ete lifecycle.
2. Owner-management permission.
3. Approved membership set.
4. Member share counts.
5. Reserved owner turn.
6. Current schedule version.

The schedule update and version increment must occur inside one database transaction.

If any validation or persistence step fails, the complete update must roll back.

The API must never leave:

- Duplicate receiving turns.
- A missing owner reserved turn.
- A member with more receiving turns than owned shares.
- Assigned turns referencing removed members.
- A partially written schedule.
- A version increment without the corresponding schedule update.

##### ASC-09 Synchronization

After a successful ASC-10 save:

- ASC-09 receiving-turn summaries must reflect the latest authoritative schedule.
- A member's `receivingTurns` must match the saved schedule.
- Share-count changes and member removal must reconcile with the schedule atomically.
- Reducing shares must not silently destroy receiving-turn assignments without an explicit backend reconciliation rule.
- Stale client state must be refreshed after a conflict.

##### Backend Authority

The backend controls:

- Schedule authorization.
- Current lifecycle eligibility.
- Approved membership.
- Share ownership.
- Owner reserved turn.
- Receiving dates.
- Timeline state.
- Schedule version.
- Conflict detection.
- Schedule structural validity.
- Schedule readiness.
- Audit information.
- Transaction integrity.

---

### Submit Join Request

```http
POST /api/associations/:associationId/join-requests
```

Creates a Public Jam3ete or Private Join Code request for the authenticated user.

#### Request Body

```json
{
  "requestedShares": 2
}
```

#### Rules

- The applicant must not submit a receiving turn.
- Receiving turns are assigned later by the Jam3ete owner through ASC-10.
- The backend validates lifecycle eligibility.
- The backend validates current available-share capacity.
- The backend prevents duplicate pending requests.
- Existing approved members cannot create another join request.
- Creating a join request does not create membership.
- Creating a join request does not reserve a receiving turn.
- Private Join Code consumption and join-request creation must remain transactionally consistent.

#### Expected Responses

- `201 Created`: Join request created successfully.
- `400 Bad Request`: Invalid requested-share count.
- `401 Unauthorized`: Authentication is required.
- `403 Forbidden`: Join request is not permitted.
- `404 Not Found`: Jam3ete does not exist.
- `409 Conflict`: Duplicate request or incompatible current state.
- `422 Unprocessable Entity`: Requested shares exceed current capacity.
- `500 Internal Server Error`: Join request creation failed.

---

### Cancel Join Request

```http
PATCH /api/association-join-requests/:requestId/cancel
```

#### Rules

- Only the applicant may cancel their own pending request.
- Only a `PENDING` request can be cancelled.
- Approved, rejected, or already-cancelled requests cannot be cancelled.
- Cancellation does not create or remove membership.
- The backend validates the latest persisted request state.

---

### ASC-11 Join Requests Management

Status: Contract approved for ASC-11. Backend implementation pending.

ASC-11 is the owner-management screen used to review pending Public Listing and Private Code join requests.

#### Read Pending Join Requests

```http
GET /api/associations/:associationId/management/join-requests
```

##### Authentication and Authorization

- A valid JWT Bearer token is required.
- The authenticated user must have `canManage: true`.
- The authenticated user must have `canReviewJoinRequests: true`.
- `canReviewJoinRequests: true` must never override `canManage: false`.
- The backend must verify Jam3ete ownership and current lifecycle eligibility.

##### Successful Response

```json
{
  "success": true,
  "code": "ASSOCIATION_JOIN_REQUESTS_LOADED",
  "message": "Join requests loaded successfully.",
  "data": {
    "associationId": "owner-association-001",
    "displayId": "DR-9921",
    "name": "Family Circle",
    "status": "OPEN_FOR_JOINING",
    "totalShares": 10,
    "filledShares": 7,
    "availableShares": 3,
    "pendingRequestsCount": 3,
    "permissions": {
      "canManage": true,
      "canReviewJoinRequests": true
    },
    "requests": [
      {
        "requestId": "request-farah-001",
        "userId": "farah-001",
        "username": "farah.nasser",
        "fullName": "Farah Nasser",
        "initials": "FN",
        "source": "PUBLIC",
        "requestedShares": 1,
        "requestedAt": "2026-08-08T09:30:00Z",
        "status": "PENDING"
      },
      {
        "requestId": "request-yousef-001",
        "userId": "yousef-001",
        "username": "yousef.odeh",
        "fullName": "Yousef Odeh",
        "initials": "YO",
        "source": "PRIVATE_CODE",
        "requestedShares": 2,
        "requestedAt": "2026-08-07T15:20:00Z",
        "status": "PENDING"
      }
    ]
  }
}
```

##### Supported Request Sources

- `PUBLIC`
- `PRIVATE_CODE`

Invitations are not returned by ASC-11.

Owner-created invitations belong to ASC-12 and member-side invitation handling belongs to ASC-13.

##### Data Rules

- Only reviewable pending requests are returned.
- Approved, rejected, and cancelled requests must not appear in the pending list.
- `pendingRequestsCount` must equal the number of current reviewable requests.
- Requested shares must be greater than zero.
- `availableShares` is backend authoritative.
- Flutter must not assume that capacity displayed during GET remains available during approval.
- Capacity must be revalidated by the backend during the approval transaction.

##### Expected Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `JOIN_REQUESTS_MANAGEMENT_FORBIDDEN` | User cannot review requests |
| `404 Not Found` | `ASSOCIATION_NOT_FOUND` | Jam3ete does not exist |
| `409 Conflict` | `JOIN_REQUESTS_MANAGEMENT_DISABLED` | Lifecycle does not allow review actions |
| `503 Service Unavailable` | `JOIN_REQUESTS_UNAVAILABLE` | Temporary backend failure |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---

#### Approve Join Request

```http
PATCH /api/association-join-requests/:requestId/approve
```

Approves one pending request and creates the approved membership.

##### Request Body

No request body is required for the current ASC-11 contract.

The requested share count comes from the authoritative pending request.

##### Approval Rules

The backend must:

1. Authenticate the owner.
2. Validate `canManage`.
3. Validate `canReviewJoinRequests`.
4. Load the latest pending request.
5. Verify that the request still has status `PENDING`.
6. Revalidate Jam3ete lifecycle.
7. Revalidate available-share capacity.
8. Create the approved membership.
9. Assign the requested number of shares.
10. Mark the join request as approved.
11. Recalculate filled and available shares.
12. Recalculate the pending-request count.
13. Create required audit and notification records.

These operations must occur atomically.

##### Important Receiving-Turn Rule

Approval does **not** automatically assign receiving turns.

The new member becomes an approved member with the requested shares.

Their receiving turns remain unassigned until the owner configures them through ASC-10.

##### Successful Response

```json
{
  "success": true,
  "code": "ASSOCIATION_JOIN_REQUEST_APPROVED",
  "message": "Join request approved successfully.",
  "data": {
    "associationId": "owner-association-001",
    "requestId": "request-farah-001",
    "requestStatus": "APPROVED",
    "member": {
      "memberId": "member-farah-001",
      "userId": "farah-001",
      "fullName": "Farah Nasser",
      "initials": "FN",
      "role": "MEMBER",
      "sharesCount": 1,
      "receivingTurns": []
    },
    "totalShares": 10,
    "filledShares": 8,
    "availableShares": 2,
    "pendingRequestsCount": 2
  }
}
```

##### Expected Approval Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `JOIN_REQUEST_APPROVAL_FORBIDDEN` | User cannot approve this request |
| `404 Not Found` | `JOIN_REQUEST_NOT_FOUND` | Request does not exist |
| `409 Conflict` | `JOIN_REQUEST_ALREADY_PROCESSED` | Request is no longer pending |
| `409 Conflict` | `INSUFFICIENT_SHARE_CAPACITY` | Capacity changed before approval |
| `409 Conflict` | `ASSOCIATION_LIFECYCLE_CONFLICT` | Jam3ete no longer allows approval |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

After `INSUFFICIENT_SHARE_CAPACITY`, Flutter must refresh the authoritative request and management state.

---

#### Reject Join Request

```http
PATCH /api/association-join-requests/:requestId/reject
```

Rejects one pending join request.

##### Request Body

No rejection reason is required in the current ASC-11 scope.

##### Rules

- Only a current pending request can be rejected.
- The backend must revalidate owner permission.
- Rejection does not create membership.
- Rejection does not change `filledShares`.
- Rejection does not change `availableShares`.
- The request becomes `REJECTED`.
- The pending-request count is updated.
- The action must be auditable.

##### Successful Response

```json
{
  "success": true,
  "code": "ASSOCIATION_JOIN_REQUEST_REJECTED",
  "message": "Join request rejected.",
  "data": {
    "associationId": "owner-association-001",
    "requestId": "request-yousef-001",
    "requestStatus": "REJECTED",
    "filledShares": 7,
    "availableShares": 3,
    "pendingRequestsCount": 2
  }
}
```

##### Expected Rejection Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `JOIN_REQUEST_REJECTION_FORBIDDEN` | User cannot reject this request |
| `404 Not Found` | `JOIN_REQUEST_NOT_FOUND` | Request does not exist |
| `409 Conflict` | `JOIN_REQUEST_ALREADY_PROCESSED` | Request is no longer pending |
| `409 Conflict` | `ASSOCIATION_LIFECYCLE_CONFLICT` | Jam3ete no longer allows review actions |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---

### ASC-12 Invite Members

Status: Contract approved for ASC-12. Backend implementation pending.

ASC-12 allows the Jam3ete owner to send invitations and manage previously sent invitations.

Sending an invitation does not reserve Jam3ete shares.

#### Read Invitations Management

```http
GET /api/associations/:associationId/management/invitations
```

##### Authentication and Authorization

- A valid JWT Bearer token is required.
- The authenticated user must have `canManage: true`.
- The authenticated user must have `canInviteMembers: true`.
- `canInviteMembers: true` must never override `canManage: false`.
- The backend validates current lifecycle eligibility.

##### Successful Response

```json
{
  "success": true,
  "code": "ASSOCIATION_INVITATIONS_LOADED",
  "message": "Invitations loaded successfully.",
  "data": {
    "associationId": "owner-association-001",
    "displayId": "DR-9921",
    "name": "Family Circle",
    "visibility": "PRIVATE",
    "status": "OPEN_FOR_JOINING",
    "totalShares": 10,
    "filledShares": 7,
    "availableShares": 3,
    "permissions": {
      "canManage": true,
      "canInviteMembers": true
    },
    "privateAccess": {
      "joinCode": "DR-9K2M",
      "canCopyCode": true,
      "canShareCode": true
    },
    "invitations": [
      {
        "invitationId": "invitation-maya-001",
        "userId": "maya-001",
        "username": "maya.khalil",
        "fullName": "Maya Khalil",
        "initials": "MK",
        "requestedShares": 1,
        "sentAt": "2026-08-07T10:00:00Z",
        "status": "PENDING"
      },
      {
        "invitationId": "invitation-ali-001",
        "userId": "ali-001",
        "username": "ali.nasser",
        "fullName": "Ali Nasser",
        "initials": "AN",
        "requestedShares": 1,
        "sentAt": "2026-08-03T10:00:00Z",
        "status": "ACCEPTED"
      }
    ]
  }
}
```

##### Supported Invitation Statuses

- `PENDING`
- `ACCEPTED`
- `DECLINED`
- `CANCELLED`

##### Private Access Rules

For a Private Jam3ete, authorized owner responses may include:

```json
{
  "privateAccess": {
    "joinCode": "DR-9K2M",
    "canCopyCode": true,
    "canShareCode": true
  }
}
```

For a Public Jam3ete:

```json
{
  "privateAccess": null
}
```

Flutter must never generate or fabricate the Join Code.

##### Read Rules

- Invitation history may include pending and completed invitation states.
- `availableShares` remains the current authoritative capacity.
- Pending invitations do not reduce `availableShares`.
- Historical accepted, declined, or cancelled invitations may remain visible.
- Only authorized owner-management users may access this endpoint.

---

#### Send Invitation

```http
POST /api/associations/:associationId/management/invitations
```

##### Request Body

```json
{
  "username": "john.smith",
  "requestedShares": 2
}
```

##### Validation Rules

- `username` is required.
- Username normalization is performed by the backend.
- `requestedShares` must be a positive integer.
- The target user must exist.
- The target user must not already be an approved member.
- The target user must not already have a pending invitation for the same Jam3ete.
- Requested shares must not exceed current available capacity.
- The current Jam3ete lifecycle must permit invitations.
- Owner permission must be revalidated.

##### Critical Capacity Rule

Sending an invitation does **not** reserve shares.

For example:

```text
availableShares before invitation = 3
requestedShares = 2
availableShares after invitation = 3
```

Capacity must be revalidated later when the invited user accepts the invitation.

##### Successful Response

```json
{
  "success": true,
  "code": "ASSOCIATION_INVITATION_SENT",
  "message": "Invitation sent successfully.",
  "data": {
    "associationId": "owner-association-001",
    "availableShares": 3,
    "invitation": {
      "invitationId": "invitation-john-001",
      "userId": "john-001",
      "username": "john.smith",
      "fullName": "John Smith",
      "initials": "JS",
      "requestedShares": 2,
      "sentAt": "2026-08-09T10:45:00Z",
      "status": "PENDING"
    }
  }
}
```

##### Expected Send Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_INVITATION_REQUEST` | Invalid username or share count |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `INVITATION_CREATION_FORBIDDEN` | User cannot send invitations |
| `404 Not Found` | `INVITED_USER_NOT_FOUND` | Username does not resolve to a user |
| `409 Conflict` | `USER_ALREADY_ASSOCIATION_MEMBER` | Target is already a member |
| `409 Conflict` | `DUPLICATE_PENDING_INVITATION` | Pending invitation already exists |
| `409 Conflict` | `ASSOCIATION_LIFECYCLE_CONFLICT` | Invitations no longer permitted |
| `422 Unprocessable Entity` | `INSUFFICIENT_SHARE_CAPACITY` | Requested shares exceed current capacity |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---

#### Cancel Invitation

```http
PATCH /api/association-invitations/:invitationId/cancel
```

##### Rules

- Only the authorized Jam3ete owner may cancel the invitation.
- Only a `PENDING` invitation may be cancelled.
- Accepted, declined, or already-cancelled invitations cannot be cancelled.
- Cancellation changes the invitation status to `CANCELLED`.
- Cancellation does not change Jam3ete share capacity because pending invitations never reserve shares.
- Historical invitation information remains available for audit/history.

##### Successful Response

```json
{
  "success": true,
  "code": "ASSOCIATION_INVITATION_CANCELLED",
  "message": "Invitation cancelled.",
  "data": {
    "associationId": "owner-association-001",
    "invitationId": "invitation-maya-001",
    "status": "CANCELLED",
    "availableShares": 3
  }
}
```

##### Expected Cancellation Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `INVITATION_CANCELLATION_FORBIDDEN` | User cannot cancel invitation |
| `404 Not Found` | `ASSOCIATION_INVITATION_NOT_FOUND` | Invitation does not exist |
| `409 Conflict` | `INVITATION_ALREADY_PROCESSED` | Invitation is no longer pending |
| `409 Conflict` | `ASSOCIATION_LIFECYCLE_CONFLICT` | Current lifecycle blocks the action |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---

### ASC-11 / ASC-12 / ASC-13 Cross-Screen Consistency

The backend must keep the following data synchronized:

- ASC-08 management totals.
- ASC-09 approved members.
- ASC-10 receiving schedule.
- ASC-11 pending join requests.
- ASC-12 sent invitations.

#### Join Request Approval

After ASC-11 approval:

- The request disappears from the pending list.
- Pending-request count decreases.
- Approved-member count increases.
- Filled shares increase.
- Available shares decrease.
- The new member appears in ASC-09.
- The new member has no automatically assigned receiving turns.
- ASC-10 shows the required unassigned receiving-turn capacity.

#### Join Request Rejection

After ASC-11 rejection:

- The request disappears from the pending list.
- Pending-request count decreases.
- Filled shares do not change.
- Available shares do not change.

#### Invitation Creation

After ASC-12 invitation creation:

- The invitation appears as `PENDING`.
- Available shares do not change.
- No membership is created.
- No receiving turn is created or assigned.

#### Invitation Cancellation

After ASC-12 cancellation:

- The invitation becomes `CANCELLED`.
- Available shares do not change.
- No membership changes occur.


#### Invitation Acceptance

After ASC-13 acceptance:

- The invitation becomes `ACCEPTED`.
- The invited user becomes an approved member.
- The new membership receives the invitation's requested share count.
- Filled shares increase by the accepted share count.
- Available shares decrease by the accepted share count.
- No receiving turn is automatically assigned.
- Jam3ete Home no longer shows the invitation as pending.
- ASC-03 reflects approved membership.
- ASC-09 reflects the new approved member after authoritative refresh.
- ASC-10 reflects the required unassigned receiving-turn capacity.

#### Invitation Decline

After ASC-13 decline:

- The invitation becomes `DECLINED`.
- Jam3ete Home no longer shows the invitation as pending.
- No membership is created.
- Filled shares do not change.
- Available shares do not change.
- Receiving schedule does not change.

---

### ASC-13 Association Invitations

Status: Contract approved for ASC-13. Backend implementation pending.

ASC-13 is the member-side screen used by the authenticated invited user to review received Jam3ete invitations and respond to current Pending invitations.

The mobile route is:

```text
/associations/invitations
```

Owner-side invitation creation and cancellation remain part of ASC-12.

ASC-13 does not provide owner-management actions.

#### Supported Invitation Statuses

- `PENDING`
- `ACCEPTED`
- `DECLINED`
- `CANCELLED`
- `EXPIRED`

Only `PENDING` invitations may expose Accept or Decline actions.

`ACCEPTED`, `DECLINED`, `CANCELLED`, and `EXPIRED` are historical read-only states.

---

#### Read Received Invitations

```http
GET /api/users/me/association-invitations
```

Returns invitations belonging to the authenticated user.

##### Authentication and Authorization

- A valid JWT Bearer token is required.
- The backend identifies the invited user from the authenticated session.
- The request must not accept a target user ID or username from Flutter.
- Only invitations addressed to the authenticated user may be returned.
- Flutter must not infer invitation ownership from locally cached data.
- Owner-side sent-invitation administration is not returned by this endpoint.

##### Query Behavior

The initial approved contract may return Pending and History records in one response.

Flutter may separate the returned records into Pending and History presentation tabs.

A later backend optimization may introduce documented filtering or pagination without changing the business meaning of the statuses.

##### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "RECEIVED_ASSOCIATION_INVITATIONS_LOADED",
  "message": "Jam3ete invitations loaded successfully.",
  "data": {
    "invitations": [
      {
        "invitationId": "invitation-001",
        "associationId": "invitation-association-001",
        "displayId": "DR-4812",
        "associationName": "Friends Planning Circle",
        "inviter": {
          "fullName": "Dana Mahmoud",
          "initials": "DM"
        },
        "requestedShares": 2,
        "monthlyContribution": 80,
        "totalShares": 10,
        "filledShares": 5,
        "availableShares": 5,
        "plannedStartDate": "2026-11-01",
        "sentAt": "2026-08-07T10:00:00Z",
        "expiresAt": "2026-08-14T10:00:00Z",
        "status": "PENDING",
        "alreadyMember": false,
        "permissions": {
          "canViewDetails": true,
          "canAccept": true,
          "canDecline": true
        }
      }
    ]
  }
}
```

##### Invitation Fields

| Field | Type | Description |
|---|---|---|
| `invitationId` | String | Internal invitation identifier |
| `associationId` | String | Internal Jam3ete identifier |
| `displayId` | String | Backend-generated user-facing Jam3ete identifier |
| `associationName` | String | Jam3ete display name |
| `inviter` | Object | Safe inviter display information |
| `requestedShares` | Integer | Share count requested by the invitation |
| `monthlyContribution` | Number | Simulated monthly contribution per share |
| `totalShares` | Integer | Current Jam3ete total share capacity |
| `filledShares` | Integer | Current backend-authoritative filled share count |
| `availableShares` | Integer | Current backend-authoritative available share count |
| `plannedStartDate` | String | Planned Jam3ete start date |
| `sentAt` | String | Invitation creation timestamp |
| `expiresAt` | String or Null | Invitation expiration timestamp when applicable |
| `status` | String | Current invitation status |
| `alreadyMember` | Boolean | Defensive current-membership indicator |
| `permissions` | Object | Backend-calculated member-side invitation actions |

##### Permission Fields

| Permission | Meaning |
|---|---|
| `canViewDetails` | The authenticated user may open the related Jam3ete details |
| `canAccept` | The invitation is currently eligible for Accept |
| `canDecline` | The invitation is currently eligible for Decline |

The backend calculates invitation permissions from:

- Authenticated invitation ownership.
- Current persisted invitation status.
- Expiration.
- Current approved membership.
- Jam3ete lifecycle.
- Current share capacity where applicable.
- Any other authoritative eligibility rule.

Flutter may hide actions defensively but must not become the source of truth for authorization.

##### Read Rules

- A Pending invitation whose expiration time has passed must be returned as `EXPIRED` or with permissions that make it non-actionable.
- A user who is already an approved member must not be allowed to accept or decline a stale Pending invitation.
- `requestedShares` must be greater than zero.
- `filledShares` must not exceed `totalShares`.
- `availableShares` must be non-negative.
- Current capacity information is informative for the initial view only.
- Capacity must be revalidated during Accept.
- The response must not expose another user's private invitation data.
- The response must not expose real payment-card data.
- All financial values remain simulated in the current training project.

##### Expected Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RECEIVED_INVITATIONS_FORBIDDEN` | User cannot access received invitations |
| `503 Service Unavailable` | `RECEIVED_INVITATIONS_UNAVAILABLE` | Temporary backend failure |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---

#### Accept Invitation

```http
PATCH /api/association-invitations/:invitationId/accept
```

Accepts one invitation belonging to the authenticated invited user.

##### Request Body

No request body is required for the current ASC-13 contract.

The authoritative requested share count comes from the persisted invitation.

Flutter must not submit or override the accepted share count.

##### Acceptance Rules

Before changing data, the backend must:

1. Authenticate the current user.
2. Load the latest persisted invitation.
3. Verify that the invitation belongs to the authenticated user.
4. Verify that the invitation still has status `PENDING`.
5. Verify that the invitation has not expired.
6. Verify that the user is not already an approved member of the Jam3ete.
7. Revalidate the current Jam3ete lifecycle.
8. Revalidate the invitation's requested share count.
9. Revalidate the latest available-share capacity.
10. Revalidate any object-level access or eligibility rules.

If the requested shares are no longer available, the operation must fail without partially changing membership, invitation status, or Jam3ete totals.

The approved capacity conflict code is:

`INSUFFICIENT_SHARE_CAPACITY`

##### Successful Acceptance Behavior

A successful acceptance must atomically:

1. Create the invited user's approved membership.
2. Assign the invitation's requested share count to the new membership.
3. Mark the invitation as `ACCEPTED`.
4. Recalculate authoritative filled shares.
5. Recalculate authoritative available shares.
6. Preserve receiving turns as unassigned for the new membership.
7. Create required audit information.
8. Create or queue any approved notification behavior.

##### Important Receiving-Turn Rule

Accepting an invitation does **not** automatically assign receiving turns.

The new member owns the accepted shares.

The Jam3ete owner later assigns one receiving turn per accepted share through ASC-10 Receiving Schedule.

##### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "ASSOCIATION_INVITATION_ACCEPTED",
  "message": "Invitation accepted successfully.",
  "data": {
    "associationId": "invitation-association-001",
    "invitationId": "invitation-001",
    "invitationStatus": "ACCEPTED",
    "member": {
      "memberId": "member-generated-001",
      "role": "MEMBER",
      "sharesCount": 2,
      "receivingTurns": []
    },
    "totalShares": 10,
    "filledShares": 7,
    "availableShares": 3
  }
}
```

##### Expected Acceptance Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `INVITATION_RESPONSE_FORBIDDEN` | Authenticated user does not own this invitation or cannot respond |
| `404 Not Found` | `ASSOCIATION_INVITATION_NOT_FOUND` | Invitation does not exist |
| `409 Conflict` | `INVITATION_ALREADY_PROCESSED` | Invitation is no longer Pending |
| `409 Conflict` | `INVITATION_EXPIRED` | Invitation can no longer be accepted |
| `409 Conflict` | `USER_ALREADY_ASSOCIATION_MEMBER` | User is already an approved member |
| `409 Conflict` | `INSUFFICIENT_SHARE_CAPACITY` | Current capacity cannot satisfy the requested shares |
| `409 Conflict` | `ASSOCIATION_LIFECYCLE_CONFLICT` | Current Jam3ete lifecycle blocks acceptance |
| `503 Service Unavailable` | `ASSOCIATION_INVITATION_RESPONSE_UNAVAILABLE` | Temporary backend failure |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

After a stale-state or capacity conflict, Flutter must refresh the authoritative received-invitation state before allowing another action.

##### Database Transaction

Invitation acceptance must be atomic.

The backend transaction must include, at minimum:

1. Invitation-state validation.
2. Invitation-owner validation.
3. Expiration validation.
4. Current membership validation.
5. Current lifecycle validation.
6. Current capacity validation.
7. Membership creation.
8. Share allocation.
9. Invitation status update.
10. Filled-share and available-share update or authoritative recalculation.
11. Audit information.
12. Required notification state.

If any required step fails, the entire transaction must roll back.

The API must never leave:

- An Accepted invitation without its membership.
- A membership with only part of the requested shares.
- `filledShares > totalShares`.
- Incorrect available-share capacity.
- Receiving turns automatically assigned without owner scheduling.
- A partial invitation-state update.

---

#### Decline Invitation

```http
PATCH /api/association-invitations/:invitationId/decline
```

Declines one Pending invitation belonging to the authenticated invited user.

##### Request Body

No request body is required in the current ASC-13 scope.

No decline reason is required.

##### Decline Rules

- Only the authenticated invited user may decline the invitation.
- Only a current `PENDING` invitation may be declined.
- The latest persisted invitation state must be revalidated.
- Expired, Accepted, Declined, and Cancelled invitations cannot be declined again.
- Declining an invitation does not create membership.
- Declining an invitation does not change `filledShares`.
- Declining an invitation does not change `availableShares`.
- Declining an invitation does not create, clear, or modify receiving turns.
- The invitation becomes `DECLINED`.
- The action must be auditable.

##### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "ASSOCIATION_INVITATION_DECLINED",
  "message": "Invitation declined.",
  "data": {
    "associationId": "invitation-association-001",
    "invitationId": "invitation-001",
    "invitationStatus": "DECLINED",
    "filledShares": 5,
    "availableShares": 5
  }
}
```

##### Expected Decline Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `INVITATION_RESPONSE_FORBIDDEN` | Authenticated user does not own this invitation or cannot respond |
| `404 Not Found` | `ASSOCIATION_INVITATION_NOT_FOUND` | Invitation does not exist |
| `409 Conflict` | `INVITATION_ALREADY_PROCESSED` | Invitation is no longer Pending |
| `409 Conflict` | `INVITATION_EXPIRED` | Invitation is no longer actionable |
| `503 Service Unavailable` | `ASSOCIATION_INVITATION_RESPONSE_UNAVAILABLE` | Temporary backend failure |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---

#### ASC-13 Cross-Screen Synchronization

After successful Accept:

- ASC-13 moves the invitation from Pending to Accepted History.
- Jam3ete Home no longer shows the invitation as a pending action.
- Jam3ete Home may show the accepted Jam3ete as a Joined group.
- ASC-03 current-user relationship becomes approved member.
- The member owns the invitation's accepted share count.
- ASC-09 must include the new member after authoritative owner-side refresh.
- ASC-10 must represent the required receiving-turn capacity as unassigned until owner configuration.
- Filled shares increase by the accepted share count.
- Available shares decrease by the accepted share count.

After successful Decline:

- ASC-13 moves the invitation from Pending to Declined History.
- Jam3ete Home no longer shows the invitation as pending.
- ASC-03 must no longer expose Accept or Decline for that invitation.
- Approved membership does not change.
- Filled shares do not change.
- Available shares do not change.
- Receiving schedule does not change.

Cancelled or Expired invitations are read-only and must not expose response actions.

#### Backend Authority

The NestJS backend is authoritative for:

- Authentication.
- Invitation ownership.
- Invitation status.
- Invitation expiration.
- Already-member validation.
- Jam3ete lifecycle.
- Accepted share count.
- Current total, filled, and available shares.
- Capacity conflicts.
- Membership creation.
- Receiving-turn non-assignment after acceptance.
- Audit information.
- Notification behavior.
- Transaction integrity.
- Concurrency protection.

Current Flutter received-invitation data and actions remain simulated until these endpoints are implemented.

---

## 6.4 Rentals

Status: Draft contracts approved for the current RNT-01 through RNT-09 mobile scope. Flutter implementation is complete through RNT-09; the approved 9-screen Rentals mobile scope is implemented. Real NestJS / Dio integration remains pending.

The Rentals module manages a closed rental relationship between a known landlord and a known tenant.

It is not a public property marketplace, legal e-signature platform, real payment system, or production property-management product.

All contracts, properties, schedules, payments, deductions, balances, and transactions are simulated training data.

### Rentals Contract Principles

- A valid JWT Bearer token is required for every Rentals endpoint in this section.
- The authenticated user identity is authoritative; Flutter must not submit a landlord user ID for contract creation.
- Landlord and tenant are contextual contract roles, not global account roles.
- Only a contract landlord or linked tenant may access protected contract details.
- A tenant must not see contract details merely by knowing or entering a Contract Code.
- Contract Code entry creates a tenant-link verification request only.
- The landlord must approve the username/account that used the Contract Code before the tenant can review the contract.
- Landlord creation/save does not mean tenant approval.
- Tenant approval is the final agreement action in the current approved mobile workflow.
- A tenant may return the contract with notes; the landlord then edits and resubmits the latest revision.
- Rental payment frequency supports only 1, 3, or 6 months.
- Scheduled payment amount equals monthly rent multiplied by the payment-frequency month count.
- The latest-payments area contains the latest six payment records, newest first. It does not mean the latest six calendar months.
- Every Latest Payments row must expose the backend-authoritative payment number/reference, covered period, due date, amount, status, and mock payment date/time when available.
- The user-facing payment number/reference is distinct from the internal `paymentId`; Flutter must not manufacture it from `sequence`.
- The rental payment status contract distinguishes a future scheduled item from an item whose due date has arrived, and distinguishes `DUE` from `OVERDUE`.
- Partial payment, overpayment, payment splitting, interest, penalties, and late fees are not supported.
- Either linked party may request termination when the current contract state permits it.
- A termination request does not end the contract by itself.
- The other party must approve termination before the contract becomes `TERMINATED`.
- Contract, revision, payment, transaction, note, and termination history must remain available after termination.
- Mutations must validate the latest persisted state.
- Significant mutations require backend duplicate-submission protection appropriate to the endpoint. `Idempotency-Key` is required only where this contract explicitly defines it; state-decision endpoints without an Idempotency-Key must still enforce atomic latest-state validation and processed/conflict protection.
- Flutter-side disabled buttons are defensive UX only and do not replace backend validation.

### Supported Rental Contract Statuses

The approved business baseline contains the following stable rental status values:

- `DRAFT`
- `WAITING_FOR_TENANT_VERIFICATION`
- `TENANT_VERIFICATION_REJECTED`
- `WAITING_FOR_TENANT_REVIEW`
- `RETURNED_WITH_NOTES`
- `APPROVED`
- `READY_TO_START`
- `ACTIVE`
- `EXPIRED`
- `TERMINATION_REQUESTED`
- `TERMINATION_REJECTED`
- `TERMINATED`
- `CANCELLED`

Flutter displays backend-provided statuses and must not create authoritative lifecycle transitions locally.

The existence of a status value does not resolve an open lifecycle decision. In particular, automatic `APPROVED -> READY_TO_START -> ACTIVE`, expiry/renewal behavior, and pre-agreement cancellation behavior remain outside the current approved transition contract until formally decided.

### Supported Contextual Contract Roles

- `LANDLORD`
- `TENANT`

The same authenticated account may be `LANDLORD` for one contract and `TENANT` for another.

---

### RNT-01 Rentals Home

#### Read Current User Rentals

```http
GET /api/rentals/contracts/me
```

Returns the authenticated user's connected rental contracts, role-aware summaries, and actions requiring attention.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_HOME_LOADED",
  "message": "Rental contracts loaded successfully.",
  "data": {
    "summary": {
      "totalContracts": 3,
      "needsAttentionCount": 2
    },
    "permissions": {
      "canCreateContract": true,
      "canSubmitContractCode": true
    },
    "needsAttention": [
      {
        "type": "TENANT_VERIFICATION",
        "contractId": "rental-contract-001",
        "requestId": "rental-link-request-001",
        "title": "Tenant verification required",
        "createdAt": "2026-08-10T09:20:00Z"
      },
      {
        "type": "TENANT_CONTRACT_REVIEW",
        "contractId": "rental-contract-002",
        "requestId": null,
        "title": "Contract review required",
        "createdAt": "2026-08-10T08:10:00Z"
      }
    ],
    "contracts": [
      {
        "contractId": "rental-contract-001",
        "displayId": "RNT-1001",
        "contractName": "Apartment 12 Rental",
        "role": "LANDLORD",
        "status": "WAITING_FOR_TENANT_VERIFICATION",
        "propertyName": "Al Yasmeen Apartment",
        "otherParty": null,
        "monthlyRent": 450,
        "paymentFrequencyMonths": 1,
        "startDate": "2026-09-01",
        "endDate": "2027-08-31",
        "permissions": {
          "canOpen": true,
          "canEdit": false,
          "canReviewTenantVerification": true,
          "canReviewContract": false,
          "canRequestTermination": false,
          "canReviewTermination": false
        }
      }
    ]
  }
}
```

##### Supported Needs-Attention Types

- `TENANT_VERIFICATION`
- `TENANT_CONTRACT_REVIEW`
- `RETURNED_WITH_NOTES`
- `PAYMENT_ISSUE`
- `TERMINATION_REQUEST`

The backend determines whether an item currently requires attention.

Flutter may group or sort the returned items for presentation, but it must not fabricate a protected action.

##### Read Rules

- Only contracts connected to the authenticated user may be returned.
- `role` is calculated from the authenticated user and the contract relationship.
- `otherParty` is relative to the authenticated user.
- Before a tenant is successfully linked, the landlord contract summary may return `otherParty: null`.
- A contract must not expose another user's protected details through a home summary.
- Counts and permissions are backend authoritative.
- Empty contract lists are valid and must return `200 OK` with empty arrays.

##### Expected Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session is missing or expired |
| `403 Forbidden` | `RENTALS_ACCESS_FORBIDDEN` | Account cannot access Rentals |
| `503 Service Unavailable` | `RENTAL_HOME_UNAVAILABLE` | Temporary Rentals read failure |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---

#### Submit Contract Code

```http
POST /api/rentals/contracts/link-requests/by-code
```

Creates a tenant-link verification request for the authenticated user.

Entering a valid Contract Code does **not** reveal contract details and does **not** immediately link the tenant.

##### Request Headers

```http
Authorization: Bearer <access-token>
Idempotency-Key: <unique-request-identifier>
Content-Type: application/json
```

##### Request Body

```json
{
  "code": "RNT9K2"
}
```

##### Rules

- The backend validates and normalizes the submitted code.
- The backend identifies the requesting tenant candidate from the authenticated session.
- Flutter must not submit a target tenant user ID.
- A valid code creates a verification request for the contract landlord.
- The tenant candidate must not receive contract terms, rent, property details, landlord private details, or schedule information in the response.
- The Contract Code becomes unusable after the correct tenant is successfully linked.
- Contract Code expiry, maximum attempts, cancellation, regeneration, and behavior for concurrent requests from different users remain open business decisions.
- The open concurrent-request decision must not be silently resolved by the Flutter mock implementation.
- Retrying the same network submission with the same idempotency key must not create a duplicate request.

##### Successful Response

```http
201 Created
```

```json
{
  "success": true,
  "code": "RENTAL_LINK_REQUEST_CREATED",
  "message": "Your verification request was sent to the landlord.",
  "data": {
    "requestId": "rental-link-request-001",
    "status": "PENDING",
    "submittedAt": "2026-08-10T09:20:00Z"
  }
}
```

##### Expected Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_CONTRACT_CODE` | Missing or invalid code format |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `404 Not Found` | `CONTRACT_CODE_NOT_FOUND` | Code does not resolve to an eligible contract |
| `409 Conflict` | `CONTRACT_CODE_UNAVAILABLE` | Code can no longer be used |
| `409 Conflict` | `DUPLICATE_RENTAL_LINK_REQUEST` | Same effective request already exists |
| `429 Too Many Requests` | `CONTRACT_CODE_RATE_LIMITED` | Request limit reached where configured |
| `500 Internal Server Error` | Stable server code | Request creation failed |

No error response may reveal protected contract details.

---

### RNT-02 / RNT-03 Create, Review, and Resubmit Contract

RNT-02 maintains the editable Flutter draft.

RNT-03 is the explicit review/submit boundary.

The initial contract creation request must be sent only after the landlord reaches RNT-03 and confirms the reviewed draft.

#### Create Rental Contract

```http
POST /api/rentals/contracts
```

##### Request Headers

```http
Authorization: Bearer <access-token>
Idempotency-Key: <unique-request-identifier>
Content-Type: application/json
```

##### Request Body

```json
{
  "contractName": "Apartment 12 Rental",
  "startDate": "2026-09-01",
  "endDate": "2027-08-31",
  "monthlyRent": 450,
  "paymentFrequencyMonths": 1,
  "description": "Training rental contract.",
  "terms": "Rent follows the simulated schedule shown in DARRA.",
  "notes": "",
  "upfront": {
    "received": true,
    "amount": 900
  },
  "property": {
    "name": "Al Yasmeen Apartment",
    "type": "APARTMENT",
    "governorate": "Amman",
    "cityArea": "Khalda",
    "detailedAddress": "Training address only",
    "buildingNumber": "12",
    "floorNumber": "3",
    "unitNumber": "12",
    "rooms": 3,
    "bathrooms": 2,
    "approximateAreaSqM": 130,
    "furnished": false,
    "description": "Synthetic property used for the training project."
  }
}
```

##### Creation Request Rules

- The authenticated user becomes the landlord.
- A landlord ID must not be accepted from Flutter.
- A tenant ID must not be submitted during creation.
- The tenant is linked later through the Contract Code workflow.
- `contractName` is required.
- `startDate` and `endDate` are required.
- `endDate` must be after `startDate`.
- `monthlyRent` must be greater than zero.
- `paymentFrequencyMonths` must be exactly `1`, `3`, or `6`.
- Scheduled payment amount is calculated by the backend as `monthlyRent * paymentFrequencyMonths`.
- Property information is part of the contract snapshot and must be persisted consistently with the revision.
- When `upfront.received` is `false`, `upfront.amount` must be `0` or omitted.
- When `upfront.received` is `true`, `upfront.amount` must be greater than zero.
- The backend calculates full months covered by an upfront amount.
- The business treatment of a non-zero upfront remainder remains an open decision.
- The current contract does not define how a non-zero remainder changes the first deduction or later schedule.
- Flutter mock data and automated happy-path examples should use exact-multiple upfront amounts until that decision is approved.
- Flutter calculations are preview-only. The backend returns the authoritative schedule.
- No request field may enable partial rent payment, overpayment, penalties, interest, or late fees.
- Contract Code and shareable application link are generated by the backend.
- Flutter must not generate a Contract Code.

##### Successful Response

```http
201 Created
```

```json
{
  "success": true,
  "code": "RENTAL_CONTRACT_CREATED",
  "message": "Contract saved successfully.",
  "data": {
    "contractId": "rental-contract-001",
    "displayId": "RNT-1001",
    "contractName": "Apartment 12 Rental",
    "status": "DRAFT",
    "revisionNumber": 1,
    "monthlyRent": 450,
    "paymentFrequencyMonths": 1,
    "scheduledPaymentAmount": 450,
    "startDate": "2026-09-01",
    "endDate": "2027-08-31",
    "upfront": {
      "received": true,
      "amount": 900,
      "fullMonthsCovered": 2,
      "remainderAmount": 0,
      "firstDeductionDate": "2026-11-01"
    },
    "schedule": [
      {
        "sequence": 1,
        "periodStart": "2026-11-01",
        "periodEnd": "2026-11-30",
        "scheduledDate": "2026-11-01",
        "amount": 450,
        "status": "SCHEDULED"
      }
    ],
    "share": {
      "appLink": "https://example.invalid/rentals/join",
      "contractCode": "RNT9K2",
      "codeAvailable": true
    },
    "createdAt": "2026-08-10T10:00:00Z"
  }
}
```

`example.invalid` above is documentation-only and is not a production link.

##### RNT-04 Share Rules

- RNT-04 uses the successful create response.
- `share.contractCode` is visible only to the landlord.
- `share.appLink` and `share.contractCode` may be copied/shared by the landlord.
- Contract Code knowledge alone must never reveal the contract.
- The mobile application must not expose a regenerate/cancel-code action until those open business decisions are approved.
- If `codeAvailable` is `false`, Flutter must disable code-copy actions.
- RNT-04 must not submit the create request again when reopened from local success state.

##### Expected Creation Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_RENTAL_CONTRACT` | Invalid request structure or values |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_CONTRACT_CREATION_FORBIDDEN` | User cannot create a contract |
| `409 Conflict` | `RENTAL_CONTRACT_CREATION_CONFLICT` | Duplicate or conflicting creation |
| `422 Unprocessable Entity` | `RENTAL_CONTRACT_VALIDATION_FAILED` | Business validation failed |
| `500 Internal Server Error` | Stable server code | Contract creation failed |

##### Creation Transaction

Initial contract creation should atomically persist:

1. Rental contract record.
2. Landlord relationship.
3. Initial property/contract revision snapshot.
4. Authoritative schedule.
5. Upfront coverage values supported by the approved rule set.
6. Contract Code and share state.
7. Audit information.

A failed creation must not leave a partially created contract, orphan schedule, or usable orphan Contract Code.

---
#### Load Contract for Landlord Edit

```http
GET /api/rentals/contracts/:contractId/edit
```

Used by RNT-02 when the landlord opens a contract that was returned by the tenant with notes.

This endpoint is not used for initial contract creation.

Create mode starts from a new client-side draft.

Edit mode must load the latest authoritative editable revision from the backend before the landlord changes or resubmits the contract.

##### Request Headers

```http
Authorization: Bearer <access-token>
```

##### Access Rules

- Only the authenticated contract landlord may access this endpoint.
- The contract must currently be eligible for landlord editing.
- The approved edit workflow is currently limited to contracts in `RETURNED_WITH_NOTES`.
- The backend returns the latest persisted revision only.
- Flutter must not fabricate or merge an older revision with newer backend data.
- The response must include the latest revision number required later by RNT-03 resubmission.
- The latest tenant return notes must be returned as read-only context.
- Historical tenant notes and older revisions remain preserved by the backend.
- The tenant is not editable or replaceable through RNT-02.
- Landlord identity is derived from the authenticated session and is not editable.
- Contract lifecycle eligibility and edit permission remain backend-authoritative.

##### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "RENTAL_CONTRACT_EDIT_LOADED",
  "message": "Contract edit data loaded successfully.",
  "data": {
    "contractId": "rental-contract-001",
    "displayId": "RNT-1001",
    "status": "RETURNED_WITH_NOTES",
    "revisionNumber": 2,
    "contract": {
      "contractName": "Apartment 12 Rental",
      "startDate": "2026-09-01",
      "endDate": "2027-08-31",
      "monthlyRent": 450,
      "paymentFrequencyMonths": 1,
      "description": "Training rental contract.",
      "terms": "Simulated rental terms.",
      "notes": "Landlord contract notes.",
      "upfront": {
        "received": true,
        "amount": 900
      }
    },
    "property": {
      "name": "Al Yasmeen Apartment",
      "type": "APARTMENT",
      "governorate": "Amman",
      "cityArea": "Khalda",
      "detailedAddress": "Training address only",
      "buildingNumber": "12",
      "floorNumber": "3",
      "unitNumber": "12",
      "rooms": 3,
      "bathrooms": 2,
      "approximateAreaSqM": 130,
      "furnished": false,
      "description": "Synthetic property used for the training project."
    },
    "calculatedPreview": {
      "scheduledPaymentAmount": 450,
      "fullMonthsCovered": 2,
      "remainderAmount": 0
    },
    "latestTenantReturn": {
      "revisionNumber": 2,
      "notes": "Please correct the property floor information.",
      "returnedAt": "2026-08-10T12:10:00Z"
    },
    "permissions": {
      "canEdit": true
    }
  }
}
```

##### Edit Data Rules

- `revisionNumber` is the landlord's latest known backend revision and must be preserved in the RNT-02 draft.
- RNT-03 sends that value as `expectedRevisionNumber` when resubmitting.
- `latestTenantReturn.notes` is read-only and must never be copied automatically into the landlord's contract `notes` field.
- Contract fields and property fields are prefilled from the latest authoritative revision.
- `scheduledPaymentAmount`, `fullMonthsCovered`, and `remainderAmount` are backend-calculated preview values.
- Flutter may calculate equivalent values for immediate form feedback, but backend values remain authoritative.
- If the landlord changes Monthly Rent, Payment Frequency, Upfront Amount, or related fields, the final authoritative values are recalculated during resubmission.
- The current approved payment frequencies remain `1`, `3`, and `6` months only.
- No partial payment, overpayment, payment splitting, interest, penalties, or late-fee behavior may be introduced.
- If the upfront amount does not map to an exact whole-month coverage value, Flutter must not invent how the remainder is applied.
- The unresolved upfront-remainder policy remains backend/business-decision pending.

##### Offline and Stale-Data Rule

RNT-02 edit mode must not treat stale cached contract data as authoritative editable state.

If the latest editable revision cannot be confirmed from the backend:

- Flutter may show previously loaded information only as non-authoritative read-only context where appropriate.
- Review / resubmit must remain unavailable until the latest editable revision is confirmed.
- Flutter must refresh when the backend reports that the contract revision or lifecycle state has changed.

##### Expected Edit Load Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_CONTRACT_EDIT_FORBIDDEN` | User is not the contract landlord or cannot edit |
| `404 Not Found` | `RENTAL_CONTRACT_NOT_FOUND` | Contract does not exist |
| `409 Conflict` | `RENTAL_CONTRACT_EDIT_STATE_CONFLICT` | Contract is no longer in an editable returned state |
| `503 Service Unavailable` | `RENTAL_CONTRACT_EDIT_UNAVAILABLE` | Latest editable revision cannot currently be loaded |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---
#### Resubmit Returned Contract

```http
PATCH /api/rentals/contracts/:contractId/resubmit
```

Used when the tenant returned the current contract with notes and the landlord has reviewed a corrected revision in RNT-03.

##### Request Headers

```http
Authorization: Bearer <access-token>
Idempotency-Key: <unique-request-identifier>
Content-Type: application/json
```

##### Request Body

The editable contract/property/payment fields follow the same shape as initial creation and include the landlord's latest known revision:

```json
{
  "expectedRevisionNumber": 2,
  "contractName": "Apartment 12 Rental",
  "startDate": "2026-09-01",
  "endDate": "2027-08-31",
  "monthlyRent": 450,
  "paymentFrequencyMonths": 1,
  "description": "Updated training rental contract.",
  "terms": "Updated simulated rental terms.",
  "notes": "Updated after tenant feedback.",
  "upfront": {
    "received": true,
    "amount": 900
  },
  "property": {
    "name": "Al Yasmeen Apartment",
    "type": "APARTMENT",
    "governorate": "Amman",
    "cityArea": "Khalda",
    "detailedAddress": "Training address only",
    "buildingNumber": "12",
    "floorNumber": "3",
    "unitNumber": "12",
    "rooms": 3,
    "bathrooms": 2,
    "approximateAreaSqM": 130,
    "furnished": false,
    "description": "Synthetic property used for the training project."
  }
}
```

##### Resubmit Rules

- Only the contract landlord may resubmit.
- The contract must currently be eligible for landlord revision.
- `expectedRevisionNumber` must match the latest persisted revision.
- The backend recalculates the complete authoritative schedule.
- A successful resubmit creates a new revision; prior revisions and tenant notes remain historical.
- The contract returns to `WAITING_FOR_TENANT_REVIEW`.
- The linked tenant is notified through the future Notifications contract.
- Which material field changes require renewed tenant approval after other lifecycle stages remains an open business decision.
- The current resubmit endpoint is for the approved `RETURNED_WITH_NOTES -> WAITING_FOR_TENANT_REVIEW` workflow only.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_CONTRACT_RESUBMITTED",
  "message": "Contract updated and sent to the tenant for review.",
  "data": {
    "contractId": "rental-contract-001",
    "status": "WAITING_FOR_TENANT_REVIEW",
    "revisionNumber": 3,
    "scheduledPaymentAmount": 450,
    "updatedAt": "2026-08-10T11:00:00Z"
  }
}
```

##### Expected Resubmit Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_RENTAL_CONTRACT_REVISION` | Invalid revised data |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_CONTRACT_RESUBMIT_FORBIDDEN` | User is not the authorized landlord |
| `404 Not Found` | `RENTAL_CONTRACT_NOT_FOUND` | Contract does not exist |
| `409 Conflict` | `RENTAL_REVISION_CONFLICT` | Submitted revision is stale |
| `409 Conflict` | `RENTAL_CONTRACT_STATE_CONFLICT` | Contract is no longer eligible for resubmit |
| `422 Unprocessable Entity` | `RENTAL_CONTRACT_VALIDATION_FAILED` | Revised business data failed validation |
| `500 Internal Server Error` | Stable server code | Resubmit failed |

---

### RNT-05 Tenant Verification Request

#### Read Tenant Verification Request

```http
GET /api/rentals/link-requests/:requestId
```

Returns a safe contract summary and the account identity that used the Contract Code.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_LINK_REQUEST_LOADED",
  "message": "Tenant verification request loaded successfully.",
  "data": {
    "requestId": "rental-link-request-001",
    "contractId": "rental-contract-001",
    "contractDisplayId": "RNT-1001",
    "contractName": "Apartment 12 Rental",
    "propertyName": "Al Yasmeen Apartment",
    "requester": {
      "userId": "user-tenant-001",
      "username": "tenant.demo",
      "fullName": "Demo Tenant",
      "initials": "DT"
    },
    "status": "PENDING",
    "requestedAt": "2026-08-10T09:20:00Z",
    "permissions": {
      "canApprove": true,
      "canReject": true
    }
  }
}
```

##### Rules

- Only the contract landlord may read the verification request.
- The backend must authorize both request ownership and access to the related contract.
- The response includes only identity information required for the landlord's verification decision.
- `requester.username` is the account identifier the landlord is approving or rejecting.
- `requester.fullName` and `requester.initials` are safe display fields only and do not represent government or national-identity verification.
- The RNT-05 response does not require or expose a real profile photo, `Verified ID`, national number, OTP state, SMS state, or email-verification state.
- The tenant candidate still has no contract visibility at this stage.
- The Contract Code value is not required in the RNT-05 response and must not be fabricated by Flutter.
- The safe contract context is limited to the fields defined in this response, including `contractId`, `contractDisplayId`, `contractName`, and `propertyName`.
- `requestedAt` is backend-authoritative.
- `permissions.canApprove` and `permissions.canReject` are backend-authoritative.
- A processed request must not return actionable decision permissions.
- Processed requests remain read-only where historical access is allowed.

##### Expected Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session is missing or expired |
| `403 Forbidden` | `RENTAL_LINK_REQUEST_FORBIDDEN` | User is not authorized to read this verification request |
| `404 Not Found` | `RENTAL_LINK_REQUEST_NOT_FOUND` | Verification request does not exist |
| `503 Service Unavailable` | `RENTAL_LINK_REQUEST_UNAVAILABLE` | Verification request cannot currently be loaded |
| `500 Internal Server Error` | Stable server code | Unexpected verification-request read failure |

Read failures must not expose requester or contract information when authorization has not been established.

---

#### Approve Tenant Verification

```http
PATCH /api/rentals/link-requests/:requestId/approve
```

No request body is required.

The landlord approves the persisted requester account associated with the verification request.

Flutter must not submit a tenant user ID, username, identity claim, or replacement requester value in the approval request.

##### Approval Rules

The backend must atomically:

1. Authenticate and authorize the contract landlord.
2. Load the latest request state.
3. Verify the request is still `PENDING`.
4. Verify the contract is still eligible for tenant linking.
5. Link the approved requester as the contract tenant.
6. Mark the verification request `APPROVED`.
7. Make the Contract Code unusable for successful linking.
8. Move the contract to `WAITING_FOR_TENANT_REVIEW`.
9. Create audit information.
10. Create/queue the future in-app notification state.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_TENANT_VERIFIED",
  "message": "Tenant verified successfully.",
  "data": {
    "requestId": "rental-link-request-001",
    "contractId": "rental-contract-001",
    "requestStatus": "APPROVED",
    "contractStatus": "WAITING_FOR_TENANT_REVIEW",
    "tenant": {
      "userId": "user-tenant-001",
      "username": "tenant.demo",
      "fullName": "Demo Tenant"
    }
  }
}
```

---

#### Reject Tenant Verification

```http
PATCH /api/rentals/link-requests/:requestId/reject
```

##### Request Body

```json
{
  "reason": "This is not the intended tenant account."
}
```

`reason` is optional in the current mobile scope.

##### Rejection Rules

- Only the landlord may reject.
- Only a current `PENDING` request may be rejected.
- `reason` is optional.
- If `reason` is supplied, the backend should normalize surrounding whitespace and apply the approved general text-safety rules.
- No RNT-05-specific maximum reason length is approved in this contract.
- Flutter must not invent a maximum length that is not documented here.
- Rejection does not link the requester.
- The requester must not gain contract visibility.
- The decision is auditable.
- Code reuse/regeneration behavior after rejection remains part of the unresolved Contract Code policy and must not be silently implemented.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_TENANT_VERIFICATION_REJECTED",
  "message": "Tenant verification request rejected.",
  "data": {
    "requestId": "rental-link-request-001",
    "contractId": "rental-contract-001",
    "requestStatus": "REJECTED",
    "contractStatus": "TENANT_VERIFICATION_REJECTED"
  }
}
```

##### Expected Verification Mutation Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_LINK_REQUEST_DECISION_FORBIDDEN` | User is not the contract landlord |
| `404 Not Found` | `RENTAL_LINK_REQUEST_NOT_FOUND` | Request does not exist |
| `409 Conflict` | `RENTAL_LINK_REQUEST_ALREADY_PROCESSED` | Request is no longer pending |
| `409 Conflict` | `RENTAL_LINK_REQUEST_STATE_CONFLICT` | Latest contract state blocks the decision |
| `503 Service Unavailable` | `RENTAL_LINK_REQUEST_DECISION_UNAVAILABLE` | Decision service is temporarily unavailable |
| `500 Internal Server Error` | Stable server code | Decision failed |

After `RENTAL_LINK_REQUEST_ALREADY_PROCESSED` or `RENTAL_LINK_REQUEST_STATE_CONFLICT`, Flutter must reload `GET /api/rentals/link-requests/:requestId` and render the latest authoritative request state instead of guessing which decision won.

Flutter must prevent a second local Approve / Reject action while one decision mutation is in progress.

No RNT-05-specific `Idempotency-Key` header is introduced by the current approved contract. Backend latest-state validation, transaction boundaries, and processed-request conflict protection remain mandatory.

---


### RNT-06 Tenant Contract Review

RNT-06 is the verified linked tenant's authoritative review surface.

The tenant reaches this screen only after the landlord has approved the tenant-link username in RNT-05 and the contract has moved to `WAITING_FOR_TENANT_REVIEW`.

RNT-06 must render the latest backend-authoritative contract revision. Flutter must not rebuild the contract from an editable landlord draft and must not recalculate the persisted payment schedule.

#### Read Tenant Review

```http
GET /api/rentals/contracts/:contractId/review
```

Returns the latest complete reviewable contract revision to the successfully verified linked tenant.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_CONTRACT_REVIEW_LOADED",
  "message": "Contract review loaded successfully.",
  "data": {
    "contractId": "rental-contract-001",
    "displayId": "RNT-1001",
    "contractName": "Apartment 12 Rental",
    "status": "WAITING_FOR_TENANT_REVIEW",
    "revisionNumber": 2,
    "landlord": {
      "userId": "user-landlord-001",
      "fullName": "Demo Landlord"
    },
    "description": "Updated training rental contract.",
    "startDate": "2026-09-01",
    "endDate": "2027-08-31",
    "monthlyRent": 450,
    "paymentFrequencyMonths": 1,
    "scheduledPaymentAmount": 450,
    "upfront": {
      "received": true,
      "amount": 900,
      "fullMonthsCovered": 2,
      "remainderAmount": 0,
      "firstDeductionDate": "2026-11-01"
    },
    "terms": "Updated simulated rental terms.",
    "notes": "Updated after tenant feedback.",
    "property": {
      "name": "Al Yasmeen Apartment",
      "type": "APARTMENT",
      "governorate": "Amman",
      "cityArea": "Khalda",
      "detailedAddress": "Training address only",
      "buildingNumber": "12",
      "floorNumber": "3",
      "unitNumber": "12",
      "rooms": 3,
      "bathrooms": 2,
      "approximateAreaSqM": 130,
      "furnished": false,
      "description": "Synthetic property used for the training project."
    },
    "schedule": [
      {
        "sequence": 1,
        "periodStart": "2026-11-01",
        "periodEnd": "2026-11-30",
        "scheduledDate": "2026-11-01",
        "amount": 450,
        "status": "SCHEDULED"
      }
    ],
    "revisionHistory": [
      {
        "revisionNumber": 1,
        "submittedAt": "2026-08-10T10:00:00Z",
        "tenantDecision": "RETURNED_WITH_NOTES",
        "tenantNotes": "Please correct the property floor information.",
        "decidedAt": "2026-08-10T12:10:00Z"
      }
    ],
    "permissions": {
      "canApprove": true,
      "canReturnWithNotes": true
    }
  }
}
```

##### Returned Review Fields

- `contractId`: Internal contract identifier.
- `displayId`: Backend-generated user-facing contract identifier.
- `contractName`: Contract display name created by the landlord.
- `status`: Current backend-authoritative contract lifecycle status.
- `revisionNumber`: Latest persisted revision currently displayed to the tenant.
- `landlord`: Safe landlord display identity for this contract relationship.
- `description`: Latest contract description from the current revision.
- `startDate`: Current revision start date.
- `endDate`: Current revision end date.
- `monthlyRent`: Current revision simulated monthly rent.
- `paymentFrequencyMonths`: Backend-authoritative frequency. Supported values remain `1`, `3`, or `6`.
- `scheduledPaymentAmount`: Backend-calculated scheduled amount for the configured frequency.
- `upfront`: Backend-authoritative upfront and coverage result.
- `terms`: Latest contract terms.
- `notes`: Latest landlord contract notes. This field is not the tenant's Return-With-Notes message.
- `property`: Complete latest property snapshot belonging to this revision.
- `schedule`: Persisted backend-authoritative simulated payment schedule for this revision.
- `revisionHistory`: Prior revision decision summaries visible to the linked tenant.
- `permissions`: Backend-calculated actions for the current authenticated tenant and latest persisted state.

##### Property Rules

- The tenant must be able to review the same material property information included in the landlord's latest submitted revision.
- The RNT-06 property snapshot therefore includes:
  - `name`
  - `type`
  - `governorate`
  - `cityArea`
  - `detailedAddress`
  - `buildingNumber`
  - `floorNumber`
  - `unitNumber`
  - `rooms`
  - `bathrooms`
  - `approximateAreaSqM`
  - `furnished`
  - `description`
- Property images are not part of the approved RNT-06 contract.
- `PREMIUM UNIT`, security-deposit data, grace-period data, legal-ID verification, and other designer-only fields must not be fabricated by Flutter or NestJS.

##### Schedule Rules

- `schedule` is authoritative persisted backend data.
- RNT-06 must not reuse the RNT-03 local `RentalSchedulePreview` calculation as the source of truth.
- Flutter may collapse the schedule visually, for example by showing the first three rows with a `VIEW FULL SCHEDULE` action.
- Collapsing or expanding schedule rows is presentation-only.
- Flutter must not modify the returned dates, amounts, sequence values, or statuses.
- A non-zero upfront remainder remains subject to the preserved open business decision.
- RNT-06 must display the backend result and must not invent a remainder-distribution policy.

##### Revision History Schema

Each `revisionHistory` item contains:

| Field | Type | Description |
|---|---|---|
| `revisionNumber` | Integer | Prior persisted contract revision |
| `submittedAt` | String | Timestamp when that revision was submitted to the tenant |
| `tenantDecision` | String | Tenant decision for that prior revision |
| `tenantNotes` | String or Null | Tenant Return-With-Notes text when applicable |
| `decidedAt` | String or Null | Timestamp when the tenant processed that revision |

Supported `tenantDecision` values for revision-history items:

- `APPROVED`
- `RETURNED_WITH_NOTES`

`revisionHistory` contains prior revisions only and is ordered newest prior revision first.

The currently displayed revision is represented by top-level `revisionNumber` and is not duplicated inside `revisionHistory`.

The backend must preserve historical revisions and tenant notes.

Flutter must not fabricate revision history from locally cached drafts.

##### Review Access and State Rules

- Only the verified linked tenant may access the tenant-review endpoint.
- The latest persisted revision must be returned.
- A tenant candidate whose username has not been approved in RNT-05 must receive no contract data.
- Contract Code knowledge alone never grants RNT-06 access.
- The authenticated tenant must be authorized against the contract relationship on every request.
- A current `WAITING_FOR_TENANT_REVIEW` response may expose tenant decision permissions.
- Previously processed reviews may remain readable where history access is allowed, but must be read-only.
- For processed states, `permissions.canApprove` and `permissions.canReturnWithNotes` must be `false`.
- The response revision number is the revision the tenant must send back when approving or returning the contract.
- Flutter must not use an older cached revision for a decision after an authoritative refresh reports a newer revision.
- If structurally inconsistent protected data is returned, Flutter must not continue with Approve or Return actions.

##### Expected Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_REVIEW_FORBIDDEN` | User is not the verified linked tenant |
| `404 Not Found` | `RENTAL_CONTRACT_NOT_FOUND` | Contract does not exist |
| `503 Service Unavailable` | `RENTAL_REVIEW_UNAVAILABLE` | Latest review data cannot currently be loaded |
| `500 Internal Server Error` | Stable server code | Unexpected tenant-review read failure |

Authorization and not-found failures must not expose protected contract, property, schedule, landlord, or revision-history data.

---

#### Approve Contract

```http
PATCH /api/rentals/contracts/:contractId/approve
```

##### Request Body

```json
{
  "revisionNumber": 2
}
```

##### Approval Rules

- Only the verified linked tenant may approve.
- The submitted `revisionNumber` must equal the latest persisted reviewable revision.
- The contract must still be `WAITING_FOR_TENANT_REVIEW`.
- Approval applies only to the revision identified by `revisionNumber`.
- Approval is final tenant approval for the current approved workflow.
- The backend updates the contract to `APPROVED`.
- The backend must not automatically implement the unresolved start-date activation policy merely because approval succeeded.
- Schedule, revision history, contract history, and audit state must remain consistent.
- Duplicate approval must not create a second tenant decision.
- Flutter must block a second local Approve / Return action while a tenant-review decision mutation is already in progress.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_CONTRACT_APPROVED",
  "message": "Contract approved successfully.",
  "data": {
    "contractId": "rental-contract-001",
    "status": "APPROVED",
    "revisionNumber": 2,
    "approvedAt": "2026-08-10T12:00:00Z"
  }
}
```

##### Successful Mobile Behavior

After a successful approval:

- RNT-06 becomes processed/read-only.
- The current contract status becomes `APPROVED`.
- RNT-07 becomes the primary contract workspace.
- Flutter must not locally convert `APPROVED` to `READY_TO_START` or `ACTIVE`.
- RNT-01 must reflect the latest authoritative contract state after refresh or temporary synchronized mock handling.

---

#### Return Contract with Notes

```http
PATCH /api/rentals/contracts/:contractId/return
```

##### Request Body

```json
{
  "revisionNumber": 2,
  "notes": "Please correct the property floor information."
}
```

##### Return Rules

- Only the verified linked tenant may return the current review.
- `notes` is required.
- `notes` must contain meaningful non-whitespace text.
- The backend applies the approved general text normalization and safety rules.
- No RNT-06-specific maximum note length is approved in this contract.
- Flutter must not invent a fixed maximum length that is not documented.
- The submitted `revisionNumber` must still be the latest reviewable revision.
- The contract must still be `WAITING_FOR_TENANT_REVIEW`.
- A successful return moves the contract to `RETURNED_WITH_NOTES`.
- The returned note is associated with the specific revision that the tenant reviewed.
- The landlord may then edit RNT-02 and resubmit through RNT-03.
- The returned notes and revision remain historical.
- A later landlord resubmission creates a newer revision and requires the tenant to review the latest revision again.
- Flutter must block a second local Approve / Return action while a tenant-review decision mutation is already in progress.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_CONTRACT_RETURNED",
  "message": "Contract returned to the landlord with notes.",
  "data": {
    "contractId": "rental-contract-001",
    "status": "RETURNED_WITH_NOTES",
    "revisionNumber": 2,
    "returnedAt": "2026-08-10T12:10:00Z"
  }
}
```

##### Successful Mobile Behavior

After a successful return:

- RNT-06 becomes processed/read-only for that revision.
- The current contract status becomes `RETURNED_WITH_NOTES`.
- The tenant is returned to Rentals Home.
- The landlord receives the Returned-With-Notes workflow through RNT-01 / RNT-02.
- RNT-03 must resubmit a new revision before the tenant receives another actionable RNT-06 review.

---

#### Tenant Review Conflict and Failure Handling

##### Expected Tenant Review Mutation Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_RENTAL_REVIEW_DECISION` | Invalid decision data or Return-With-Notes text |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_REVIEW_FORBIDDEN` | User is not the verified linked tenant |
| `404 Not Found` | `RENTAL_CONTRACT_NOT_FOUND` | Contract does not exist |
| `409 Conflict` | `RENTAL_REVIEW_ALREADY_PROCESSED` | Review is no longer pending |
| `409 Conflict` | `RENTAL_REVISION_CONFLICT` | Tenant is acting on an outdated revision |
| `409 Conflict` | `RENTAL_CONTRACT_STATE_CONFLICT` | Latest contract state blocks the action |
| `503 Service Unavailable` | `RENTAL_REVIEW_DECISION_UNAVAILABLE` | Tenant-review decision service is temporarily unavailable |
| `500 Internal Server Error` | Stable server code | Review action failed |

After:

- `RENTAL_REVIEW_ALREADY_PROCESSED`
- `RENTAL_REVISION_CONFLICT`
- `RENTAL_CONTRACT_STATE_CONFLICT`

Flutter must reload:

```http
GET /api/rentals/contracts/:contractId/review
```

and replace the displayed tenant-review state with the latest authoritative response.

For `RENTAL_REVISION_CONFLICT`, the mobile user message is:

```text
A newer contract revision is available. Review the latest version.
```

Flutter must not guess whether another decision succeeded and must not continue to display stale action permissions after a conflict.

No RNT-06-specific `Idempotency-Key` header is introduced by the current approved contract.

Backend latest-state validation, revision matching, transaction boundaries, audit state, and processed-review conflict protection remain mandatory.

---

### RNT-07 Contract Details

#### Read Contract Details

```http
GET /api/rentals/contracts/:contractId
```

Returns the complete authorized contract relationship and backend-calculated current actions.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_CONTRACT_LOADED",
  "message": "Contract details loaded successfully.",
  "data": {
    "contractId": "rental-contract-001",
    "displayId": "RNT-1001",
    "contractName": "Apartment 12 Rental",
    "role": "LANDLORD",
    "status": "ACTIVE",
    "revisionNumber": 2,
    "landlord": {
      "userId": "user-landlord-001",
      "fullName": "Demo Landlord"
    },
    "tenant": {
      "userId": "user-tenant-001",
      "fullName": "Demo Tenant"
    },
    "property": {},
    "startDate": "2026-09-01",
    "endDate": "2027-08-31",
    "monthlyRent": 450,
    "paymentFrequencyMonths": 1,
    "scheduledPaymentAmount": 450,
    "upfront": {},
    "schedule": [],
    "termination": null,
    "permissions": {
      "canEdit": false,
      "canRequestTermination": true,
      "canReviewTermination": false
    }
  }
}
```

##### Detail Rules

- Only the linked landlord or linked tenant may view protected contract details.
- Pre-agreement contract responses may omit payment and termination sections when they are not applicable.
- Backend-calculated permissions determine allowed actions.
- `TERMINATION_REQUESTED` does not mean unilateral termination; the contract remains effective according to the approved current state until the other party approves.
- Terminated and expired contracts are historical read-only records.
- Historical records must not be deleted by termination.
- Contract Details, Latest Payments, and Contract History are independent read boundaries so a safe supplemental Payments or History failure does not discard successfully authorized main contract data.
- Authentication, authorization, or not-found failures from any protected RNT-07 boundary must hide protected contract data rather than leaving stale protected content visible.

---

#### Read Latest Rental Payments

```http
GET /api/rentals/contracts/:contractId/payments?limit=6
```

The initial mobile contract uses `limit=6`.

This boundary supports PAY-010 through PAY-013 from the approved business baseline:

- Latest means payment records, not calendar months.
- The rule applies equally to 1-, 3-, and 6-month rental payment frequencies.
- Records are returned newest first.
- Every returned row contains the payment number/reference, covered period, due date, amount, status, and mock payment date/time when available.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_PAYMENTS_LOADED",
  "message": "Rental payment records loaded successfully.",
  "data": {
    "contractId": "rental-contract-001",
    "payments": [
      {
        "paymentId": "rental-payment-006",
        "paymentNumber": "RNT-1001-P006",
        "sequence": 6,
        "periodStart": "2027-04-01",
        "periodEnd": "2027-04-30",
        "scheduledDate": "2027-04-01",
        "amount": 450,
        "status": "PAID",
        "transactionId": "transaction-006",
        "paidAt": "2027-04-01T10:30:00Z"
      }
    ]
  }
}
```

##### Returned Payment Fields

| Field | Type | Required | Meaning |
|---|---|---|---|
| `paymentId` | String | Yes | Internal backend payment-record identifier. Used for object identity and future MOB-11 navigation. |
| `paymentNumber` | String | Yes | Backend-authoritative user-facing simulated payment number/reference. It is not derived by Flutter from `paymentId` or `sequence`. |
| `sequence` | Integer | Yes | Positive schedule/order position for the persisted payment record. |
| `periodStart` | ISO Date | Yes | Start of the rental period covered by this payment record. |
| `periodEnd` | ISO Date | Yes | End of the rental period covered by this payment record. Must not precede `periodStart`. |
| `scheduledDate` | ISO Date | Yes | Backend-authoritative due date for the payment. |
| `amount` | Number | Yes | Fixed positive simulated amount for this payment record. |
| `status` | String | Yes | Backend-authoritative rental payment status from the approved status catalogue below. |
| `transactionId` | String or Null | No | Related simulated transaction identifier when one exists. Used for navigation to the implemented MOB-10 Transaction Details screen. |
| `paidAt` | ISO Date-Time or Null | No | Backend-authoritative successful mock payment timestamp when available. It must never be fabricated from `scheduledDate`. |

##### Supported Rental Payment Statuses

| API Value | Business Meaning |
|---|---|
| `SCHEDULED` | The business-baseline `Upcoming` state: the payment is scheduled for a future due date. |
| `DUE` | The scheduled due date has arrived and the payment has not yet completed. |
| `PROCESSING` | A simulated payment attempt is being processed. |
| `PAID` | The simulated payment completed successfully. |
| `FAILED` | The simulated payment attempt did not complete successfully. |
| `RETRYING` | A new simulated payment attempt is in progress. |
| `OVERDUE` | The due date passed without successful completion; no fee is added. |

`SCHEDULED` is the API wire value used for the business concept named `Upcoming`.
The API does not introduce a second `UPCOMING` wire value.

##### Payment Rules

- The response contains at most six records for the initial RNT-07 request.
- Results are returned newest first.
- The latest section represents payment records, not calendar months.
- The same latest-six rule applies to 1-, 3-, and 6-month payment frequencies.
- `paymentId` and `paymentNumber` serve different purposes and must not be substituted for one another.
- `paymentNumber` must be non-empty and backend-authoritative.
- `sequence` must be a positive integer.
- `amount` must be positive.
- `periodEnd` must be on or after `periodStart`.
- `paidAt` is optional and, for the current initial contract, may be present only when `status` is `PAID`.
- Flutter must not infer or manufacture `paidAt` from the due/scheduled date.
- `DUE` is distinct from `OVERDUE`.
- `OVERDUE` never changes the scheduled amount and never adds a penalty, fee, or interest.
- No payment item may expose partial-payment, overpayment, payment-splitting, penalty, late-fee, or interest actions.
- `transactionId` remains null when no related simulated transaction exists.
- RNT-07 retains `paymentId` for navigation to the implemented MOB-11 Payment Details screen.
- RNT-07 retains `transactionId` for navigation to the implemented MOB-10 Transaction Details screen when a related transaction exists.
- MOB-10 now consumes the approved shared `GET /api/transactions/:transactionId` contract defined in Section 6.5.
- MOB-11 now consumes the approved shared `GET /api/payments/:paymentId` contract defined in Section 6.5. RNT-07 does not invent a separate payment-detail route or response schema.

---

#### Read Contract History

```http
GET /api/rentals/contracts/:contractId/history
```

Returns an auditable timeline of contract changes that the current user is authorized to see.

History may include:

- Contract creation.
- Tenant-link request and landlord decision.
- Tenant review approval or return.
- Contract revisions/resubmissions.
- Status changes.
- Termination requests and decisions.
- Simulated payment-status references where appropriate.

A history endpoint must not reveal security-sensitive audit metadata or another user's unrelated activity.

##### Common Contract Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_CONTRACT_FORBIDDEN` | User is not an authorized contract party |
| `404 Not Found` | `RENTAL_CONTRACT_NOT_FOUND` | Contract does not exist |
| `503 Service Unavailable` | `RENTAL_CONTRACT_UNAVAILABLE` | Temporary read failure |
| `500 Internal Server Error` | Stable server code | Unexpected backend failure |

---

### RNT-08 Request Contract Termination

```http
POST /api/rentals/contracts/:contractId/termination-requests
```

Creates a mutual-termination request.

##### Request Headers

```http
Authorization: Bearer <access-token>
Idempotency-Key: <unique-request-identifier>
Content-Type: application/json
```

##### Request Body

```json
{
  "reason": "The parties want to end the simulated rental relationship early."
}
```

##### Rules

- Only the linked landlord or linked tenant may request termination.
- The authenticated requester identity comes from the JWT context; Flutter must not submit a requester user ID.
- The contract must be in an eligible state and the backend must revalidate the latest persisted termination permission/state before creating the request.
- `reason` is required and must contain meaningful non-whitespace text.
- The backend applies approved general text normalization/safety rules and any backend-configured limits.
- No RNT-08-specific fixed reason-length limit is approved for Flutter; the client must not hardcode one.
- Only one effective pending termination request may exist for the contract.
- The requester cannot unilaterally terminate the contract.
- Creating the request does not stop future scheduled payments.
- The contract remains active/effective according to its current approved behavior while the request is pending.
- The backend records requester identity, contextual role, normalized reason, and timestamp.
- RNT-08 does not submit an effective termination date.
- If the other party later approves in RNT-09, `effectiveAt` is generated by the backend from the server-side approval timestamp inside the termination-decision transaction. Flutter does not select or submit this value.
- RNT-08 does not introduce a fee, penalty, settlement, legal-signature, or digital-signature field.
- Retrying the same unresolved intentional termination request must reuse the same `Idempotency-Key`.
- A distinct intentional termination submission, including a deliberately changed reason, must use a new `Idempotency-Key`.
- Backend duplicate-pending-request protection remains mandatory even when the client disables duplicate in-flight submission.

##### Successful Response

```http
201 Created
```

```json
{
  "success": true,
  "code": "RENTAL_TERMINATION_REQUEST_CREATED",
  "message": "Termination request sent. The contract remains active pending the other party's decision.",
  "data": {
    "requestId": "rental-termination-001",
    "contractId": "rental-contract-001",
    "status": "PENDING",
    "contractStatus": "TERMINATION_REQUESTED",
    "requestedByRole": "LANDLORD",
    "requestedAt": "2026-08-10T13:00:00Z"
  }
}
```

##### Expected Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_TERMINATION_REQUEST` | Missing or invalid reason |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_TERMINATION_REQUEST_FORBIDDEN` | User cannot request termination |
| `404 Not Found` | `RENTAL_CONTRACT_NOT_FOUND` | Contract does not exist |
| `409 Conflict` | `RENTAL_TERMINATION_ALREADY_PENDING` | Pending request already exists |
| `409 Conflict` | `RENTAL_TERMINATION_STATE_CONFLICT` | Contract is not currently eligible |
| `500 Internal Server Error` | Stable server code | Request creation failed |

##### RNT-08 Flutter Alignment

- The mobile route is `/rentals/:contractId/termination/request`.
- RNT-08 reuses the authoritative `GET /api/rentals/contracts/:contractId` contract context; no new RNT-08-specific read endpoint is introduced.
- The client uses backend-returned `canRequestTermination` and current pending-termination state to decide whether the request form may be shown.
- Authentication, authorization, and not-found failures must not expose protected contract context.
- Flutter normalizes surrounding whitespace before submitting `reason`.
- Whitespace-only reasons are rejected before the mutation boundary, while backend validation remains authoritative.
- Flutter prevents duplicate in-flight submissions.
- Retryable unresolved submissions retain the same pending command and `Idempotency-Key`.
- A deliberately changed reason creates a distinct intentional submission with a new `Idempotency-Key`.
- A successful response is accepted only when it matches the current `contractId`, returns request status `PENDING`, and returns contract status `TERMINATION_REQUESTED`.
- Successful temporary mock synchronization updates the current requester's local contract state only.
- The requester-side Flutter mock must not fabricate the other party's `TERMINATION_REQUEST` Needs Attention item or `canReviewTermination` permission.
- The other party's review availability remains backend-authoritative and belongs to RNT-09.
- `RENTAL_TERMINATION_ALREADY_PENDING` and `RENTAL_TERMINATION_STATE_CONFLICT` require authoritative state recovery rather than another blind create attempt.
- Creating the request does not mean the contract is terminated.

---

### RNT-09 Review Contract Termination

RNT-09 is the other-party review boundary for a pending mutual-termination request.

The mobile route is:

```text
/rentals/:contractId/termination/:requestId/review
```

RNT-09 reuses the existing authorized Contract Details read boundary for contract context:

```http
GET /api/rentals/contracts/:contractId
```

The termination-request read itself remains contract-scoped.

The route contains both `contractId` and `requestId`; Flutter must verify that the authoritative termination request returned for the contract has the exact same `requestId` before it displays actionable protected decision content or submits a decision.

---

#### Read Current Termination Request

```http
GET /api/rentals/contracts/:contractId/termination-request
```

Returns the current or latest termination request visible to an authorized contract party.

##### Successful Pending Response

```json
{
  "success": true,
  "code": "RENTAL_TERMINATION_REQUEST_LOADED",
  "message": "Termination request loaded successfully.",
  "data": {
    "requestId": "rental-termination-001",
    "contractId": "rental-contract-001",
    "status": "PENDING",
    "requester": {
      "userId": "user-landlord-001",
      "role": "LANDLORD",
      "fullName": "Demo Landlord"
    },
    "reason": "The parties want to end the simulated rental relationship early.",
    "requestedAt": "2026-08-10T13:00:00Z",
    "decision": null,
    "permissions": {
      "canApprove": true,
      "canReject": true
    }
  }
}
```

##### Returned Request Fields

| Field | Type | Description |
|---|---|---|
| `requestId` | String | Backend termination-request identifier. Must match the RNT-09 route `requestId` before actions are enabled. |
| `contractId` | String | Related rental contract identifier. Must match the route `contractId`. |
| `status` | String | Current request status: `PENDING`, `APPROVED`, or `REJECTED`. |
| `requester` | Object | Safe requester identity and contextual contract role. |
| `reason` | String | Normalized termination reason submitted in RNT-08. |
| `requestedAt` | ISO Date-Time | Backend-authoritative request timestamp. |
| `decision` | Object or Null | Decision information for a processed request; `null` while Pending. |
| `permissions` | Object | Backend-calculated RNT-09 decision permissions for the current authenticated user. |

##### Request Status Values

- `PENDING`
- `APPROVED`
- `REJECTED`

##### Decision Object

For a processed request, `decision` may contain:

```json
{
  "status": "APPROVED",
  "decidedAt": "2026-08-10T13:20:00Z",
  "note": null,
  "effectiveAt": "2026-08-10T13:20:00Z"
}
```

Decision rules:

- `decision.status` is `APPROVED` or `REJECTED`.
- `decidedAt` is backend-authoritative.
- `note` is optional and is primarily relevant to a Reject decision.
- `effectiveAt` is present for an approved termination and is backend-generated.
- `effectiveAt` must be `null` or omitted for a rejected request.
- The current contract does not require a separate decision-actor field in this mobile response.

##### Read and Permission Rules

- Only an authenticated linked landlord or linked tenant with object-level access may read the termination request.
- The backend must verify access to both the contract and the termination request.
- The requester may read the request where historical/current access is allowed, but must receive:
  - `canApprove: false`
  - `canReject: false`
- The linked non-requesting party may receive `canApprove: true` and `canReject: true` only while the request is still `PENDING` and the latest contract state permits a decision.
- An `APPROVED` or `REJECTED` request is read-only and must return no actionable decision permissions.
- Flutter must not infer decision permission from the request status alone.
- The requester cannot review their own request.
- A route/request identity mismatch is treated by Flutter as inconsistent or stale protected state; no mutation may be submitted from that state.
- Protected request data must not remain visible after an authentication, authorization, or not-found failure.

##### Expected Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_TERMINATION_REQUEST_FORBIDDEN` | User cannot access this contract termination request |
| `404 Not Found` | `RENTAL_TERMINATION_REQUEST_NOT_FOUND` | No accessible termination request exists |
| `503 Service Unavailable` | `RENTAL_TERMINATION_REQUEST_UNAVAILABLE` | Termination request cannot currently be loaded |
| `500 Internal Server Error` | Stable server code | Unexpected termination-request read failure |

---

#### Approve Termination

```http
PATCH /api/rental-termination-requests/:requestId/approve
```

No request body is required in the current mobile scope.

No RNT-09-specific `Idempotency-Key` header is defined for this decision endpoint.

##### Approval Rules

The backend must atomically:

1. Authenticate the current user.
2. Load the latest termination request.
3. Verify that the request is still `PENDING`.
4. Verify that the current user is the linked non-requesting party.
5. Verify that the contract is still eligible for mutual termination.
6. Mark the request `APPROVED`.
7. Mark the contract `TERMINATED`.
8. Set `effectiveAt` to the server-side approval timestamp inside the same decision transaction.
9. Ensure future rental obligations after `effectiveAt` are no longer treated as active/due obligations.
10. Preserve the original schedule and all prior payment, transaction, contract, revision, note, and termination history for audit/history presentation.
11. Create required audit information and future notification state.

The current rental-payment status catalogue does **not** introduce `CANCELLED` or `VOIDED` payment wire statuses as part of RNT-09.

The backend is responsible for applying termination to future obligations without rewriting or deleting historical schedule/payment records.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_TERMINATION_APPROVED",
  "message": "Contract terminated by mutual approval.",
  "data": {
    "requestId": "rental-termination-001",
    "contractId": "rental-contract-001",
    "requestStatus": "APPROVED",
    "contractStatus": "TERMINATED",
    "effectiveAt": "2026-08-10T13:20:00Z"
  }
}
```

##### Successful Approval Rules

- `requestId` must identify the decision target.
- `contractId` must identify the same contract currently being reviewed.
- `requestStatus` must be `APPROVED`.
- `contractStatus` must be `TERMINATED`.
- `effectiveAt` is required and backend-generated.
- Flutter must not generate, substitute, or locally choose `effectiveAt`.
- The successful decision is historical and read-only after completion.

---

#### Reject Termination

```http
PATCH /api/rental-termination-requests/:requestId/reject
```

##### Request Body

```json
{
  "note": "I do not agree to terminate the contract."
}
```

`note` is optional.

If the user supplies only whitespace, Flutter normalizes the value to `null`.

No RNT-09-specific fixed note-length limit is approved for Flutter.

##### Rejection Rules

- Only the linked non-requesting party may reject.
- Only a current `PENDING` request may be rejected.
- The backend must revalidate the latest request and contract state before applying the decision.
- The request becomes `REJECTED`.
- The contract result status is `TERMINATION_REJECTED`.
- The contract relationship continues; rejection does not terminate the contract.
- Rejection must not stop future payments or obligations merely because a termination request existed.
- Rejection history remains visible.
- `TERMINATION_REJECTED` must not be interpreted by Flutter as an inactive or terminated contract.
- Whether and when a future new termination request is permitted after rejection remains backend-authoritative.
- Flutter must not locally restore or infer `canRequestTermination` after a rejection.

##### Successful Response

```json
{
  "success": true,
  "code": "RENTAL_TERMINATION_REJECTED",
  "message": "Termination request rejected. The contract remains in effect.",
  "data": {
    "requestId": "rental-termination-001",
    "contractId": "rental-contract-001",
    "requestStatus": "REJECTED",
    "contractStatus": "TERMINATION_REJECTED",
    "decidedAt": "2026-08-10T13:20:00Z"
  }
}
```

##### Successful Rejection Rules

- `requestStatus` must be `REJECTED`.
- `contractStatus` must be `TERMINATION_REJECTED`.
- `decidedAt` is backend-authoritative.
- A processed rejected request is read-only.
- Future termination eligibility must come from a later authoritative contract response.

---

#### Termination Decision Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `RENTAL_TERMINATION_DECISION_FORBIDDEN` | User is requester or otherwise unauthorized |
| `404 Not Found` | `RENTAL_TERMINATION_REQUEST_NOT_FOUND` | Request does not exist |
| `409 Conflict` | `RENTAL_TERMINATION_ALREADY_DECIDED` | Request is no longer pending |
| `409 Conflict` | `RENTAL_TERMINATION_STATE_CONFLICT` | Latest contract state blocks the decision |
| `503 Service Unavailable` | `RENTAL_TERMINATION_DECISION_UNAVAILABLE` | Decision service is temporarily unavailable |
| `500 Internal Server Error` | Stable server code | Decision failed |

##### Conflict and Retry Rules

After:

- `RENTAL_TERMINATION_ALREADY_DECIDED`
- `RENTAL_TERMINATION_STATE_CONFLICT`

Flutter must reload authoritative RNT-09 state instead of guessing whether Approve or Reject won.

RNT-09 does not automatically retry an uncertain Approve / Reject mutation.

The user must first refresh the authoritative request state before another decision is offered.

The client prevents a second local decision while one mutation is in flight.

Backend atomic `PENDING` validation and transaction boundaries remain mandatory because UI locking alone cannot prevent concurrent decisions.

No RNT-09-specific `Idempotency-Key` contract is introduced.

##### RNT-09 Flutter Alignment

- The implemented route is `/rentals/:contractId/termination/:requestId/review`.
- Contract context is reused from `GET /api/rentals/contracts/:contractId`.
- Termination-request context is loaded from `GET /api/rentals/contracts/:contractId/termination-request`.
- Flutter verifies both `contractId` and `requestId` identity before displaying actionable protected content.
- A mismatched route/request response is treated as inconsistent/stale and blocks mutation.
- The requester receives a read-only state and cannot self-review.
- Processed `APPROVED` and `REJECTED` requests are read-only.
- Approve requires explicit confirmation before the mutation.
- Reject supports an optional note; surrounding whitespace is normalized and whitespace-only input becomes `null`.
- Flutter prevents duplicate in-flight decisions.
- RNT-09 does not send an `Idempotency-Key`.
- `RENTAL_TERMINATION_ALREADY_DECIDED` and `RENTAL_TERMINATION_STATE_CONFLICT` trigger authoritative refresh.
- Authentication, authorization, and not-found failures hide protected contract/request data.
- Retryable read failures may expose explicit `Try Again`.
- A decision failure that requires fresh server truth exposes `Refresh Status` rather than blindly repeating the mutation.
- Successful Approve synchronizes the current user's temporary Rentals state to `TERMINATED`, removes the matching termination attention item, and returns to RNT-07.
- Successful Reject synchronizes the current user's temporary Rentals state to `TERMINATION_REJECTED`, removes the matching termination attention item, and returns to RNT-07.
- Successful temporary synchronization affects only the current user's mock state; Flutter must not fabricate the other party's separate Home state.
- Flutter does not locally re-enable `canRequestTermination` after a rejected request.
- A terminated contract is historical/read-only in RNT-07.
- All final persistence, decision concurrency, audit behavior, `effectiveAt`, future-obligation handling, and future termination eligibility remain backend-authoritative.

---

### Rentals Cross-Screen Consistency

#### Contract Creation

After successful RNT-03 initial submission:

- The landlord receives one contract identifier and one authoritative revision.
- RNT-04 displays the backend-generated share information.
- RNT-01 includes the newly created landlord contract after refresh.
- Tenant approval does not exist yet.
- No tenant relationship is created by contract creation.

#### Contract Code Submission

After RNT-01 Contract Code submission:

- A tenant-link verification request is created.
- The tenant candidate still cannot access RNT-06 or protected RNT-07 data.
- The landlord receives a Needs Attention item for RNT-05 when the backend exposes it.
- No final tenant link exists until landlord approval.

#### Landlord Verification Approval

After RNT-05 approval:

- The requester becomes the linked tenant.
- The Contract Code becomes unusable for successful linking.
- The contract moves to `WAITING_FOR_TENANT_REVIEW`.
- The tenant may access RNT-06.
- RNT-01 reflects the linked contextual parties and pending tenant review.

#### Tenant Return with Notes

After RNT-06 Return:

- Contract status becomes `RETURNED_WITH_NOTES`.
- Tenant notes and revision remain historical.
- Landlord may edit RNT-02.
- RNT-03 resubmits a new revision.
- Tenant must review the latest revision again.

#### Tenant Approval

After RNT-06 Approve:

- Contract status becomes `APPROVED`.
- RNT-07 becomes the primary contract workspace.
- The unresolved automatic activation rule must not be fabricated by Flutter.
- Future simulated payment schedule behavior follows backend-authoritative status and date rules.

#### Termination Request

After RNT-08 submission:

- The request becomes Pending.
- The contract is not unilaterally terminated.
- The other party receives the review action.
- The requester cannot approve their own request.

#### Termination Approval

After RNT-09 approval:

- The request becomes `APPROVED`.
- Contract status becomes `TERMINATED`.
- `effectiveAt` is the backend-generated server approval timestamp.
- Future obligations after `effectiveAt` must no longer be treated as active/due obligations.
- The original schedule and historical payment/transaction records remain preserved.
- RNT-09 does not introduce a new `CANCELLED` or `VOIDED` payment wire status.
- Historical payments, transactions, notes, revisions, and termination events remain available.

#### Termination Rejection

After RNT-09 rejection:

- The request becomes `REJECTED`.
- Contract result status becomes `TERMINATION_REJECTED`.
- The contract relationship continues.
- Future payments are not stopped because of the rejected request.
- The rejection remains in history.
- Flutter does not infer whether another termination request may be created later; future permission remains backend-authoritative.

---

### Rentals Open Decisions Preserved

The following items are intentionally **not** resolved by this API contract:

- Upfront amount remainder behavior when the amount is not an exact multiple of monthly rent.
- Contract Code expiry.
- Contract Code maximum attempts.
- Contract Code cancellation.
- Contract Code regeneration.
- Different-user concurrent pending Contract Code requests.
- Which material contract changes reset a tenant approval outside the approved Returned-with-Notes resubmission workflow.
- Contract cancellation before final tenant approval.
- Automatic `APPROVED -> READY_TO_START -> ACTIVE` transition behavior.
- Contract expiry and renewal behavior.
- Number and timing of simulated payment retries.
- Whether and when a new termination request becomes eligible after a previous termination request is rejected.
- Contract PDF generation or attachments.
- Formal legal meaning of in-app approval.

Flutter, NestJS, Prisma, tests, and seed data must not silently convert these open decisions into permanent business rules.

---

### Rentals Audit, Concurrency, and Transaction Rules

The backend must preserve audit events for:

- Contract creation.
- Contract revisions/resubmissions.
- Contract Code/link-request creation where auditable.
- Landlord tenant-verification approval/rejection.
- Tenant approval/return with notes.
- Contract lifecycle changes.
- Termination request creation.
- Termination approval/rejection.
- Simulated payment-status changes through the future Wallet/Payments backend.

Mutations must:

- Revalidate object-level authorization from the authenticated user.
- Revalidate the latest persisted contract/request/revision status.
- Use idempotency keys or an equivalent server-side duplicate-request strategy where specified.
- Return the authoritative resulting state.
- Use database transactions when one business action updates multiple records.
- Roll back the whole business action when a required persistence step fails.
- Never leave a linked tenant without the matching verification decision.
- Never mark a termination Approved without the corresponding terminated contract state.
- Never delete historical records merely because a contract was terminated.

Current Flutter Rentals behavior may use Riverpod mock providers and service/executor boundaries while the NestJS backend is pending, but mock state must conform to these contracts and must not become the final source of truth.

---

### Rental Categories and Pricing Units (December 2026)

Status: Implemented locally on `feature/rental-categories`; not deployed.

#### Read Rental Categories

`GET /api/rentals/categories` (authenticated). Success code `RENTAL_CATEGORIES_LOADED`. Returns the backend registry: categories, subtypes, allowed pricing units per subtype, billing options per pricing unit, the shared property columns each category uses, and the attribute rules (key, type, required, subtypes, conditional `when`, min / max, enum options). Labels are owned by each client (Flutter l10n, admin constants).

#### Create / Resubmit Contract: New Optional Fields

`POST /api/rentals/contracts` and `PATCH /api/rentals/contracts/:contractId/resubmit` accept these optional fields. Omitting all of them produces the previous RESIDENTIAL / MONTH behavior, so older clients keep working.

| Field | Type | Rules |
|---|---|---|
| `category` | `RESIDENTIAL` \| `COMMERCIAL` \| `VEHICLE` \| `MACHINERY` | Default `RESIDENTIAL`. Locked after the first revision. |
| `pricingUnit` | `DAY` \| `WEEK` \| `MONTH` | Default `MONTH`. Must be allowed for the category / subtype. |
| `unitPrice` | number (JOD, 2 decimals) | Required for DAY / WEEK. For MONTH, `monthlyRent` or `unitPrice`. |
| `billingEveryUnits` | number | MONTH 1/3/6 (12 commercial only); DAY 7/30; WEEK 1/2. Ignored for single-payment DAY (<= 30 days) and WEEK (<= 28 days) contracts. |
| `monthlyRent`, `paymentFrequencyMonths` | number | Legacy MONTH fields. Must be omitted or null for DAY / WEEK. |
| `securityDepositAmount` | number (JOD) | Default 0. Informational; never charged. |
| `property.subtype` | subtype code | Must belong to the category. Residential requests may send only the legacy `property.type`. |
| `property.attributes` | object | Validated against the registry. Unknown keys, wrong types, out-of-range values and missing required keys return 400. |

Residential-only property columns (rooms, bathrooms, building / floor / unit number) are nullable and are not required for categories that do not use them.

#### Schedule Rules

- MONTH: unchanged.
- DAY: 1 to 90 days, inclusive dates; one payment on the start date up to 30 days.
- WEEK: 7 to 366 days, any length; one payment on the start date up to 28 days.
- Half-up rounding to 0.01 JOD once per contract; the last installment holds the remainder.

#### Tenant Review

`drivingLicenseConfirmed: true` is required to approve a VEHICLE contract and is ignored otherwise. It is stored as `driving_license_confirmed_at` on the tenant review. It is not required to return a contract with notes. No license number is collected.

#### Responses

Contract responses keep every existing field and add `category`, `subtype`, `attributes`, `pricingUnit`, `unitPrice`, `billingEveryUnits` and `securityDepositAmount`. `monthlyRent` and `paymentFrequencyMonths` are null for DAY / WEEK contracts. The tenant verification request response includes the contract category.

#### Admin

`GET /api/admin/rentals` accepts `category`. List items and details include category, subtype, pricing unit, unit price, billing, security deposit (details) and attributes (details).

---

## 6.5 Wallet, Transactions, and Payments

Status: Draft contracts approved for MOB-08 Unified Wallet, MOB-09 All Transactions, MOB-10 Transaction Details, MOB-11 Payment Details, and MOB-16 Manage Mock Payment Card. Flutter implementation is complete through MOB-16 using temporary mock/provider boundaries. Real NestJS / Dio integration remains pending.

The Unified Wallet is a read-only simulated ledger shared by Jam3ete and Rentals.

It is not a bank account, stored-value wallet, money-transfer service, top-up service, real payment processor, or real card-management platform.

All balances, payments, deductions, additions, and transaction records in the current training project are synthetic or simulated.

### Wallet Contract Principles

- A valid JWT Bearer token is required for every protected Wallet endpoint in this section.
- The authenticated user identity is authoritative.
- Flutter must never submit a target wallet owner or target user ID.
- The backend/provider boundary supplies authoritative wallet totals and transaction records.
- Flutter must not derive the authoritative wallet balance by aggregating independent Jam3ete or Rentals providers.
- Flutter may validate returned wallet consistency before rendering.
- The current training currency is `JOD`.
- `totalBalance` must reconcile with `totalCredited - totalDeducted`.
- Monetary summary values must be finite.
- `totalCredited` and `totalDeducted` must not be negative.
- Current-month summary amounts must not be negative.
- Transaction records are ordered newest first.
- Transaction identifiers are backend-authoritative and must be unique in a returned collection.
- Transaction amounts are represented as positive absolute values.
- Credit/debit meaning is derived from the transaction type.
- Source navigation permission is backend-authoritative; the presence of `sourceObjectId` alone does not grant source access.
- Payment identity is optional because not every wallet transaction corresponds to a payment record.
- No real money is stored, deposited, withdrawn, transferred, or settled.
- No bank top-up endpoint exists in the current approved scope.
- No real banking integration exists.
- No real card credentials are stored.
- MOB-08 through MOB-11 are read-only and do not create or mutate financial records.
- MOB-16 mutates only the authenticated user's synthetic mock-card profile; it must not mutate the Wallet ledger, balances, payments, or historical transaction records.
- MOB-16 supports zero or one active synthetic mock card and supports Create, View, and Remove only in the approved first version.
- No existing-card edit / replace endpoint is approved.
- Flutter uses explicit user-triggered retry for retryable Wallet reads; automatic Riverpod retry is disabled for the current Wallet providers where implemented.

### Supported Wallet Transaction Types

The approved transaction type catalogue is:

- `RENTAL_RECEIVED`
- `RENTAL_PAID`
- `JAM3ETE_PAYOUT`
- `JAM3ETE_CONTRIBUTION`

Type semantics:

| API Value | Module | Direction | User Meaning |
|---|---|---|---|
| `RENTAL_RECEIVED` | `RENTALS` | `CREDIT` | Simulated rental amount received |
| `RENTAL_PAID` | `RENTALS` | `DEBIT` | Simulated rental amount paid |
| `JAM3ETE_PAYOUT` | `JAM3ETE` | `CREDIT` | Simulated Jam3ete payout received |
| `JAM3ETE_CONTRIBUTION` | `JAM3ETE` | `DEBIT` | Simulated Jam3ete contribution paid |

Flutter derives display module, direction, Added / Deducted wording, and signed presentation from the returned transaction type.

The backend remains authoritative for the persisted transaction type and amount.

### Supported Wallet Transaction Statuses

MOB-09 and MOB-10 use the following stable transaction statuses:

- `COMPLETED`
- `PENDING`
- `FAILED`

The backend is authoritative for transaction status.

Flutter must not derive a persisted status from timestamps, payment state, or source-module state.

---

### MOB-08 Read Unified Wallet Summary

```http
GET /api/wallet
```

Returns the authoritative simulated summary required by MOB-08 Unified Wallet.

#### Authentication and Authorization

- A valid JWT Bearer token is required.
- The backend identifies the wallet owner from the authenticated session.
- Flutter must not submit a target user ID.
- The endpoint returns only the authenticated user's authorized simulated wallet summary.
- Authentication or authorization failure must not expose protected balances or wallet activity.

#### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "WALLET_SUMMARY_RETRIEVED",
  "message": "Wallet summary retrieved successfully.",
  "data": {
    "currencyCode": "JOD",
    "lifetime": {
      "totalBalance": 1240.00,
      "totalCredited": 4740.00,
      "totalDeducted": 3500.00
    },
    "currentMonth": {
      "year": 2026,
      "month": 8,
      "rentalReceived": 1200.00,
      "rentalPaid": 450.00,
      "jam3etePayouts": 1000.00,
      "jam3eteContributions": 100.00
    },
    "permissions": {
      "canManageMockCard": true
    }
  }
}
```

#### Returned Summary Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `currencyCode` | String | Yes | Current training currency. Must be `JOD` for the approved scope. |
| `lifetime.totalBalance` | Number | Yes | Backend-authoritative net simulated balance. |
| `lifetime.totalCredited` | Number | Yes | Lifetime simulated amount added / credited. |
| `lifetime.totalDeducted` | Number | Yes | Lifetime simulated amount deducted / debited. |
| `currentMonth.year` | Integer | Yes | Gregorian year represented by the monthly summary. |
| `currentMonth.month` | Integer | Yes | Gregorian month number `1..12`. |
| `currentMonth.rentalReceived` | Number | Yes | Simulated rental credits during the represented month. |
| `currentMonth.rentalPaid` | Number | Yes | Simulated rental debits during the represented month. |
| `currentMonth.jam3etePayouts` | Number | Yes | Simulated Jam3ete payouts during the represented month. |
| `currentMonth.jam3eteContributions` | Number | Yes | Simulated Jam3ete contributions during the represented month. |
| `permissions.canManageMockCard` | Boolean | Yes | Whether navigation to the approved MOB-16 mock-card surface may be exposed. |

#### Summary Consistency Rules

The following must be true:

```text
currencyCode = JOD
totalCredited >= 0
totalDeducted >= 0
totalBalance = totalCredited - totalDeducted
1 <= currentMonth.month <= 12
currentMonth summary amounts >= 0
```

MOB-08 does not add a separate sign constraint to `totalBalance` beyond requiring it to be finite and reconciled.

Flutter must not replace the returned authoritative balance with a locally calculated sum from another module.

The monthly summary is dynamic and must not hardcode a presentation month.

#### Expected Summary Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `WALLET_ACCESS_FORBIDDEN` | User cannot access the wallet |
| `503 Service Unavailable` | `WALLET_UNAVAILABLE` | Wallet summary cannot currently be loaded |
| `500 Internal Server Error` | Stable server code | Unexpected wallet-summary failure |

A structurally inconsistent successful response is treated by Flutter as an `inconsistentResponse` failure and must not be rendered as authoritative wallet data.

---

### Shared Wallet Transaction Record

MOB-08 recent activity, MOB-09 All Transactions, and MOB-10 Transaction Details use one shared transaction identity model.

Collection responses use the following transaction shape:

```json
{
  "transactionId": "wallet-transaction-1001",
  "paymentId": "wallet-payment-2001",
  "type": "RENTAL_RECEIVED",
  "status": "COMPLETED",
  "title": "Rental Received",
  "sourceObjectId": "rental-contract-001",
  "sourceDisplayName": "Dabouq Apartment",
  "canOpenSource": true,
  "amount": 1200.00,
  "occurredAt": "2026-08-16T18:30:00+03:00"
}
```

#### Shared Transaction Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `transactionId` | String | Yes | Unique backend-authoritative simulated transaction identifier. |
| `paymentId` | String or Null | No | Related simulated payment identifier when a payment record exists. |
| `type` | String | Yes | One approved Wallet transaction type. |
| `status` | String | Yes | `COMPLETED`, `PENDING`, or `FAILED`. |
| `title` | String | Yes | Safe user-facing transaction title. |
| `sourceObjectId` | String | Yes | Identifier of the originating Jam3ete or Rental object. |
| `sourceDisplayName` | String | Yes | Historical-safe display name for the originating object. |
| `canOpenSource` | Boolean | Yes | Backend-authoritative permission to open the current source object. |
| `amount` | Number | Yes | Positive absolute simulated transaction amount. |
| `occurredAt` | ISO Date-Time | Yes | Backend-authoritative transaction occurrence timestamp. |

#### Shared Record Rules

- `transactionId` must be non-empty and backend-generated.
- `paymentId` is optional and must not be manufactured by Flutter.
- `type` must belong to the approved type catalogue.
- `status` must belong to the approved status catalogue.
- `title`, `sourceObjectId`, and `sourceDisplayName` must be non-empty.
- `amount` must be finite and greater than zero.
- `occurredAt` must be a valid backend-authoritative timestamp.
- Module and direction are derived from `type`; collection responses do not require duplicate `module` or `direction` fields.
- `sourceDisplayName` may remain visible as historical context even when `canOpenSource` is `false`.
- `canOpenSource: false` means Flutter must not navigate to the related Jam3ete or Rental object.
- A present `paymentId` enables navigation to the implemented MOB-11 Payment Details screen; it does not replace `transactionId`.
- No Bank Top-up, Security Deposit, or unrelated transaction types are introduced by this contract.

---

### MOB-08 Read Recent Wallet Transactions

```http
GET /api/transactions?limit=5
```

Returns the latest unified simulated Wallet transactions displayed by MOB-08.

#### Query Rules

- MOB-08 requests `limit=5`.
- The response contains at most five transaction records.
- Results are newest first.
- The collection uses the Shared Wallet Transaction Record shape above.
- MOB-08 ignores filtering and cursor pagination; those belong to MOB-09.

#### Successful Response

```json
{
  "success": true,
  "code": "WALLET_TRANSACTIONS_RETRIEVED",
  "message": "Wallet transactions retrieved successfully.",
  "data": {
    "transactions": [
      {
        "transactionId": "wallet-transaction-1001",
        "paymentId": "wallet-payment-2001",
        "type": "RENTAL_RECEIVED",
        "status": "COMPLETED",
        "title": "Rental Received",
        "sourceObjectId": "rental-contract-001",
        "sourceDisplayName": "Dabouq Apartment",
        "canOpenSource": true,
        "amount": 1200.00,
        "occurredAt": "2026-08-16T18:30:00+03:00"
      }
    ]
  }
}
```

#### MOB-08 Collection Rules

- At most five records are returned.
- Records are ordered newest first.
- Transaction IDs are unique in the collection.
- The response must satisfy all Shared Wallet Transaction Record rules.
- MOB-08 does not create or mutate transactions.

---

### MOB-09 Read Transaction Filter Options

MOB-09 has a dedicated backend-ready read boundary for source filter options.

```http
GET /api/transactions/filter-options
```

This endpoint exists only to provide authorized source choices for the conditional MOB-09 source filter.

It does not return transaction history.

#### Successful Response

```json
{
  "success": true,
  "code": "WALLET_TRANSACTION_FILTER_OPTIONS_RETRIEVED",
  "message": "Transaction filter options retrieved successfully.",
  "data": {
    "jam3eteSources": [
      {
        "sourceObjectId": "association-001",
        "module": "JAM3ETE",
        "displayName": "Family Circle"
      }
    ],
    "rentalSources": [
      {
        "sourceObjectId": "rental-contract-001",
        "module": "RENTALS",
        "displayName": "Dabouq Apartment"
      }
    ]
  }
}
```

#### Filter Option Rules

- Only source objects relevant to the authenticated user's visible transaction history may be returned.
- `jam3eteSources` may contain only `module: JAM3ETE` records.
- `rentalSources` may contain only `module: RENTALS` records.
- `sourceObjectId` and `displayName` must be non-empty.
- Source IDs must be unique within their module list.
- Empty source lists are valid.
- This endpoint does not grant source-object access by itself.
- The transaction record's `canOpenSource` remains the authoritative navigation permission for a specific transaction.
- Authentication or authorization failures must not expose source relationships.

#### Expected Filter-Option Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `WALLET_TRANSACTIONS_FORBIDDEN` | User cannot access transaction history |
| `503 Service Unavailable` | `WALLET_TRANSACTION_FILTER_OPTIONS_UNAVAILABLE` | Filter options cannot currently be loaded |
| `500 Internal Server Error` | Stable server code | Unexpected filter-option failure |

---

### MOB-09 Read All Transactions

```http
GET /api/transactions
```

MOB-09 uses the shared transaction collection endpoint with filters and cursor pagination.

Example request:

```http
GET /api/transactions?module=RENTALS&direction=CREDIT&status=COMPLETED&from=2026-08-01&to=2026-08-16&sourceObjectId=rental-contract-001&limit=20&cursor=<opaque-cursor>
```

#### Query Parameters

| Parameter | Type | Required | MOB-09 Rule | Description |
|---|---|---|---|---|
| `module` | String | No | `RENTALS` or `JAM3ETE` | Filters by source module. |
| `direction` | String | No | `CREDIT` or `DEBIT` | Filters by Added / Deducted direction. |
| `status` | String | No | `COMPLETED`, `PENDING`, or `FAILED` | Filters by transaction status. |
| `from` | ISO Date | No | Inclusive | Earliest selected transaction calendar date. |
| `to` | ISO Date | No | Inclusive | Latest selected transaction calendar date. |
| `sourceObjectId` | String | No | Conditional | Filters by a specific source object after a module is selected. |
| `limit` | Integer | Yes for MOB-09 | Exactly `20` | MOB-09 page size. |
| `cursor` | String | No | Opaque | Requests the next page returned by the previous response. |

#### Filter Rules

- All filters are optional except MOB-09's required `limit=20` request behavior.
- `module` values are `RENTALS` or `JAM3ETE`.
- `direction` values are `CREDIT` or `DEBIT`.
- `status` values are `COMPLETED`, `PENDING`, or `FAILED`.
- `from` and `to` use ISO calendar-date format `YYYY-MM-DD`.
- If both dates are supplied, `from` must not be after `to`.
- Date filtering is inclusive for the selected calendar dates using the backend-configured DARRA application timezone.
- `sourceObjectId` may be supplied only with a specific `module` filter.
- The backend must verify that the selected source belongs to the selected module and is visible to the authenticated user.
- Selecting a source does not grant object access beyond the authenticated user's existing authorization.
- MOB-09 intentionally has no text-search query in the approved initial scope.
- Changing any filter resets pagination to the first page; Flutter must not reuse a cursor from another filter set.

#### Cursor Pagination Rules

- MOB-09 requests exactly 20 records per page.
- `cursor` is opaque; Flutter must store and return it unchanged.
- Flutter must not parse, generate, increment, or otherwise interpret the cursor.
- Pagination order is newest first using backend-authoritative transaction ordering.
- The backend must use a stable deterministic ordering/tie-breaker so cursor pagination does not duplicate or skip records when timestamps are equal.
- Transaction IDs must remain unique across pages returned for one unchanged query sequence.
- A refreshed first page represents a new read snapshot and replaces the current loaded list.

#### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "WALLET_TRANSACTIONS_RETRIEVED",
  "message": "Wallet transactions retrieved successfully.",
  "data": {
    "transactions": [
      {
        "transactionId": "wallet-transaction-1001",
        "paymentId": "wallet-payment-2001",
        "type": "RENTAL_RECEIVED",
        "status": "COMPLETED",
        "title": "Rental Received",
        "sourceObjectId": "rental-contract-001",
        "sourceDisplayName": "Dabouq Apartment",
        "canOpenSource": true,
        "amount": 1200.00,
        "occurredAt": "2026-08-16T18:30:00+03:00"
      }
    ],
    "hasMore": true,
    "nextCursor": "opaque-next-cursor"
  }
}
```

#### Page Consistency Rules

- Each page contains at most 20 records.
- Every record satisfies the Shared Wallet Transaction Record rules.
- Records are newest first.
- Transaction IDs are unique in each page.
- When `hasMore` is `true`, `transactions` must not be empty and `nextCursor` must be non-empty.
- When `hasMore` is `false`, `nextCursor` must be `null`, omitted, or empty according to the final DTO serializer policy; Flutter treats no cursor as end-of-list.
- A malformed pagination state is an inconsistent response and must not be appended to the current list.

#### Navigation Rules

- Every row retains `transactionId` for MOB-10.
- If `paymentId` is non-empty, the row may navigate to the implemented MOB-11 Payment Details screen.
- If `paymentId` is absent, the row opens MOB-10 Transaction Details.
- `canOpenSource: true` allows the source shortcut to the related Jam3ete or Rental object.
- `canOpenSource: false` leaves the historical source name visible but removes the source-navigation action.

#### MOB-09 Refresh and Failure Behavior

- Initial load may request filter options and the first transaction page independently/alongside one another.
- Pull-to-refresh keeps the current filters and reloads the first page.
- Applying filters reloads from the first page.
- A load-more failure must not discard already loaded transactions.
- A refresh failure may preserve already displayed safe transaction content while showing retry feedback.
- A protected authentication or authorization failure must hide protected transaction data.
- Flutter uses explicit Retry and does not automatically retry the MOB-09 provider behind the user's action.

#### Expected MOB-09 Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_TRANSACTION_QUERY` | Invalid filter, date range, limit, source, or cursor format |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `WALLET_TRANSACTIONS_FORBIDDEN` | User cannot access wallet transactions |
| `404 Not Found` | `TRANSACTION_SOURCE_NOT_FOUND` | Selected source filter no longer exists or is not available to the user |
| `503 Service Unavailable` | `WALLET_TRANSACTIONS_UNAVAILABLE` | Transactions cannot currently be loaded |
| `500 Internal Server Error` | Stable server code | Unexpected transaction read failure |

A structurally invalid or internally inconsistent success payload must not be appended or presented as authoritative activity.

---

### MOB-10 Read Transaction Details

```http
GET /api/transactions/:transactionId
```

Returns one backend-authoritative simulated transaction visible to the authenticated user.

The mobile route is:

```text
/wallet/transactions/:transactionId
```

#### Authentication and Object-Level Authorization

- A valid JWT Bearer token is required.
- The backend identifies the current user from the authenticated session.
- Flutter submits only the route `transactionId`; it must not submit a target user ID.
- Knowing or guessing a transaction ID is never sufficient for access.
- The backend must verify that the transaction belongs to, or is otherwise visible to, the authenticated user.
- Authorization is revalidated on every detail read.
- `403 Forbidden` and `404 Not Found` responses must not expose protected transaction fields.

#### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "WALLET_TRANSACTION_RETRIEVED",
  "message": "Transaction retrieved successfully.",
  "data": {
    "transactionId": "wallet-transaction-1001",
    "paymentId": "wallet-payment-2001",
    "type": "RENTAL_RECEIVED",
    "status": "COMPLETED",
    "title": "Rental Received",
    "sourceObjectId": "rental-contract-001",
    "sourceDisplayName": "Dabouq Apartment",
    "canOpenSource": true,
    "amount": 1200.00,
    "currencyCode": "JOD",
    "occurredAt": "2026-08-16T18:30:00+03:00"
  }
}
```

#### Transaction Detail Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `transactionId` | String | Yes | Backend-authoritative transaction identifier; must equal the requested route ID. |
| `paymentId` | String or Null | No | Related payment identity when one exists. |
| `type` | String | Yes | One approved Wallet transaction type. |
| `status` | String | Yes | `COMPLETED`, `PENDING`, or `FAILED`. |
| `title` | String | Yes | Safe user-facing title. |
| `sourceObjectId` | String | Yes | Historical source-object identifier. |
| `sourceDisplayName` | String | Yes | Historical-safe source display name. |
| `canOpenSource` | Boolean | Yes | Whether the authenticated user may currently open source details. |
| `amount` | Number | Yes | Positive absolute simulated amount. |
| `currencyCode` | String | Yes | Must be `JOD` for the approved current scope. |
| `occurredAt` | ISO Date-Time | Yes | Backend-authoritative transaction timestamp. |

#### Detail Consistency Rules

- The returned `transactionId` must exactly match the requested normalized path identifier.
- `currencyCode` must be `JOD`.
- `amount` must be finite and greater than zero.
- `type`, `status`, identity, source, and timestamp rules match the Shared Wallet Transaction Record contract.
- Module and direction remain derived from `type` and do not require duplicate response fields.
- `paymentId` remains optional.
- If `paymentId` is absent, MOB-10 simply omits the Payment Details action.
- `canOpenSource` is backend-authoritative and may be `false` even when historical source identity remains visible.
- A source that no longer exists or is no longer accessible does not erase the transaction's historical `sourceDisplayName`.

#### MOB-10 Presentation / Action Boundary

MOB-10 is a read-only detail screen.

Local presentation may:

- Show Added / Deducted based on transaction type.
- Show status using Completed / Pending / Failed.
- Copy `transactionId` to the local device clipboard.
- Open the related Jam3ete or Rental object only when `canOpenSource` is `true`.
- Open MOB-11 when a non-empty authorized `paymentId` exists.
- Return to MOB-09 or the Wallet through client navigation.

MOB-10 does not define or expose:

- A Download PDF Receipt endpoint or action.
- A financial-proof document.
- A transaction processing-location / branch field.
- A map or location field.
- A mutation that changes transaction status or amount.
- Real banking, settlement, refund, transfer, or card-processing behavior.

The MOB-10 training notice is intentionally clear that the transaction is simulated and is not financial proof.

#### Expected MOB-10 Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_TRANSACTION_ID` | Transaction identifier is structurally invalid |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `TRANSACTION_FORBIDDEN` | User is authenticated but cannot access the transaction |
| `404 Not Found` | `TRANSACTION_NOT_FOUND` | Transaction does not exist or is not available through this object path |
| `503 Service Unavailable` | `TRANSACTION_UNAVAILABLE` | Transaction detail cannot currently be loaded |
| `500 Internal Server Error` | `TRANSACTION_SERVER_ERROR` or stable server code | Unexpected transaction-detail failure |

#### MOB-10 Retry and Protected-Data Rules

- Authentication-required failure maps to the Sign In / session-recovery path, not an ordinary Retry action.
- Authorization failure hides protected transaction data.
- Not Found does not expose transaction data.
- Network, unavailable, server, or unknown transport failures may expose explicit Retry.
- Structurally inconsistent successful data is rejected client-side and is not automatically retried as authoritative content.
- Riverpod automatic retry is disabled for the MOB-10 detail provider.

---


### MOB-11 Read Payment Details

```http
GET /api/payments/:paymentId
```

Returns one backend-authoritative simulated payment record visible to the authenticated user.

The mobile route is:

```text
/wallet/payments/:paymentId
```

#### Authentication and Object-Level Authorization

- A valid JWT Bearer token is required.
- The backend identifies the current user from the authenticated session.
- Flutter submits only the route `paymentId`; it must not submit a target wallet owner, payer, payee, landlord, tenant, Jam3ete member, or source user ID.
- Knowing or guessing a payment ID never grants access.
- The backend must authorize the payment against the authenticated user's allowed Rentals / Jam3ete relationship before returning protected data.
- Authorization is revalidated on every detail read.
- `403 Forbidden` and `404 Not Found` responses must not expose protected payment fields.

#### Supported Payment Statuses

MOB-11 uses the same stable simulated payment lifecycle catalogue used by the approved Rentals payment projection:

- `SCHEDULED`
- `DUE`
- `PROCESSING`
- `PAID`
- `FAILED`
- `RETRYING`
- `OVERDUE`

Status semantics:

| API Value | Meaning |
|---|---|
| `SCHEDULED` | Payment record exists for a future due date. |
| `DUE` | The due date has arrived and the simulated payment is not completed. |
| `PROCESSING` | A simulated payment attempt is being processed. |
| `PAID` | The simulated payment completed successfully. |
| `FAILED` | The simulated payment attempt did not complete successfully. |
| `RETRYING` | Another simulated attempt is in progress. |
| `OVERDUE` | The due date passed without successful completion. No fee, penalty, or interest is added. |

The backend is authoritative for payment status.

Flutter must not derive a persisted payment status from the current clock, transaction status, contract status, or another feature provider.

#### Successful Rental Payment Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "WALLET_PAYMENT_RETRIEVED",
  "message": "Payment retrieved successfully.",
  "data": {
    "paymentId": "wallet-payment-2001",
    "paymentNumber": "RNT-1001-P001",
    "source": {
      "module": "RENTALS",
      "objectId": "rental-contract-001",
      "displayName": "Dabouq Apartment",
      "canOpen": true
    },
    "amount": 1200.00,
    "currencyCode": "JOD",
    "status": "PAID",
    "dueDate": "2026-08-16",
    "coverage": {
      "periodStart": "2026-08-01",
      "periodEnd": "2026-08-31"
    },
    "paidAt": "2026-08-16T18:30:00+03:00",
    "transactionId": "wallet-transaction-1001",
    "timeline": [
      {
        "status": "SCHEDULED",
        "occurredAt": "2026-08-09T00:00:00+03:00"
      },
      {
        "status": "DUE",
        "occurredAt": "2026-08-16T00:00:00+03:00"
      },
      {
        "status": "PAID",
        "occurredAt": "2026-08-16T18:30:00+03:00"
      }
    ]
  }
}
```

#### Successful Jam3ete Payment Response

```json
{
  "success": true,
  "code": "WALLET_PAYMENT_RETRIEVED",
  "message": "Payment retrieved successfully.",
  "data": {
    "paymentId": "wallet-payment-3004",
    "paymentNumber": "JAM-1001-P004",
    "source": {
      "module": "JAM3ETE",
      "objectId": "association-001",
      "displayName": "Family Circle",
      "canOpen": true
    },
    "amount": 150.00,
    "currencyCode": "JOD",
    "status": "SCHEDULED",
    "dueDate": "2026-09-01",
    "coverage": {
      "cycleNumber": 4,
      "shareNumber": 2
    },
    "paidAt": null,
    "transactionId": null,
    "timeline": [
      {
        "status": "SCHEDULED",
        "occurredAt": "2026-08-25T00:00:00+03:00"
      }
    ]
  }
}
```

#### Payment Detail Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `paymentId` | String | Yes | Internal backend-authoritative payment identifier. Must exactly match the requested normalized route ID. |
| `paymentNumber` | String | Yes | User-facing backend-authoritative simulated payment number/reference. Flutter must not derive it from `paymentId`, sequence, or another field. |
| `source.module` | String | Yes | `RENTALS` or `JAM3ETE`. |
| `source.objectId` | String | Yes | Related Rental contract or Jam3ete identifier. |
| `source.displayName` | String | Yes | Historical-safe source display name. |
| `source.canOpen` | Boolean | Yes | Backend-authoritative permission to open the related source object. |
| `amount` | Number | Yes | Positive finite simulated payment amount. |
| `currencyCode` | String | Yes | Must be `JOD` for the approved current training scope. |
| `status` | String | Yes | One approved MOB-11 payment status. |
| `dueDate` | ISO Date | Yes | Backend-authoritative payment due date. |
| `coverage` | Object | Yes | Module-specific payment coverage. |
| `paidAt` | ISO Date-Time or Null | No | Backend-authoritative successful simulated payment timestamp. |
| `transactionId` | String or Null | No | Related simulated transaction identifier when one exists. |
| `timeline` | Array | Yes | Backend-authoritative payment lifecycle events in chronological order. |

#### Coverage Rules

For `source.module = RENTALS`, `coverage` uses:

```json
{
  "periodStart": "2026-08-01",
  "periodEnd": "2026-08-31"
}
```

Rental coverage rules:

- `periodStart` and `periodEnd` are required.
- `periodEnd` must not precede `periodStart`.
- `cycleNumber` and `shareNumber` are not part of Rental coverage.

For `source.module = JAM3ETE`, `coverage` uses:

```json
{
  "cycleNumber": 4,
  "shareNumber": 2
}
```

Jam3ete coverage rules:

- `cycleNumber` must be a positive integer.
- `shareNumber` must be a positive integer.
- `periodStart` and `periodEnd` are not part of Jam3ete coverage.

Flutter rejects a response whose coverage shape does not match the returned source module.

The backend remains authoritative for the actual covered Rental period or Jam3ete cycle/share relationship.

#### Payment and Transaction Identity Rules

- `paymentId` and `paymentNumber` are different identifiers and must not be substituted for one another.
- `transactionId` is optional.
- A payment record may exist without a related transaction.
- When `transactionId` is returned, MOB-11 may open the implemented MOB-10 Transaction Details route.
- MOB-11 must not fabricate a transaction when `transactionId` is absent.
- The transaction endpoint independently re-authorizes access to the related transaction.
- A transaction carrying a `paymentId` and a payment carrying a `transactionId` must refer to the same logical relationship when both sides are returned.

#### Source Rules

- `source.objectId` is historical identity and does not grant access by itself.
- `source.canOpen: true` allows Flutter to expose the related source-navigation action.
- `source.canOpen: false` keeps the historical source display name visible but removes the source-navigation action.
- Opening the related Rental or Jam3ete screen triggers that destination's own object-level authorization rules.

#### `paidAt` Rules

- `paidAt` is optional.
- Under the approved current contract, `paidAt` may be non-null only when `status = PAID`.
- Flutter must never manufacture `paidAt` from `dueDate`, timeline values, transaction time, or the current device clock.
- A non-`PAID` record carrying `paidAt` is inconsistent and must not be rendered as authoritative.

#### Payment Timeline Rules

Each timeline item contains:

| Field | Type | Required | Description |
|---|---|---|---|
| `status` | String | Yes | One approved payment status. |
| `occurredAt` | ISO Date-Time | Yes | Backend-authoritative time at which that lifecycle state/event occurred. |

Timeline rules:

- Timeline events are returned in chronological order from oldest to newest.
- The final timeline event represents the latest authoritative lifecycle event for the returned payment state.
- Timeline timestamps must not move backwards.
- Timeline events must belong to the approved payment-status catalogue.
- Flutter may format or style the timeline but must not create the authoritative production lifecycle history.
- The current temporary Flutter mock may synthesize timeline values only as deterministic training fixture data.
- Once NestJS integration begins, the backend response is the source of truth for timeline events and timestamps.

#### MOB-11 Presentation / Action Boundary

MOB-11 is read-only.

Local presentation may:

- Display amount, status, payment number, due date, coverage, source, optional paid timestamp, optional related transaction, payment ID, and timeline.
- Copy the internal `paymentId` to the local device clipboard.
- Open the related source only when `source.canOpen` is `true`.
- Open MOB-10 when a valid related `transactionId` is returned.
- Return to Wallet through client navigation.

MOB-11 does not define or expose:

- `PAY NOW`.
- A payment retry mutation.
- Partial payment.
- Overpayment.
- Payment splitting.
- Interest.
- Penalties.
- Late fees.
- Real bank/card settlement.
- Card number, CVV/CVC, PIN, bank-account, or real payment credentials.
- Download PDF Receipt.
- A financial-proof document.

The approved training notice is:

```text
No real money was processed. This payment record is for training only.
```

#### Expected MOB-11 Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_PAYMENT_ID` | Payment identifier is structurally invalid |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `PAYMENT_FORBIDDEN` | User is authenticated but cannot access the payment |
| `404 Not Found` | `PAYMENT_NOT_FOUND` | Payment does not exist or is not available through this object path |
| `503 Service Unavailable` | `PAYMENT_UNAVAILABLE` | Payment detail cannot currently be loaded |
| `500 Internal Server Error` | `PAYMENT_SERVER_ERROR` or stable server code | Unexpected payment-detail failure |

#### MOB-11 Retry and Protected-Data Rules

- Authentication-required failure maps to Sign In / session recovery, not an ordinary Retry action.
- Authorization failure hides protected payment data.
- Not Found hides payment data.
- Network, unavailable, server, or unknown transport failures may expose explicit Retry.
- Structurally inconsistent successful data is rejected client-side and must not be presented as authoritative payment content.
- Riverpod automatic retry is disabled for the current payment-detail provider.
- Retrying a read does not create, retry, settle, or mutate the payment.

---

### MOB-16 Manage Mock Payment Card

MOB-16 route:

```text
/wallet/card
```

MOB-16 is a synthetic training-card profile, not a real payment-card vault or payment gateway.

Approved current-user boundaries:

```http
GET /api/users/me/mock-payment-card
POST /api/users/me/mock-payment-card
DELETE /api/users/me/mock-payment-card
```

The backend identifies the user from the authenticated session. Flutter must not submit a target user ID.

#### Approved Core Rules

- One authenticated training account may have zero or one active mock payment-card profile.
- The approved first version supports Create, View, and Remove.
- Editing or replacing an existing mock card is not approved.
- Cardholder identity remains tied to the authenticated Profile context.
- The backend/system generates the synthetic mock-card profile.
- Flutter does not submit or store a real PAN, CVV/CVC, PIN, IBAN, bank credentials, payment-gateway credentials, or processor secrets.
- Creating or removing the mock card must not change Unified Wallet balance, totals, payments, or transaction ledger entries.
- Removing the mock card must not erase historical payments, transactions, Jam3ete records, Rental records, or audit history.
- Backend state is authoritative for whether a card already exists and whether a remove request is still valid.
- Authentication or authorization failure must not expose protected mock-card data.
- All mock-card data is synthetic training data only.

#### Read Current Mock Card

```http
GET /api/users/me/mock-payment-card
```

A user with no active mock card is a valid account state. The backend must return an authoritative empty/current-card state rather than treating the authenticated user as missing.

#### Create Mock Card

```http
POST /api/users/me/mock-payment-card
```

Create must atomically recheck that no active mock card already exists.

A stale client empty state must not permit a second active card.

No client-supplied real card credentials are accepted.

#### Remove Mock Card

```http
DELETE /api/users/me/mock-payment-card
```

Removal targets the authenticated user's current singleton mock-card profile.

Removal is a current-profile mutation only. Historical simulated financial/business records remain unchanged.

#### Conflict Recovery

- An already-existing-card conflict requires authoritative reload instead of client guessing.
- A stale/already-removed conflict requires authoritative reload instead of blind repeated Delete.
- Conflict recovery does not create a Wallet ledger transaction.

#### Transport-Schema Note

The latest verified implementation confirms the endpoint family and product rules above, but the available evidence does not establish a final exact mock-card DTO field list, response JSON schema, validation table, or stable backend error-code names.

Those transport details must be synchronized from the committed MOB-16 Flutter model/provider implementation and the future NestJS DTO/service implementation before they are frozen in this contract.

No `PATCH` or `PUT` mock-card endpoint is approved for the first version.

---

### Wallet / Rentals Shared Payment Identity

RNT-07, MOB-08, MOB-09, MOB-10, and MOB-11 preserve one consistent shared identity model:

- `paymentId` identifies one payment record and opens MOB-11.
- `paymentNumber` is the user-facing payment reference and is not a route identity.
- `transactionId` identifies one transaction record and opens MOB-10 when present.
- `sourceObjectId` / `source.objectId` identifies the originating Rental or Jam3ete object.
- Source navigation permission remains backend-authoritative.

Approved shared detail reads are:

```http
GET /api/transactions/:transactionId
GET /api/payments/:paymentId
```

No screen may replace one identifier with another.

A payment record does not require a transaction record.

A transaction record does not require a payment record.

When both sides reference each other, the backend must preserve consistent relationship identity.

At the historical MOB-11 checkpoint, MOB-16 had not yet been defined. The current approved MOB-16 GET / POST / DELETE endpoint family and product rules above supersede that earlier pending note; exact DTO/response/error-code details remain pending source-level backend binding.

---

### MOB-08 / MOB-09 / MOB-10 / MOB-11 / MOB-16 Flutter Alignment

Current Flutter implementation uses:

- `wallet_models.dart` for the shared Wallet transaction model and MOB-08 summary projection.
- `wallet_transactions_models.dart` for MOB-09 filters, source options, query, and cursor-page contracts.
- `wallet_transaction_details_models.dart` for MOB-10 detail and detail-specific failure contracts.
- `wallet_payment_details_models.dart` for MOB-11 payment source, coverage, status timeline, detail projection, and failure contracts.
- `mock_payment_card_models.dart` for MOB-16 synthetic-card state, safe display fields, and typed failures.
- `wallet_provider.dart` for MOB-08 replaceable read boundaries.
- `wallet_transactions_provider.dart` for MOB-09 filter-option and paged-list read boundaries.
- `wallet_transaction_details_provider.dart` for MOB-10 read-by-ID boundary.
- `wallet_payment_details_provider.dart` for MOB-11 read-by-ID boundary.
- `mock_payment_card_provider.dart` for MOB-16 replaceable read/create/remove boundaries and authoritative conflict recovery.
- `unified_wallet_screen.dart` for MOB-08.
- `wallet_transactions_screen.dart` for MOB-09.
- `wallet_transaction_details_screen.dart` for MOB-10.
- `wallet_payment_details_screen.dart` for MOB-11.
- `mock_payment_card_screen.dart` for MOB-16.
- Shared `DarraAppShell` navigation without duplicate Wallet / Payment application shells.

The current temporary mock implementation models:

- JOD Wallet summary.
- Lifetime balance, credited, and deducted totals.
- Dynamic current-month summaries.
- Shared transaction type, status, source identity, optional payment identity, positive amount, and occurrence time.
- MOB-09 module, direction, status, date-range, and conditional source filtering.
- MOB-09 cursor-style pagination with page size 20.
- MOB-10 strict requested-ID / response-ID consistency.
- MOB-11 strict requested-payment-ID / response-payment-ID consistency.
- MOB-11 JOD-only validation for the current training scope.
- MOB-11 Rental-period and Jam3ete cycle/share coverage validation.
- MOB-11 optional related transaction and source navigation.
- MOB-11 payment lifecycle timeline fixture data.
- MOB-16 zero-or-one active synthetic card state.
- MOB-16 safe `last4`, expiry, synthetic identity, and active-status validation.
- MOB-16 authoritative reload after already-exists or already-removed conflicts.
- MOB-16 Profile-sourced cardholder display identity without a duplicated cardholder-name field.
- Protected authorization failures.
- Retryable infrastructure failures.
- Historical source display even when source navigation is no longer available.

The temporary MOB-11 fixture may derive deterministic timeline timestamps and status examples for UI/testing only.

That temporary fixture behavior is not the final production payment-lifecycle rule.

The mock transport is temporary only.

It must be replaceable by Dio / NestJS without moving backend-authoritative business rules into Flutter screens.

---

### Wallet Failure Mapping

The current Flutter Wallet boundaries recognize logical failure categories including:

- `authenticationRequired`
- `forbidden`
- `notFound` where applicable
- `unavailable`
- `network`
- `inconsistentResponse`
- `server`
- `unknown`

Rules:

- Authentication and authorization failures hide protected Wallet / transaction / payment data.
- Authentication-required failures are not presented as ordinary retryable network errors.
- Retryable infrastructure/read failures may expose explicit Retry.
- Structurally inconsistent responses are rejected before rendering or pagination append.
- Read retries do not create, settle, retry, or mutate financial data.

---

## 6.6 Notifications

Status: Draft contracts approved for MOB-12 Notifications. Flutter implementation is complete using temporary mock/provider boundaries. Real NestJS / Dio integration remains pending.

The Notifications module is the authenticated user's shared in-app inbox across Jam3ete, Rentals, Wallet, and safe system messages.

The official mobile route is:

```text
/notifications
```

`AppRoutes.alerts` may remain temporarily as an internal Flutter compatibility alias, but `Alerts` is not the approved user-facing product label.

### Notifications Contract Principles

- A valid JWT Bearer token is required for every protected Notifications endpoint.
- The backend identifies notification ownership from the authenticated session.
- Flutter must never submit a target notification owner or target user ID.
- Notification identifiers do not grant access by themselves.
- Notifications may reference another protected object, but the destination API must independently re-authorize that object.
- The backend returns typed target metadata, not raw Flutter route strings.
- Flutter maps approved target types to local `AppRoutes`.
- A notification may have no target.
- A notification does not execute the referenced business decision directly.
- For example, an Association Invitation notification opens the invitation workflow; it does not accept the invitation itself.
- The global unread count is backend-authoritative.
- A filtered notification page still returns the global unread count, not the unread count only inside that filter.
- Read timestamps are backend-authoritative.
- Flutter may optimistically update read state for UX, but the successful final state must adopt backend-returned `readAt` and `unreadCount`.
- All current notification data is synthetic / simulated training data until real backend integration.

### Supported Notification Modules

- `JAM3ETE`
- `RENTALS`
- `WALLET`
- `SYSTEM`

The MOB-12 visible module filters are:

- All: no module query parameter.
- Jam3ete: `module=JAM3ETE`.
- Rentals: `module=RENTALS`.
- Wallet: `module=WALLET`.

`SYSTEM` notifications remain visible under All and do not require a dedicated initial filter.

### Supported Notification Types

The approved initial notification type catalogue is:

- `ASSOCIATION_INVITATION`
- `ASSOCIATION_JOIN_REQUEST`
- `ASSOCIATION_JOIN_REQUEST_APPROVED`
- `ASSOCIATION_UPDATE`
- `RENTAL_TENANT_VERIFICATION`
- `RENTAL_CONTRACT_REVIEW`
- `RENTAL_UPDATE`
- `RENTAL_TERMINATION_REQUESTED`
- `RENTAL_TERMINATION_UPDATED`
- `PAYMENT_DUE`
- `PAYMENT_RECEIVED`
- `PAYMENT_UPDATED`
- `TRANSACTION_UPDATED`
- `SYSTEM_UPDATE`

The backend remains authoritative for the notification type.

Flutter may select icons and presentation styles by type/module, but it must not derive protected workflow permissions from a notification type.

### Supported Notification Target Types

The approved initial typed target catalogue is:

- `ASSOCIATION_DETAILS`
- `ASSOCIATION_INVITATIONS`
- `ASSOCIATION_JOIN_REQUEST`
- `RENTAL_DETAILS`
- `RENTAL_VERIFICATION_REQUEST`
- `RENTAL_TENANT_REVIEW`
- `RENTAL_TERMINATION_REVIEW`
- `PAYMENT_DETAILS`
- `TRANSACTION_DETAILS`

Target contract principles:

- `target` may be `null`.
- `target.type` must be one approved target type when a target exists.
- `target.available` is backend-authoritative.
- A target marked unavailable must not be opened even when an identifier remains present for historical context.
- A target does not contain a raw path such as `/wallet/...`.
- Flutter maps typed target fields to its approved route helpers.
- The destination endpoint performs its own authentication and object-level authorization.

### MOB-12 Read Notifications

```http
GET /api/notifications
```

Example filtered request:

```http
GET /api/notifications?module=RENTALS&limit=20&cursor=<opaque-cursor>
```

#### Query Parameters

| Parameter | Type | Required | Rule | Description |
|---|---|---|---|---|
| `module` | String | No | `JAM3ETE`, `RENTALS`, or `WALLET` | Optional visible module filter. Omit for All. |
| `limit` | Integer | Yes for MOB-12 | Exactly `20` | MOB-12 page size. |
| `cursor` | String | No | Opaque | Requests the next page returned by the previous response. |

#### Successful Response

```http
200 OK
```

```json
{
  "success": true,
  "code": "NOTIFICATIONS_RETRIEVED",
  "message": "Notifications retrieved successfully.",
  "data": {
    "notifications": [
      {
        "notificationId": "notification-1001",
        "module": "JAM3ETE",
        "type": "ASSOCIATION_INVITATION",
        "title": "New Jam3ete Invitation",
        "message": "Rana Khalil invited you to Family Circle.",
        "createdAt": "2026-08-17T08:30:00+03:00",
        "readAt": null,
        "target": {
          "type": "ASSOCIATION_INVITATIONS",
          "available": true
        }
      },
      {
        "notificationId": "notification-1002",
        "module": "WALLET",
        "type": "PAYMENT_RECEIVED",
        "title": "Payment Received",
        "message": "A simulated rental payment was received.",
        "createdAt": "2026-08-17T08:00:00+03:00",
        "readAt": "2026-08-17T08:10:00+03:00",
        "target": {
          "type": "PAYMENT_DETAILS",
          "available": true,
          "paymentId": "wallet-payment-2000"
        }
      }
    ],
    "unreadCount": 3,
    "hasMore": true,
    "nextCursor": "opaque-next-cursor"
  }
}
```

#### Notification Record Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `notificationId` | String | Yes | Unique backend-authoritative notification identifier. |
| `module` | String | Yes | One approved notification module. |
| `type` | String | Yes | One approved notification type. |
| `title` | String | Yes | Safe user-facing notification title. |
| `message` | String | Yes | Safe user-facing notification message. |
| `createdAt` | ISO Date-Time | Yes | Backend-authoritative notification creation timestamp. |
| `readAt` | ISO Date-Time or Null | No | Backend-authoritative read timestamp. `null` means unread. |
| `target` | Object or Null | No | Typed optional destination metadata. |

#### Target-Specific Fields

##### Association Details

```json
{
  "type": "ASSOCIATION_DETAILS",
  "available": true,
  "associationId": "association-001"
}
```

##### Association Invitations

```json
{
  "type": "ASSOCIATION_INVITATIONS",
  "available": true
}
```

##### Association Join Request

```json
{
  "type": "ASSOCIATION_JOIN_REQUEST",
  "available": true,
  "requestId": "join-request-001"
}
```

##### Rental Details

```json
{
  "type": "RENTAL_DETAILS",
  "available": true,
  "contractId": "rental-contract-001"
}
```

##### Rental Verification Request

```json
{
  "type": "RENTAL_VERIFICATION_REQUEST",
  "available": true,
  "requestId": "rental-link-request-001"
}
```

##### Rental Tenant Review

```json
{
  "type": "RENTAL_TENANT_REVIEW",
  "available": true,
  "contractId": "rental-contract-002"
}
```

##### Rental Termination Review

```json
{
  "type": "RENTAL_TERMINATION_REVIEW",
  "available": true,
  "contractId": "rental-contract-004",
  "requestId": "rental-termination-request-001"
}
```

##### Payment Details

```json
{
  "type": "PAYMENT_DETAILS",
  "available": true,
  "paymentId": "wallet-payment-2000"
}
```

##### Transaction Details

```json
{
  "type": "TRANSACTION_DETAILS",
  "available": true,
  "transactionId": "wallet-transaction-1002"
}
```

#### Target Rules

- Target identifiers must be non-empty when required by their target type.
- Association Invitations requires no object identifier.
- A target marked `available: false` remains historical context only and must not navigate.
- A structurally invalid target makes the notification payload inconsistent.
- Flutter must never interpret a notification target as authorization to perform a mutation.
- No target may contain arbitrary client route text.

#### Read-State Rules

- `readAt = null` means the notification is unread.
- A non-null `readAt` must not be earlier than `createdAt`.
- `unreadCount` is the authenticated user's global unread total across all modules.
- `unreadCount` must be zero or greater.
- The number of unread items in the current page may be smaller than `unreadCount`.
- Flutter must not recalculate the global unread badge from only the currently loaded page.
- The shared app-bar / bottom-navigation badge uses the backend-authoritative total.

#### Ordering and Cursor Rules

- MOB-12 requests exactly 20 records per page.
- Records are ordered newest first by backend-authoritative creation time with a deterministic tie-breaker.
- Notification IDs must be unique in each page.
- Notification IDs must remain unique across pages for one unchanged query sequence.
- `cursor` is opaque.
- Flutter must not parse, increment, manufacture, or interpret the cursor.
- When `hasMore = true`, the returned page must not be empty and `nextCursor` must be non-empty.
- When `hasMore = false`, `nextCursor` is null, omitted, or empty according to the final DTO serializer policy.
- Changing the module filter resets pagination to the first page.
- Refresh replaces the first-page read snapshot for the current filter.

#### Safe Refresh / Failure Rule

- A transient network or service failure may allow already loaded notification rows to remain visible as safe cached in-memory presentation.
- Authentication or authorization failure must hide protected notification content rather than preserve it as readable inbox data.
- The shared unread badge must not continue exposing a protected count after the authenticated session is no longer valid.
- Final client implementation must treat `authenticationRequired` / `forbidden` differently from retryable network failures.

#### Expected Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_NOTIFICATION_QUERY` | Invalid module, limit, or cursor |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `NOTIFICATIONS_FORBIDDEN` | User cannot access notifications |
| `503 Service Unavailable` | `NOTIFICATIONS_UNAVAILABLE` | Notification inbox cannot currently be loaded |
| `500 Internal Server Error` | `NOTIFICATIONS_SERVER_ERROR` or stable server code | Unexpected notification read failure |

A structurally invalid successful payload must not be rendered or appended as authoritative notification data.

---

### MOB-12 Mark One Notification Read

```http
PATCH /api/notifications/:notificationId/read
```

Marks one notification belonging to the authenticated user as read.

No request body is required.

#### Rules

- The backend must authenticate the current user.
- The backend must verify notification ownership.
- The notification must not be readable or mutable through another user's account.
- The operation is idempotent.
- Marking an already-read notification again must not decrement the global unread count again.
- The backend returns the authoritative stored `readAt`.
- The backend returns the updated global `unreadCount`.
- The endpoint does not execute the notification's business target.

#### Successful Response

```json
{
  "success": true,
  "code": "NOTIFICATION_MARKED_READ",
  "message": "Notification marked as read.",
  "data": {
    "notificationId": "notification-1001",
    "readAt": "2026-08-17T09:30:00+03:00",
    "unreadCount": 2
  }
}
```

#### Response Rules

- Returned `notificationId` must match the requested identifier.
- `readAt` is backend-authoritative.
- `readAt` must not precede the notification's `createdAt`.
- `unreadCount` must be zero or greater.
- Flutter may optimistically mark the row read and decrement the badge while the request is pending.
- On success, Flutter must replace the optimistic timestamp/count with the returned authoritative values.
- On failure, Flutter rolls back the optimistic row state and unread badge.

#### Expected Mark-Read Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `400 Bad Request` | `INVALID_NOTIFICATION_ID` | Notification identifier is structurally invalid |
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `NOTIFICATION_READ_FORBIDDEN` | Notification does not belong to the authenticated user or cannot be read |
| `404 Not Found` | `NOTIFICATION_NOT_FOUND` | Notification does not exist or is not visible to the user |
| `503 Service Unavailable` | `NOTIFICATION_READ_UNAVAILABLE` | Read-state update cannot currently be completed |
| `500 Internal Server Error` | Stable server code | Unexpected read-state mutation failure |

---

### MOB-12 Mark All Notifications Read

```http
PATCH /api/notifications/read-all
```

Marks all currently unread notifications belonging to the authenticated user as read.

No request body is required.

#### Rules

- The backend identifies the user from JWT authentication.
- The operation is user-scoped, not filter-scoped.
- If MOB-12 currently displays Rentals only, Mark All still applies to all of the authenticated user's unread notifications across the approved modules.
- The operation is idempotent.
- Already-read notifications keep their original historical `readAt`.
- Previously unread notifications receive the authoritative read timestamp used by the operation.
- The endpoint returns the updated global unread count.
- A successful result must not depend on how many notification pages are currently loaded in Flutter.

#### Successful Response

```json
{
  "success": true,
  "code": "ALL_NOTIFICATIONS_MARKED_READ",
  "message": "All notifications marked as read.",
  "data": {
    "readAt": "2026-08-17T09:35:00+03:00",
    "unreadCount": 0
  }
}
```

#### Response Rules

- `readAt` is backend-authoritative for notifications that were unread at the time of the mutation.
- `unreadCount` is the authoritative global result and must be zero or greater.
- Flutter may optimistically mark currently loaded unread rows read.
- On success, Flutter adopts the backend timestamp for rows that were previously unread.
- Rows that were already read retain their earlier `readAt`.
- On failure, Flutter rolls back the loaded list and shared unread badge.

The approved successful mobile feedback is:

```text
All notifications marked as read.
```

#### Expected Mark-All Errors

| HTTP Status | Stable Code | Meaning |
|---|---|---|
| `401 Unauthorized` | `AUTHENTICATION_REQUIRED` | Session missing or expired |
| `403 Forbidden` | `NOTIFICATIONS_READ_ALL_FORBIDDEN` | User cannot update notification read state |
| `503 Service Unavailable` | `NOTIFICATIONS_READ_ALL_UNAVAILABLE` | Mark-all operation cannot currently be completed |
| `500 Internal Server Error` | Stable server code | Unexpected mark-all failure |

---

### MOB-12 Mutation Concurrency and Flutter Alignment

Current Flutter uses:

- `notification_models.dart` for module, type, filter, typed target, page, query, read-result, and failure contracts.
- `notification_unread_count_provider.dart` for one shared unread-count state used by MOB-12 and shared navigation badges.
- `notifications_provider.dart` for replaceable page, mark-one-read, and mark-all-read boundaries.
- `notifications_screen.dart` for the Inbox UI.
- `DarraAppShell` and `DarraBottomNavigation` for shared navigation / badge presentation.

Current Flutter rules:

- Automatic Riverpod retry is disabled for the Notifications provider.
- Read mutations are serialized locally.
- Filter changes, refresh, and pagination do not proceed while a read mutation is pending.
- Mark One Read and Mark All Read use optimistic UI updates with rollback.
- Successful mutations adopt backend-authoritative `readAt` and `unreadCount`.
- Pagination failure preserves previously loaded records.
- Module-filter results still use the global backend unread count.
- The final protected-data rule requires authentication / authorization failures to hide protected rows and unread badge data rather than preserving them like a transient network failure.
- Notification targets map through typed Flutter route helpers only.
- The Notifications screen does not expose direct business mutations such as Accept Invitation.
- The supplied designer-only confetti behavior is not part of the approved implementation.

The current temporary mock store is development-only and must be replaced by Dio / NestJS without moving ownership, unread-count, read-time, target-availability, or authorization rules into Flutter.

---

## 6.7 Administration

Status: Not defined yet.

---

## 7. Current Approved Mobile API Summary

### 7.1 Jam3ete

| Screen / Feature | Method | Endpoint | Contract |
|---|---|---|---|
| ASC-02 Public Jam3ete | GET | `/api/associations?visibility=PUBLIC` | Draft Approved |
| ASC-03 Jam3ete Details | GET | `/api/associations/:associationId` | Draft Approved |
| ASC-04 Validate Join Code | POST | `/api/associations/join-codes/validate` | Approved |
| ASC-05 / ASC-06 Create Jam3ete | POST | `/api/associations` | Approved |
| ASC-08 Management | GET | `/api/associations/:associationId/management` | Approved |
| ASC-09 Members & Shares | GET | `/api/associations/:associationId/management/members` | Approved |
| ASC-09 Adjust Shares | PATCH | `/api/associations/:associationId/members/:memberId/shares` | Approved |
| ASC-09 Remove Member | DELETE | `/api/associations/:associationId/members/:memberId` | Approved |
| Join Request | POST | `/api/associations/:associationId/join-requests` | Draft Approved |
| Cancel Join Request | PATCH | `/api/association-join-requests/:requestId/cancel` | Draft Approved |
| ASC-10 Receiving Schedule | GET | `/api/associations/:associationId/management/schedule` | Approved |
| ASC-10 Save Receiving Schedule | PUT | `/api/associations/:associationId/management/schedule` | Approved |
| ASC-11 Join Requests | GET | `/api/associations/:associationId/management/join-requests` | Approved |
| ASC-11 Approve Join Request | PATCH | `/api/association-join-requests/:requestId/approve` | Approved |
| ASC-11 Reject Join Request | PATCH | `/api/association-join-requests/:requestId/reject` | Approved |
| ASC-12 Invitations | GET | `/api/associations/:associationId/management/invitations` | Approved |
| ASC-12 Send Invitation | POST | `/api/associations/:associationId/management/invitations` | Approved |
| ASC-12 Cancel Invitation | PATCH | `/api/association-invitations/:invitationId/cancel` | Approved |
| ASC-13 Received Invitations | GET | `/api/users/me/association-invitations` | Approved |
| ASC-13 Accept Invitation | PATCH | `/api/association-invitations/:invitationId/accept` | Approved |
| ASC-13 Decline Invitation | PATCH | `/api/association-invitations/:invitationId/decline` | Approved |

### 7.2 Rentals

| Screen / Feature | Method | Endpoint | Contract |
|---|---|---|---|
| RNT-01 Rentals Home | GET | `/api/rentals/contracts/me` | Draft Approved |
| RNT-01 Submit Contract Code | POST | `/api/rentals/contracts/link-requests/by-code` | Draft Approved |
| RNT-02 / RNT-03 Create Contract | POST | `/api/rentals/contracts` | Draft Approved |
| RNT-04 Contract Saved and Share | N/A | Consumes successful `POST /api/rentals/contracts` response; no second mutation | Draft Approved |
| RNT-03 Resubmit Returned Contract | PATCH | `/api/rentals/contracts/:contractId/resubmit` | Draft Approved |
| RNT-05 Tenant Verification | GET | `/api/rentals/link-requests/:requestId` | Draft Approved |
| RNT-05 Approve Username | PATCH | `/api/rentals/link-requests/:requestId/approve` | Draft Approved |
| RNT-05 Reject Username | PATCH | `/api/rentals/link-requests/:requestId/reject` | Draft Approved |
| RNT-06 Tenant Contract Review | GET | `/api/rentals/contracts/:contractId/review` | Draft Approved |
| RNT-06 Approve Contract | PATCH | `/api/rentals/contracts/:contractId/approve` | Draft Approved |
| RNT-06 Return with Notes | PATCH | `/api/rentals/contracts/:contractId/return` | Draft Approved |
| RNT-07 Contract Details | GET | `/api/rentals/contracts/:contractId` | Draft Approved |
| RNT-07 Latest Six Payments | GET | `/api/rentals/contracts/:contractId/payments?limit=6` | Draft Approved |
| RNT-07 Contract History | GET | `/api/rentals/contracts/:contractId/history` | Draft Approved |
| RNT-08 Request Termination | POST | `/api/rentals/contracts/:contractId/termination-requests` | Draft Approved |
| RNT-09 Read Termination Request | GET | `/api/rentals/contracts/:contractId/termination-request` | Draft Approved |
| RNT-09 Approve Termination | PATCH | `/api/rental-termination-requests/:requestId/approve` | Draft Approved |
| RNT-09 Reject Termination | PATCH | `/api/rental-termination-requests/:requestId/reject` | Draft Approved |
| Rental Categories | GET | `/api/rentals/categories` | Implemented locally (not deployed) |
| Admin Rentals Category Filter | GET | `/api/admin/rentals?category=RESIDENTIAL\|COMMERCIAL\|VEHICLE\|MACHINERY` | Implemented locally (not deployed) |

### 7.3 Wallet

| Screen / Feature | Method | Endpoint | Contract |
|---|---|---|---|
| MOB-08 Unified Wallet Summary | GET | `/api/wallet` | Draft Approved |
| MOB-08 Recent Transactions | GET | `/api/transactions?limit=5` | Draft Approved |
| MOB-09 Transaction Filter Options | GET | `/api/transactions/filter-options` | Draft Approved |
| MOB-09 All Transactions | GET | `/api/transactions` with approved filters, `limit=20`, and optional cursor | Draft Approved |
| MOB-10 Transaction Details | GET | `/api/transactions/:transactionId` | Draft Approved |
| MOB-11 Payment Details | GET | `/api/payments/:paymentId` | Draft Approved |
| MOB-16 Read Mock Payment Card | GET | `/api/users/me/mock-payment-card` | Draft Approved |
| MOB-16 Create Mock Payment Card | POST | `/api/users/me/mock-payment-card` | Draft Approved |
| MOB-16 Remove Mock Payment Card | DELETE | `/api/users/me/mock-payment-card` | Draft Approved |

MOB-08 through MOB-11 read contracts and the MOB-16 synthetic mock-card profile contract are approved at the current checkpoint.

---


### 7.4 Notifications

| Screen / Feature | Method | Endpoint | Contract |
|---|---|---|---|
| MOB-12 Notifications | GET | `/api/notifications` with optional module, `limit=20`, and optional cursor | Draft Approved |
| MOB-12 Mark Notification Read | PATCH | `/api/notifications/:notificationId/read` | Draft Approved |
| MOB-12 Mark All Notifications Read | PATCH | `/api/notifications/read-all` | Draft Approved |

MOB-12 uses typed notification targets and a backend-authoritative global unread count.

The backend does not return raw Flutter routes.

---

### 7.5 Users, Profile, and Settings

| Screen / Feature | Method | Endpoint | Contract |
|---|---|---|---|
| MOB-14 Profile | GET | `/api/users/me/profile` | Draft Approved |
| MOB-15 Edit Profile | TBD | Transport binding pending source-level synchronization | Implementation Complete / Transport Pending |
| MOB-17 Settings | GET | `/api/users/me/settings` | Draft Approved |
| MOB-17 Update In-app Notifications | PATCH | `/api/users/me/settings` | Draft Approved |

MOB-15 is implemented and verified in Flutter, but this document does not invent its exact method/path/DTO/error-code contract before source-level backend binding.

MOB-17 mutates only the In-app Notifications preference in the approved first version.

Secure Logout remains part of the future Authentication/session contract and is not a Settings-specific token endpoint.

## 8. Current Backend Implementation Status

The API contracts above describe the approved application boundary.

The NestJS backend has not yet been installed or implemented.

Current Flutter Jam3ete behavior uses:

- Riverpod providers.
- Mock responses.
- Mock member mutations.
- Shared ASC-08 / ASC-09 / ASC-10 management mock data.
- Mock receiving-schedule assignments, draft saving, and local versioning.
- Mock ASC-11 join-request state and mutations.
- Mock ASC-12 owner-side invitation state and mutations.
- Mock ASC-13 received-invitation state and response mutations.
- Client-side display calculations.

The Rentals API boundary for RNT-01 through RNT-09 is draft-approved in this document.

Current Flutter Users / Profile / Settings implementation status:

- MOB-14 Profile is implemented through a replaceable authenticated-user read boundary. Approved endpoint: `GET /api/users/me/profile`.
- MOB-15 Edit Profile is implemented, verified, and committed as `e988525 feat(profile): implement MOB-15 edit profile`.
- MOB-15 exact transport method/path/DTO/error-code contract remains pending source-level synchronization; it must not be inferred from MOB-14 or invented in documentation.
- MOB-15 final success-response payload shape remains part of the pending transport-level binding and must be confirmed from committed source plus the future NestJS DTO/service design.
- MOB-15 Flutter blocks duplicate in-flight saves and uses a dedicated validated mutation boundary; exact editable-field and transport rules must be synchronized from the committed implementation before NestJS binding.
- MOB-16 Manage Mock Payment Card is implemented, verified, and committed as `d18f396 feat(wallet): implement MOB-16 mock payment card`.
- MOB-17 Settings is implemented and fully verified locally; its implementation/tests/documentation are synchronized in the current focused source-control checkpoint.
- MOB-17 uses the approved `GET /api/users/me/settings` and `PATCH /api/users/me/settings` boundaries.
- MOB-17 first-version Settings state is English-only and contains only the In-app Notifications preference as a mutable setting.
- MOB-17 Terms navigation reuses MOB-06 in read-only Settings context.
- Profile and Settings share reusable logout confirmation UI, while real access/refresh-token cleanup remains pending the centralized Auth/session layer.
- Real NestJS / Dio integration remains pending for MOB-14 through MOB-17.

Current Flutter Wallet implementation status:

- MOB-08 Unified Wallet: Implemented using dedicated Wallet domain models, a replaceable `walletLoaderProvider`, a read-only `unifiedWalletProvider`, explicit response validation, protected failure handling, pull-to-refresh, manual Retry, shared-shell integration, and automated tests; real NestJS / Dio integration is pending.
- MOB-08 uses the approved `GET /api/wallet` and `GET /api/transactions?limit=5` backend-ready read boundaries.
- MOB-09 All Transactions: Implemented using dedicated filter/query/page models, a replaceable filter-options loader, a replaceable paged transaction loader, explicit cursor pagination, filtering, protected failure handling, pull-to-refresh, load-more retry, shared-shell integration, and automated tests; real NestJS / Dio integration is pending.
- MOB-09 uses the approved `GET /api/transactions/filter-options` and filtered/paged `GET /api/transactions` boundaries with a fixed Flutter page size of 20.
- MOB-10 Transaction Details: Implemented using dedicated detail/failure models, a replaceable read-by-ID loader, strict requested-ID/response-ID validation, JOD validation, protected failure handling, source/payment navigation boundaries, real route integration, and automated tests; real NestJS / Dio integration is pending.
- MOB-10 uses the approved `GET /api/transactions/:transactionId` read boundary.
- MOB-11 Payment Details: Implemented using dedicated payment-detail models, module-specific coverage models, a replaceable read-by-ID loader, strict requested-ID/response-ID validation, JOD validation, seven-state payment lifecycle presentation, source/transaction navigation, payment timeline presentation, protected failure handling, real route integration, and automated tests; real NestJS / Dio integration is pending.
- MOB-11 uses the approved `GET /api/payments/:paymentId` read boundary.
- Shared Wallet transaction records preserve `status` and backend-authoritative `canOpenSource` in addition to transaction, payment, type, title, source, amount, and timestamp identity.
- MOB-11 keeps `paymentNumber` distinct from internal `paymentId`.
- Flutter validates JOD currency where the response carries currency, positive amounts, valid identity, unique transaction IDs, newest-first ordering, MOB-08's five-record limit, MOB-09's 20-record page constraint, valid cursor state, MOB-10 route/response identity, MOB-11 route/response identity, coverage/source consistency, and payment timeline consistency.
- The temporary MOB-11 mock may synthesize deterministic timeline fixture timestamps for training UI/tests only; production payment timeline state remains backend-authoritative.
- Riverpod automatic retry is disabled for the current Wallet transaction/payment detail providers so retry remains explicit and user-triggered.
- MOB-08 through MOB-11 do not implement real money transfer, Bank Top-up, Add Money, Security Deposit, real banking integration, real payment-card storage, financial-proof PDF receipt generation, payment mutation, or transaction-location behavior.
- MOB-16 Manage Mock Payment Card: Implemented using dedicated synthetic-card domain models, a replaceable loader/create/remove boundary, zero-or-one current-card state, protected-data handling, authoritative conflict reload, Profile-sourced cardholder identity, explicit create/remove confirmation behavior, and automated tests; real NestJS / Dio integration is pending.
- MOB-16 uses the approved `GET /api/users/me/mock-payment-card`, `POST /api/users/me/mock-payment-card`, and `DELETE /api/users/me/mock-payment-card` boundaries.
- MOB-16 does not accept or store PAN, CVV/CVC, PIN, IBAN, bank credentials, or real processor data, and its mutations do not change the Wallet ledger or historical payments/transactions.

Current Flutter Notifications implementation status:

- MOB-12 Notifications: Implemented using dedicated notification domain models, typed target models, one shared unread-count provider, a replaceable page loader, replaceable Mark One Read and Mark All Read executors, cursor-ready page state, optimistic read mutations with rollback, shared-shell badge integration, real `/notifications` routing, and automated tests; real NestJS / Dio integration is pending.
- MOB-12 uses the approved `GET /api/notifications`, `PATCH /api/notifications/:notificationId/read`, and `PATCH /api/notifications/read-all` boundaries.
- The current page size is 20.
- Module filters are All, Jam3ete, Rentals, and Wallet.
- The backend unread count is global even when the visible page is filtered.
- Successful read mutations return authoritative `readAt` and global `unreadCount`.
- Notification targets are typed; the backend does not provide raw Flutter routes.
- Flutter maps target types to existing approved Jam3ete, Rentals, MOB-10, and MOB-11 route helpers.
- The destination screen must independently re-authorize access.
- The Notifications screen does not directly perform the target business mutation.
- Riverpod automatic retry is disabled for the current Notifications provider.
- The protected-data rule requires authentication / authorization failures to hide protected notification rows and unread badge data; transient network failures may preserve safe already-loaded presentation with retry feedback.
- The temporary Notifications mock store is training-only and does not replace backend ownership, pagination, unread-count, read-time, or authorization rules.

Current Flutter Rentals implementation status:

- RNT-01 Rentals Home: Implemented using temporary Riverpod providers and mock responses; real NestJS / Dio integration is pending.
- RNT-02 Create / Edit Contract Profile: Implemented using backend-ready draft, edit-load, validation, and mock-provider boundaries; real NestJS / Dio integration is pending.
- RNT-03 Review Contract: Implemented as the explicit create / resubmit review boundary using temporary Riverpod mutation providers and simulated backend responses; real NestJS / Dio integration is pending.
- RNT-04 Contract Saved and Share: Implemented as the successful initial-Create result-consumption and sharing screen using retained submission state plus replaceable clipboard/native-share executors; real NestJS / Dio integration is pending.
- RNT-05 Tenant Verification Request: Implemented using dedicated tenant-verification domain models, a Riverpod provider boundary, temporary mock store, replaceable load / approve / reject executors, authoritative conflict reload, privacy-safe rendering, and automated tests; real NestJS / Dio integration is pending.
- RNT-06 Tenant Contract Review: Implemented using dedicated tenant-review domain models, replaceable read / approve / return boundaries, exact revision-safe decisions, authoritative conflict reload, processed read-only states, protected-data handling, and automated tests; real NestJS / Dio integration is pending.
- RNT-07 Contract Details: Implemented using dedicated contract-details domain models plus independent Contract Details, Latest Payments, and Contract History Riverpod read boundaries; PAY-013 fields, permission-driven actions, termination-entry routing, protected-data handling, and automated tests are implemented; real NestJS / Dio integration is pending.
- RNT-08 Request Contract Termination: Implemented using dedicated termination-request domain models, a replaceable Riverpod contract-context loader and mutation executor, retry-safe `Idempotency-Key` handling, temporary mock backend behavior, protected failure handling, requester-side Rentals Home synchronization, real route integration, and automated tests; real NestJS / Dio integration is pending.
- RNT-09 Review Contract Termination: Implemented using dedicated termination-review domain models, replaceable read / approve / reject Riverpod boundaries, strict route/request identity validation, requester self-review prevention, processed read-only states, authoritative conflict refresh, current-user Rentals Home synchronization, protected-data handling, real route integration, and automated tests; real NestJS / Dio integration is pending.

Current RNT-03 API alignment:

- Initial creation uses `POST /api/rentals/contracts`.
- Returned With Notes resubmission uses `PATCH /api/rentals/contracts/:contractId/resubmit`.
- Create and resubmit mutations use an `Idempotency-Key`.
- Retrying the same unresolved retryable submission must reuse the same idempotency key.
- Clearing visible client feedback does not resolve the mutation; retrying the identical unresolved payload must still reuse that same idempotency key.
- A changed submission payload must use a new idempotency key.
- Flutter prevents duplicate submission while a mutation is in progress, but backend duplicate protection remains mandatory.
- RNT-03 preserves the latest backend revision number and sends it as `expectedRevisionNumber` for resubmission.
- Revision and lifecycle conflicts require authoritative reload rather than local conflict resolution.
- Client-side payment and schedule calculations are preview-only and must not replace backend-authoritative values.
- Local schedule rows are presentation previews only and are not persisted schedule records.
- Flutter must not silently continue a locally clamped month-end date into later preview periods; ambiguous calendar-boundary cases must defer to backend confirmation.
- Temporary mock responses must not fabricate authoritative schedules for calendar-boundary cases whose month-end semantics are not yet approved.
- Flutter does not generate Contract Codes, share links, authoritative schedules, lifecycle transitions, or tenant relationships.
- Successful initial creation passes the authoritative creation result forward to RNT-04; RNT-04 must not submit a second create request.
- Successful Returned With Notes resubmission continues to RNT-07 and expects the backend result to return `WAITING_FOR_TENANT_REVIEW`.
- Upfront-payment remainder behavior remains unresolved and must not be invented by Flutter, NestJS, Prisma, tests, or seed data.

Current RNT-04 API alignment:

- RNT-04 consumes the successful `POST /api/rentals/contracts` response already retained by the RNT-03 submission flow.
- RNT-04 does not issue a second `POST /api/rentals/contracts`.
- RNT-04 does not generate, recalculate, or fabricate the authoritative `contractId`, `displayId`, `status`, `revisionNumber`, Contract Code, Contract Code availability, application link, upfront result, or persisted schedule.
- `share.contractCode`, `share.appLink`, and `share.codeAvailable` remain backend-authoritative Create-response values.
- Contract Code copy and application-link copy are local device actions and do not require another backend mutation.
- Native sharing is a local device action and does not create a backend mutation.
- When `share.codeAvailable` is `false`, Flutter disables Contract Code copying and does not invent regeneration behavior.
- Direct access to RNT-04 without a retained successful Create result must recover safely and must not retry contract creation or fabricate share values.
- System-back behavior from RNT-04 must not reopen the already-consumed RNT-03 Create flow.
- RNT-04 may navigate to Rentals Home or to the implemented RNT-07 Contract Details screen using the authoritative `contractId`.
- RNT-04 does not directly create or open an RNT-05 verification request.
- RNT-05 begins only after a tenant submits the Contract Code and the backend creates the tenant-link verification request.
- Contract Code expiry, maximum attempts, cancellation, regeneration, and different-user concurrent pending-request behavior remain unresolved.
- No legal or digital-signature behavior is introduced by RNT-04.

Current RNT-05 API alignment:

- RNT-05 loads `/rentals/verification-requests/:requestId` from the authoritative route parameter and maps it to `GET /api/rentals/link-requests/:requestId`.
- Flutter does not use a fixed verification-request identifier outside the current training mock data.
- The implemented RNT-05 model matches the approved safe response fields: `requestId`, contract identifiers/summary, requester identity display fields, `status`, `requestedAt`, and decision permissions.
- Flutter does not add Contract Code, Verified ID, real-photo, OTP, SMS, email-verification, national-number, or government-identity fields to the RNT-05 API model.
- Flutter treats the requester username as the account being approved or rejected; landlord approval is not represented as final tenant contract approval.
- Approve uses the existing `PATCH /api/rentals/link-requests/:requestId/approve` boundary with no request body.
- Reject uses the existing `PATCH /api/rentals/link-requests/:requestId/reject` boundary and forwards an optional normalized reason.
- The current Flutter implementation does not invent an RNT-05-specific rejection-reason maximum length.
- While a decision mutation is in progress, Flutter blocks duplicate Approve / Reject actions.
- A successful Approve result must return request status `APPROVED` and contract status `WAITING_FOR_TENANT_REVIEW`.
- A successful Reject result must return request status `REJECTED` and contract status `TENANT_VERIFICATION_REJECTED`.
- Flutter validates decision responses against the current `requestId` and `contractId` before applying the local successful state.
- `RENTAL_LINK_REQUEST_ALREADY_PROCESSED` and `RENTAL_LINK_REQUEST_STATE_CONFLICT` require authoritative reload through the RNT-05 GET endpoint.
- Authorization, authentication, and not-found failures remove protected requester/contract data from the visible RNT-05 state.
- Temporary unavailable failures expose explicit user Retry behavior.
- Processed Approved / Rejected requests are rendered read-only and do not expose another decision action.
- RNT-05 `OPEN CONTRACT` uses the authoritative `contractId` and routes to the implemented RNT-07 Contract Details screen.
- RNT-05 Back returns to Rentals Home.
- RNT-05 does not navigate the landlord directly to RNT-06; successful approval only makes the tenant eligible for the later tenant-review flow.
- RNT-04 does not directly create or open RNT-05.
- No RNT-05-specific `Idempotency-Key` contract was invented; backend latest-state validation and conflict protection remain authoritative.
- Contract Code expiry, maximum attempts, cancellation, regeneration, and concurrent pending-request policy remain unresolved.

Current RNT-06 API alignment:

- RNT-06 loads the latest reviewable contract revision through `GET /api/rentals/contracts/:contractId/review`.
- Only the successfully verified linked tenant may receive protected RNT-06 contract-review data.
- Approve uses `PATCH /api/rentals/contracts/:contractId/approve` and submits the exact displayed `revisionNumber`.
- Return With Notes uses `PATCH /api/rentals/contracts/:contractId/return` and submits the exact displayed `revisionNumber` plus normalized meaningful notes.
- Successful tenant approval returns `APPROVED`; Flutter does not promote it locally to `READY_TO_START` or `ACTIVE`.
- Successful Return With Notes returns `RETURNED_WITH_NOTES` and returns the workflow to landlord edit/resubmit before the tenant reviews a newer revision.
- Already-processed, revision-conflict, and lifecycle/state-conflict results require an authoritative RNT-06 reload.
- Authentication, authorization, and not-found failures hide protected contract-review data.
- No RNT-06-specific `Idempotency-Key` contract is introduced; backend latest-state validation, revision matching, transaction boundaries, and duplicate-decision protection remain mandatory.

Current RNT-07 API alignment:

- RNT-07 uses the authoritative route `/rentals/:contractId`.
- Main contract data uses `GET /api/rentals/contracts/:contractId`.
- Latest Payments uses `GET /api/rentals/contracts/:contractId/payments?limit=6`.
- Contract History uses `GET /api/rentals/contracts/:contractId/history`.
- The three RNT-07 read boundaries remain independently replaceable and independently retryable when the failure can safely remain section-scoped.
- Protected authentication, authorization, and not-found failures hide contract data.
- The main response remains authoritative for role, lifecycle status, revision, party relationship, contract/property data, persisted payment configuration, full schedule, termination summary, and permissions.
- Flutter preserves `APPROVED` exactly as returned and does not implement the still-open automatic activation rule.
- Pre-agreement contracts do not receive fabricated persisted payment records or persisted schedule truth.
- Latest Payments means at most six payment records, newest first, regardless of 1-, 3-, or 6-month frequency.
- Each Latest Payments record includes the backend-authoritative `paymentNumber`, covered period, due date, amount, status, and optional `paidAt` when available.
- `paymentNumber` is the user-facing backend value required by the approved Payment Details workflow and is distinct from internal `paymentId` and schedule `sequence`.
- Current rental payment wire statuses are `SCHEDULED`, `DUE`, `PROCESSING`, `PAID`, `FAILED`, `RETRYING`, and `OVERDUE`.
- `SCHEDULED` maps to the business-baseline `Upcoming` concept; `DUE` means the due date has arrived; `OVERDUE` means the due date passed without success and without any fee.
- `paidAt` is never manufactured from `scheduledDate`; under the current initial contract it is accepted only for `PAID` records when available.
- RNT-07 retains `paymentId` for the implemented MOB-11 Payment Details integration and optional `transactionId` for the implemented MOB-10 Transaction Details integration.
- MOB-10 and MOB-11 use the approved shared transaction-detail and payment-detail contracts in Section 6.5. RNT-07 does not invent substitute detail schemas.
- RNT-07 does not define a PDF schedule-export endpoint or a termination mutation endpoint.
- RNT-08 and RNT-09 remain the dedicated mutual-termination mutation workflow.

Current RNT-08 API alignment:

- RNT-08 uses the mobile route `/rentals/:contractId/termination/request`.
- RNT-08 reuses `GET /api/rentals/contracts/:contractId` for authoritative contract context and does not invent a separate request-form read endpoint.
- The current contract ID, role, status, other-party display context, `canRequestTermination`, and pending-termination state remain backend-authoritative.
- Request creation uses `POST /api/rentals/contracts/:contractId/termination-requests`.
- The mutation request body contains only the normalized meaningful `reason`; requester identity comes from JWT authentication.
- Flutter does not hardcode an RNT-08-specific reason-length limit.
- Flutter requires explicit user confirmation before creating the request.
- Flutter blocks duplicate local in-flight submission.
- Retrying the same unresolved retryable request reuses its existing `Idempotency-Key`.
- A deliberately different submission, including a changed reason, receives a new `Idempotency-Key`.
- Successful creation must return the matching `contractId`, a non-empty `requestId`, request status `PENDING`, contract status `TERMINATION_REQUESTED`, contextual requester role, and request timestamp.
- A successful RNT-08 request does not terminate the contract.
- The requester cannot review their own pending request.
- RNT-09 remains the other party's approval / rejection boundary.
- Temporary requester-side Flutter synchronization sets the current contract to `TERMINATION_REQUESTED`, disables another local termination request, and does not fabricate the other party's Needs Attention item.
- Authentication, authorization, and not-found failures hide protected context.
- Already-pending and lifecycle/state conflicts require authoritative recovery instead of a blind duplicate create.
- Network/server retry preserves the unresolved mutation identity.
- Automatic termination, auto-approval, timeout, cancellation, effective-date input, fees, penalties, settlement, legal-signature, and digital-signature behavior are not introduced by RNT-08.

Current RNT-09 API alignment:

- RNT-09 uses the mobile route `/rentals/:contractId/termination/:requestId/review`.
- RNT-09 reuses `GET /api/rentals/contracts/:contractId` for authorized contract context.
- RNT-09 loads the current/latest termination request through `GET /api/rentals/contracts/:contractId/termination-request`.
- The read endpoint is contract-scoped even though the route also contains `requestId`; Flutter verifies that the returned `requestId` matches the route before showing protected decision content or enabling a mutation.
- A route/response `contractId` or `requestId` mismatch is treated as inconsistent/stale state and blocks Approve / Reject.
- The requester is read-only and cannot approve or reject their own request.
- Only the linked non-requesting party may receive `canApprove` / `canReject` while the request is still `PENDING`.
- Processed `APPROVED` and `REJECTED` requests are read-only.
- Approve uses `PATCH /api/rental-termination-requests/:requestId/approve` with no request body.
- Successful Approve must return the matching request/contract, request status `APPROVED`, contract status `TERMINATED`, and backend-generated `effectiveAt`.
- `effectiveAt` is the server-side approval timestamp recorded inside the authoritative decision transaction; Flutter does not submit or select it.
- Future obligations after `effectiveAt` are backend-managed and must no longer behave as active/due obligations, while original schedule/payment history remains preserved.
- RNT-09 does not invent `CANCELLED` or `VOIDED` payment wire statuses.
- Reject uses `PATCH /api/rental-termination-requests/:requestId/reject`.
- Reject forwards an optional normalized note; whitespace-only input becomes `null`.
- No RNT-09-specific maximum rejection-note length is hardcoded in Flutter.
- Successful Reject must return request status `REJECTED` and contract status `TERMINATION_REJECTED`.
- Flutter does not interpret `TERMINATION_REJECTED` as terminated/inactive and does not locally restore `canRequestTermination`.
- Future termination eligibility after rejection remains backend-authoritative.
- RNT-09 blocks a second local decision while one mutation is in progress.
- No RNT-09-specific `Idempotency-Key` is defined or sent.
- Backend latest-state validation and atomic `PENDING` checks remain responsible for stale/concurrent decision protection.
- `RENTAL_TERMINATION_ALREADY_DECIDED` and `RENTAL_TERMINATION_STATE_CONFLICT` require authoritative refresh before another decision can be offered.
- Flutter does not blindly retry an uncertain decision mutation; the user refreshes the latest server state first.
- Authentication, authorization, and not-found failures hide protected contract/request data.
- Successful temporary Flutter synchronization updates only the current user's local Rentals state and removes the matching termination attention item; the other party's independent client state is never fabricated.
- Successful Approve / Reject returns the user to RNT-07 Contract Details, where terminated contracts remain historical read-only.
- All RNT-09 persistence, concurrency, audit behavior, effective-time handling, and future-obligation behavior remain backend-authoritative.

Current client Idempotency-Key implementation hardening:

- The API rule remains unchanged: retrying the same unresolved intentional mutation reuses the same `Idempotency-Key`, while a distinct intentional submission uses a new key.
- The Flutter implementation adds an in-memory sequence component when generating new Create / Resubmit and RNT-08 termination-request keys so distinct intentional submissions cannot accidentally receive the same key within the same test-clock microsecond.
- The sequence component is a client implementation detail; it does not change the API header name, request schema, response schema, or backend idempotency responsibilities.
- Reuse of the stored pending request still preserves the original key for the same unresolved retry.

Historical verified Flutter checkpoint for RNT-05 retained for traceability:

- RNT-05 provider tests: 5 / 5 passed.
- RNT-05 screen widget tests: 8 / 8 passed.
- RNT-05 focused total: 13 / 13 passed.
- RNT-01 Rentals Home integration tests: 11 / 11 passed.
- RNT-01 -> RNT-05 navigation passes the verification `requestId` through the approved route.
- Complete Flutter regression suite: 164 / 164 passed.
- Flutter static analysis: No issues found.
- Physical Android release-APK runtime verification: Pending.
- Real NestJS / Dio integration: Pending.
- Next active Rentals screen at that historical checkpoint: RNT-06 Tenant Contract Review.

Historical verified Flutter checkpoint for RNT-07 retained for traceability:

- RNT-07 provider-focused tests: 14 / 14 passed.
- RNT-07 screen widget tests: 13 / 13 passed.
- RNT-07 focused provider + screen total: 27 / 27 passed.
- Complete Flutter regression suite: 209 / 209 passed.
- Flutter static analysis: No issues found.
- Verified `flutter analyze` result: `No issues found! (ran in 71.6s)`.
- Verified complete `flutter test` result: `00:52 +209: All tests passed!`.
- Verified focused RNT-07 result: `01:26 +27: All tests passed!`.
- `git diff --check`: No whitespace errors were reported for the verified RNT-07 checkpoint; only informational Windows LF-to-CRLF working-copy warnings were produced.
- Physical Android release-APK runtime verification: Pending.
- Real NestJS / Dio integration: Pending.
- Next active Rentals screen at that historical checkpoint: RNT-08 Request Contract Termination.

Historical verified Flutter checkpoint for RNT-08:

- RNT-08 provider-focused tests: 13 / 13 passed.
- RNT-08 screen widget tests: 7 / 7 passed.
- Real Rentals router regression tests: 2 / 2 passed.
- RNT-08 focused provider + screen + router total: 22 / 22 passed.
- Complete Flutter regression suite: 231 / 231 passed.
- Flutter static analysis: No issues found.
- Verified `flutter analyze` result after RNT-08 route integration: `No issues found! (ran in 6.9s)`.
- Verified focused RNT-08 result: `00:05 +22: All tests passed!`.
- Verified complete `flutter test` result: `00:43 +231: All tests passed!`.
- `git diff --check`: No whitespace errors were reported for the verified RNT-08 source checkpoint.
- Physical Android release-APK runtime verification: Pending.
- Real NestJS / Dio integration: Pending.
- Next active Rentals screen at that historical checkpoint: RNT-09 Review Contract Termination.

Historical verified Flutter checkpoint for RNT-09:

- RNT-09 provider-focused tests: 11 / 11 passed.
- RNT-09 screen widget tests: 8 / 8 passed.
- RNT-09 focused provider + screen total: 19 / 19 passed.
- Current real Rentals router regression tests: 3 / 3 passed.
- Complete Flutter regression suite: 251 / 251 passed.
- Flutter static analysis: No issues found.
- Verified RNT-09 screen result: `00:04 +8: All tests passed!`.
- Verified current real-router result: `00:07 +3: All tests passed!`.
- Verified complete `flutter analyze` result: `No issues found! (ran in 13.9s)`.
- Verified complete `flutter test` result: `00:51 +251: All tests passed!`.
- `git diff --check`: No whitespace errors were reported.
- RNT-09 route `/rentals/:contractId/termination/:requestId/review` opens the real implemented screen.
- Provider behavior covers authoritative load, route/request mismatch protection, requester read-only behavior, protected failures, Approve/Reject synchronization, duplicate-decision blocking, conflict invalidation, and inconsistent-response protection.
- Screen behavior covers pending review, Approve confirmation/success, Reject optional-note normalization/success, requester read-only state, protected failures, retryable read failures, and Refresh Status for authoritative decision recovery.
- Approved Rentals mobile screen implementation: 9 / 9 (100%).
- Physical Android release-APK runtime verification: Pending.
- Real NestJS / Dio integration: Pending.
- No remaining screen exists in the approved 9-screen Rentals mobile scope.

Latest verified Flutter checkpoint for MOB-15 / MOB-16 / MOB-17:

- MOB-15 Edit Profile is implemented, verified, and committed as `e988525 feat(profile): implement MOB-15 edit profile`.
- MOB-16 Manage Mock Payment Card is implemented, verified, and committed as `d18f396 feat(wallet): implement MOB-16 mock payment card`.
- MOB-17 Settings is implemented and fully verified locally; its implementation, tests, and documentation are synchronized in the current focused source-control checkpoint.
- MOB-15 route `/profile/edit` opens the real Edit Profile screen.
- MOB-16 route `/wallet/card` opens the real Manage Mock Payment Card screen.
- MOB-17 route `/profile/settings` opens the real Settings screen.
- MOB-15 transport-level mutation method/path/DTO remains pending source-level synchronization and is intentionally not invented here.
- MOB-16 approved backend-ready boundaries: `GET /api/users/me/mock-payment-card`, `POST /api/users/me/mock-payment-card`, and `DELETE /api/users/me/mock-payment-card`.
- MOB-17 approved backend-ready boundaries: `GET /api/users/me/settings` and `PATCH /api/users/me/settings`.
- MOB-15 exact editable-field transport DTO remains pending source-level synchronization; unsupported profile-photo, credential, banking/card, and unrelated account mutations remain outside the approved screen scope.
- MOB-16 supports Create, View, and Remove for a system-generated synthetic card only; no existing-card edit/replace and no real payment-card credentials are approved.
- MOB-17 exposes In-app Notifications, English language display, Terms and Conditions, and Logout; no Change Password duplication, Email Alerts, Push Notifications setting, or Arabic toggle is approved.
- Secure logout/token cleanup remains pending the centralized Auth/session implementation.
- Jam3ete implementation: 13 / 13 (100%).
- Rentals implementation: 9 / 9 (100%).
- Shared / Account implementation: 16 / 16 (100%).
- Approved Mobile implementation: 38 / 38 (100%).
- Approved total Core implementation: 38 / 45 (84.4%).
- MOB-15 focused tests: 19 / 19 passed.
- MOB-16 focused tests: 33 / 33 passed.
- MOB-17 targeted provider + screen + Profile-router tests: 18 / 18 passed.
- Complete Flutter regression suite: 442 / 442 passed.
- Flutter static analysis: No issues found (`4.9s`).
- `git diff --cached --check`: No whitespace errors.
- Real NestJS / Dio integration: Pending.
- Release APK / physical Android runtime verification: Pending.
- Approved Flutter mobile screen implementation is complete at 38 / 38; no approved mobile implementation screen remains.
- MOB-17 implementation and documentation are maintained as one focused source-control checkpoint.

Historical checkpoint preserved below without rewriting its point-in-time counts or next-screen statements.

Latest verified Flutter checkpoint for MOB-14:

- MOB-11 Payment Details and MOB-12 Notifications are committed as `4e25d8d feat(mobile): implement MOB-11 and MOB-12`.
- MOB-13 Favorites has been formally removed from the approved core scope and no Favorites API is approved.
- Approved Mobile screen scope is now 38.
- Approved total Core screen scope is now 45.
- MOB-14 Profile route `/profile` opens the real implemented Profile screen.
- MOB-15 `/profile/edit` and MOB-17 `/profile/settings` are registered child destinations.
- MOB-16 `/wallet/card` remains the registered Mock Payment Card destination.
- MOB-14 Profile focused provider + screen + router tests: 13 / 13 passed.
- Complete Flutter regression suite: 359 / 359 passed.
- Flutter static analysis: No issues found.
- Verified full `flutter analyze` result: `No issues found! (ran in 11.5s)`.
- `git diff --check`: No whitespace errors; the `app_routes.dart` LF/CRLF warning is informational only.
- MOB-14 Profile behavior covers authenticated identity, safe initials, username, Jam3ete count, Rental Contracts count, Wallet balance, permission-driven account navigation, pull-to-refresh, protected failures, retryable failures, response consistency validation, and training-only logout confirmation.
- MOB-14 contains no profile-photo upload, Favorites, Support Center, real card behavior, government-ID behavior, or real session/token implementation.
- `GET /api/users/me/profile` is the approved backend-ready MOB-14 read boundary.
- Mobile implemented screen count: 33 / 38 (86.8%).
- Total core implemented screen count: 33 / 45 (73.3%).
- Current MOB-14 source-control checkpoint remains pending final documentation synchronization and focused commit.
- Physical Android release-APK runtime verification: Pending.
- Real NestJS / Dio integration: Pending.
- Next active mobile screen: MOB-15 Edit Profile.

Previous verified Flutter checkpoint for MOB-11 + MOB-12:

- MOB-09 All Transactions and MOB-10 Transaction Details are already committed in source control as `6fe5bf9 feat(wallet): implement MOB-09 and MOB-10`.
- MOB-11 Payment Details provider-focused tests: 9 / 9 passed.
- MOB-11 Payment Details screen widget tests: 10 / 10 passed.
- MOB-11 payment / transaction integration tests: 2 / 2 passed.
- MOB-11 focused Wallet regression: 41 / 41 passed.
- MOB-12 Notifications provider tests: 11 / 11 passed.
- MOB-12 Notifications screen tests: 9 / 9 passed.
- MOB-12 real-router test: 1 / 1 passed.
- MOB-12 protected-data hardening tests: 6 / 6 passed.
- MOB-12 focused provider + screen + protected-data + router verification: 27 / 27 passed.
- Main Module Selection navigation regression after `Alerts` -> `Notifications`: 2 / 2 passed.
- Complete Flutter regression suite: 346 / 346 passed.
- Flutter static analysis: No issues found.
- Verified complete `flutter analyze` result: `No issues found! (ran in 16.6s)`.
- Verified complete `flutter test` result: `01:24 +346: All tests passed!`.
- `git diff --check`: No whitespace errors were reported; Windows LF/CRLF conversion warnings are informational only.
- MOB-11 route `/wallet/payments/:paymentId` opens the implemented Payment Details screen inside the shared DARRA shell.
- MOB-12 route `/notifications` opens the implemented Notifications screen inside the shared DARRA shell.
- The shared bottom-navigation destination is now user-facing `Notifications`; `AppRoutes.alerts` remains only a temporary compatibility alias.
- MOB-11 behavior covers payment identity, payment number, JOD amount, seven payment statuses, due date, module-specific coverage, optional `paidAt`, optional related transaction, typed source navigation, timeline, protected failures, Retry, and training-only framing.
- MOB-11 intentionally contains no `PAY NOW`, payment retry mutation, partial payment, overpayment, penalty, late fee, PDF receipt, real card, or real bank behavior.
- MOB-12 behavior covers All / Jam3ete / Rentals / Wallet filtering, newest-first grouping, cursor pagination, global unread count, Mark One Read, Mark All Read, optimistic rollback, typed targets, protected states, unavailable-target safety, real route integration, and verified 401/403 protected-data clearing with target-navigation blocking.
- MOB-12 does not contain designer-only direct Accept actions or confetti.
- Mobile implemented screen count: 32 / 39 (82.1%).
- Total core implemented screen count: 32 / 46 (69.6%).
- At that checkpoint, the MOB-11 + MOB-12 source-control commit remained pending final documentation synchronization and focused review.
- Physical Android release-APK runtime verification: Pending.
- Real NestJS / Dio integration: Pending.
- At that checkpoint, MOB-13 Favorites was the next planned mobile screen.

Historical verified Flutter checkpoint for MOB-09 + MOB-10:

- MOB-08 remains implemented and previously committed as the Unified Wallet foundation.
- MOB-09 All Transactions provider-focused tests: 7 / 7 passed.
- MOB-09 All Transactions screen widget tests: 5 / 5 passed.
- MOB-10 Transaction Details provider-focused tests: 8 / 8 passed.
- MOB-10 Transaction Details screen widget tests: 7 / 7 passed.
- Current Wallet real-router regression tests: 5 / 5 passed.
- Focused MOB-10 provider + screen + Wallet router verification: 20 / 20 passed.
- Complete Flutter regression suite: 298 / 298 passed.
- Flutter static analysis: No issues found.
- Verified focused result: `00:12 +20: All tests passed!`.
- Verified complete `flutter analyze` result: `No issues found! (ran in 7.4s)`.
- Verified complete `flutter test` result: `01:15 +298: All tests passed!`.
- `git diff --check`: No whitespace errors were reported.
- MOB-09 route `/wallet/transactions` opens the real All Transactions screen inside the shared DARRA shell.
- MOB-10 route `/wallet/transactions/:transactionId` opens the real Transaction Details screen inside the shared DARRA shell.
- MOB-11 `/wallet/payments/:paymentId` and MOB-16 `/wallet/card` remain pending route destinations.
- MOB-09 behavior covers module/direction/status/date/source filters, filter clearing, conditional source options, newest-first grouping, cursor pagination, load-more retry, refresh, filtered/unfiltered empty states, protected failures, and navigation identity.
- MOB-10 behavior covers strict route transaction identity, Added / Deducted presentation, Completed / Pending / Failed status, related source visibility, optional payment navigation, Transaction ID copy, protected authentication/authorization/not-found states, retryable failures, and training-only financial-proof disclaimer.
- MOB-10 intentionally contains no Download PDF Receipt action and no transaction branch/location/map field.
- Mobile implemented screen count: 30 / 39 (76.9%).
- Total core implemented screen count: 30 / 46 (65.2%).
- Physical Android release-APK runtime verification: Pending.
- Real NestJS / Dio integration: Pending.
- Next active mobile screen: MOB-11 Payment Details.

Historical MOB-08 checkpoint retained for traceability:

- MOB-08 Wallet provider tests: 9 / 9 passed.
- MOB-08 Unified Wallet screen widget tests: 6 / 6 passed.
- Wallet real-router regression tests at that checkpoint: 5 / 5 passed.
- Complete Flutter regression suite at that checkpoint: 271 / 271 passed.
- Flutter static analysis: No issues found.
- MOB-08 route `/wallet` opens the real Unified Wallet screen inside the shared DARRA application shell.

Historical RNT-04 checkpoint retained for traceability:

- RNT-04 focused tests: 6 / 6 passed.
- RNT-03 focused regression tests after Idempotency-Key hardening: 19 / 19 passed.
- Complete Flutter regression suite after RNT-04: 151 / 151 passed.

Historical RNT-03 checkpoint retained for traceability:

- RNT-03 focused tests: 19 / 19 passed.
- Rentals regression suite after RNT-03: 43 / 43 passed.
- Complete Flutter regression suite after RNT-03: 145 / 145 passed.

These are temporary training-development mechanisms only.

They must not become the final source of truth once the NestJS backend is connected.

---

## 9. Change Rule

API paths, request fields, response fields, validation rules, status codes, authorization rules, and lifecycle rules must be documented in this file before implementation.

Any contract change must also update:

- Related screen documentation
- Decision Log
- Project Status when applicable
- Automated tests
- Flutter models and providers
- NestJS DTOs and services after backend implementation

No client application may connect directly to PostgreSQL.

No new API path should be implemented solely because a temporary Flutter mock action currently exists.

The approved backend contract must define the final behavior first.

## 9. Authentication Recovery Addendum — MOB-04 / MOB-05

This addendum records the implemented Flutter recovery behavior without rewriting or superseding the earlier approved API sections.

### 9.1 MOB-04 Forgot Password

Flutter route:

```text
/forgot-password
```

Planned backend boundary from the approved mobile specification:

```http
POST /api/auth/forgot-password
```

Current status:

- Flutter implementation: Complete.
- Commit: `d023211 feat(auth): implement MOB-04 forgot password`.
- Real NestJS endpoint: Pending.
- Real Dio repository binding: Pending.

Behavior that must be preserved when the backend is implemented:

- Accept an email address or supported mobile identifier.
- Normalize the identifier before validation.
- Do not expose whether an account exists.
- Preserve privacy-safe externally visible behavior for known and unknown accounts.
- Do not claim that a real email or SMS was sent unless real delivery integration exists.
- Successful recovery-start behavior must establish an opaque recovery context usable by MOB-05.
- Apply backend abuse/throttling protection.
- Do not allow the client to infer account existence from status, timing, text, or response shape.

The exact request DTO field names, response envelope, stable backend error-code names, throttling details, and recovery-context persistence format remain pending the future NestJS Authentication implementation.

### 9.2 MOB-05 Reset Password

Flutter route:

```text
/reset-password
```

Planned backend boundary from the approved mobile specification:

```http
POST /api/auth/reset-password
```

Current status:

- Flutter implementation: Complete.
- Commit: `284149d feat(auth): implement MOB-05 reset password`.
- Real NestJS endpoint: Pending.
- Real Dio repository binding: Pending.

Behavior that must be preserved when the backend is implemented:

- A valid recovery context is mandatory.
- Missing, invalid, expired, or consumed recovery context must not permit a password reset.
- New password and confirmation must match.
- The backend is authoritative for the final password policy.
- A successful real reset must securely persist the new password and make the prior password unusable.
- Session/token invalidation or rotation after reset must be defined and enforced by the Authentication backend.
- The Flutter training client must not claim these backend side effects before they exist.

The current Flutter training UI uses at least 8 characters with at least one letter and one number for local feedback only. That rule is not frozen as the final NestJS password-policy contract.

The exact request DTO field names, response envelope, stable backend error-code names, recovery-context representation, authoritative password-policy values, and token/session side effects remain pending NestJS design.

### 9.3 Recovery Verification

- MOB-04 full regression checkpoint: 427 / 427 passed.
- MOB-04 + MOB-05 targeted recovery suite: 27 / 27 passed.
- Final complete Flutter regression after MOB-05: 442 / 442 passed.
- Flutter static analysis: No issues found.
- Real NestJS / Dio integration: Pending.