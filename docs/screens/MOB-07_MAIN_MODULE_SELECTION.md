# MOB-07 - Main Module Selection

- Screen ID: MOB-07
- Route: /home
- Module: Shared / Home
- Status: UI Implemented and Tested / API Pending
- Language: English only
- Permission: Authenticated User

---

## Purpose

Provide the authenticated DARRA user with one central home screen
for entering the Jam3ete and Rentals modules and accessing the shared
Wallet, Alerts, and Profile destinations.

---

## Entry Points

- Successful Login
- Successful Account Creation
- Successful Terms and Conditions acceptance
- Home destination in the bottom navigation

---

## Shared Application Shell

MOB-07 introduced the shared protected-area navigation shell.

### Shared Header

- DARRA icon-only logo
- English DARRA wordmark
- Current screen title
- Notifications action
- Unread-notifications badge
- Profile action

### Shared Bottom Navigation

- Home
- Wallet
- Alerts
- Profile

### Navigation Decision

- No hamburger menu or navigation drawer is used.
- Secondary options will be placed under Profile and Settings.
- The bottom navigation is the primary mobile menu.
- Deep workflow screens may use a back button without bottom navigation.

---

## Module Cards

### Jam3ete

- User-facing name: Jam3ete
- Internal technical names may use Association
- Route: /home/jam3ete
- Future screen: ASC-01 Jam3ete Home
- Summary: active cycles count

### Rentals

- User-facing name: Rentals
- Route: /home/rentals
- Future screen: RNT-01 Rentals Home
- Summary: payments due soon count

---

## Shared Destinations

- /home
- /wallet
- /alerts
- /profile

The shared destinations currently use temporary placeholder screens
until their approved designs are implemented.

---

## Data Requirements

Future endpoint:

- GET /api/home/summary

Expected summary data:

- User display name
- Active Jam3ete cycles count
- Rental payments due soon count
- Unread notifications count

The module cards must remain available when summary loading fails.

---

## Implemented States

- Summary loading
- Summary loaded
- Summary unavailable
- Pull-to-refresh
- Retry
- Zero active Jam3ete cycles
- Zero rental payments due
- Unread notification badge

---

## Branding and Content Rules

- English-only UI
- DARRA official local asset
- Jam3ete replaces Jam'iya and Associations in visible UI
- No unsupported AI branding
- Training activity is clearly identified as simulated

---

## Design Deviations

- Replaced the external logo URL with the official local DARRA asset.
- Replaced Jam'iya with Jam3ete.
- Removed Powered by Darra Intelligence.
- Added a shared application shell.
- Added reusable shared header and bottom navigation.
- Added API-ready summary loading, error, refresh, and retry states.
- Removed fixed user and summary values from the screen widget.
- Added temporary providers until backend integration.

---

## Related Screens

- ASC-01 Jam3ete Home
- RNT-01 Rentals Home
- MOB-08 Unified Wallet
- MOB-12 Notifications
- MOB-14 Profile

---

## Verification

- flutter analyze: No issues found
- flutter test: 10 tests passed
- English-only check: Required
- Backend integration: Pending