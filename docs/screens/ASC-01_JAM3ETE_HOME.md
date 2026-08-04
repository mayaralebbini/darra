# ASC-01 - Jam3ete Home

- Screen ID: ASC-01
- Route: /associations
- Module: Jam3ete
- Internal module name: Associations
- Status: UI Implemented and Tested / API Pending
- Language: English only
- Permission: Authenticated User

---

## Purpose

Provide the authenticated user with a role-aware home screen for
viewing created, joined, and pending Jam3ete groups and accessing
the main association workflows.

---

## Entry Points

- Main Module Selection -> Jam3ete
- Return from an association workflow
- Shared protected navigation context

---

## Shared Application Shell

ASC-01 uses the existing DARRA shared application shell.

The screen does not create a second header or bottom navigation.

### Shared Header

- DARRA branding
- Jam3ete title
- Back to Main Module Selection
- Notifications shortcut
- Profile shortcut

### Shared Bottom Navigation

- Home
- Wallet
- Alerts
- Profile

---

## Visible Sections

### Hero

- Social Savings label
- Community Pools title
- Jam3ete training description
- Group icon

### Quick Actions

- Browse Public
- Join by Code
- Create Jam3ete
- Invitations

### Summary

- Created count
- Joined count
- Pending count

### Group Tabs

- Created
- Joined
- Pending

### Group Card

Each card displays:

- Group name
- Current user role
- Lifecycle status
- Monthly contribution in JOD
- Start date or pending state
- Filled shares
- Total shares
- Progress
- Next role-aware action

### Needs Attention

- Invitations
- Join requests requiring owner review

Decisions are not completed directly from the home screen.
The user opens the related review screen first.

---

## Implemented States

- Initial loading
- Loaded data
- General error
- Retry
- Pull-to-refresh
- Empty Created tab
- Empty Joined tab
- Empty Pending tab
- Active group
- Open group
- Ready group
- Pending group
- Suspended-status visual support
- Invitation badge
- Simulated-training notice

---

## Navigation Contract

- Browse Public -> /associations/public
- Join by Code -> /associations/join-code
- Create Jam3ete -> /associations/create
- Invitations -> /associations/invitations
- Member group -> /associations/:associationId
- Owner group -> /associations/:associationId/manage
- Join request -> /associations/join-requests/:requestId
- Back -> Main Module Selection

The destination screens currently use temporary placeholders until
their approved designs are implemented.

---

## Naming Decision

- User-facing product label: Jam3ete
- Internal code namespace: associations
- Internal domain entities may continue using Association
- Jam'iya and Associations Home are not displayed in the UI

---

## Data Readiness

Current implementation:

- Riverpod FutureProvider
- Simulated local training data
- No direct database access from Flutter

Future backend response must provide:

- Created groups
- Joined groups
- Pending groups
- Pending invitations
- Pending owner join requests
- Role-aware status and next actions

The final NestJS endpoint contract remains pending and must be
documented before backend integration.

---

## Acceptance Verification

- flutter analyze: No issues found
- ASC-01 widget tests: 2 passed
- Complete Flutter test suite: 12 passed
- English-only visible content: Verified
- Jam3ete naming: Verified
- Backend integration: Pending