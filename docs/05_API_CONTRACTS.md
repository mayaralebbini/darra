# DARRA API Contracts

- Last Updated: 2026-08-06
- Status: Draft Contracts Approved for Current Mobile Scope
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

Status: Not defined yet.

Planned responsibilities:

- Read the authenticated user profile
- Update allowed profile information
- Read terms-acceptance status
- Read user role
- Read account status

---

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

The detailed Join Code and sharing contract will be defined for ASC-12 Invite Members.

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

### Submit Join Request

```http
POST /api/associations/:associationId/join-requests
```

#### Request Body

```json
{
  "requestedShares": 2
}
```

The applicant must not submit a receiving turn.

Receiving turns are assigned later by the Jam3ete owner.

#### Expected Responses

- `201 Created`: Join request created successfully.
- `400 Bad Request`: Invalid requested-share count.
- `401 Unauthorized`: Authentication is required.
- `403 Forbidden`: Join request is not permitted.
- `404 Not Found`: Jam3ete does not exist.
- `409 Conflict`: Duplicate request, closed Jam3ete, or insufficient capacity.
- `500 Internal Server Error`: Join request creation failed.

The backend is responsible for:

- Validating the Jam3ete lifecycle status
- Validating available capacity
- Preventing duplicate pending requests
- Preventing requests from existing members
- Creating audit information
- Preserving receiving-turn assignment for the owner workflow

---

### Cancel Join Request

```http
PATCH /api/association-join-requests/:requestId/cancel
```

Expected behavior:

- Only the applicant may cancel their eligible pending request.
- Completed, rejected, or already-cancelled requests cannot be cancelled.
- The backend validates the current request status.

---

### Accept Invitation

```http
POST /api/association-invitations/:invitationId/accept
```

Expected behavior:

- Only the invited user may accept the invitation.
- The backend validates invitation validity and expiration.
- The backend validates available Jam3ete capacity.
- Membership creation must occur inside a database transaction.

---

### Reject Invitation

```http
POST /api/association-invitations/:invitationId/reject
```

Expected behavior:

- Only the invited user may reject the invitation.
- The backend validates invitation status.
- A completed invitation cannot be processed again.

The backend is the source of truth for lifecycle transitions, permissions, capacity checks, membership creation, audit records, and notifications.

---

## 6.4 Rentals

Status: Not defined yet.

---

## 6.5 Wallet and Transactions

Status: Not defined yet.

---

## 6.6 Notifications

Status: Not defined yet.

---

## 6.7 Administration

Status: Not defined yet.

---

## 7. Change Rule

API paths, request fields, response fields, validation rules, status codes, authorization rules, and lifecycle rules must be documented in this file before implementation.

Any contract change must also update:

- Related screen documentation
- Decision Log
- Project Status when applicable
- Automated tests
- Flutter models and providers
- NestJS DTOs and services after backend implementation