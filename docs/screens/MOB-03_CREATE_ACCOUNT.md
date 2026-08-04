# MOB-03 - Create Account

- Screen ID: MOB-03
- Route: /register
- Module: Authentication
- Status: UI Implemented and Tested / API Pending
- Language: English only
- Permission: Public
- Approved Date: 2026-08-04

---

## Purpose

Create a new DARRA training account using personal information,
credentials, required legal acceptance, and an automatically
generated simulated payment-card profile.

---

## Entry Point

- MOB-02 Login -> Create Account

---

## Approved Visible Content

- DARRA icon-only logo
- Create Account
- Join the DARRA community today
- Full Name
- Username
- Mobile Number
- Email Address
- Password
- Confirm Password
- Demo / Mock Payment Data
- Terms and Conditions
- Privacy Policy
- Create Account
- Already have an account?
- Log In

No Arabic text is permitted.

---

## Fields

### Full Name

- Required
- 2-100 characters
- Used as the mock cardholder display name

### Username

- Required
- 3-30 characters
- Letters, numbers, dot, and underscore only
- Must be unique when backend integration is completed

### Mobile Number

- Required
- Country code and local mobile number
- Must be unique when backend integration is completed
- Stored later in normalized international format

### Email Address

- Required
- Valid email format
- Must be unique when backend integration is completed

### Password

- Required
- Minimum provisional training length: 8 characters
- Visibility toggle required

### Confirm Password

- Required
- Must match Password
- Visibility toggle required

### Terms Acceptance

- Required
- Create Account remains disabled until accepted and the form is valid

---

## Automatically Generated Mock Card

- The card profile is simulated.
- Cardholder name comes from Full Name.
- Display only masked card information.
- Never request or store CVV/CVC.
- Never allow real payment-card information.
- Backend later creates the mock-card profile with the user and wallet.

---

## Navigation

- Terms and Conditions:
  - Open MOB-06
  - Preserve registration draft

- Privacy Policy:
  - Open the privacy section of MOB-06
  - Preserve registration draft

- Log In:
  - Return to MOB-02
  - Confirm before discarding entered data

- Successful Registration:
  - Create user, mock wallet, and mock-card profile
  - Establish authenticated session
  - Navigate to MOB-07 Main Module Selection

---

## Backend Dependency

- POST /api/auth/register
- Unique username validation
- Unique email validation
- Unique mobile validation
- User creation
- Mock wallet creation
- Mock-card profile creation
- Terms acceptance timestamp
- Authentication token/session

---

## Required States

- Initial
- Field validation
- Loading
- Duplicate username
- Duplicate email
- Duplicate mobile
- Network error
- Success
- Unsaved-data confirmation

---

## Approved Messages

- Enter your full name.
- Choose a valid username.
- Enter a valid mobile number.
- Enter a valid email address.
- Password must be at least 8 characters.
- Passwords must match.
- You must accept the Terms and Conditions.
- This username is already in use.
- This email address is already registered.
- This mobile number is already registered.
- Use mock card information only. Do not enter real card data.
- Your DARRA training account has been created.
- Discard the information you entered?

---

## Design Deviations

- Replaced the wallet icon with the approved DARRA icon-only logo.
- Removed the misleading three-step progress indicator.
- Removed CVV completely.
- Converted the payment card into an automatically generated mock profile.
- Masked the displayed card number.
- Cardholder name is derived from Full Name.
- Both legal links reuse MOB-06.
- Removed Jam'iya wording.
- UI is English only.

