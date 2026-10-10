# Campus LMS — Antigravity Project Rules

## 1. Project identity
Campus LMS is a college-focused academic learning and campus management application.

Primary stack:
- Mobile: Flutter + Dart
- Backend: Java + Spring Boot
- API: REST/JSON
- Real-time: WebSocket/STOMP where required
- ORM: JPA/Hibernate
- Database: PostgreSQL
- Authentication/authorization: Spring Security + JWT
- Password hashing: BCrypt
- Push notifications: Firebase Cloud Messaging (FCM)
- Design source of truth: Figma
- API testing: Postman
- Version control: Git/GitHub
- Android first; iOS later

## 2. Non-negotiable engineering principles
1. Never expose, hardcode, commit, log, or return secrets, passwords, JWT signing keys, API keys, database credentials, or private tokens.
2. Never bypass backend authorization by relying only on hidden Flutter UI controls.
3. PostgreSQL is the source of truth for academic data.
4. Flutter must never connect directly to PostgreSQL.
5. Students cannot modify attendance or institutional profile data.
6. Admin must not manually edit attendance records. Attendance changes happen through controlled teacher workflows and backend rules.
7. Teachers may edit attendance only within the defined 7-day correction window.
8. Never claim that code works, tests pass, or a feature is complete unless it has actually been verified.
9. Do not silently invent requirements. Mark assumptions and unresolved decisions explicitly.
10. Do not introduce unnecessary libraries or architecture when the existing stack can solve the problem cleanly.
11. Do not build the entire LMS in one generated step. Implement vertical feature slices.
12. Preserve existing working behavior unless the requested change requires otherwise.
13. Never remove security, validation, tests, or error handling just to make a feature work.
14. Prefer soft deactivation/archival of academic accounts over destructive deletion when records must be preserved.

## 3. Development workflow
Use vertical development:

Flutter UI
-> Spring Boot controller/API
-> service/business logic
-> repository
-> PostgreSQL
-> integration
-> tests
-> UI verification

For every feature:
1. Understand the requirement.
2. Inspect the existing code before changing it.
3. Identify affected entities, APIs, permissions, and UI.
4. Implement the smallest complete vertical slice.
5. Run appropriate tests/build checks.
6. Verify persistence and authorization.
7. Test normal, empty, invalid, unauthorized, and boundary cases.
8. Only then mark the feature done.

## 4. Architecture boundaries
Flutter:
- presentation/UI
- navigation
- local state
- secure token storage
- API/WebSocket client
- local cache for explicitly supported offline features

Spring Boot:
- authentication
- authorization
- validation
- business rules
- attendance calculations
- assignment deadline rules
- notification/activity generation
- WebSocket event publishing
- file metadata and access control
- audit-sensitive operations

PostgreSQL:
- users and roles
- academic structure
- courses
- teacher/course relationships
- enrollments
- timetable
- attendance
- assignments/submissions
- study materials
- announcements
- notifications/activity records
- events
- journey records
- other persistent institutional data

## 5. Attendance — critical requirement
Attendance is a core MVP feature.

Required behavior:
- Teacher marks attendance for a scheduled lecture.
- Backend validates that the teacher is authorized for that course/lecture.
- Attendance is persisted in PostgreSQL.
- Attendance percentages are derived from authoritative attendance/session data.
- Connected student clients receive the relevant update in real time.
- Student UI updates without requiring a manual refresh.
- Students can see overall attendance and subject-wise attendance.
- Subject detail must show:
  - total lectures conducted
  - lectures attended
  - lectures absent
  - percentage
  - date of each lecture
  - lecture start/end time
  - present/absent status
- Teacher attendance correction window: up to 7 days after the lecture.
- Attendance warning is required at or below 75%, subject to final institutional-policy wording.
- Never trust attendance values sent by Flutter as authoritative calculations.

## 6. Assignments and study materials
Assignments are a highest-priority workflow.

Students:
- view assignment
- read instructions
- see deadline
- upload PDF/DOC/DOCX/PPT/PPTX
- replace the submission before deadline
- cannot submit after the deadline unless a future policy explicitly allows it

Current recommended submission size: 20 MB per submission. Treat this as a project decision to verify before final implementation.

Study materials:
- PDF/DOC/DOCX/PPT/PPTX and reference links
- organized by course and unit
- students can view/download

Only authorized teachers can create/update content for their assigned courses.

## 7. Academic activity ordering
Campus LMS must provide a WhatsApp-like recency pattern for academic updates without pretending the LMS is a chat application.

When a course receives a new:
- assignment
- study material
- relevant academic update

that course's activity item should move to the top of the student's Updates/Activity list.

The activity item should show:
- course
- activity type
- title/short description
- timestamp
- unread/read state where implemented

Tapping an activity should deep-link to the relevant assignment/material.

This is separate from system notifications:
- Activity = content updates by course.
- Notification = alerts such as deadline warnings, attendance warnings, timetable changes, announcements, etc.

## 8. Real-time behavior
Use server-authoritative real-time events.

Preferred pattern:
- REST API for normal CRUD/actions.
- WebSocket/STOMP for live updates where justified.
- Persist the underlying state before publishing the event.
- Clients must tolerate reconnects and missed events by re-fetching authoritative state.
- Never use WebSocket messages as the only source of truth.

## 9. Role-based access
Three roles:
- STUDENT
- TEACHER
- ADMIN

Authorization must be enforced server-side.

Student:
- can read only their own profile/academic data
- can view only their enrolled courses and permitted content
- can submit/replace their own assignment submission before deadline
- cannot mark/edit attendance
- cannot edit institutional profile fields

Teacher:
- can operate only on courses/classes they are assigned to
- can mark attendance for authorized lectures
- can correct attendance within the allowed window
- can create/update assignments/materials only for assigned courses
- can view submissions for assigned courses

Admin:
- manages institutional users, academic structure, courses, accounts, imports, and approved administrative content
- must not manually edit attendance
- can activate/deactivate accounts
- should preserve academic history when accounts are deactivated

## 10. Security requirements
Minimum security expectations:
- BCrypt password hashing
- Spring Security
- JWT-based authentication
- short-lived access tokens and secure refresh strategy where implemented
- secure token storage in Flutter
- server-side RBAC
- object-level authorization
- DTOs rather than exposing persistence entities directly
- request validation
- parameterized/database-safe queries through JPA/repository APIs
- file type and size validation on the server
- access-controlled file downloads
- rate limiting / abuse protection for authentication endpoints where feasible
- email OTP reset flow
- session/token expiration
- no sensitive information in logs
- no secrets in Git
- HTTPS in deployed environments
- audit-sensitive attendance changes should record who changed what and when

## 11. UI/UX principles
Visual direction:
Modern University + Professional SaaS + Student-Friendly.

Use:
- deep red
- cream
- white
- black
- clean cards
- strong hierarchy
- generous spacing
- minimal friction

Avoid:
- excessive gradients
- neon
- excessive glassmorphism
- clutter
- unnecessary gamification
- social-media-like layouts

The Figma design is the visual source of truth.

## 12. AI-agent behavior
The coding agent must:
- explain important architectural choices before large changes
- inspect existing files before generating replacements
- avoid giant files and giant generated features
- keep modules/components focused
- reuse existing components/services
- update documentation when architecture changes
- create migrations for schema changes
- never silently change the database schema without documenting it
- ask for clarification only when an unresolved requirement blocks safe implementation; otherwise use clearly labeled conservative assumptions

## 13. Definition of Done
A feature is not done merely because code was generated.

Done means:
- requirement implemented
- UI matches approved Figma intent
- backend API works
- authorization works
- database persistence works
- validation/error states work
- relevant tests pass
- refresh/restart behavior is checked
- unauthorized access is checked
- real-time behavior is checked where applicable
- documentation is updated
- assumptions and remaining limitations are recorded
