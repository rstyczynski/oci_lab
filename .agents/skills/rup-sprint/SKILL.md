---
name: rup-sprint
description: Create, activate, close, inspect, or change a RUP sprint in PLAN.md. Use before any PLAN.md or sprint-status change; do not use to define or promote backlog items.
---

# RUP Sprint Adapter

Use this skill for every mutation of `PLAN.md` or a sprint's lifecycle status.

## Mandatory procedure

1. Read `RUPStrikesBack/rules/generic/codex_adoption.md` and any project
   policy in the root `RUP_patch.md`. Read `USER_PREFERENCES.md` when the work involves drafting or revising narrative artifacts.
   Treat absent local files as optional.
2. Read `RUPStrikesBack/.claude/commands/sprint.md` and
   `RUPStrikesBack/rules/generic/sprint_definition.md`.
3. Read `PLAN.md`, `BACKLOG.md`, and `PROGRESS_BOARD.md` before deciding the
   affected sprint and its assigned PBIs.
4. Validate numbering under the adopted convention (P0.phase), required
   fields, valid transitions, and that every assigned PBI exists in
   `BACKLOG.md` and is not in another active sprint.
5. When configuring a YOLO sprint, show the selected speed, time limit and
   coverage to the user. Write Speed explicitly when creating the sprint
   or changing its mode to YOLO.
6. When the procedure requires a progress-board update, use the direct
   sprint assignment or the authorized P6 parent assignment and design
   record. Preserve the four-column board.
7. On close, locate evidence under P0.3. Apply P9's handover requirement or
   its explicit sprint-description waiver and use the applicable quality
   evidence under P1.

Do not add, promote, or reprioritize a PBI here. Route those decisions to
`rup-backlog`; stop for a Product Owner decision when the intended assignment
or transition is ambiguous.

## Project-wide bug override

Read root BUGS.md for direct Bug Fixes assignments. Validate global IDs, canonical assigned sprint and absence of conflicting active assignments. Bug-only sprints need no new PBI. Keep the four-column board consistent and preserve a Done origin; use the project-wide bug policy for correction/closure.
