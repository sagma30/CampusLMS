# Campus LMS — Engineering-Ready PRD
Version: 2.0 Working Draft
Status: Requirements consolidated from user decisions; unresolved items are explicitly marked.

## 1. Product vision
Campus LMS is a modern, student-centric academic and campus management application for MET Institute of Management that puts the most important college information and actions in one place.

The product should feel simpler than the current LMS:
- fewer navigation steps
- fast access to courses
- clear attendance
- clear assignments and materials
- live academic updates
- polished, reliable workflows

## 2. MVP philosophy
Build fewer features extremely well.

Priority order:
1. Authentication + RBAC
2. Student dashboard
3. Today + weekly timetable
4. Real-time attendance + attendance history
5. Courses
6. Study materials
7. Assignments + submissions
8. Teacher workflows
9. Admin user/course management
10. Announcements
11. Notifications/activity feed
12. Search
13. Academic calendar
14. Limited offline support
15. Events
16. My Campus Journey
17. Results/SGPA/CGPA
18. Messaging

## 3. Roles
Student, Teacher, Admin.

One authentication system serves all roles.
No public signup.

## 4. Authentication
Required:
- login
- dual identifier support: Students log in via Student ID, Teachers via Employee ID, Administrators via college email
- single shared login screen with backend account resolution and role routing
- global identifier uniqueness enforced across all supported login identifiers
- logout
- change password
- forgot password
- college-email OTP
- session/token expiration
- backend RBAC
- backend resource-level authorization

Recommended stack:
Spring Security + JWT + BCrypt.

## 5. Student dashboard
Show:
- greeting
- today's timetable
- current/“NOW” lecture where applicable
- attendance summary
- assignment deadlines
- activity updates
- notifications
- important announcements
- relevant events
- semester/course information

Holiday/empty states must be designed.

## 6. Timetable
Today's view and weekly view.

Lecture:
- course
- teacher
- date/day
- start time
- end time
- room

Class coordinator should be able to update timetable subject to final permission definition.

## 7. Attendance
### 7.1 Teacher workflow
1. Teacher opens an authorized course/lecture.
2. Teacher marks students present/absent.
3. Backend validates authorization and lecture context.
4. Backend persists attendance.
5. Backend recalculates/serves authoritative attendance state.
6. Backend publishes a real-time attendance event.
7. Connected student clients update automatically.

### 7.2 Student overview
For each subject:
- attended
- conducted
- absent
- percentage

Overall:
- total attended
- total conducted
- total absent
- percentage

### 7.3 Student detail
Selecting a subject opens minimal attendance history:
- date
- start/end time
- present/absent

### 7.4 Rules
- Teacher initial marking window: within 24 hours of scheduled lecture.
- Teacher correction window: 7 days.
- Attendance corrections record teacher identity and timestamp audit information.
- Admin cannot manually edit attendance.
- Student cannot edit attendance.
- Attendance percentages are derived, not trusted from client input.
- <=75% shows an attendance warning; exact policy wording must be verified.

### 7.5 Real-time requirement
The student must not have to manually refresh after the teacher saves attendance.

Preferred technology:
WebSocket/STOMP over the Spring Boot backend.

Reliability rule:
- Persist first.
- Publish event second.
- On reconnect, client re-fetches authoritative data.
- A lost WebSocket event must not corrupt state.

## 8. Courses
Courses are academic units under programs/degrees.

Academic structure organizes subjects under distinct academic terms (semester within an academic year), ensuring historical enrollments and attendance remain bound to their specific term.

Examples:
- Java Programming
- Java Programming Lab
- UI/UX Designing
- Practical UI/UX

A course can have multiple teachers.
A teacher can teach multiple courses.

Students should see only their relevant/enrolled courses.

## 9. Study materials
Teacher can upload:
- PDF
- DOC/DOCX
- PPT/PPTX
- links

Organized:
Course -> Unit -> Material

Students can view/download.

Exact file-size/storage limit: OPEN.

## 10. Assignments
Teacher:
- create assignment
- define title
- instructions
- deadline
- attach supporting material if required
- view/download submissions

Student:
- view
- upload
- replace submission before deadline
- view current status

Accepted file types:
PDF, DOC, DOCX, PPT, PPTX

Recommended max size:
20 MB/submission.

After deadline:
- submission is locked unless future institutional policy explicitly allows late submissions.

Grading is future scope.

## 11. Activity feed
The student gets an academic Updates/Activity area.

Course activity ordering is recency-based:
- newest course update appears first
- new assignment/material moves that course to the top
- timestamp is shown
- unread state can be shown
- tapping opens the relevant content

This is WhatsApp-like in behavior, not in appearance or function.

## 12. Notifications
Two channels:
- in-app
- push

Triggers include:
- new assignment
- approaching deadline
- new material
- attendance warning
- announcement
- timetable change
- class cancellation
- event
- important academic information

Students can manage notification categories.

## 13. Announcements
Separate content module.

Example:
“Mid-semester examination schedule released.”

Exact creator permissions are OPEN.

## 14. Search
Global search at top.

Searches:
- courses
- materials
- assignments
- events
- announcements
- teachers

Natural search examples:
“Unit 1 Java assignment”
“Unit 1 Java study material”

Ranking/implementation is OPEN.

## 15. Academic calendar
Calendar includes:
- classes
- holidays
- exams
- deadlines
- events
- important dates

Source and exact update permissions are OPEN.

## 16. Events
Late-stage module.

Fields:
- name
- description
- date
- start/end
- location
- organizer
- image/poster

Student registration required.

## 17. My Campus Journey
Read-only student record of verified institutional participation.

Potential entries:
- workshops
- competitions
- events
- scholarships
- certificates
- college activities

Records are created/verified by authorized staff, not freely self-authored by students.

## 18. Offline
Partial offline support only.

Potentially cached/downloaded:
- previously loaded academic information
- downloaded study materials
- other explicitly approved read-only content

Network required for:
- login where session renewal is needed
- attendance marking
- assignment upload
- other server mutations

Exact cache policy and sync rules are OPEN.

## 19. Data model — conceptual
Core entities:
- User
- Role
- StudentProfile
- TeacherProfile
- Program
- Department
- AcademicYear
- Semester
- Course
- CourseTeacher
- Enrollment
- TimetableEntry
- LectureSession
- AttendanceRecord
- Assignment
- AssignmentSubmission
- StudyMaterial
- Unit
- Announcement
- Notification
- ActivityUpdate
- Event
- EventRegistration
- JourneyEntry
- PasswordResetOTP

Important relationships:
- Program -> Semesters
- Semester -> Courses
- Course <-> Teacher through CourseTeacher
- Student <-> Course through Enrollment
- Course -> LectureSession
- LectureSession -> AttendanceRecord
- Course -> Assignment
- Assignment -> AssignmentSubmission
- Course -> Unit -> StudyMaterial
- Course -> ActivityUpdate

## 20. Attendance data model principle
Do not store only a percentage.

Store authoritative lecture/session and student attendance records.

A subject percentage is derived from:
attended sessions / conducted sessions * 100

This supports:
- history
- correction
- real-time updates
- auditability
- overall aggregation

## 21. Authorization matrix — baseline
| Action | Student | Teacher | Admin |
|---|---|---|---|
| View own profile | Yes | Yes | Yes | 
| Edit student profile | No | No | Yes |
| Mark attendance | No | Assigned classes only | No |
| Correct attendance | No | Assigned, <=7 days | No |
| View own attendance | Yes | N/A | As permitted |
| Create assignment | No | Assigned courses | As permitted |
| Submit assignment | Own only | No | No |
| Upload material | No | Assigned courses | As permitted |
| Manage users | No | No | Yes |
| Manage courses | No | No | Yes |
| Bulk import students | No | No | Yes |
| Create announcements | No | TBD | TBD |
| Manage timetable | No | Class coordinator/TBD | TBD |
| Manage events | No | TBD | TBD |

TBD permissions must be resolved before final RBAC implementation.

## 22. Security
Required:
- password hashing
- JWT authentication
- secure token storage
- server-side RBAC
- object-level authorization
- DTO validation
- file validation
- protected file access
- rate limiting where feasible
- OTP expiry/single-use
- HTTPS in deployment
- secure logging
- audit trail for attendance corrections
- no secrets in Git

## 23. Technical architecture
Flutter
-> HTTPS REST API / WebSocket
-> Spring Boot
-> JPA/Hibernate
-> PostgreSQL

Push:
Spring Boot -> FCM -> Flutter

File storage:
Spring Boot -> free object/file storage provider
Exact provider OPEN until current free-tier limits are verified.

## 24. Development method
Vertical feature slices.

Example attendance slice:
- Figma attendance UI
- Flutter screen
- API endpoint
- service logic
- DB schema/migration
- teacher authorization
- student aggregation
- WebSocket event
- Flutter listener
- tests
- verification

## 25. Definition of Done
A feature is complete only when:
- UI implemented
- backend implemented
- persistence works
- authorization works
- validation works
- error/empty/loading states work
- tests/checks pass
- real-time behavior works where required
- restart/refresh behavior works
- documentation is updated

## 26. Known open decisions
- exact program count
- exact admin permissions
- class coordinator permissions
- actual BCA timetable
- assignment late policy
- material storage/file limits
- free file storage provider
- free email OTP provider
- offline policy
- notification categories
- search ranking
- academic calendar source
- event registration rules
- journey verification
- CSV import behavior
- JWT expiry/refresh strategy
- backup/recovery plan
