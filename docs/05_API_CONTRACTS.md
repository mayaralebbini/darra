# DARRA API Contracts

- Last Updated: 2026-08-09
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

## 7. Current Approved Jam3ete API Summary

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

---

## 8. Current Backend Implementation Status

The API contracts above describe the approved application boundary.

The NestJS backend has not yet been installed or implemented.

Current Flutter behavior uses:

- Riverpod providers.
- Mock responses.
- Mock member mutations.
- Shared ASC-08 / ASC-09 / ASC-10 management mock data.
- Mock receiving-schedule assignments, draft saving, and local versioning.
- Mock ASC-11 join-request state and mutations.
- Mock ASC-12 owner-side invitation state and mutations.
- Mock ASC-13 received-invitation state and response mutations.
- Client-side display calculations.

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