---
trigger: glob
globs: "backend/**/*.java, backend/**/*.sql, **/src/main/**/*.java, **/src/main/**/*.sql"
description: Spring Boot and PostgreSQL rules for Campus LMS.
---

# Backend Rules

- Use layered architecture: controller -> service -> repository.
- Keep business rules in services/domain logic, not controllers.
- Use DTOs for API boundaries.
- Validate all incoming requests.
- Enforce authorization at the service/resource level.
- Use transactions for multi-step state changes where required.
- Use migrations for schema changes.
- Never expose JPA entities directly when doing so would leak internal fields.
- Attendance calculations must be derived from persisted lecture/session and attendance records.
- Persist attendance before broadcasting real-time events.
- Real-time events must never be the only copy of state.
- Use pagination for potentially large lists.
- Return consistent error responses.
- Add indexes based on actual query patterns.
- Preserve historical academic records when deactivating users.
