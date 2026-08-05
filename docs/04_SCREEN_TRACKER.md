# DARRA Screen Tracker

- Last Updated: 2026-08-04
- Total Mobile Screens: 39
- Total Administration Screens: 7
- Total Core Screens: 46
- Current Screen Group: Group 1 - Core Entry and Authentication UI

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
| Completed | Design, UI, API, testing, documentation, and Git commit are complete. |
| Blocked | Work cannot continue until a listed issue is resolved. |

---

## Completion Rules

A screen is not considered completed until:

- Its design is approved.
- Its route and navigation work correctly.
- Required fields and validation are implemented.
- Loading, empty, error, unauthorized, and success states are handled where applicable.
- Duplicate submissions are prevented.
- The screen is prepared for or connected to the backend API.
- It has been tested on the Android Emulator or browser.
- Static analysis completes successfully.
- The tracker and project status files are updated.
- A Git commit is created.

---

# 1. Shared and Account Mobile Screens

| ID | Screen | Design | UI | Mock Data | API | Tested | Status |
|---|---|---|---|---|---|---|---|
| MOB-01 | Splash Screen | Pending | No | No | No | No | Not Started |
| MOB-02 | Login | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-03 | Create Account | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-04 | Forgot Password | Pending | No | No | No | No | Not Started |
| MOB-05 | Reset Password | Pending | No | No | No | No | Not Started |
| MOB-06 | Terms and Conditions | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-07 | Main Module Selection | Approved | Yes | Temporary | Pending | Yes | API Pending |
| MOB-08 | Unified Wallet | Pending | No | No | No | No | Not Started |
| MOB-09 | All Transactions | Pending | No | No | No | No | Not Started |
| MOB-10 | Transaction Details | Pending | No | No | No | No | Not Started |
| MOB-11 | Payment Details | Pending | No | No | No | No | Not Started |
| MOB-12 | Notifications | Pending | No | No | No | No | Not Started |
| MOB-13 | Favorites | Pending | No | No | No | No | Not Started |
| MOB-14 | Profile | Pending | No | No | No | No | Not Started |
| MOB-15 | Edit Profile | Pending | No | No | No | No | Not Started |
| MOB-16 | Manage Mock Payment Card | Pending | No | No | No | No | Not Started |
| MOB-17 | Settings | Pending | No | No | No | No | Not Started |

---

# 2. Associations Mobile Screens

| ID | Screen | Design | UI | Mock Data | API | Tested | Status |
|---|---|---|---|---|---|---|---|
| ASC-01 | Jam3ete Home | Approved | Yes | Temporary | Pending | Yes | API Pending |
| ASC-02 | Public Jam3ete | Approved | Yes | Temporary | Pending | Yes | API Pending |
| ASC-03 | Jam3ete Details | Approved | Yes | Temporary | Pending | Yes | API Pending |
| ASC-04 | Join by Code | Approved | Yes | Temporary | Pending | Yes | API Pending |
| ASC-05 | Create Jam3ete | Approved | Yes | Temporary Draft | Pending | Yes | API Pending |
| ASC-06 | Review Jam3ete | Approved | Yes | Riverpod Draft + Mock Executor | Pending | Yes | API Pending |
| ASC-07 | Jam3ete Created & Share | Pending | No | No | No | No | Not Started |
| ASC-08 | Association Management | Pending | No | No | No | No | Not Started |
| ASC-09 | Members and Shares | Pending | No | No | No | No | Not Started |
| ASC-10 | Receiving Schedule | Pending | No | No | No | No | Not Started |
| ASC-11 | Join Requests | Pending | No | No | No | No | Not Started |
| ASC-12 | Invite Members | Pending | No | No | No | No | Not Started |
| ASC-13 | Association Invitations | Pending | No | No | No | No | Not Started |

---

# 3. Rentals Mobile Screens

| ID | Screen | Design | UI | Mock Data | API | Tested | Status |
|---|---|---|---|---|---|---|---|
| RNT-01 | Rentals Home | Pending | No | No | No | No | Not Started |
| RNT-02 | Create / Edit Contract Profile | Pending | No | No | No | No | Not Started |
| RNT-03 | Review Contract | Pending | No | No | No | No | Not Started |
| RNT-04 | Contract Saved and Share | Pending | No | No | No | No | Not Started |
| RNT-05 | Tenant Verification Request | Pending | No | No | No | No | Not Started |
| RNT-06 | Tenant Contract Review | Pending | No | No | No | No | Not Started |
| RNT-07 | Contract Details | Pending | No | No | No | No | Not Started |
| RNT-08 | Request Contract Termination | Pending | No | No | No | No | Not Started |
| RNT-09 | Review Contract Termination | Pending | No | No | No | No | Not Started |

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

They must not be implemented unless a new approved decision is added to the Decision Log.

---

# 6. Current Work Group

- Group Name: Group 1 - Core Entry and Authentication UI
- Status: Planning
- Start Date: 2026-08-04

## Included Screens

- MOB-01 Splash Screen
- MOB-02 Login
- MOB-03 Create Account
- MOB-06 Terms and Conditions
- MOB-07 Main Module Selection

## Deferred Screens

- MOB-04 Forgot Password
- MOB-05 Reset Password

These screens are deferred until the authentication backend and recovery workflow are reviewed.

## Required Designs

- Splash Screen
- Login
- Create Account
- Terms and Conditions
- Main Module Selection

## Expected Navigation

Splash:

- Login when no valid session exists.
- Main Module Selection when a valid session exists.

Login:

- Create Account.
- Terms and Conditions when acceptance is missing.
- Main Module Selection after successful login.

Create Account:

- Terms and Conditions.
- Main Module Selection after successful registration.

Terms and Conditions:

- Return to Create Account.
- Main Module Selection when acceptance is required after login.

Main Module Selection:

- Associations Home.
- Rentals Home.
- Unified Wallet.
- Notifications.
- Profile.

## Initial Backend Dependencies

- Register user.
- Login.
- JWT access and refresh tokens.
- Current authenticated user.
- Account status.
- Terms acceptance.
- Logout.

## Completion Criteria

- All five designs are approved.
- Flutter routes and navigation work.
- Forms and validation are implemented.
- Loading and error states are implemented.
- UI works with temporary mock repositories.
- Architecture is ready for Dio API integration.
- Screens run successfully on Android Emulator.
- flutter analyze completes with no issues.
- Documentation is updated.
- A Git commit is created.
