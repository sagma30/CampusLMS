---
trigger: glob
globs: "**/*.dart"
description: Flutter architecture and UI rules for Campus LMS.
---

# Flutter Rules

- Keep presentation, state/business logic, and data/API concerns separated.
- Do not put network calls, database logic, or business rules directly inside large widget build methods.
- Reuse shared components for cards, buttons, loading states, error states, empty states, and typography.
- Keep screens focused and modular.
- Never hardcode authentication/authorization decisions in the UI.
- Always represent loading, success, empty, error, and unauthorized states where relevant.
- Handle WebSocket disconnect/reconnect safely.
- When a real-time event is received, update UI state but retain the ability to re-fetch authoritative server state.
- Store authentication tokens using secure platform storage.
- Follow the approved Figma design rather than inventing a different visual system.
