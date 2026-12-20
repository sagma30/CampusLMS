# CampusLMS — REST & WebSocket API Reference

This document summarizes all endpoints implemented in the Spring Boot backend (`backend/src/main/java/com/campuslms/controller/` and `websocket/`).

- **Base URL (local):** `http://localhost:8080/api`
- **Android Emulator:** `http://10.0.2.2:8080/api`
- **WebSocket / STOMP:** `ws://localhost:8080/ws` (with SockJS fallback at `/ws-sockjs`)
- **Format:** `application/json` (except file uploads using `multipart/form-data` and file downloads returning binary streams with `Content-Disposition: attachment`)

---

## 1. Authentication & Authorization

### Header Format
All protected endpoints require a JWT bearer token:

```http
Authorization: Bearer <jwt_token>
```

### Roles & Enforcement
- `STUDENT` — access restricted to `/api/student/**` and authorized course records via active enrollments.
- `TEACHER` — access restricted to `/api/teacher/**` (and `/api/faculty/**` prefix rule) and assigned course offerings/lectures. Designated department heads can also manage curricula for their department under `/api/curriculum/**`.
- `ADMIN` — access restricted to `/api/admin/**` and `/api/curriculum/**`. Administrators **cannot** directly create or edit student attendance records.

### Standard Error Responses
- `400 Bad Request` — validation failure, invalid parameters, unsupported file format, or file > 20 MB
- `401 Unauthorized` — missing, invalid, or expired JWT / invalid credentials
- `403 Forbidden` — deactivated account or insufficient role/object-level authorization
- `404 Not Found` — requested resource does not exist
- `409 Conflict` — duplicate resource, expired 7-day attendance window, or deletion/removal blocked due to linked historical academic records

---

## 2. Public & Authentication Endpoints

| Method | Path | Auth | Description |
|---|---|---|---|
| `GET` | `/api/health` | Public | Health check returning `{"status": "UP"}` |
| `POST` | `/api/auth/login` | Public | Authenticate via Student ID, Employee ID, or college email (`LoginRequest`) and receive JWT (`LoginResponse`) |
| `GET` | `/api/auth/me` | Authenticated | Return current authenticated user metadata (`CurrentUserResponse`) |

---

## 3. Student Endpoints (`ROLE_STUDENT`)

### Profile & Courses
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/student/profile` | Retrieve read-only student institutional profile |
| `GET` | `/api/student/courses` | List actively enrolled course offerings |
| `GET` | `/api/student/courses/{offeringId}` | Retrieve detail for an enrolled course offering |

### Attendance
| Method | Path | Query Params | Description |
|---|---|---|---|
| `GET` | `/api/student/attendance/overview` | — | Overall and subject-wise attendance summary (server-calculated) |
| `GET` | `/api/student/attendance/courses/{offeringId}/history` | `filter` (default `ALL`) | Chronological lecture session history and status for an enrolled course |

### Assignments & Submissions
| Method | Path | Content-Type / Notes | Description |
|---|---|---|---|
| `GET` | `/api/student/assignments` | — | Overview of all assignments across enrolled courses |
| `GET` | `/api/student/courses/{offeringId}/assignments` | — | Assignments for a specific enrolled course offering |
| `GET` | `/api/student/assignments/{assignmentId}` | — | Detailed assignment instructions, deadline, submission state, score & feedback |
| `POST` | `/api/student/assignments/{assignmentId}/submissions` | `multipart/form-data` (`file`, optional `studentNote`) | Submit initial assignment file before deadline (max 20 MB; PDF/DOC/DOCX/PPT/PPTX) |
| `PUT` | `/api/student/assignments/{assignmentId}/submissions` | `multipart/form-data` (`file`, optional `studentNote`) | Replace existing submission before deadline (archives previous version) |
| `GET` | `/api/student/assignments/{assignmentId}/reference-file` | Binary stream | Download teacher's optional reference document |
| `GET` | `/api/student/assignments/{assignmentId}/submission/file` | Binary stream | Download student's current submission file |
| `GET` | `/api/student/assignments/{assignmentId}/submission/history` | — | List archived previous submission versions |
| `GET` | `/api/student/assignments/{assignmentId}/submission/history/{historyId}/file` | Binary stream | Download an archived submission version file |

---

## 4. Teacher Endpoints (`ROLE_TEACHER`)

### Profile & Attendance
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/teacher/profile` | Retrieve teacher institutional profile |
| `GET` | `/api/teacher/lectures` | List authorized lecture sessions with deadline & extension status |
| `GET` | `/api/teacher/lectures/assigned-courses` | List course offerings assigned to the teacher |
| `POST` | `/api/teacher/lectures` | Create a new `SCHEDULED` lecture session (validates teacher assignment & schedule overlap) |
| `GET` | `/api/teacher/lectures/{lectureSessionId}/roster` | Retrieve active student roster, existing statuses, and effective submission deadline |
| `POST` | `/api/teacher/lectures/{lectureSessionId}/attendance` | Submit or correct complete attendance roster (`PRESENT`/`ABSENT`), audit status changes, transition `SCHEDULED` → `CONDUCTED`, and publish real-time update after commit |

> **Attendance Window Policy:** Standard submissions and corrections are permitted within **7 days** of the scheduled lecture start time (`Asia/Kolkata`). Past 7 days, submission is rejected with `409 Conflict` unless an active administrative deadline extension exists. Enforced in both `TeacherAttendanceService` and the PostgreSQL trigger `trg_enforce_attendance_correction_window`.

### Assignments & Submission Grading
| Method | Path | Content-Type / Notes | Description |
|---|---|---|---|
| `GET` | `/api/teacher/courses` | — | List assigned course offerings |
| `GET` | `/api/teacher/courses/{offeringId}/assignments` | — | List assignments for an assigned course offering |
| `POST` | `/api/teacher/courses/{offeringId}/assignments` | `application/json` | Create assignment without reference file |
| `POST` | `/api/teacher/courses/{offeringId}/assignments` | `multipart/form-data` (`request`, optional `referenceFile`) | Create assignment with optional reference file (max 20 MB) |
| `GET` | `/api/teacher/assignments/{assignmentId}` | — | Retrieve assignment details |
| `PUT` | `/api/teacher/assignments/{assignmentId}` | `application/json` | Update assignment metadata/instructions/deadline |
| `GET` | `/api/teacher/assignments/{assignmentId}/submissions` | — | List student submission roster |
| `GET` | `/api/teacher/assignments/{assignmentId}/status-breakdown` | — | Retrieve submission status counts breakdown |
| `GET` | `/api/teacher/assignments/{assignmentId}/submissions/{studentProfileId}` | — | Inspect a student's submission detail & history |
| `PUT` | `/api/teacher/assignments/{assignmentId}/submissions/{studentProfileId}/review` | `application/json` | Record evaluation score and written feedback (`204 No Content`) |
| `GET` | `/api/teacher/assignments/{assignmentId}/reference-file` | Binary stream | Download assignment reference file |
| `GET` | `/api/teacher/assignments/submissions/{submissionId}/file` | Binary stream | Download student submitted file |

---

## 5. Administrator Endpoints (`ROLE_ADMIN`)

### Overview & Directories
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/admin/overview` | Institutional summary counts (students, faculty, courses, offerings, active year) |
| `GET` | `/api/admin/departments` | List all departments |
| `GET` | `/api/admin/students` | List all student accounts and profiles |
| `POST` | `/api/admin/students` | Provision new student account (`BCrypt`) and profile |
| `PATCH` | `/api/admin/students/{id}/status` | Activate or deactivate student account |
| `DELETE` | `/api/admin/students/{id}` | Permanently delete eligible student account (blocked with `409 Conflict` if academic records exist) |
| `GET` | `/api/admin/teachers` | List all faculty accounts and profiles |
| `GET` | `/api/admin/teachers/{id}` | Retrieve single faculty profile |
| `POST` | `/api/admin/teachers` | Provision new faculty account (`BCrypt`) and profile |
| `PUT` | `/api/admin/teachers/{id}` | Update faculty profile metadata |
| `PATCH` | `/api/admin/teachers/{id}/status` | Activate or deactivate faculty account |

### Academic Structure (`/api/admin/academic-structure`)
| Method | Path | Description |
|---|---|---|
| `GET` | `/departments` | List departments |
| `PUT` | `/departments/{id}/head` | Assign department head teacher |
| `GET` / `POST` | `/programs` | List / create degree programs |
| `PUT` / `DELETE` | `/programs/{id}` | Update / delete unreferenced program |
| `GET` / `POST` | `/academic-years` | List / create academic years |
| `PUT` | `/academic-years/{id}/current` | Mark academic year as current |
| `GET` / `POST` | `/terms` | List / create academic terms |
| `PUT` / `PATCH` | `/terms/{id}/status` | Activate or archive academic term |
| `GET` / `POST` | `/courses` | List / create master courses |
| `PUT` / `DELETE` | `/courses/{id}` | Update / delete unreferenced course |
| `GET` / `POST` | `/offerings` | List / create course offerings (optional filters) |
| `DELETE` | `/offerings/{id}` | Delete unreferenced course offering |
| `GET` / `POST` | `/offerings/{offeringId}/teachers` | List / assign teachers to offering |
| `DELETE` | `/offerings/{offeringId}/teachers/{teacherProfileId}` | Remove teacher (blocked with `409` if sessions/attendance exist) |
| `PUT` | `/offerings/{offeringId}/teachers/{teacherProfileId}/replace` | Replace assigned teacher (integrity-checked) |
| `PATCH` | `/offerings/{offeringId}/teachers/{teacherProfileId}/primary` | Toggle primary teacher flag |
| `GET` | `/teachers/{teacherProfileId}/offerings` | List offerings assigned to a teacher |
| `GET` / `POST` | `/offerings/{offeringId}/enrollments` | List / enroll student in offering |
| `DELETE` | `/offerings/{offeringId}/enrollments/{studentProfileId}` | Remove enrollment (blocked with `409` if academic records exist) |
| `GET` | `/students/{studentProfileId}/enrollments` | List enrollments for a student |
| `GET` / `POST` | `/enrollments` | List / create enrollment |
| `DELETE` | `/enrollments/{id}` | Remove enrollment by ID (integrity-checked) |

### Attendance Deadline Extensions (`/api/admin/attendance/deadline-extensions`)
| Method | Path | Description |
|---|---|---|
| `GET` | `/sessions` | List lecture sessions with standard 7-day deadlines, overdue flags, and extension history |
| `GET` | `/sessions/{sessionId}` | Retrieve deadline and extension status for a single lecture session |
| `POST` | `/sessions/{sessionId}` | Grant an exceptional deadline extension (requires future deadline strictly after existing deadline and reason ≥ 10 chars) |

> Administrators never modify attendance entries directly. Extensions solely unlock the assigned teacher's entry/correction window.

---

## 6. Curriculum Management Endpoints (`ADMIN` or Department Head `TEACHER`)

Base path: `/api/curriculum` (enforced via `CurriculumSecurityService`).

| Method | Path | Description |
|---|---|---|
| `GET` | `/` | List curricula (optional query params: `courseId`, `departmentId`, `status`) |
| `GET` | `/{id}` | Retrieve full curriculum with units and topics |
| `POST` | `/` | Create draft curriculum |
| `PUT` | `/{id}` | Update draft curriculum |
| `DELETE` | `/{id}` | Delete draft curriculum |
| `POST` | `/{id}/publish` | Publish curriculum (enforces immutability via DB triggers) |
| `POST` | `/{id}/revisions` | Create new editable draft revision from a published curriculum |
| `POST` | `/{id}/units` | Add unit to draft curriculum |
| `PUT` / `DELETE` | `/{id}/units/{unitId}` | Update / delete unit in draft curriculum |
| `POST` | `/{id}/units/{unitId}/topics` | Add topic to unit |
| `PUT` / `DELETE` | `/{id}/units/{unitId}/topics/{topicId}` | Update / delete topic |
| `PUT` | `/offerings/{offeringId}/bind` | Bind a curriculum version to a course offering |

---

## 7. Real-Time WebSocket / STOMP Specification

- **Endpoints:** `/ws` (raw WebSocket) and `/ws-sockjs` (SockJS fallback)
- **Authentication:** Supply `Authorization: Bearer <jwt_token>` in the STOMP `CONNECT` header. Missing, invalid, or expired tokens are rejected.
- **Allowed Client Operations:** `CONNECT` and authorized `SUBSCRIBE` only. Client `SEND` frames are rejected.
- **Authorized Topics:**
  - `/topic/courses/{courseOfferingId}/attendance` (alias: `/topic/attendance/courses/{courseOfferingId}`) — permitted for actively enrolled students, assigned teachers, and admins.
  - `/topic/students/{studentProfileId}/attendance` (alias: `/topic/attendance/students/{studentProfileId}`) — permitted for the owning student and admins.
- **Publishing Guarantee:** `AttendanceWebSocketPublisher` emits `AttendanceUpdatedEvent` via `@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)`, ensuring clients only receive updates after PostgreSQL commits.
- **Current Scaling Note:** Uses Spring's simple in-memory STOMP broker (suitable for a single-instance deployment).
- **Client Recovery:** Clients must re-fetch authoritative state from `GET /api/student/attendance/overview` on reconnect and app resume.

---

## 8. File Upload Validation Rules

Applied uniformly by `FileContentValidator` across both Local and Supabase storage providers:
- **Allowed extensions:** `.pdf`, `.doc`, `.docx`, `.ppt`, `.pptx`
- **Maximum size:** 20 MB (`20,971,520` bytes) per file (`25MB` max multipart request)
- **Content verification:** File magic bytes are inspected (`%PDF`, `PK\x03\x04`, or OLE compound document signature) to reject disguised files.
