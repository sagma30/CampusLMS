---
trigger: always_on
description: Security rules for Campus LMS.
---

# Campus LMS Security Rules

1. Treat every client as untrusted. Flutter is not a security boundary.
2. Enforce role and object-level authorization in Spring Boot.
3. A student may never access another student's attendance, submissions, profile, or private data by changing an ID in a request.
4. A teacher may access only courses/classes assigned to that teacher.
5. Admin privileges must be explicit; do not use "admin" as a shortcut to bypass all business rules.
6. Never accept attendance percentages, totals, role IDs, owner IDs, or permission decisions from the client as authoritative.
7. Validate assignment/material file extension AND MIME type AND size server-side.
8. Do not expose private file-storage paths or unrestricted object-storage URLs.
9. Do not log passwords, OTPs, access tokens, refresh tokens, authorization headers, or sensitive student data.
10. Do not commit .env files or secrets.
11. Password reset OTPs must expire and be single-use.
12. Authentication endpoints should have rate limiting/abuse protection where feasible.
13. Attendance corrections must record actor and timestamp.
14. Use HTTPS in all deployed environments.
15. Security-sensitive failures should return safe, non-revealing error messages.
