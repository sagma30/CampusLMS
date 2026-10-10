# Campus LMS — Project Memory / Context

This file is project context, not a substitute for current requirements. If it conflicts with an explicit current user request, the current request wins.

## Product
Campus LMS is a student-centric academic and campus management app for the user's institute. It aims to be easier and less frustrating than the existing LMS/Moodle-style experience.

Core promise:
- easy navigation
- easy course discovery
- easy attendance access
- fewer pages/search steps
- polished, reliable core workflows

Primary project constraint:
- ₹0 project infrastructure/cost
- prefer free/open-source tools and free tiers
- polished MVP over feature quantity

## Current institutional scope
Programs mentioned by the user:
- MBA
- MCA
- BCA
- BBA
- BMS

MVP data focus:
- BCA

BCA:
- Semester 1 through Semester 6
- Odd semesters: 1, 3, 5
- Even semesters: 2, 4, 6

The exact official institute name still needs verification because both MET and MBT have appeared in prior discussions.

## Roles
- Student
- Teacher
- Admin

One shared login system:
login -> authenticate -> determine role -> role dashboard

No public signup.

## Student profile
Read-only:
- student ID
- full name
- profile photo
- college email
- department
- academic year
- division (currently not used; can remain nullable/future-ready)
- semester
- program/degree

No mobile number.

Student may change/reset password.

## Teacher profile
- name
- photo
- teacher/employee ID
- college email
- department
- assigned subjects/courses
- contact information where appropriate

A teacher can teach multiple courses.
A course can have multiple teachers.

## Academic structure
BCA is the degree/program.
Java Programming, Java Programming Lab, UI/UX Designing, etc. are academic courses/subjects under the program.

Theory and practical courses may be separate records.

## Timetable
Student:
- today's lectures
- weekly timetable

Lecture data:
- course
- teacher
- date/day
- start time
- end time
- room

Building/division are not currently required.

Class coordinator should be able to update timetable; exact scope needs final confirmation.

## Attendance — critical
Attendance is one of the highest-priority workflows.

Teacher:
- marks attendance
- may correct attendance for up to 7 days

Admin:
- must NOT manually edit attendance

Student:
- sees overall attendance
- sees subject-wise attendance
- sees attendance history

Subject detail:
- total lectures conducted
- lectures attended
- lectures absent
- percentage
- date of lecture
- start/end time
- present/absent

Overall:
- total lectures conducted
- total attended
- total absent
- percentage

Calculation:
attended lectures / total conducted lectures * 100

Warning:
- at or below 75% should show a prominent attendance warning
- exact institutional wording/policy should be verified

Real-time:
Teacher marks attendance
-> backend persists
-> connected student client receives update
-> student UI updates without manual refresh

Recommended implementation:
REST for normal operations + WebSocket/STOMP for real-time updates.
PostgreSQL remains source of truth.

Attendance marking window duration is still an open decision.

## Assignments — critical
Student:
- views assignment
- instructions/details
- deadline
- uploads PDF/DOC/DOCX/PPT/PPTX
- can replace submission before deadline
- locked after deadline

Teacher:
- creates assignment
- views/downloads submissions

Grading/marks/feedback are future enhancements.

Recommended max submission size:
- 20 MB

## Study materials
Teacher uploads:
- PDF
- DOC/DOCX
- PPT/PPTX
- links

Organized by course and unit.

Example:
Java Programming
- Unit 1
- Unit 2
- Unit 3

Each unit may contain study materials, question papers, and reference links.

## Academic activity feed
The user wants a WhatsApp-like recency behavior for assignments and study materials.

This is NOT a chat feature.

When a course gets a new assignment/material/update:
- its activity item moves to the top
- shows course
- activity type
- title
- timestamp
- unread/read state if implemented
- tapping opens the relevant content

Example:
Java Programming — New Assignment — 2 min ago
Cloud Computing — New Material — 1 hr ago
UI/UX — Deadline reminder — 3 hrs ago

Activity feed is separate from notifications.

## Notifications
Both:
- in-app
- push

Likely triggers:
- new assignment
- approaching assignment deadline
- new material
- attendance warning
- announcement
- event
- timetable change
- class cancellation
- important academic information

Student should be able to control notification categories.

FCM is the intended push technology, subject to final implementation verification.

## Announcements
Separate from notifications.
Example:
“Mid-semester examination schedule released.”

Exact authoring permissions need finalization.

## Events
Lower priority; execute near the end.

Event fields:
- name
- description
- date
- start/end time
- location
- organizer
- image/poster

Student registration is desired.

## My Campus Journey
Student sees verified institutional records such as:
- events attended
- workshops
- competitions
- scholarships
- certificates
- college activities

Students should not freely create official records.
Teacher/class coordinator/admin should add or verify records.

## Academic calendar
Required.
Should contain:
- classes
- holidays
- exams
- deadlines
- events
- important academic dates

Class coordinator is a likely updater with admin involvement.
Exact data source is still open.

## Search
Global search at top.

Search across:
- courses
- materials
- assignments
- events
- announcements
- teachers

Should support natural queries such as:
- Unit 1 Java assignment
- Unit 1 Java study material

## Offline
Partial offline support only.

Previously loaded/downloaded content should remain accessible where practical.
Live operations such as attendance marking and assignment upload require network.

Exact cache/download/sync rules remain open.

## Account lifecycle
- no public signup
- admin/institution controls accounts
- bulk Excel/CSV import
- graduating students can become inactive
- prefer deactivation/archival over destructive deletion when records must be retained

## Future
- teacher messaging
- exam results
- SGPA/CGPA
- events expansion
- richer journey
- iOS
- other advanced features

Do not scope creep into:
- AI chatbot
- social feed
- payments
- parent portal
- video conferencing
- complex grading
- advanced analytics

## Design
Modern University × Professional SaaS × Student-Friendly.

Palette:
- deep red
- cream
- white
- black

Avoid:
- excessive gradients
- neon
- excessive glassmorphism
- clutter
- over-gamification
- social-media-like UI

Figma is the source of truth.

## Development philosophy
Use vertical slices:
Flutter UI -> Spring Boot -> PostgreSQL -> integration -> tests -> done

Do not build the whole app in one AI prompt.

Use Antigravity as a coding assistant, not as a replacement for understanding the architecture.

## Open decisions
1. Official institute name: MET or MBT.
2. Confirm exact program count.
3. Attendance marking window.
4. Exact admin permissions.
5. Exact class coordinator permissions.
6. Actual BCA timetable/sample data.
7. Academic-year mapping.
8. Assignment deadline timezone/late policy.
9. Material file-size/storage limits.
10. File-storage provider for free deployment.
11. Email OTP delivery method that remains ₹0.
12. Exact offline cache policy.
13. Notification category list.
14. Search implementation/ranking.
15. Academic calendar source.
16. Event registration rules.
17. Journey verification rules.
18. SGPA/CGPA placement.
19. CSV import template/error handling.
20. JWT expiry/refresh policy.
21. Backup/recovery strategy for the selected free PostgreSQL tier.
