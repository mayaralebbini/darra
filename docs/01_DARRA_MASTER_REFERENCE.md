# DARRA Master Reference

## 1. Project Identity

- Project Name: DARRA
- Project Type: Training Full-Stack Application
- Main Modules:
  - Associations
  - Rentals
  - Unified Mock Wallet
  - Administration Portal
- Financial Scope: Simulated data and mock financial activity only.

## 2. Approved Technology Stack

### Mobile Application
- Flutter
- Dart
- Riverpod
- go_router
- Dio
- flutter_secure_storage

### Backend API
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

### Authentication and Security
- JWT Authentication
- USER and ADMIN roles
- Backend-enforced authorization

### Development Tools
- Cursor AI
- Git
- GitHub
- Android Emulator
- Postman
- pgAdmin

## 3. Excluded Technologies

The following technologies are not part of the approved architecture:

- Supabase as the main backend or database
- Firebase
- Direct database access from Flutter
- Direct database access from Next.js

## 4. Project Architecture

Flutter Mobile App
        |
        v
NestJS REST API
        |
        v
Prisma ORM
        |
        v
PostgreSQL Database

Next.js Administration Portal
        |
        v
NestJS REST API

Flutter and Next.js must never connect directly to PostgreSQL.

## 5. Project Scope

### Mobile Application
- 39 approved mobile screens
- Shared account and authentication
- Associations module
- Rentals module
- Unified mock Wallet
- Notifications
- User profile and settings

### Administration Portal
- 7 approved administration screens
- User oversight
- Association oversight
- Mock transaction monitoring

Optional rental administration screens are excluded until formally approved.

## 6. Development Approach

DARRA will be developed from a completely new codebase.

The old associations-platform mobile project will not be continued.

Development will proceed in small verified groups:

1. Select the next screen group.
2. Review and approve the screen designs.
3. Define fields, actions, states, navigation, and validation.
4. Implement Flutter UI using a backend-ready architecture.
5. Run and test on the Android Emulator.
6. Run flutter analyze.
7. Build the related database and backend features.
8. Connect the mobile application to the API.
9. Test success, validation, authorization, and error cases.
10. Update project documentation and create a Git commit.

## 7. Working Rules

- Work one verified step at a time.
- Do not move forward before the current step succeeds.
- Store tools and project files on drive D whenever possible.
- Do not change the approved technology stack without a documented decision.
- Do not add screens or features without approval.
- The backend is authoritative for calculations, permissions, validation, and status transitions.
- Flutter screens must not contain permanent hardcoded business data.
- Every screen must be prepared for loading, error, empty, and success states where applicable.
- Every stable stage must be committed to Git.

## 8. Official Project Location

D:\Development\Projects\darra

## 9. Controlling Documents

- 01_DARRA_MASTER_REFERENCE.md
- 02_DECISION_LOG.md
- 03_PROJECT_STATUS.md
- 04_SCREEN_TRACKER.md
- 05_API_CONTRACTS.md
- 06_CHANGELOG.md

This file is the controlling technical and organizational reference for the DARRA project.
