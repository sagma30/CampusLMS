# CampusLMS

**A role-based Academic Learning & Campus Management System for MET Institute of Management.**

Built with **Flutter (Dart)**, **Spring Boot 3.3.5 (Java 21)**, **PostgreSQL**, **Flyway**, **Spring Security + JWT**, and **WebSocket/STOMP** to unify attendance governance, assignment submissions, academic structure management, and real-time updates in one clean mobile-first platform.

![Java 21](https://img.shields.io/badge/Java-21-007396?logo=openjdk&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.3.5-6DB33F?logo=springboot&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-Dart%203.13+-02569B?logo=flutter&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Flyway%20V1--V7-4169E1?logo=postgresql&logoColor=white)
![Security](https://img.shields.io/badge/Auth-Spring%20Security%20%2B%20JWT-A61B25)
![Docker](https://img.shields.io/badge/Docker-Multi--stage%20Build-2496ED?logo=docker&logoColor=white)

---

## Table of Contents

- [Overview & Problem Statement](#overview--problem-statement)
- [Project Objectives](#project-objectives)
- [Key Features](#key-features)
- [Role-Based Functionality](#role-based-functionality)
- [UI/UX Design Overview](#uiux-design-overview)
- [Screenshots](#screenshots)
- [Technology Stack](#technology-stack)
- [System Architecture](#system-architecture)
- [Database Architecture](#database-architecture)
- [Project Directory Structure](#project-directory-structure)
- [API Overview](#api-overview)
- [Deployment Information](#deployment-information)
- [Installation Instructions](#installation-instructions)
- [Environment Variables Setup](#environment-variables-setup)
- [Testing Instructions](#testing-instructions)
- [Future Enhancements](#future-enhancements)
- [Contributors](#contributors)
- [License](#license)

---

## Overview & Problem Statement

Managing day-to-day academic workflows in colleges often relies on scattered spreadsheets, static portals, and manual follow-ups. Students struggle to check accurate attendance percentages or verify assignment submission status, teachers lack guardrails for deadline-bound attendance updates and organized grading, and administrators need strict governance over institutional structure without risking accidental edits to historical academic records.

**CampusLMS** addresses these challenges with a server-authoritative architecture where PostgreSQL acts as the single source of truth, every academic rule is enforced server-side (and reinforced via database triggers), and connected student clients receive attendance updates in real time.

---

## Project Objectives

1. **Unify core academic workflows** (authentication, attendance, assignments, courses, academic structure, and curriculum governance) behind a single mobile-first experience.
2. **Enforce strict institutional governance and RBAC** across `STUDENT`, `TEACHER`, and `ADMIN` roles using stateless JWT authentication and object-level authorization.
3. **Guarantee attendance integrity** with a 7-day marking/correction window, mandatory audit logging, PostgreSQL trigger enforcement, and controlled administrative deadline extensions—never allowing admins to directly alter student attendance.
4. **Deliver reliable assignment management** with pre-deadline replacement, immutable submission version history, file content validation (up to 20 MB), and teacher grading/feedback.
5. **Provide real-time updates safely** by persisting state in PostgreSQL before broadcasting WebSocket/STOMP events, with automatic reconnect and REST re-fetch recovery.

---

## Key Features

- **Unified Multi-Identifier Login:** One shared login screen supporting Student IDs, Employee IDs, and college email addresses, backed by `BCrypt` password hashing and stateless JWT tokens.
- **Real-Time Attendance Engine:** Authoritative server-calculated overall and subject-wise percentages, 75% cutoff awareness, `SCHEDULED` → `CONDUCTED` lecture lifecycle, 7-day correction window, audit trail (`attendance_audit_logs`), and STOMP push updates after transaction commit.
- **Administrative Attendance Deadline Extensions:** Administrators inspect overdue sessions and grant exceptional deadline extensions with a mandatory reason (≥ 10 characters) and full history—while remaining barred from editing attendance records directly.
- **Assignment Lifecycle & File Integrity:** Create assignments (with optional reference files), submit/replace files before deadlines with version archival, download authorized files, and evaluate/grade submissions. Uniform validation enforces `.pdf`, `.doc`, `.docx`, `.ppt`, `.pptx`, ≤ 20 MB size, and magic-byte content signature checks.
- **Pluggable Private File Storage:** Supports local filesystem storage for development/testing and private **Supabase Storage** buckets via REST API for production deployment.
- **Institutional Governance & Curriculum Management:** Manage departments, department heads, programs, academic years, terms, courses, offerings, teacher assignments, student enrollments, and versioned immutable curricula (`DRAFT` → `PUBLISHED` → revisions).

---

## Role-Based Functionality

### Implemented End-to-End (Frontend + Backend + PostgreSQL)

| Role | Implemented Capabilities |
|---|---|
| **Student** | Login via Student ID or email; read-only profile on dashboard; enrolled courses & course overview; overall & subject-wise attendance with chronological lecture history; real-time WebSocket attendance refresh; assignment listing, detail view, reference file download, initial submission & pre-deadline replacement (PDF/DOC/DOCX/PPT/PPTX, ≤ 20 MB), submission version history, and score/feedback review. |
| **Teacher** | Login via Employee ID or email; profile tab; dashboard of assigned courses and lectures; create `SCHEDULED` lecture sessions with overlap checks; retrieve full active roster and submit/correct complete attendance within the 7-day window (or active admin extension) with audit logging; create/update assignments (JSON or multipart with optional reference file); inspect submission rosters, status breakdowns, download student files, and save scores/feedback. |
| **Administrator** | Login via college email; 4-tab `AdminNavigationShell` (Home, Users, Academics, Profile); institutional overview metrics; searchable Student & Faculty directories; user provisioning (`BCrypt`), activation/deactivation, and safe student deletion (blocked when historical records exist); academic structure CRUD (departments, department heads, programs, years, terms, courses, offerings); faculty-to-offering assignments/replacements & student enrollments (conflict-protected); attendance deadline extension review, audit history, and granting with mandatory justification. |
| **Dept. Head / Admin** | Curriculum management API (`/api/curriculum/**`) for draft curricula, units, topics, publishing with database-enforced immutability triggers, revisions, and binding curricula to course offerings. |

### UI Previews / Partially Wired / Database-Only (Roadmap)

- **Student Timetable & Study Materials screens:** UI screens and repository contracts are built in Flutter, currently backed by mock repositories (no backend REST controllers yet).
- **Forgot Password / OTP Reset flow:** Full Flutter screen sequence (`ForgotPasswordScreen` → `OtpVerificationScreen` → `ResetPasswordScreen` → `PasswordResetSuccessScreen`) and `password_reset_otps` database table exist; backend OTP dispatch/verification endpoints are not yet wired.
- **Navigation Tab Placeholders:** Student bottom navigation tabs for *Timetable & Events* and *Profile & ID* (with Sign Out), and Teacher tabs for *Teachings* and *Schedule*, are currently marked as upcoming sprint placeholders.
- **Announcements & Campus Events:** Relational tables (`announcements`, `campus_events`) exist in Flyway `V1`; REST APIs and UI feeds are planned for future iterations.

---

## UI/UX Design Overview

CampusLMS follows a **Modern University + Clean SaaS** visual language tailored to **MET Institute of Management**:

- **Color Palette:** Institutional maroon/deep red accents (`#8B0000` / `#A61B25`), soft light canvas backgrounds, crisp white cards, and dark navy/slate typography for high contrast and readability.
- **Navigation:** Persistent bottom-navigation shells (`IndexedStack`) across Student, Teacher, and Administrator portals to preserve scroll position and tab state while minimizing taps.
- **Clarity & Hierarchy:** Card-based layouts, status pill badges (e.g., attendance standing, submission state, deadline extensions), inline validation, pull-to-refresh, and clear empty/loading/error states.
- **Design Source of Truth:** All core screens were built against the project's visual UI reference specifications stored in [`docs/ui-references/`](docs/ui-references/).

---

## Screenshots

Selected visual UI reference specifications from `docs/ui-references/` that guided the implemented Flutter screens:

| Login | Student Dashboard | Attendance Overview |
| :---: | :---: | :---: |
| ![Login Screen](docs/ui-references/login-screen.png) | ![Student Dashboard](docs/ui-references/student-dashboard.png) | ![Attendance Overview](docs/ui-references/attendance-overview.png) |

| Subject Attendance Detail | Assignment Detail | Assignment Submission |
| :---: | :---: | :---: |
| ![Subject Attendance Detail](docs/ui-references/subject-attendance-detail.png) | ![Assignment Detail](docs/ui-references/assignment-detail.png) | ![Assignment Submit](docs/ui-references/assignment-submit.png) |

| Teacher Dashboard | Create Assignment | Student Submissions |
| :---: | :---: | :---: |
| ![Teacher Dashboard](docs/ui-references/teacher_dashboard_reference.png) | ![Create Assignment](docs/ui-references/Create%20Assignment.png) | ![Student Submissions](docs/ui-references/Student%20Submissions.png) |

*(Additional references for password reset, attendance history/corrections, and submission details are available in [`docs/ui-references/`](docs/ui-references/).)*

---

## Technology Stack

| Layer | Technologies |
|---|---|
| **Mobile / Frontend** | Flutter, Dart (`sdk: ^3.13.5`), Material Design, `http`, `http_parser`, `file_picker`, `stomp_dart_client` |
| **Backend** | Java 21, Spring Boot `3.3.5`, Spring Web, Spring Data JPA (Hibernate), Spring Security, Jakarta Bean Validation, Spring WebSocket/STOMP, Maven |
| **Authentication & Security** | Stateless JWT (`io.jsonwebtoken:jjwt` `0.12.6`), `BCrypt` password hashing, RBAC (`@PreAuthorize`), object-level ownership checks, magic-byte file validation |
| **Database & Migrations** | PostgreSQL, Flyway (`flyway-core`, `flyway-database-postgresql`), Hibernate `ddl-auto: validate` |
| **File Storage** | Pluggable `FileStorageService`: Local filesystem (dev/test) and private Supabase Storage REST API (production) |
| **Deployment & Testing** | Multi-stage Docker (Eclipse Temurin OpenJDK 21 JDK → JRE, non-root user), Render-ready `$PORT` binding, JUnit 5 / Spring Boot Test / MockMvc, `flutter_test` / `flutter_lints` |

---

## System Architecture

```mermaid
flowchart LR
    subgraph Client["Flutter Client (Android-first / Web / Desktop)"]
        UI["Student, Teacher & Admin Shells"]
        API["ApiClient (HTTP / Multipart / Binary)"]
        WS["WebSocketService (STOMP)"]
        UI --> API
        UI --> WS
    end

    subgraph Backend["Spring Boot 3.3.5 Backend (Java 21)"]
        SEC["Spring Security + JWT Filter"]
        CTRL["16 REST Controllers"]
        SVC["14 Business Services"]
        REPO["25 JPA Repositories"]
        STOMP["STOMP Broker + Auth Interceptor"]
        STORE["FileStorageService + FileContentValidator"]
        SEC --> CTRL --> SVC --> REPO
        SVC -->|AFTER_COMMIT event| STOMP
        SVC --> STORE
    end

    subgraph Data["Data & Storage"]
        PG[("PostgreSQL (Flyway V1–V7, Triggers)")]
        FS["Local Filesystem (dev/test)"]
        SB["Supabase Private Storage (prod)"]
    end

    API -->|REST/JSON + Bearer JWT| SEC
    WS -->|WS/WSS + STOMP CONNECT JWT| STOMP
    REPO --> PG
    STORE --> FS
    STORE --> SB
```

### Architecture Highlights
- **Authoritative Server State:** Flutter never connects directly to PostgreSQL; all calculations, deadlines, and permission checks live in Spring Boot and PostgreSQL.
- **Transactional Real-Time Publishing:** `AttendanceWebSocketPublisher` fires `AttendanceUpdatedEvent` strictly inside `@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)`, so clients never observe uncommitted attendance changes.
- **Fail-Closed Startup Safeguards:** Backend refuses to boot if `JWT_SECRET` is missing or `< 32` bytes, if `supabase` storage is selected without credentials, or if JPA entities drift from Flyway migrations (`ddl-auto: validate`).

---

## Database Architecture

PostgreSQL stores **28 relational tables** managed exclusively through **7 versioned Flyway migrations** (`backend/src/main/resources/db/migration/`):

| Migration | Key Additions |
|---|---|
| `V1__baseline_schema.sql` | 24 core tables (users, roles, `login_identifiers`, `password_reset_otps`, academic structure, profiles, courses, offerings, enrollments, timetable, `lecture_sessions`, `attendance_records`, `attendance_audit_logs`, assignments, submissions & history, announcements, events) + 4 trigger functions |
| `V2__curriculum_management.sql` | `course_curricula`, `curriculum_units`, `curriculum_topics` + 3 published-curriculum immutability triggers |
| `V3__department_head.sql` | Adds `head_teacher_id` and index on `departments` |
| `V4__assignment_extensions.sql` | Extends assignment & submission columns and adds lookup indexes |
| `V5__assignment_submission_history_grading.sql` | Adds review/grading metadata columns and index on `assignment_submission_history` |
| `V6__lecture_session_scheduled_lifecycle.sql` | Introduces `SCHEDULED` default status and nullable `conducted_at` for lecture sessions |
| `V7__attendance_deadline_extensions.sql` | Adds `attendance_deadline_extensions` table and updates `fn_enforce_attendance_correction_window()` trigger to enforce 7-day deadlines + active extensions across both `INSERT` and `UPDATE` |

### UML Class Diagrams

Rendered UML diagrams and PlantUML sources are available in [`docs/uml/`](docs/uml/):

- **User & Academic Management:** [`CampusLMS_Class_Diagram_A_User_Academic.puml`](docs/uml/CampusLMS_Class_Diagram_A_User_Academic.puml)
- **Attendance Management:** [`CampusLMS_Class_Diagram_B_Attendance.puml`](docs/uml/CampusLMS_Class_Diagram_B_Attendance.puml)
- **Assignment & Submission Management:** [`CampusLMS_Class_Diagram_C_Assignment.puml`](docs/uml/CampusLMS_Class_Diagram_C_Assignment.puml)

![Attendance Module Class Diagram](docs/uml/CampusLMS_Class_Diagram_B_Attendance.png)

*(See also the [User & Academic diagram](docs/uml/CampusLMS_Class_Diagram_A_User_Academic.png) and [Assignment diagram](docs/uml/CampusLMS_Class_Diagram_C_Assignment.png).)*

---

## Project Directory Structure

```text
CampusLMS/
├── backend/
│   ├── Dockerfile                              # Multi-stage Java 21 production container
│   ├── .dockerignore
│   ├── pom.xml                                 # Maven dependencies & Spring Boot 3.3.5 parent
│   ├── mvnw / mvnw.cmd                         # Maven Wrapper
│   ├── scripts/
│   │   └── manage-test-db.ps1                  # Windows helper for isolated campuslms_test DB
│   └── src/
│       ├── main/java/com/campuslms/
│       │   ├── common/controller/              # Health check controller
│       │   ├── controller/                     # 15 role-scoped REST controllers
│       │   ├── dev/DevDemoDataSeeder.java      # Opt-in local dev-only seeder
│       │   ├── dto/                            # Request/response DTOs
│       │   ├── entity/                         # 28 JPA entities
│       │   ├── repository/                     # 25 Spring Data JPA repositories
│       │   ├── security/                       # SecurityConfig, JwtService, filter, RBAC services
│       │   ├── service/                        # 14 business logic services
│       │   ├── storage/                        # Local & Supabase storage + FileContentValidator
│       │   └── websocket/                      # STOMP config, auth interceptor & publisher
│       ├── main/resources/
│       │   ├── application.yml                 # Environment-driven Spring configuration
│       │   └── db/
│       │       ├── migration/                  # Flyway V1–V7 SQL migrations
│       │       └── dev/demo_seed.sql           # Local development-only SQL seed (not run by Flyway)
│       └── test/                               # 30 Java unit, slice, trigger & integration tests
├── frontend/
│   ├── pubspec.yaml / pubspec.lock             # Flutter dependencies
│   ├── analysis_options.yaml                   # Dart lint rules
│   ├── README.md                               # Frontend-specific guide
│   ├── assets/images/                          # Institutional logo asset
│   ├── android/                                # Android project files
│   ├── lib/
│   │   ├── main.dart                           # App entrypoint & role routing
│   │   └── src/
│   │       ├── core/                           # ApiConfig, ApiClient, WebSocketService, TokenStorage, theme
│   │       ├── features/                       # Admin, assignments, attendance, auth, courses, dashboard, materials, navigation, profile, timetable
│   │       └── shared/widgets/                 # Reusable UI components
│   └── test/                                   # 53 Flutter unit, widget & integration test files
├── docs/
│   ├── API.md                                  # Complete REST & WebSocket API reference
│   ├── DEPLOYMENT.md                           # Docker, Render, DB & storage deployment guide
│   ├── PRD_ENGINEERING_READY.md                # Product requirements specification
│   ├── DECISION_LEDGER.md                      # Confirmed engineering & policy decisions
│   ├── PROJECT_PROGRESS.md                     # Historical development log
│   ├── ui-references/                          # Visual UI reference specifications
│   └── uml/                                    # PlantUML sources & rendered class diagrams
├── .env.example                                # Environment variables template (placeholders only)
└── .gitignore                                  # Excludes secrets, uploads, dumps, build & temp files
```

---

## API Overview

See the full endpoint specification in [`docs/API.md`](docs/API.md). Key route groups:

| Prefix | Access | Purpose |
|---|---|---|
| `/api/health` | Public | Liveness health check (`{"status":"UP"}`) |
| `/api/auth` | Public / Auth | Multi-identifier login (`POST /login`) & current user (`GET /me`) |
| `/api/student/**` | `STUDENT` | Read-only profile, courses, attendance overview/history, assignment submissions & downloads |
| `/api/teacher/**` | `TEACHER` | Profile, assigned courses, lecture creation, attendance marking/correction, assignment creation & grading |
| `/api/admin/**` | `ADMIN` | Overview metrics, student/faculty provisioning, academic structure CRUD, enrollments, teacher assignments, attendance deadline extensions |
| `/api/curriculum/**` | `ADMIN` / Dept. Head | Versioned curriculum authoring, publishing, revisions & offering binding |
| `/ws`, `/ws-sockjs` | JWT on STOMP `CONNECT` | Real-time attendance topic subscriptions (`/topic/courses/{offeringId}/attendance`) |

---

## Deployment Information

See the full guide in [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md).

- **Backend Container:** [`backend/Dockerfile`](backend/Dockerfile) uses a multi-stage build (`eclipse-temurin:21-jdk-jammy` → `eclipse-temurin:21-jre-jammy`), runs as non-root user `campuslms`, applies container-aware JVM memory limits, and listens on `${PORT:8080}` (ready for Render Web Services or any container host).
- **Persistent Storage:** Set `FILE_STORAGE_PROVIDER=supabase` with a private bucket so uploaded files survive container restarts.
- **Flutter Production Builds:** Inject target backend URLs at build time using `--dart-define=API_BASE_URL=...` and `--dart-define=API_WS_URL=...`.

---

## Installation Instructions

### Prerequisites
- **Java 21** (JDK)
- **PostgreSQL 16+** (running locally)
- **Flutter SDK** compatible with Dart `^3.13.5`
- **Android Studio / Emulator** or **Chrome** (optional: Docker)

### 1. Create Local PostgreSQL Databases

Create separate databases for development and automated tests:

```sql
CREATE DATABASE campuslms_dev;
CREATE DATABASE campuslms_test;
```

### 2. Configure & Start Backend

Copy `.env.example` to understand the required variables, then set them in your shell (never commit real secrets):

```bash
cd backend

# Linux / macOS
export SPRING_DATASOURCE_URL="jdbc:postgresql://localhost:5432/campuslms_dev"
export SPRING_DATASOURCE_USERNAME="postgres"
export SPRING_DATASOURCE_PASSWORD="<your-local-password>"
export JWT_SECRET="$(openssl rand -base64 48)"
./mvnw spring-boot:run
```

```powershell
# Windows PowerShell
$env:SPRING_DATASOURCE_URL="jdbc:postgresql://localhost:5432/campuslms_dev"
$env:SPRING_DATASOURCE_USERNAME="postgres"
$env:SPRING_DATASOURCE_PASSWORD="<your-local-password>"
$env:JWT_SECRET="<random-secret-at-least-32-bytes>"
.\mvnw.cmd spring-boot:run
```

Flyway automatically applies migrations `V1`–`V7` on startup. Verify at `http://localhost:8080/api/health`.

> **Optional Local Demo Data (Development Only):**  
> Never enable demo seeding in staging or production. For local manual testing only, you can pass `-Dapp.seed-demo.enabled=true` with a custom `-Dapp.seed-demo.password=<local-password>` (see `DevDemoDataSeeder.java`), or inspect `backend/src/main/resources/db/dev/demo_seed.sql` (intentionally kept outside Flyway's `db/migration/` directory).

### 3. Run Flutter Frontend

```bash
cd frontend
flutter pub get

# Android Emulator (defaults to http://10.0.2.2:8080/api and ws://10.0.2.2:8080/ws)
flutter run

# Web / Chrome (defaults to http://localhost:8080/api and ws://localhost:8080/ws)
flutter run -d chrome
```

---

## Environment Variables Setup

All required and optional environment variables are documented with placeholder values in [`.env.example`](.env.example).

Core backend variables:
- `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME`, `SPRING_DATASOURCE_PASSWORD`
- `JWT_SECRET` (required, ≥ 32 bytes) and `JWT_EXPIRATION_SECONDS`
- `FILE_STORAGE_PROVIDER` (`local` or `supabase`), `STORAGE_BASE_PATH`
- `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_STORAGE_BUCKET` (required when `FILE_STORAGE_PROVIDER=supabase`)
- `SPRING_FLYWAY_ENABLED` (default `true`) and `PORT` (default `8080`)

Local demo-only flags (must stay disabled in production):
- `APP_SEED_DEMO_ENABLED` (default unset/`false`), `APP_SEED_DEMO_PASSWORD`

Flutter client build-time overrides (`--dart-define`):
- `API_BASE_URL` and `API_WS_URL` (public URLs only; never pass backend secrets to Flutter)

---

## Testing Instructions

### Backend Tests

Backend tests include both **real PostgreSQL verification suites** (asserting `campuslms_test` so `campuslms_dev` is never touched) and **mocked slice/integration suites** (using `SharedTestMockConfig`, scoped to `@Profile("!test")`).

```bash
cd backend

# 1. PostgreSQL-backed migration, schema & trigger tests (targets campuslms_test)
./mvnw test -Dspring.profiles.active=test \
  -Dtest="FlywayMigrationVerificationTest,HibernateSchemaValidationTest,AttendanceDatabaseTriggerTest"

# 2. Mocked controller, service & WebSocket tests
./mvnw test \
  -Dtest="AttendanceControllerIntegrationTest,AttendanceDeadlineExtensionControllerTest,WebSocketAttendanceIntegrationTest"
```

*(On Windows PowerShell, quote `-D` arguments: `"-Dspring.profiles.active=test"` and `"-Dtest=..."`.)*

### Frontend Tests & Static Analysis

```bash
cd frontend
flutter analyze
flutter test
```

### Latest Verified Results
- **Backend targeted suites:** 58/58 passing (`FlywayMigrationVerificationTest` 6/6, `HibernateSchemaValidationTest` 1/1, `AttendanceDatabaseTriggerTest` 3/3, `AttendanceControllerIntegrationTest` 25/25, `AttendanceDeadlineExtensionControllerTest` 9/9, `WebSocketAttendanceIntegrationTest` 14/14).
- **Frontend static analysis:** `flutter analyze` — 0 issues found.
- **Frontend full test suite:** `flutter test` — 636/636 passing.

---

## Future Enhancements

- Persistent encrypted session token storage (`flutter_secure_storage`) replacing `InMemoryTokenStorage`.
- Refresh-token rotation and authentication endpoint rate limiting.
- Backend APIs for Forgot Password / email OTP verification and password change.
- Live backend endpoints for Student Timetable, Study Materials (unit-wise downloads), Announcements, and Campus Events.
- Firebase Cloud Messaging (FCM) push notifications and a WhatsApp-style course activity recency feed.
- OpenAPI / Swagger API explorer, GitHub Actions CI pipeline, and JaCoCo/Flutter coverage reporting.
- External STOMP broker for multi-instance horizontal scaling and Android release signing configuration.

---

## Contributors

- **sagma30** — Project Author & Developer (MET Institute of Management) — [@sagma30](https://github.com/sagma30)

---

## License

This project is licensed under the **MIT License** — see the [`LICENSE`](LICENSE) file for full details.

Copyright (c) 2026 sagma30
