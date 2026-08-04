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

Status: Not defined yet.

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
