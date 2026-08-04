# MOB-06 - Terms and Conditions

- Screen ID: MOB-06
- Route: /terms
- Module: Legal / Onboarding
- Status: UI Implemented and Tested / API Pending
- Language: English only
- Terms Version: 1.0
- Effective Date: 2026-08-04

---

## Purpose

Display DARRA training-scope terms, privacy and data-use information,
and simulated-financial-activity restrictions.

The screen also records or returns the user's acceptance according to
the screen from which it was opened.

---

## Entry Points

- MOB-03 Create Account
- MOB-02 Login when terms acceptance is missing
- MOB-17 Settings
- Privacy Policy link from Create Account

---

## Branding

- Compact DARRA icon-only logo inside the application bar
- English DARRA wordmark
- No Arabic content
- No large decorative image

---

## Query Parameters

### source

- register
- login
- settings

### section

- terms
- privacy

---

## Source-Aware Behavior

### Registration

- Accept returns true to MOB-03.
- MOB-03 selects the terms checkbox.
- Registration draft remains available.
- Decline returns false without deleting the draft.

### Login Onboarding

- Accept later calls the terms-acceptance API.
- Success routes to MOB-07 Main Module Selection.
- Decline returns to Login and prevents access.

### Settings

- Screen is used for review.
- Bottom action is Done.
- Done returns to Settings.

---

## Main Content

- Training Environment
- About DARRA
- Training Scope and Simulated Activity
- User Responsibilities
- Jam3ete
- Rentals
- Mock Wallet and Payment Card
- Privacy and Data Use
- Account Access
- Acceptance and Future Changes

---

## Backend Dependency

- Optional GET /api/legal/terms
- PATCH /api/users/me/terms-acceptance

Future acceptance payload:

- termsVersion
- acceptedAt
- userId

---

## Required States

- Loaded
- Saving acceptance
- Acceptance save error
- Offline static-content mode
- Decline confirmation

---

## Approved Messages

- Training environment
- All data and financial activity are simulated.
- We could not save your acceptance. Check your connection and try again.
- Decline Terms and Conditions?
- You cannot continue without accepting the Terms and Conditions.
- Terms and Conditions accepted.

---

## Design Deviations

- Added application-bar back navigation.
- Added compact DARRA branding.
- Removed the external decorative image.
- Replaced the outdated 2023 date.
- Replaced Jam'iya with Jam3ete.
- Removed unsupported encryption and data-sale commitments.
- Added source-aware registration, login, and settings behavior.
- Added Privacy deep-link support.
- Added terms version and effective date.
- Added loading, error, and decline-confirmation states.
