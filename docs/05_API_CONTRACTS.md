# DARRA API Contracts

- Last Updated: 2026-08-04
- Status: Initial Structure
- Backend: NestJS REST API
- Consumers:
  - Flutter Mobile Application
  - Next.js Administration Portal

---

## 1. Purpose

This document defines the official API contracts used between:

- Flutter and NestJS
- Next.js and NestJS
- NestJS business services

No screen may assume an undocumented request or response structure.

---

## 2. General API Rules

- Base API path: /api
- Data format: JSON
- Authentication: JWT Bearer Token
- Roles:
  - USER
  - ADMIN
- The backend validates permissions and object-level access.
- Duplicate submissions must be prevented.
- Dates use ISO 8601 format.
- Monetary values use JOD and are simulated only.

---

## 3. Standard Success Response

Example:

{
  "success": true,
  "message": "Operation completed successfully.",
  "data": {}
}

---

## 4. Standard Error Response

Example:

{
  "success": false,
  "code": "ERROR_CODE",
  "message": "Readable error message.",
  "errors": []
}

---

## 5. HTTP Status Codes

| Status | Usage |
|---|---|
| 200 | Successful request |
| 201 | Resource created |
| 400 | Invalid request |
| 401 | Authentication required or expired |
| 403 | User is not authorized |
| 404 | Resource not found |
| 409 | Duplicate or conflicting operation |
| 422 | Field validation error |
| 500 | Unexpected server error |

---

## 6. API Modules

### Authentication

Status: Not defined yet.

Future endpoints:

- Register
- Login
- Refresh Token
- Logout
- Forgot Password
- Reset Password
- Change Password
- Terms Acceptance

### Users and Profile

Status: Not defined yet.

### Associations

Status: Draft contract approved for mobile implementation. Backend implementation is pending.

#### Public Jam3ete Directory

```http
GET /api/associations?visibility=PUBLIC
```

Returns public Jam3ete summaries including:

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

#### Jam3ete Details

```http
GET /api/associations/:associationId
```

Returns group details, current-user relationship, pending-request information, invitation information, and backend-calculated permissions.

Expected permission fields:

- `canRequestToJoin`
- `canCancelJoinRequest`
- `canOpenManagement`
- `canAcceptInvitation`
- `canRejectInvitation`
#### Validate Join Code

```http
POST /api/associations/join-codes/validate
```

Validates a six-character private Jam3ete code and returns limited preview information.

Request body:

```json
{
  "code": "JAM123"
}
```

The backend must normalize and validate the submitted code. The client-side uppercase conversion is only a user-interface convenience and must not be trusted as backend validation.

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

Expected code statuses:

- `VALID`
- `INVALID`
- `EXPIRED`
- `ALREADY_USED`

Expected responses:

- `200 OK`: Validation completed. The response contains the code status and preview data when valid.
- `400 Bad Request`: Missing code or invalid code format.
- `401 Unauthorized`: Authentication required.
- `403 Forbidden`: User is not permitted to validate the code.
- `404 Not Found`: Code does not exist.
- `409 Conflict`: Code is expired, already used, or the related Jam3ete cannot accept requests.
- `429 Too Many Requests`: Too many validation attempts.
- `500 Internal Server Error`: Validation could not be completed.

Validating a code:

- Does not create membership.
- Does not create a join request.
- Does not consume the single-use code.
- Returns limited private Jam3ete preview information only.

The code must be consumed only when the backend successfully creates the related join request. Join-request creation and code consumption must occur in one database transaction.


#### Create Jam3ete

```http
POST /api/associations
```

Creates a new Jam3ete after the owner reviews and confirms the creation draft in ASC-06.

The request must not be sent directly from ASC-05.

Request body:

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

Request fields:

- `name`
- `visibility`
- `monthlyReceivingAmount`
- `totalShares`
- `startDate`
- `ownerReceivingTurn`
- `description`
- `conditions`

Supported visibility values:

- `PUBLIC`
- `PRIVATE`

Business rules:

- The authenticated user becomes the Jam3ete owner.
- Total Shares must be between 2 and 50.
- Monthly Cycles always equals Total Shares.
- Monthly Contribution per Share is calculated by the backend as Monthly Receiving Amount divided by Total Shares.
- The start date must be in the future.
- Owner Receiving Turn must be between 1 and Total Shares.
- Applicants and invited members do not select their receiving turns.
- Description and Conditions are stored separately.
- Public Jam3ete groups may appear in the public directory.
- Private Jam3ete groups must not appear in the public directory.
- Private access information is generated by the backend.
- All financial activity is simulated in the current training project.

Suggested successful response:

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
    "startDate": "2026-09-05"
  }
}
```

For a private Jam3ete, the response may additionally include:

```json
{
  "privateAccess": {
    "joinCodeAvailable": true,
    "invitationsAvailable": true
  }
}
```

Expected responses:

- `201 Created`: Jam3ete created successfully.
- `400 Bad Request`: Missing fields, invalid amounts, invalid share count, invalid owner turn, or invalid start date.
- `401 Unauthorized`: Authentication required.
- `403 Forbidden`: User is not permitted to create a Jam3ete.
- `409 Conflict`: Duplicate submission or conflicting creation request.
- `422 Unprocessable Entity`: Business validation failed.
- `500 Internal Server Error`: Jam3ete creation failed.

The backend must create the following inside one database transaction:

1. Association record.
2. Owner membership.
3. Owner share and receiving-turn reservation.
4. Initial schedule structure.
5. Private access information when required.
6. Audit record.

If any step fails, the complete transaction must be rolled back.

The backend is the source of truth for financial precision, contribution calculation, capacity, lifecycle status, owner membership, receiving-turn reservation, private-code generation, audit information, and duplicate-submission protection.



#### Submit Join Request

```http
POST /api/associations/:associationId/join-requests
```

Request body:

```json
{
  "requestedShares": 2
}
```

The applicant must not submit a receiving turn. Receiving turns are assigned later by the Jam3ete owner.

Expected responses:

- `201 Created`: Request created.
- `400 Bad Request`: Invalid requested-share count.
- `401 Unauthorized`: Authentication required.
- `403 Forbidden`: Join request is not permitted.
- `404 Not Found`: Jam3ete group does not exist.
- `409 Conflict`: Duplicate request, closed group, or insufficient capacity.

#### Cancel Join Request

```http
PATCH /api/association-join-requests/:requestId/cancel
```

#### Accept Invitation

```http
POST /api/association-invitations/:invitationId/accept
```

#### Reject Invitation

```http
POST /api/association-invitations/:invitationId/reject
```

The backend is the source of truth for lifecycle transitions, permissions, capacity checks, membership creation, audit records, and notifications.
### Rentals

Status: Not defined yet.

### Wallet and Transactions

Status: Not defined yet.

### Notifications

Status: Not defined yet.

### Administration

Status: Not defined yet.

---

## 7. Change Rule

API paths, request fields, response fields, validation rules, status codes, and authorization rules must be documented here before implementation.
