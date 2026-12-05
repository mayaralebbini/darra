# DARRA Decision Log

This document records the approved decisions for the DARRA project.

No approved decision may be changed silently. Any change must be added as a new decision with its reason and date.

---

## DEC-001 - Project Name

- Date: 2026-08-04
- Status: Approved
- Decision: The official project and product name is DARRA.
- Previous Name: JAMEYTE
- Rule: Use DARRA consistently in documentation, code, screen titles, routes, messages, and future discussions.

---

## DEC-002 - Project Type

- Date: 2026-08-04
- Status: Approved
- Decision: DARRA is a training full-stack application.
- Scope: All users, associations, rental contracts, cards, balances, payments, deductions, credits, and transactions are simulated.
- Excluded: Real banking, real payment processing, legal e-signature, OTP, SMS verification, and government identity integration.

---

## DEC-003 - Approved Technology Stack

- Date: 2026-08-04
- Status: Approved

### Mobile
- Flutter
- Dart
- Riverpod
- go_router
- Dio
- flutter_secure_storage

### Backend
- Node.js
- NestJS
- TypeScript
- REST API
- Swagger / OpenAPI

### Database
- PostgreSQL
- Prisma ORM
- Prisma Migrate

### Administration Portal
- Next.js
- React
- TypeScript
- Tailwind CSS
- shadcn/ui

### Authentication
- JWT
- USER role
- ADMIN role

- Excluded: Supabase and Firebase as the main backend or database.

---

## DEC-004 - New Project Codebase

- Date: 2026-08-04
- Status: Approved
- Decision: DARRA will be created as a completely new project from scratch.
- Rule: The old associations-platform mobile project will not be continued.
- Reason: The old project was used for learning and experimentation.

---

## DEC-005 - Project Location

- Date: 2026-08-04
- Status: Approved
- Decision: The official project location is:

D:\Development\Projects\darra

- Rule: Install tools, SDKs, databases, emulators, and project files on drive D whenever possible.

---

## DEC-006 - Development Method

- Date: 2026-08-04
- Status: Approved
- Decision: Development will proceed in small verified groups.

Approved sequence:

1. Select a small group of mobile screens.
2. Review and approve their designs.
3. Analyze fields, actions, navigation, states, and validation.
4. Implement the Flutter UI using a backend-ready architecture.
5. Test on the Android Emulator.
6. Run flutter analyze.
7. Install or verify the required backend tools.
8. Build the related database and backend features.
9. Connect the mobile screens to the real API.
10. Test the complete workflow.
11. Update documentation and create a Git commit.
12. Move to the next screen group.

---

## DEC-007 - Technical Responsibilities

- Date: 2026-08-04
- Status: Approved
- Decision:
  - The user acts as Product Owner and approves requirements, behavior, and designs.
  - ChatGPT acts as Technical Lead and helps analyze, plan, structure, implement, review, and test the project.
- Rule: Code must not be provided without considering architecture, future backend integration, validation, states, permissions, and maintainability.

---

## DEC-008 - Official Project References

- Date: 2026-08-04
- Status: Approved
- Decision: The files inside the project docs directory and Git history are the official project references.
- ChatGPT project sources are supporting copies used for continuity and review.
- Rule: If the copies differ, the latest approved version stored in the project repository is authoritative.

---

## DEC-009 - Approved Screen Scope

- Date: 2026-08-04
- Status: Approved
- Mobile Application: 39 screens
- Administration Portal: 7 screens
- Total Core Scope: 46 screens
- Optional rental administration screens remain excluded until formally approved.

---

## DEC-010 - Architecture Authority

- Date: 2026-08-04
- Status: Approved
- Decision:
  - Flutter and Next.js communicate through the NestJS REST API.
  - Prisma communicates with PostgreSQL.
  - Flutter and Next.js must not connect directly to PostgreSQL.
  - The backend is authoritative for permissions, calculations, validation, and status transitions.

---

## DEC-011 - Official Brand Logo

- Date: 2026-08-04
- Status: Approved
- Decision: The official DARRA logo is the geometric interlocking-circle and house symbol.
- English Wordmark: DARRA
- Arabic Wordmark: Ã˜Â¯Ã˜Â§Ã˜Â±Ã™â€˜Ã˜Â©
- Arabic Spelling Rule: The Arabic name must include the shadda on the letter Ã˜Â±.
- Usage:
  - Flutter application
  - Splash screen
  - Authentication screens
  - Application icon
  - Next.js Administration Portal
  - Project documentation
  - Future brand materials
- Rule: The logo geometry, spelling, and proportions must not be changed without a new approved branding decision.

---

## DEC-012 - Flutter Project Identity

- Date: 2026-08-04
- Status: Approved
- Project Directory: D:\Development\Projects\darra\mobile_app
- Dart Package Name: darra_app
- Android Application ID: com.darra.darra_app
- Initial Platform: Android
- Decision: The first verified DARRA mobile build targets Android. Additional Flutter mobile platforms may be added later without changing the approved architecture.
- Rule: The package name and application identifier must not be changed without a documented technical decision.

---

## DEC-013 - English-Only User Interface

- Date: 2026-08-04
- Status: Approved
- Decision: All DARRA mobile and administration user interfaces are English-only.
- Rule: Arabic text supplied in screen designs must be removed before implementation.
- Scope:
  - Titles
  - Labels
  - Placeholders
  - Buttons
  - Validation messages
  - Success and error messages
  - Empty states
  - Dialogs
  - Notifications
- Branding Rule: Application screens use the icon-only DARRA logo or an English-only DARRA lockup.

---

## DEC-014 - User-Facing Module Names

- Date: 2026-08-04
- Status: Approved
- Application Name: DARRA
- Associations Module User-Facing Name: Jam3ete
- Rentals Module User-Facing Name: Rentals
- Rule: Internal code and database names may continue using the technical term Association.

---

## DEC-015 - Automatically Generated Mock Payment Card

- Date: 2026-08-04
- Status: Approved
- Screen: MOB-03 Create Account
- Decision:
  - Registration creates a simulated payment-card profile automatically.
  - The mock cardholder name is derived from the registered full name.
  - Only masked card information may be displayed.
  - CVV/CVC must never be requested, displayed, submitted, logged, or stored.
  - Users must never enter real payment-card information.
- Reason:
  - DARRA is a training project with simulated financial activity only.
  - The registration design must remain safe and clearly distinguish mock data from real payment data.

---

## DEC-016 - Registration Terms and Privacy Navigation

- Date: 2026-08-04
- Status: Approved
- Decision:
  - Terms and Conditions opens MOB-06.
  - Privacy Policy opens the privacy section of MOB-06.
  - Registration form data must remain available when returning.
  - No separate Privacy Policy screen is added to the approved core screen count.

---

## DEC-017 - Source-Aware Terms and Conditions

- Date: 2026-08-04
- Status: Approved
- Screen: MOB-06 Terms and Conditions
- Decision:
  - MOB-06 is reused from Registration, Login onboarding, and Settings.
  - Registration acceptance returns a positive result to MOB-03 and preserves the registration draft.
  - Login onboarding acceptance continues to MOB-07 Main Module Selection.
  - Settings opens MOB-06 in read-only review mode.
  - Privacy Policy opens the privacy section inside MOB-06.
  - Terms acceptance must later record the terms version and acceptance timestamp.
  - Static legal content is bundled with the Flutter application for offline readability.
- Branding:
  - Use a compact DARRA icon and English wordmark in the application bar.
  - Do not use a large decorative brand block inside the legal content.
- Content:
  - English only.
  - Use Jam3ete as the user-facing module name.
  - Do not make unsupported production security or legal commitments.
  - Clearly state that financial activity, cards, wallets, and payments are simulated.

---

## DEC-018 - Shared Mobile Application Shell

- Date: 2026-08-04
- Status: Approved
- Decision:
  - Protected mobile screens use a reusable DARRA application shell.
  - The primary mobile navigation contains Home, Wallet, Alerts, and Profile.
  - The shared header contains the DARRA logo, current title, notifications, and profile actions.
  - No hamburger menu or navigation drawer is added.
  - Secondary actions are placed under Profile and Settings.
  - StatefulShellRoute.indexedStack preserves each main tab state.
  - Deep workflow screens may use back navigation without the bottom navigation bar.

---

## DEC-019 - Jam3ete User-Facing Naming and Routing

- Date: 2026-08-04
- Status: Approved
- Decision:
  - The user-facing module name is Jam3ete.
  - Internal code and backend naming may use Associations.
  - The module root route is `/associations`.
  - Jam'iya and Associations Home must not appear in user-facing UI.
  - ASC-01 uses the shared DARRA application shell.
  - Invitation and join-request decisions require opening their review screens.
  - The Flutter screen uses temporary simulated provider data until the NestJS API contract is approved.

---

## DEC-020 - Public Jam3ete Browsing and Join Entry

- Date: 2026-08-04
- Status: Approved
- Decision:
  - ASC-02 is the public Jam3ete browsing screen.
  - The technical route is `/associations/public`.
  - Visible user-facing terminology uses Jam3ete.
  - Search supports group name and safe owner display name only.
  - Quick filters are All, Open, Starting Soon, and Few Shares Left.
  - Detailed filters use a reusable modal bottom sheet.
  - A public group card opens ASC-03 Jam3ete Details.
  - The public list never creates automatic membership.
  - Join requests require owner approval through ASC-11.
  - The screen reuses the shared DARRA application shell.
  - Temporary Riverpod data is used until the NestJS endpoint is approved.

---



## DEC-022 - Join by Code Validation Flow

- Date: 2026-08-05
- Status: Approved
- Decision:
  - ASC-04 is the official Join by Code screen.
  - The technical route is `/associations/join-code`.
  - The screen is used to access private Jam3ete groups through a six-character code.
  - Codes accept English letters and numbers only and are normalized to uppercase.
  - The Validate Code action checks the code but does not create membership or submit a join request.
  - Code validation does not consume the single-use code.
  - The code is consumed only when the backend successfully creates the related join request.
  - A successful validation displays limited Jam3ete preview information.
  - Complete Jam3ete information is displayed through the existing ASC-03 Jam3ete Details screen.
  - A separate private Jam3ete details screen will not be created.
  - Private Jam3ete records must not appear in ASC-02 Public Jam3ete.
  - Invalid, expired, already-used, loading, and API-error states are required.
  - ASC-04 uses the shared `DarraAppShell`; duplicate designer headers and navigation components are not implemented.
  - Current validation codes and responses are temporary mock data used for development and automated testing.
  - The future NestJS backend remains authoritative for code validity, expiration, usage, eligibility, available shares, duplicate requests, join-request creation, and code consumption.
  - The expected validation endpoint is `POST /api/associations/join-codes/validate`.


  ## DEC-023 - Jam3ete Creation Draft and Review Workflow

- Date: 2026-08-05
- Status: Approved
- Decision:
  - ASC-05 is the official Create Jam3ete screen.
  - The technical route is `/associations/create`.
  - ASC-06 is the official Review Jam3ete screen.
  - The review route is `/associations/create/review`.
  - ASC-05 collects and validates the creation information but does not create the Jam3ete.
  - Final creation must occur only after explicit confirmation from ASC-06.
  - Creation information is stored temporarily in `jam3eteCreationDraftProvider`.
  - The draft is preserved when the user returns from ASC-06 to ASC-05 for editing.
  - Leaving ASC-05 after entering information requires a discard-confirmation dialog.
  - Discarding the draft resets all creation information.
  - User-facing terminology uses Jam3ete, while internal code and backend naming may use Association.
  - The supported visibility types are Public and Private.
  - Public Jam3ete groups may appear in the public directory, but joining still requires owner approval.
  - Private Jam3ete groups remain hidden from the public directory and are accessed through a valid code or invitation.
  - Monthly Cycles is read-only and always equals Total Shares.
  - Monthly Contribution per Share is calculated as Monthly Receiving Amount divided by Total Shares.
  - Client-side financial calculations are previews only and must be recalculated by the backend.
  - The owner must select one specific Owner Receiving Turn during creation.
  - The `Any Turn` option is not supported.
  - Applicants and invited members do not select their own receiving turns.
  - Remaining receiving turns are assigned later by the Jam3ete owner.
  - Description and Conditions are stored as separate fields.
  - The planned start date is required and must be in the future.
  - Reaching the planned start date does not automatically activate an incomplete Jam3ete.
  - The current training implementation supports between 2 and 50 shares.
  - Duplicate designer headers and bottom navigation are not implemented inside ASC-05.
  - ASC-05 uses the shared `DarraAppShell` and approved reusable components.
  - All financial activity remains simulated and no real payment information is collected.
  - The expected creation endpoint is `POST /api/associations`.
  - The creation request must be sent from ASC-06 only.
  - The NestJS backend remains authoritative for validation, financial precision, capacity, owner membership, receiving-turn reservation, lifecycle status, private-code generation, database transactions, audit records, and duplicate-submission protection.
## DEC-024 - Review Jam3ete Submission and Creation States

- Date: 2026-08-05
- Status: Approved
- Decision:
  - ASC-06 is a review-only screen and does not allow direct field editing.
  - Selecting Edit returns the user to ASC-05 while preserving the complete creation draft.
  - ASC-06 reads creation information from `jam3eteCreationDraftProvider`.
  - Missing and invalid drafts must display dedicated recovery states.
  - Confirm & Create is the only action that starts the Jam3ete creation request.
  - The creation request is managed through `jam3eteCreationProvider`.
  - `jam3eteCreationExecutorProvider` separates the screen from the mock or future API implementation.
  - Duplicate submissions are prevented while a creation request is in progress.
  - Edit, Confirm, and normal back navigation are disabled during submission.
  - Retry is available only for retryable network, server, or unexpected failures.
  - Invalid-draft and conflict failures require returning to ASC-05 for review.
  - Creation failures must preserve the complete creation draft.
  - Successful creation returns a `Jam3eteCreationResult`.
  - Successful creation navigates to `/associations/create/success`.
  - ASC-07 is responsible for displaying creation success and sharing options.
  - ASC-06 must not display an embedded success overlay.
  - The visible status before creation is `READY FOR REVIEW`, not `Ready to Launch`.
  - Smart Contract wording is not used because the project does not implement blockchain or smart contracts.
  - The owner receiving position is displayed as `Turn N`.
  - Mobile financial calculations are display previews only.
  - The backend remains authoritative for validation, financial calculations, identifiers, lifecycle status, capacity, private access, and transaction integrity.
  - The future backend must provide server-side duplicate-request protection through an idempotency key or equivalent mechanism.
  - All current creation activity and financial information remain simulated for training purposes.

---

## DEC-025 - Jam3ete Created and Sharing Flow

- Date: 2026-08-06
- Status: Approved
- Decision:
  - ASC-07 is the official Jam3ete Created and Share screen.
  - The technical route is `/associations/create/success`.
  - ASC-07 is reached only after a successful creation request from ASC-06.
  - The screen displays the authoritative `Jam3eteCreationResult` returned by the creation operation.
  - Direct access without an available creation result must display a safe recovery state instead of fabricated data.
  - Private Jam3ete groups display a six-character Join Code containing English letters and numbers only.
  - Private Join Codes are generated by the backend and must never be generated by Flutter.
  - Private invitation actions are disabled when the Join Code or invitations are unavailable.
  - Public Jam3ete groups do not display a Join Code.
  - Public sharing directs members to find the group through the Public Jam3ete directory.
  - Copy Code uses the device clipboard.
  - Share uses the native Android or iOS sharing sheet through a replaceable sharing executor.
  - Every shared invitation clearly states that the owner must approve the join request.
  - The proposed Early Bird badge is excluded because badges are not part of the approved project scope.
  - Go to Management navigates to `/associations/{associationId}/manage`.
  - Back to Jam3ete Home navigates to `/associations`.
  - System back navigation from ASC-07 returns to Jam3ete Home and must not return to ASC-06 or resubmit creation.
  - Missing-result, unavailable-code, copying, copied, sharing, and sharing-error states are required.
  - The screen displays a creation summary using values returned by the creation result.
  - All payment and wallet activity remains simulated for training purposes.
  - Current creation results and Join Codes are temporary mock data until the NestJS backend is connected.
  - The NestJS backend remains authoritative for identifiers, lifecycle status, capacity, private access, Join Code generation, invitation availability, and persisted creation data.

---

## DEC-026 - Jam3ete Owner Management Hub

- Date: 2026-08-06
- Status: Approved
- Decision:
  - ASC-08 is the official Jam3ete Management screen.
  - The technical route is `/associations/{associationId}/manage`.
  - User-facing terminology uses `Manage Jam3ete`; internal code and backend naming may continue using `AssociationManagement`.
  - ASC-08 is available only to the Jam3ete owner.
  - Approved members may view their membership information in ASC-03 but must not see or access owner-management actions.
  - Direct access without owner permission must display a dedicated `Management Access Required` state.
  - Flutter must not infer management permission only from the user's local relationship.
  - The NestJS backend remains authoritative for `canManage` and all individual management permissions.
  - `canManage` is the primary permission gate; no child action may open when `canManage` is false.
  - Individual permissions include managing members, managing the receiving schedule, reviewing join requests, and inviting members.
  - ASC-08 uses a dedicated management model and provider instead of expanding `AssociationDetails` with management-only information.
  - The management summary displays the backend-provided Jam3ete display ID, name, lifecycle status, share capacity, active-member count, planned start date, and receiving day.
  - `displayId` is returned as part of `Jam3eteCreationResult` and must not be generated by the Flutter interface.
  - The management hub links to:
    - ASC-09 Members & Shares at `/associations/{associationId}/manage/members`.
    - ASC-10 Receiving Schedule at `/associations/{associationId}/manage/schedule`.
    - ASC-11 Join Requests at `/associations/{associationId}/manage/join-requests`.
    - ASC-12 Invite Members at `/associations/{associationId}/manage/invite`.
  - Temporary placeholders may be used for ASC-09 through ASC-12 until their approved implementations are completed.
  - Private Jam3ete invitation actions require both an available Join Code and available invitations.
  - Public Jam3ete groups use public sharing and never display or require a private Join Code.
  - Pending-request badges are displayed only when the backend returns a pending count greater than zero.
  - ASC-08 displays one prioritized management insight returned by the backend.
  - Flutter displays the management insight but must not independently determine its business priority.
  - View Jam3ete Details reuses ASC-03 at `/associations/{associationId}` and must not create a duplicate details screen.
  - ASC-08 supports loading, refresh, not-found, permission-denied, management-disabled, temporary-unavailable, unknown-error, and retry states.
  - Automatic Riverpod retry is disabled for the management provider because retry behavior is explicitly controlled by the screen.
  - Destructive actions such as cancelling or deleting a Jam3ete are excluded from ASC-08 and require separate approved rules and screens.
  - All members, shares, schedules, payments, wallet activity, and management data remain simulated until the NestJS backend is connected.
---

## DEC-027 - Jam3ete Members and Shares Management

- Date: 2026-08-09
- Status: Approved
- Screen: ASC-09 Members & Shares

- Decision:
  - ASC-09 is the official Members & Shares management screen for a Jam3ete.
  - The technical route is `/associations/{associationId}/manage/members`.
  - ASC-09 is part of the owner-management workflow and is reached from ASC-08 Jam3ete Management.
  - User-facing terminology uses `Members & Shares`; internal code and backend naming may continue using Association and Member entities.
  - Access requires the primary `canManage` permission and the specific `canManageMembers` permission.
  - `canManageMembers` must never override a false `canManage` permission.
  - The NestJS backend remains authoritative for all management permissions.
  - ASC-09 displays approved members only.
  - Pending membership requests are excluded from ASC-09 and remain part of ASC-11 Join Requests.
  - The screen displays:
    - Total approved members.
    - Filled shares.
    - Total shares.
    - Available shares.
    - Member role.
    - Member share count.
    - Assigned receiving turns.
    - Contribution status.
  - Supported member roles are Owner and Member.
  - The Jam3ete owner is represented as an approved member.
  - A member may own one or multiple shares.
  - Each share must correspond to exactly one receiving turn.
  - A member owning multiple shares therefore requires the same number of receiving turns as owned shares.
  - ASC-09 must represent receiving-turn assignment as:
    - Complete when all required turns are assigned.
    - Partial when only some required turns are assigned.
    - Unassigned when no receiving turn is assigned.
  - An incomplete receiving-turn assignment is allowed during configuration but must prevent final schedule completion or activation when complete scheduling is required.
  - Receiving-turn assignment and schedule editing are handled by ASC-10 Receiving Schedule.
  - ASC-09 routes a selected member to ASC-10 using the `memberId` query parameter.
  - ASC-09 does not independently persist receiving-turn changes.
  - Member contribution states are:
    - Not Started
    - Due
    - Paid
    - Overdue
    - Completed
  - Contribution status is informational in ASC-09 and must later come from authoritative backend data.
  - Fake online or presence indicators are not supported.
  - Member avatars are optional.
  - Initials are used as the fallback when no avatar is available.
  - Member sorting supports:
    - Receiving Turn
    - Member Name
    - Share Count
  - When sorting by receiving turn, members without an assigned turn are displayed last.
  - The owner may adjust a member's share count while the Jam3ete lifecycle and available capacity permit the change.
  - Increasing a member's shares must not exceed the Jam3ete total share capacity.
  - Reducing a member's shares must keep receiving-turn assignments consistent with the resulting share count.
  - The Jam3ete owner must always retain at least one share.
  - The owner cannot be removed from the Jam3ete.
  - Non-owner approved members may be removed only when management permissions and lifecycle rules permit it.
  - Member removal requires explicit confirmation.
  - Removing a member releases that member's shares back into the available-share capacity.
  - Removed-member receiving-turn assignments must later be reconciled by the authoritative backend transaction.
  - ASC-09 routes invitation actions to ASC-12 Invite Members.
  - ASC-09 becomes read-only when the Jam3ete lifecycle is:
    - Active
    - Suspended
    - Cancelled
    - Completed
  - Lifecycle restrictions must be enforced by the backend and must not depend only on Flutter UI disabling.
  - ASC-09 supports:
    - Loading state.
    - Successful state.
    - Permission-denied state.
    - Retryable temporary-unavailable state.
    - Inconsistent-data state.
    - Unknown-error state.
    - Read-only lifecycle state.
  - Retry behavior is explicitly controlled by the screen.
  - Automatic Riverpod retry is disabled where controlled retry behavior is required.
  - ASC-08 and ASC-09 use one shared temporary mock catalog for common Jam3ete management information.
  - Shared mock data prevents member totals and share-capacity values from diverging between management screens.
  - The shared mock catalog is temporary development infrastructure and does not replace backend persistence.
  - Member share adjustment and removal currently use simulated operations for training and automated testing.
  - Flutter must not become the authoritative source for member totals, share ownership, permissions, lifecycle transitions, or receiving schedules.
  - The NestJS backend remains authoritative for:
    - Owner authorization.
    - Member-management authorization.
    - Approved membership.
    - Member roles.
    - Share ownership.
    - Total share capacity.
    - Filled shares.
    - Available shares.
    - Receiving-turn assignments.
    - Contribution status.
    - Owner minimum-share enforcement.
    - Owner-removal protection.
    - Lifecycle edit restrictions.
    - Transaction consistency.
    - Conflict handling.
  - Planned ASC-09 backend endpoints are:
    - `GET /api/associations/{associationId}/management/members`
    - `PATCH /api/associations/{associationId}/members/{memberId}/shares`
    - `DELETE /api/associations/{associationId}/members/{memberId}`
  - Receiving-schedule mutation endpoints are deferred to the approved ASC-10 contract.
  - All current members, shares, receiving turns, contribution states, payments, and wallet activity remain simulated until NestJS integration is completed.

### Verification

- ASC-09 route integrated successfully.
- Shared ASC-08 / ASC-09 mock management catalog implemented.
- Member and share domain models implemented.
- Riverpod members provider implemented.
- Member-management action provider implemented.
- Share adjustment implemented.
- Member removal implemented.
- Owner-removal protection implemented.
- Owner minimum-share rule implemented.
- Lifecycle read-only behavior implemented.
- ASC-10 selected-member navigation implemented.
- ASC-12 invitation navigation implemented.
- Loading, permission, retry, and failure states implemented.
- `flutter analyze lib test`: No issues found.
- ASC-09 tests: 12 passed.
- Complete Flutter regression suite: 61 tests passed.
---

## DEC-028 - Jam3ete Receiving Schedule Management

- Date: 2026-08-09
- Status: Approved
- Related Screen: ASC-10 Receiving Schedule

### Decision

- ASC-10 is the official Receiving Schedule management screen for a Jam3ete.
- The technical route is `/associations/{associationId}/manage/schedule`.
- ASC-10 is part of the owner-management workflow and is accessible from ASC-08 Jam3ete Management.
- ASC-09 Members & Shares may open ASC-10 with an optional `memberId` query parameter:
  - `/associations/{associationId}/manage/schedule?memberId={memberId}`
- The `memberId` query parameter only focuses the selected member in the UI.
- The `memberId` query parameter does not create a separate schedule screen or change authorization.
- User-facing terminology uses `Receiving Schedule`.
- Payment, payout, transfer, settlement, and real financial terminology are excluded from ASC-10.
- Each Jam3ete share requires exactly one receiving turn.
- A member owning multiple shares therefore requires the same number of receiving turns as owned shares.
- Receiving turns are numbered from `1` through `totalShares`.
- Every valid turn number must appear exactly once.
- A receiving turn may be:
  - Owner Reserved.
  - Assigned.
  - Unassigned.
- The owner's receiving turn selected during Jam3ete creation is reserved.
- The reserved owner turn:
  - Must remain assigned to the owner.
  - Cannot be cleared.
  - Cannot be reassigned.
  - Cannot be moved through ASC-10.
- Editable assigned turns support:
  - Change Member.
  - Clear Assignment.
- Unassigned turns support:
  - Assign Member.
- A member may only be selected when that member still needs one or more receiving turns for owned shares.
- ASC-10 must never assign more receiving turns to a member than the member's current share count.
- A schedule may remain partially assigned while the Jam3ete is still being configured.
- Partial schedules may be saved before activation.
- A schedule is considered complete only when:
  - `assignedTurns == totalShares`.
  - Every approved member has exactly one receiving turn for every owned share.
  - No receiving turn is duplicated.
  - No receiving turn is outside the valid range.
  - The owner reserved turn exists and remains valid.
- Flutter may calculate and display schedule completeness for UI feedback.
- Flutter must not independently activate the Jam3ete or advance its lifecycle when the schedule becomes complete.
- The backend remains authoritative for schedule readiness and lifecycle transitions.
- ASC-10 displays timeline state as:
  - Upcoming.
  - Current.
  - Completed.
- Receiving dates and timeline state become backend-authoritative after NestJS integration.
- Temporary Flutter mock dates may be calculated during the training phase only.
- ASC-10 becomes read-only when the Jam3ete lifecycle is:
  - Active.
  - Suspended.
  - Cancelled.
  - Completed.
- Lifecycle restrictions must be enforced by the backend and must not depend only on Flutter UI disabling.
- ASC-10 access requires:
  - `canManage: true`.
  - `canManageSchedule: true`.
- `canManageSchedule` must never override `canManage: false`.
- Schedule authorization remains backend-authoritative.
- ASC-10 supports:
  - Loading state.
  - Successful state.
  - Permission-denied state.
  - Management-disabled state.
  - Not-found state.
  - Retryable temporary-unavailable state.
  - Inconsistent-data state.
  - Unknown-error state.
  - Lifecycle read-only state.
  - Save validation failure.
  - Save conflict.
  - Save temporary-unavailable failure.
- ASC-10 uses a local draft while the owner edits receiving-turn assignments.
- Unsaved schedule changes must be protected before leaving the screen.
- `Save Schedule` is enabled only when the draft:
  - Contains changes.
  - Is structurally valid.
  - Is still editable.
- ASC-10 saves the complete receiving schedule as one logical update rather than independent per-turn mutations.
- The approved backend save contract uses optimistic concurrency through a schedule `version`.
- A stale version must result in a conflict instead of silently overwriting newer schedule changes.
- The backend update must be atomic.
- A successful schedule save must keep ASC-09 member receiving-turn summaries synchronized with the authoritative schedule.
- Member share adjustment and member removal must reconcile receiving-turn assignments atomically.
- Reducing member shares must not silently delete receiving-turn assignments through ambiguous client-side behavior.
- The final reconciliation behavior belongs to the NestJS backend contract.
- Flutter must not become the source of truth for:
  - Receiving-turn ownership.
  - Member share ownership.
  - Schedule dates.
  - Schedule version.
  - Lifecycle status.
  - Permissions.
  - Schedule readiness.
  - Conflict resolution.
- The approved ASC-10 backend endpoints are:
  - `GET /api/associations/{associationId}/management/schedule`
  - `PUT /api/associations/{associationId}/management/schedule`
- The `PUT` endpoint represents the complete editable receiving schedule and must be processed atomically.
- The current Flutter implementation uses simulated schedule data, local draft persistence, and simulated saves for training and automated testing only.
- All current receiving schedules, member assignments, financial activity, and related data remain simulated until NestJS integration is completed.

### Verification

- ASC-10 route integrated successfully.
- ASC-08 Receiving Schedule navigation integrated.
- ASC-09 selected-member navigation integrated.
- Receiving Schedule domain models implemented.
- Riverpod schedule provider implemented.
- Schedule draft state implemented.
- Schedule action provider implemented.
- Schedule version handling implemented.
- Owner reserved-turn protection implemented.
- Assign Member behavior implemented.
- Change Assignment behavior implemented.
- Clear Assignment behavior implemented.
- Partial schedule saving implemented.
- Schedule structural validation implemented.
- Member share-to-turn validation implemented.
- Lifecycle read-only behavior implemented.
- Loading, permission, retry, inconsistent-data, and failure states implemented.
- Unsaved-change protection implemented.
- ASC-09 receiving-turn synchronization implemented after schedule save.
- Approved GET schedule API contract documented.
- Approved PUT schedule API contract documented.
- Receiving-turn timeline layout issue discovered during testing and fixed.
- `flutter analyze`: No issues found.
- ASC-10 tests: 11 passed.
- Complete Flutter regression suite: 72 tests passed.
- NestJS backend implementation remains pending.

---

## DEC-029 - Jam3ete Join Requests Management

- Date: 2026-08-09
- Status: Approved
- Related Screen: ASC-11 Join Requests

### Decision

- ASC-11 is the official owner-management screen for reviewing pending Jam3ete join requests.
- The technical route is `/associations/{associationId}/manage/join-requests`.
- Access requires:
  - `canManage: true`.
  - `canReviewJoinRequests: true`.
- `canReviewJoinRequests` must never override `canManage: false`.
- The NestJS backend remains authoritative for owner authorization and review permissions.
- ASC-11 displays pending join requests only.
- Supported request sources are:
  - Public Listing.
  - Private Code.
- Invitations are not handled by ASC-11.
- Owner-sent invitations remain part of ASC-12 Invite Members.
- Member-side received invitations remain part of ASC-13 Association Invitations.
- Each request displays:
  - Applicant identity.
  - Safe display initials when no avatar is available.
  - Request source.
  - Requested share count.
  - Request date/time.
  - Current available-share capacity.
- The owner may approve or reject an eligible pending request.
- Approve and Reject require explicit confirmation.
- Duplicate actions must be disabled while a request action is processing.
- The backend must revalidate the latest request state before processing Approve or Reject.
- The backend must revalidate current Jam3ete lifecycle and permissions during each action.
- Approval must revalidate available share capacity at transaction time.
- Flutter must not assume that the capacity displayed during the initial load remains available during approval.
- Approval creates an approved member and assigns the number of shares requested in the authoritative pending request.
- Approval does not automatically assign receiving turns.
- A newly approved member appears in ASC-09 Members & Shares with the accepted share count.
- Required receiving turns remain unassigned until the owner configures them through ASC-10 Receiving Schedule.
- After approval, ASC-11 may provide an optional `Assign Turn` action that opens ASC-10 using the new `memberId`.
- The optional navigation does not automatically modify the receiving schedule.
- Rejection does not create membership.
- Rejection does not change filled-share capacity.
- Rejection does not change available-share capacity.
- Approved and rejected requests are removed from the current pending list.
- The pending-request count must remain synchronized with ASC-08 Jam3ete Management.
- Approval must keep ASC-09 Members & Shares synchronized.
- Approval must keep ASC-10 Receiving Schedule structurally consistent.
- ASC-11 becomes read-only when the Jam3ete lifecycle is:
  - Active.
  - Suspended.
  - Cancelled.
  - Completed.
- Lifecycle restrictions must be enforced by NestJS and must not depend only on Flutter UI disabling.
- ASC-11 supports:
  - Loading state.
  - Successful state.
  - Empty state.
  - Permission-denied state.
  - Read-only lifecycle state.
  - Action submitting state.
  - Capacity conflict state.
  - Temporary-unavailable state.
  - Inconsistent-data state.
  - Unknown-error state.
  - Retry behavior where applicable.
- A capacity change that makes approval impossible must return a conflict and require authoritative refresh.
- The approved capacity conflict code is `INSUFFICIENT_SHARE_CAPACITY`.
- Rejection does not require a rejection reason in the current training scope.
- The approved ASC-11 backend endpoints are:
  - `GET /api/associations/{associationId}/management/join-requests`
  - `PATCH /api/association-join-requests/{requestId}/approve`
  - `PATCH /api/association-join-requests/{requestId}/reject`
- Join-request approval must be processed atomically.
- The approval transaction must keep membership, shares, request status, totals, audit, and notification data consistent.
- Current Flutter join-request data and actions are simulated for development and automated testing only.
- All final authorization, lifecycle checks, capacity checks, membership creation, persistence, audit, and concurrency rules remain backend-authoritative.

### Verification

- ASC-11 route integrated successfully.
- Join Requests domain models implemented.
- Riverpod join-requests provider implemented.
- Join-request action provider implemented.
- Public and Private Code request sources implemented.
- Pending-request summary implemented.
- Approve confirmation implemented.
- Reject confirmation implemented.
- Capacity validation implemented.
- Membership creation in simulated state implemented.
- ASC-09 member-store synchronization implemented.
- ASC-08 pending-request count synchronization implemented.
- Optional ASC-10 Assign Turn navigation implemented.
- Approval without automatic receiving-turn assignment implemented.
- Rejection without capacity modification implemented.
- Lifecycle read-only behavior implemented.
- Loading, empty, permission, conflict, retry, inconsistent-data, and failure states implemented.
- ASC-11 automated tests: 9 / 9 passed.
- NestJS backend implementation remains pending.

---

## DEC-030 - Jam3ete Member Invitations Management

- Date: 2026-08-09
- Status: Approved
- Related Screen: ASC-12 Invite Members

### Decision

- ASC-12 is the official owner-management screen for sending and managing Jam3ete invitations.
- The technical route is `/associations/{associationId}/manage/invite`.
- Access requires:
  - `canManage: true`.
  - `canInviteMembers: true`.
- `canInviteMembers` must never override `canManage: false`.
- The NestJS backend remains authoritative for owner authorization, invitation permissions, lifecycle eligibility, and current capacity.
- ASC-12 supports inviting a user by username.
- The owner selects the number of requested shares before sending the invitation.
- Username input is normalized and validated.
- The backend must resolve the target username.
- The target user must exist before a final invitation is created.
- The target user must not already be an approved member of the same Jam3ete.
- The target user must not already have another pending invitation for the same Jam3ete.
- Requested shares must be greater than zero.
- Requested shares must not exceed current available Jam3ete share capacity at invitation creation time.
- Sending an invitation does not reserve shares.
- Pending invitations therefore do not reduce `availableShares`.
- Available-share capacity must be revalidated again when the invited user accepts the invitation.
- ASC-12 must not create membership when an invitation is sent.
- ASC-12 must not create or assign receiving turns when an invitation is sent.
- Invitation history supports:
  - Pending.
  - Accepted.
  - Declined.
  - Cancelled.
- Only Pending invitations may be cancelled.
- Cancelling a Pending invitation changes its invitation status to Cancelled.
- Cancelling an invitation does not change Jam3ete share capacity because pending invitations never reserve shares.
- Accepted, declined, and cancelled invitations remain available as historical invitation states where the backend returns them.
- Private Jam3ete may display the backend-provided Private Join Code.
- Flutter must never generate or fabricate a Private Join Code.
- Private Join Code display is conditional on backend permission and availability.
- Copy Code uses the device clipboard.
- ASC-12 supports a lightweight invitation-message preview for training purposes.
- No additional native sharing dependency is required for the ASC-12 invitation preview flow.
- No live user search screen is added.
- No contacts integration is added.
- No QR-code generator is added.
- No SMS invitation workflow is added.
- No email invitation workflow is added.
- Favorites remain a separate approved shared screen and are not duplicated inside ASC-12.
- ASC-12 becomes read-only when the Jam3ete lifecycle no longer permits sending or cancelling invitations.
- Current lifecycle restrictions remain aligned with backend-authoritative rules.
- ASC-12 supports:
  - Loading state.
  - Successful state.
  - Empty sent-invitations state.
  - Permission-denied state.
  - Read-only lifecycle state.
  - Validation state.
  - Duplicate-pending-invitation state.
  - Existing-member validation state.
  - Capacity validation state.
  - Action submitting state.
  - Cancellation confirmation.
  - Conflict state.
  - Temporary-unavailable state.
  - Inconsistent-data state.
  - Unknown-error state.
- Invitation state must remain synchronized with current Jam3ete management information.
- Sending an invitation must not modify:
  - Approved-member count.
  - Filled shares.
  - Available shares.
  - Receiving schedule.
- Cancelling an invitation must not modify:
  - Approved-member count.
  - Filled shares.
  - Available shares.
  - Receiving schedule.
- Accepted invitation behavior is handled by the member-side ASC-13 workflow.
- ASC-13 remains a separate screen and separate decision.
- No final ASC-13 API method or path is approved by this decision.
- The approved ASC-12 backend endpoints are:
  - `GET /api/associations/{associationId}/management/invitations`
  - `POST /api/associations/{associationId}/management/invitations`
  - `PATCH /api/association-invitations/{invitationId}/cancel`
- The backend must revalidate current lifecycle, owner permission, target-user eligibility, duplicate invitation state, and capacity for invitation creation.
- The backend must revalidate latest persisted invitation state before cancellation.
- Current Flutter invitation data and mutations are simulated for development and automated testing only.
- Final persistence, audit, notifications, concurrency, capacity validation, and acceptance behavior remain backend-authoritative.

### Verification

- ASC-12 route integrated successfully.
- Invitations domain models implemented.
- Riverpod invitations provider implemented.
- Invitation action provider implemented.
- Username validation implemented.
- Requested-share selection implemented.
- Existing-member validation implemented.
- Duplicate pending invitation validation implemented.
- Capacity validation implemented.
- Sending invitation without reserving shares implemented.
- Invitation history implemented.
- Pending, Accepted, Declined, and Cancelled states implemented.
- Private Join Code display implemented.
- Copy Private Join Code implemented.
- Lightweight invitation-message preview implemented.
- Pending invitation cancellation implemented.
- Cancellation without capacity modification implemented.
- Lifecycle read-only behavior implemented.
- Loading, empty, permission, validation, conflict, and failure states implemented.
- ASC-12 automated tests: 9 / 9 passed.
- Combined ASC-11 and ASC-12 automated tests: 18 / 18 passed.
- Complete Flutter regression suite after ASC-12: 90 / 90 passed.
- NestJS backend implementation remains pending.

---

## DEC-031 - Jam3ete Received Association Invitations

- Date: 2026-08-09
- Status: Approved
- Related Screen: ASC-13 Association Invitations

### Decision

- ASC-13 is the official member-side screen for reviewing invitations received by the authenticated user.
- The technical route is `/associations/invitations`.
- ASC-13 is separate from ASC-12:
  - ASC-12 is the owner-side invitation-management screen.
  - ASC-13 is the invited-user response screen.
- ASC-13 uses Pending and History views.
- Pending contains currently actionable invitations.
- History may contain:
  - Accepted.
  - Declined.
  - Cancelled.
  - Expired.
- Each received invitation may display:
  - Jam3ete display ID.
  - Jam3ete name.
  - Inviter name.
  - Requested share count.
  - Monthly contribution per share.
  - Planned start date.
  - Sent date.
  - Expiration date when applicable.
  - Current invitation status.
- The invited user may open ASC-03 Jam3ete Details from an eligible invitation instead of using a duplicate details screen.
- Only a current Pending invitation may be accepted or declined.
- Only the invited user may respond to their invitation.
- Accept and Decline require explicit confirmation.
- Duplicate actions are blocked while an invitation response is being processed.
- Acceptance must revalidate the latest persisted invitation state.
- Acceptance must revalidate current Jam3ete lifecycle and current available-share capacity at transaction time.
- Sending an invitation does not reserve shares; therefore the capacity visible when the invitation was sent is not guaranteed at acceptance time.
- If the requested shares are no longer available, acceptance must fail without creating membership or partially changing invitation state.
- The approved capacity conflict code remains `INSUFFICIENT_SHARE_CAPACITY`.
- Successful acceptance:
  - Marks the invitation as Accepted.
  - Creates the invited user's approved membership.
  - Assigns the invitation's requested share count to that membership.
  - Increases filled shares by the accepted share count.
  - Decreases available shares by the accepted share count.
  - Does not automatically assign any receiving turn.
- Receiving turns for the newly accepted membership remain unassigned until the Jam3ete owner configures them through ASC-10 Receiving Schedule.
- Declining an invitation:
  - Marks the invitation as Declined.
  - Does not create membership.
  - Does not change filled shares.
  - Does not change available shares.
  - Does not change the receiving schedule.
- Cancelled and Expired invitations are read-only historical states.
- A stale Pending invitation for a user who is already an approved member must not expose Accept or Decline actions.
- The Jam3ete Home invitation state, ASC-13 state, and ASC-03 relationship state must remain synchronized after invitation actions.
- After successful acceptance, the accepted Jam3ete is treated as joined membership in the member-side Jam3ete experience.
- Current Flutter invitation data and mutations remain simulated for development and automated testing until NestJS integration.
- The approved ASC-13 backend endpoints are:
  - `GET /api/users/me/association-invitations`
  - `PATCH /api/association-invitations/{invitationId}/accept`
  - `PATCH /api/association-invitations/{invitationId}/decline`
- The `GET /api/users/me/association-invitations` endpoint must return only invitations belonging to the authenticated user.
- Invitation acceptance must be processed atomically.
- The backend remains authoritative for authentication, invitation ownership, latest invitation state, expiration, lifecycle eligibility, capacity, membership creation, share allocation, totals, audit, notifications, and concurrency protection.
- DEC-031 finalizes the ASC-13 API methods and paths that DEC-030 intentionally left pending.

### Verification

- ASC-13 route integrated successfully.
- Received-invitation domain models implemented.
- Pending and History invitation views implemented.
- Received-invitation Riverpod provider implemented.
- Invitation response action provider implemented.
- Accept confirmation implemented.
- Decline confirmation implemented.
- Acceptance-time share-capacity validation implemented.
- Accepted membership state implemented in the simulated store.
- Accepted-share capacity updates implemented.
- Acceptance without automatic receiving-turn assignment implemented.
- Decline without capacity modification implemented.
- Expired invitation handling implemented.
- Already-member defensive state implemented.
- ASC-03 View Details navigation implemented.
- Jam3ete Home invitation synchronization implemented.
- ASC-03 relationship synchronization implemented.
- Loading, empty, unavailable, conflict, processed, expired, and already-member behavior implemented.
- ASC-13 automated tests: 11 / 11 passed.
- ASC-01 regression tests updated for deterministic invitation-provider isolation: 2 / 2 passed.
- Complete Flutter regression suite: 101 / 101 passed.
- `flutter analyze`: No issues found.
- Android Emulator verification remains pending for the complete Jam3ete screen group.
- NestJS backend implementation remains pending.

---
## DEC-032 - Remove MOB-13 Favorites from Approved Core Scope

- Date: 2026-08-17
- Status: Approved
- Related Screen: MOB-13 Favorites

### Decision

- MOB-13 Favorites is removed from the approved DARRA training core scope.
- No Favorites screen will be implemented in the current version.
- No Favorites route will be registered.
- No Favorite / Save action will be added to Jam3ete, Rentals, Wallet, Notifications, or Profile solely to support the removed screen.
- No Favorites provider, persistent store, database entity, or backend API will be invented for the current scope.
- Favorites may be reconsidered only if a future approved business requirement introduces a real cross-module bookmarking use case.
- MOB-13 remains listed in the Screen Tracker for historical traceability with status `Removed from Scope`.
- MOB-13 is excluded from current screen totals.

### Revised Approved Scope

- Mobile Application: 38 screens.
- Administration Portal: 7 screens.
- Total Core Scope: 45 screens.
- DEC-032 supersedes only the screen-count values in DEC-009.
- All historical documents and changelog entries that recorded 39 Mobile / 46 Core at earlier checkpoints remain valid point-in-time history and must not be rewritten.

### Reason

- No approved Jam3ete workflow depends on Favorites.
- No approved Rentals workflow depends on Favorites.
- No approved Wallet, Notifications, Profile, or account workflow depends on Favorites.
- Implementing Favorites would require inventing unsupported cross-module behavior only to justify a screen.
- Removing it keeps the training scope complete without unnecessary feature inflation.

---

## DEC-033 - MOB-14 Profile Account Hub

- Date: 2026-08-17
- Status: Approved
- Related Screen: MOB-14 Profile

### Decision

- MOB-14 is the authenticated user's primary Account Hub.
- The technical route is `/profile`.
- MOB-14 is the root destination for the Profile branch in the shared `StatefulShellRoute`.
- The Profile root does not show a back button.
- MOB-14 reuses `DarraAppShell`; no duplicate designer header or bottom navigation is implemented.
- User-facing UI remains English-only.
- The supplied designer screen is a visual reference only and does not override approved DARRA business or navigation rules.
- The designer title `Jam'iya Home` is not used; the screen title is `Profile`.
- The designer external profile photo is not required.
- MOB-14 uses safe initials derived from the user's full name in the current implementation.
- Profile-photo upload is not part of the approved MOB-14 scope.
- MOB-14 displays:
  - Full Name.
  - Username.
  - Jam3ete count.
  - Rental Contracts count.
  - Wallet balance.
- Jam3ete count and Rental Contracts count are informational on MOB-14.
- Wallet balance is actionable and opens MOB-08 Unified Wallet.
- Current training currency is `JOD`.
- Profile summary values must come from one backend-authoritative Profile boundary.
- Flutter must not calculate authoritative Profile totals by aggregating independent Jam3ete, Rentals, or Wallet providers.
- Edit Profile opens MOB-15 at `/profile/edit`.
- Manage Mock Payment Card opens MOB-16 at `/wallet/card`.
- Settings opens MOB-17 at `/profile/settings`.
- Edit Profile, Mock Card, and Settings actions are controlled by backend-ready permission flags.
- Favorites is not displayed because MOB-13 is removed by DEC-032.
- Support Center is not displayed because no approved support-center workflow exists.
- Logout requires explicit user confirmation.
- In the current training build, confirmed logout returns to `/login`.
- MOB-14 does not claim JWT/access-token/refresh-token cleanup until the real Auth/session layer is implemented.
- Authentication and authorization failures must not expose protected Profile content.
- Retryable read failures use explicit Retry.
- Structurally inconsistent successful responses are rejected before rendering.
- Current Flutter Profile data is simulated for development and automated testing only.

### Approved MOB-14 Backend Boundary

- `GET /api/users/me/profile`

The backend response is authoritative for:

- `userId`
- `fullName`
- `username`
- Jam3ete count
- Rental Contracts count
- Wallet balance
- Currency
- `canEditProfile`
- `canManageMockCard`
- `canOpenSettings`

Flutter may derive safe display initials from `fullName`.

No MOB-14 profile-photo endpoint is approved.

No Favorites API is approved.

MOB-15 will separately approve the profile-update fields and mutation contract.

### Verification

- MOB-14 route integrated successfully.
- MOB-15 `/profile/edit` child route registered.
- MOB-17 `/profile/settings` child route registered.
- MOB-16 `/wallet/card` route preserved.
- Profile domain model implemented.
- Riverpod Profile provider implemented.
- Profile screen implemented.
- Loading state implemented.
- Pull-to-refresh implemented.
- Authentication-protected state implemented.
- Forbidden state implemented.
- Retryable failure handling implemented.
- Inconsistent-response validation implemented.
- Permission-disabled actions implemented.
- Wallet navigation implemented.
- Logout confirmation implemented.
- Favorites and Support Center exclusion verified.
- Profile action-list Material assertion discovered during testing and fixed.
- MOB-14 focused automated tests: 13 / 13 passed.
- Complete Flutter regression suite: 359 / 359 passed.
- `flutter analyze`: No issues found (`11.5s`).
- `git diff --check`: No whitespace errors; Windows LF/CRLF warning only.
- Real NestJS / Dio integration remains pending.
- Release APK / physical Android runtime verification remains pending.

---

## Pending Next Decision

MOB-15 Edit Profile is the next active shared/account mobile screen.

Its editable fields, read-only fields, validation rules, unsaved-change behavior, update API method, and backend conflict/error contract must be approved from the MOB-15 product/design review before implementation.
---

## Rental Categories Expansion (December 2026)

### Decision

The Rentals module supports four rental categories while keeping the existing contract workflow unchanged (owner creates contract, single-use Contract Code, owner verifies tenant, tenant reviews and approves, schedule, attachments, mutual termination). Rentals is still not a public listing marketplace.

| Category | Subtypes | Pricing units |
|---|---|---|
| RESIDENTIAL | APARTMENT, STUDIO, HOUSE, VILLA, CHALET_FARM, OTHER | MONTH (CHALET_FARM also DAY and WEEK) |
| COMMERCIAL | SHOP, OFFICE, WAREHOUSE, SHOWROOM, OTHER | MONTH (billing 1, 3, 6 or 12 months) |
| VEHICLE | CAR, PICKUP_VAN, OTHER | DAY, WEEK, MONTH |
| MACHINERY | EXCAVATOR, LOADER, BULLDOZER, CRANE, FORKLIFT, GENERATOR, CONCRETE_MIXER, OTHER | DAY, WEEK, MONTH |

Out of scope: event halls, land, small tools, hotel-style short-stay booking.

### Data Model

- One generic contract model. `rental_property_snapshots` gains `category`, `subtype` and a backend-validated `attributes` JSONB; it is not renamed and no per-category tables are added.
- `rental_contract_revisions` gains `pricing_unit` (default MONTH), `unit_price`, `billing_every_units` and `security_deposit_amount` (default 0).
- The backend category registry (`backend/src/rentals/rental-category.registry.ts`) is the single source of truth for subtypes, pricing units, billing options and attribute rules. It is exposed through `GET /rentals/categories`.
- Legacy monthly columns (`monthly_rent`, `payment_frequency_months`) are filled exactly for MONTH contracts and are NULL for DAY / WEEK contracts. No derived monthly amount is stored for DAY / WEEK.
- Legacy `type` is kept for residential snapshots and is NULL for other categories.
- Migrations are additive and data-preserving. Every pre-existing contract reads as RESIDENTIAL, its original property type, and MONTH, with unchanged schedules, payments and history.

### Pricing and Schedule Rules

- MONTH: unchanged behavior (1, 3 or 6 months; 12 months for COMMERCIAL only).
- DAY: 1 to 90 days, inclusive dates. Up to 30 days is one payment on the start date; longer contracts are billed every 7 or 30 days.
- WEEK: 7 to 366 days, any length (not forced to whole weeks). Up to 28 days is one payment on the start date; longer contracts are billed every 1 or 2 weeks.
- Rounding: half-up to 0.01 JOD, once per contract. The last installment holds the remainder so the installments always sum to the contract total.
- Upfront payment covers whole installments in every pricing unit.
- Security deposit is informational only. It is never charged, deducted or moved in the wallet, and it is separate from the upfront payment.

### Category Terms

- Category-specific fees and terms (key money, extra km fee, overtime, operator cost, etc.) are recorded and displayed only. They are not charged automatically.
- VEHICLE approval requires the tenant to confirm holding a valid driving license during approval. The confirmation time is stored on the tenant review (`driving_license_confirmed_at`); no license number is collected. Returning a contract with notes does not require the confirmation.
- The category is locked after the first revision.

### Compatibility

- New request fields are optional; older mobile builds that send residential monthly payloads keep working with RESIDENTIAL / MONTH defaults.
- Existing response fields are preserved; new fields are added alongside them.
- Wallet transaction and notification texts are unchanged in this phase.

### Testing

- Backend e2e tests that need a real database use a separate local `darra_test` database passed inline, never `darra_local` and never Railway.

### Administration Portal

- Rental Contracts Management adds a Category filter and a Category column, and shows the unit price with its pricing unit.
- Rental Contract Details shows category, subtype, pricing unit, unit price, billing, security deposit and all category attributes as labeled rows.
- The dashboard has no rental counts area, so no category counts were added.
