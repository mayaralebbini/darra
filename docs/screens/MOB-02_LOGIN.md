# MOB-02 - Login

- Screen ID: MOB-02
- Route: /login
- Module: Authentication
- Status: UI Implemented and Tested / API Pending
- Language: English only
- Design Approved Date: 2026-08-04

---

## Purpose

Authenticate an existing DARRA user using an email address or mobile number and password.

---

## Entry Points

- MOB-01 Splash Screen when no valid session exists
- Logout from a protected screen
- Session expiry from a protected screen

---

## Approved Visible Content

- DARRA icon-only logo
- Welcome back
- Email or Mobile Number
- Enter your email or mobile number
- Password
- Remember me
- Forgot Password?
- Log In
- Don't have an account?
- Create Account
- Training mode: all data and activity are simulated.

No Arabic text is permitted on this screen.

---

## Fields

### Email or Mobile Number

- Type: Text
- Required: Yes
- Trim surrounding spaces
- Accept a valid email address or supported mobile-number format
- Placeholder: Enter your email or mobile number
- Preserve its value after a failed login attempt

### Password

- Type: Password
- Required: Yes
- Minimum provisional UI length: 8 characters
- Visibility toggle is required
- Clear after invalid backend credentials when API integration is implemented

### Remember Me

- Type: Checkbox
- Required: No
- Default: Off
- Future behavior: Controls whether the authenticated training session remains stored on the device

---

## Actions and Navigation

- Log In:
  - Validate fields
  - Disable while loading
  - Prevent duplicate submission
  - Backend endpoint: POST /api/auth/login
  - Missing terms acceptance: MOB-06 Terms and Conditions
  - Accepted terms: MOB-07 Main Module Selection

- Forgot Password:
  - Opens MOB-04 Forgot Password

- Create Account:
  - Opens MOB-03 Create Account

- Show/Hide Password:
  - Toggles password visibility without changing the value

---

## Required States

- Initial
- Field validation
- Loading
- Invalid credentials
- Inactive account
- Network error
- Session expired
- Success

---

## Approved Messages

- Enter your email or mobile number.
- Enter a valid email address or mobile number.
- Enter your password.
- Password must be at least 8 characters.
- The email/mobile or password is incorrect.
- This account is inactive. Contact the training administrator.
- We could not load this information. Check your connection and try again.
- Your session has expired. Please sign in again.
- Welcome back.

---

## Design Deviations

- Removed the Arabic subtitle.
- Replaced the image placeholder with the approved DARRA icon-only logo.
- Changed the identifier placeholder to:
  Enter your email or mobile number
- Added Remember me because it is required by the controlling mobile specification.
- Added the English-only training notice.
- Forgot Password and Create Account temporarily open reusable placeholder screens until their approved designs are implemented.
- Login currently uses a temporary mock success transition until NestJS authentication is connected.

---

## Related Screens

- MOB-01 Splash Screen
- MOB-03 Create Account
- MOB-04 Forgot Password
- MOB-06 Terms and Conditions
- MOB-07 Main Module Selection

---

## Backend Dependency

- POST /api/auth/login
- JWT access token
- JWT refresh token
- User account status
- Terms-acceptance status
- Remember-me session-storage policy

---

## Completion Requirements

- UI matches the approved design direction
- English-only content
- Validation works
- Password visibility works
- Loading disables duplicate submission
- Navigation links are prepared
- flutter analyze passes
- flutter test passes
- Screen Tracker is updated
- Git commit is created

