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
| ASC-07 | Jam3ete Created & Share | Approved | Yes | Mock Result + Native Share | Pending | Yes | API Pending |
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

- Group Name: Group 2 - Jam3ete Core Experience
- Status: Completed
- Start Date: 2026-08-05
- Completion Date: 2026-08-06

## Completed Screens

- ASC-01 Jam3ete Home
- ASC-02 Public Jam3ete
- ASC-03 Jam3ete Details
- ASC-04 Join by Code
- ASC-05 Create Jam3ete
- ASC-06 Review Jam3ete
- ASC-07 Jam3ete Created and Share

## Completed Workflow

~~~text
Jam3ete Home
    ↓
Public Jam3ete / Join by Code / Create Jam3ete
    ↓
Create Jam3ete
    ↓
Review Jam3ete
    ↓
POST /api/associations
    ↓
Jam3ete Created and Share
    ↓
Jam3ete Management or Jam3ete Home
~~~

## Implemented ASC-07 Behavior

- Displays the successful creation result returned from ASC-06.
- Displays a six-character Join Code for Private Jam3ete only.
- Public Jam3ete does not display a Join Code.
- Copy Code uses the device clipboard.
- Share uses the native Android or iOS sharing sheet.
- Invitation text states that owner approval is required.
- Missing creation results display a safe recovery state.
- Unavailable Join Codes disable copy and invitation actions.
- Go to Management navigates to `/associations/{associationId}/manage`.
- Back navigation and system navigation return to `/associations`.
- Returning to ASC-06 after successful creation is prevented.
- All payment and wallet activity remains simulated.

## Current Backend Dependencies

- `POST /api/associations`
- Server-generated association identifier.
- Server-generated Private Join Code.
- Association lifecycle status.
- Available and filled shares.
- Invitation availability.
- Public-directory visibility.
- Duplicate-submission protection.
- Persisted creation result.
- Owner membership and receiving-turn reservation.

The current Flutter implementation uses temporary Riverpod providers and mock creation responses until NestJS integration is completed.

## Verification

- `flutter analyze`: No issues found.
- ASC-07 widget tests: 7 passed.
- Complete Flutter test suite: 42 passed.
- `git diff --check`: No whitespace errors.

## Deferred Authentication Screens

- MOB-04 Forgot Password
- MOB-05 Reset Password

These screens remain deferred until the authentication backend and account-recovery workflow are reviewed.

## Next Screen

- ASC-08 Association Management

ASC-08 will be reviewed and approved only after the ASC-07 documentation and focused Git commit are completed.