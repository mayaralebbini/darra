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
