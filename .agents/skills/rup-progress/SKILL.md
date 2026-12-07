---
name: rup-progress
description: Update or inspect RUP execution tracking in PROGRESS_BOARD.md. Use before any PROGRESS_BOARD.md change; only track a named sprint and its assigned backlog items.
---

# RUP Progress-Board Adapter

Use this skill for every mutation of `PROGRESS_BOARD.md`.

## Mandatory procedure

1. Read `RUPStrikesBack/rules/generic/codex_adoption.md` and any project
   policy in the root `RUP_patch.md`. Read `USER_PREFERENCES.md` when the work involves drafting or revising narrative artifacts.
   Treat absent local files as optional.
2. Read the Progress Tracking section in
   `RUPStrikesBack/rules/generic/GENERAL_RULES.md` and the canonical procedure
   for the phase or sprint operation causing the update.
3. Read `PLAN.md`, the current board, and the active sprint evidence before
   changing a row.
4. Preserve the canonical four-column board. A backlog-item row must name the
   sprint that assigns it in `PLAN.md`. For a child authorized by P6, use
   the parent's active assignment and cite the accepted design record.
   Unscheduled backlog items have no standalone board row.
5. Update only the affected sprint and assigned-PBI rows. Do not rewrite prior
   sprint history, alter `BACKLOG.md`, or change `PLAN.md` from this skill.

Stop when the source procedure does not define a valid state transition or the
row has neither a direct sprint assignment nor an authorized P6 parent assignment.

## Project-wide bug override

For directly scheduled bugs, read BUGS.md and the sprint’s Bug Fixes list. Use the linked global BUG ID in the item column of the existing four-column board. The board tracks execution phase; BUGS.md owns defect status/assignment. This locally refines the product-item row constraint above under RUP_patch.md.
