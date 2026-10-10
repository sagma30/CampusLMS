# Antigravity Setup for Campus LMS

## Recommended project structure

```text
campus-lms/
├── AGENTS.md
├── docs/
│   ├── PRD_ENGINEERING_READY.md
│   └── ANTIGRAVITY_SETUP.md
├── .agents/
│   ├── rules/
│   │   ├── security.md
│   │   ├── flutter.md
│   │   └── backend.md
│   └── memories/
│       └── campus-lms-context.md
├── frontend/
│   └── ...
└── backend/
    └── ...
```

## What these files are

- `AGENTS.md`: always-on project-wide agent instructions and engineering constraints.
- `.agents/rules/*.md`: focused rules that can be scoped/activated by Antigravity.
- `.agents/memories/*.md`: persistent project knowledge/context that should help the agent understand the project.
- `docs/PRD_ENGINEERING_READY.md`: human-readable engineering requirements.
- `docs/ANTIGRAVITY_SETUP.md`: explanation of this setup.

Antigravity currently supports workspace rules through `AGENTS.md`, `GEMINI.md`, and `.agents/rules/*.md`. It also supports rule activation modes such as always-on, glob, model-decision, and manual.

## Important
Do not put secrets into these files.

Do not use a memory file as a replacement for the PRD. Requirements should remain in the PRD; memory provides durable context.

## Suggested first Antigravity prompt

Read:
- @AGENTS.md
- @docs/PRD_ENGINEERING_READY.md
- @.agents/memories/campus-lms-context.md

Do not write application code yet.

First:
1. inspect the repository,
2. identify current frontend/backend structure,
3. identify existing dependencies,
4. compare the repository against the PRD,
5. produce an implementation plan,
6. identify conflicts or missing requirements,
7. identify security risks,
8. do not change files until I approve the plan.

## Recommended working pattern

Do not ask Antigravity:
“Build my whole Campus LMS.”

Instead give one vertical slice at a time, for example:

“Implement login end-to-end according to the PRD. First inspect the current project. Do not overwrite existing code blindly. Implement Flutter UI, Spring Boot API, PostgreSQL persistence, JWT authentication, password hashing, RBAC, validation, tests, and error states. After implementation, verify the flow and report exactly what was tested.”

Then move to:
- timetable
- attendance
- courses
- materials
- assignments
- teacher workflows
- admin workflows
- notifications/activity
- etc.

## Verification rule

Before accepting an AI-generated feature, personally verify:
- what files changed
- what API was added
- what database tables changed
- what permissions are enforced
- what tests were run
- what happens on invalid input
- what happens after app restart
- whether the UI matches Figma

You are the project owner. Antigravity is the implementation assistant.
