# ASC-02 - Public Jam3ete

- Screen ID: ASC-02
- Route: /associations/public
- Module: Jam3ete
- Internal module name: Associations
- Status: UI Implemented and Tested / API Pending
- Language: English only
- Permission: Authenticated User

---

## Purpose

Allow an authenticated user to browse public Jam3ete groups,
search and filter available groups, and open the related
Jam3ete Details screen before submitting any join request.

Opening a group does not create membership.

---

## Entry Point

- ASC-01 Jam3ete Home -> Browse Public

---

## Shared Application Shell

ASC-02 reuses the existing DARRA protected application shell.

### Shared Header

- DARRA local branding
- Public Jam3ete title
- Back to ASC-01 Jam3ete Home
- Notifications shortcut
- Profile shortcut

### Shared Bottom Navigation

- Home
- Wallet
- Alerts
- Profile

No duplicate local header or bottom navigation is implemented.

---

## Visible Sections

### Search

Search supported against:

- Jam3ete group name
- Public owner display name

Search does not inspect or expose sensitive user data.

### Quick Filters

- All
- Open
- Starting Soon
- Few Shares Left

### Detailed Filters

Displayed through a reusable modal bottom sheet:

- Lifecycle status
- Start date range
- Minimum available shares
- Apply Filters
- Clear Filters

The filter sheet is a component and not a separate screen.

### Public Jam3ete Cards

Each card displays:

- Group name
- Owner display name
- Public badge
- Lifecycle status
- Monthly contribution per share in JOD
- Start month and year
- Filled shares
- Total shares
- Available shares
- Capacity progress
- View Details action
- Owner-approval requirement when join requests are allowed

---

## Joining Rule

A public Jam3ete card never creates automatic membership.

Approved flow:

1. Open ASC-02 Public Jam3ete.
2. Open one group card.
3. Continue to ASC-03 Jam3ete Details.
4. Review group information.
5. Select the requested number of shares.
6. Submit a join request.
7. The request remains pending.
8. The owner reviews the request in ASC-11.
9. Membership begins only after owner approval.

---

## Implemented States

- Loading skeleton
- Loaded list
- Search results
- Quick-filter results
- Detailed-filter results
- Initial empty list
- Search/filter empty result
- General error
- Retry
- Pull-to-refresh
- Active detailed-filter indicator
- Zero available shares
- One share remaining
- Multiple shares available

---

## Empty and Error Messages

### Initial Empty

No public Jam3ete groups are available right now.

Action:

- Create Jam3ete

### Filtered Empty

No public Jam3ete groups match your search or filters.

Action:

- Clear Filters

### Error

We could not load public Jam3ete groups.

Actions:

- Retry
- Pull to refresh

---

## Design Adaptations

The supplied browse-associations design was used as the visual base.

Approved adaptations:

- Replaced Jam'iya and Jam'iyat with Jam3ete.
- Removed the design-specific duplicate header.
- Removed the design-specific five-item bottom navigation.
- Reused the approved DARRA shared application shell.
- Replaced external branding assets with existing local DARRA assets.
- Removed duplicated group names inside cards.
- Added owner name and monthly contribution.
- Added explicit Public badge.
- Clarified filled shares and available shares.
- Removed ambiguous High Amount quick filter.
- Removed direct join behavior from the list.
- Removed the repeated Create Your Own promotional panel.
- Kept Create Jam3ete only for the true empty state.
- Replaced outdated dates with dynamic future training dates.
- Added loading, error, empty, refresh, and filter states.

---

## Navigation Contract

- Entry: /associations
- Current: /associations/public
- Card: /associations/:associationId
- Empty Create action: /associations/create
- Back fallback: /associations

The ASC-03 destination currently remains a placeholder until its
approved design is implemented.

---

## Data Readiness

Current implementation:

- Riverpod FutureProvider
- Simulated local training data
- Client-side temporary filtering
- No direct PostgreSQL access
- No authoritative calculations inside Flutter widgets

Future endpoint:

- GET /api/associations

Expected query support:

- type=PUBLIC
- search
- status
- startDateFrom
- startDateTo
- minimumAvailableShares
- page
- limit

Future backend responsibility:

- Return public records only
- Calculate join availability
- Enforce capacity and lifecycle rules
- Validate object-level access
- Determine whether join requests are accepted

---

## Acceptance Verification

- flutter analyze: No issues found
- ASC-02 widget tests: 3 passed
- Complete Flutter test suite: 15 passed
- Search by group and safe owner fields: Verified
- Few-shares filter: Verified
- English-only visible content: Verified
- Jam3ete naming: Verified
- Public-only filtering support: Implemented
- Backend integration: Pending