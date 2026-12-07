# RUP Strikes Back Process

This project uses the `RUPStrikesBack` submodule as its agentic delivery method.

## Process entry point

The Codex method entry point is `.agents/skills/rup-strikes-back/SKILL.md`. Its references map Codex invocation to the canonical manager, agent-role, and rule procedures in `RUPStrikesBack/.claude/commands/` and `RUPStrikesBack/rules/`.

The root [BUGS.md](BUGS.md) is the single authoritative defect register; use globally unique BUG IDs and record discovery/assigned sprints as metadata. Apply the [project-wide bug policy](RUP_patch.md#project-wide-bug-register) instead of the pinned sprint-local registration instructions.

The root `BACKLOG.md` is the Product Owner’s prioritized backlog. The root `PLAN.md` is the sprint plan and identifies the active sprint. The root [RUP_patch.md](RUP_patch.md) defines local method policy. [USER_PREFERENCES.md](USER_PREFERENCES.md) records durable Product Owner preferences.

The shared Codex iteration rules are in [codex_adoption.md](RUPStrikesBack/rules/generic/codex_adoption.md). Apply the project's explicit local refinements, including its phase-based sprint IDs and mandatory handover under P9.

For an explicit request to start, plan, inspect, or manage a RUP Strikes Back sprint in Codex, read and use `.agents/skills/rup-strikes-back/SKILL.md`. Do not load that workflow for ordinary product, documentation, or implementation requests.

For upstream patch registration, use `.agents/skills/rup-register-patch/SKILL.md`.
For an explicit request to upgrade the project's method and installed adapters,
use `.agents/skills/rup-upgrade/SKILL.md`.

## Mandatory RUP artifact routing

RUP Strikes Back procedures are mandatory for every change to its managed
artifacts. Before changing `BUGS.md`, read and follow the
[project-wide bug policy](RUP_patch.md#project-wide-bug-register) and the canonical
bug procedure with that local override. Use the existing sprint/progress adapters
for any related PLAN or board assignment changes. Do not create a second bug
register or a new PBI merely to assign a bug. Before changing `BACKLOG.md`, use
`.agents/skills/rup-backlog/SKILL.md`; before changing `PLAN.md` or a sprint
status, use `.agents/skills/rup-sprint/SKILL.md`; and before changing
`PROGRESS_BOARD.md`, use `.agents/skills/rup-progress/SKILL.md`. For an active
sprint cycle, use `.agents/skills/rup-strikes-back/SKILL.md` and the phase
adapters it selects.

When a request affects more than one managed artifact, read and follow every
applicable skill before editing. Do not infer a procedure from prior turns or
conversation context. If the canonical method and local patch do not state how
to proceed, stop and request a Product Owner decision; do not invent a state,
transition, or artifact format.

## Starting a sprint

Do not start a RUP cycle automatically. Start one only when the Product Owner explicitly requests it and the selected sprint has `Status: Progress` in the root `PLAN.md`.

Before executing the cycle:

1. Read the shared Codex rules and [RUP_patch.md](RUP_patch.md). Read [USER_PREFERENCES.md](USER_PREFERENCES.md) before drafting or revising project narrative artifacts or a sprint review.
2. Read the Codex skill's manager adapter and only the phase adapters selected by the iteration profile.
3. Read the canonical submodule procedures identified by those adapters.
4. Apply local policy where it explicitly refines or overrides the shared method.

Codex does not natively register the submodule's Claude slash commands. An explicit request to use the `rup-strikes-back` skill for the active sprint is the Codex invocation.

## Scope

The submodule’s instructions describe the adopted delivery method. They do not authorize unrelated actions such as remote pushes, copying submodule policies wholesale, or changing project scope without a Product Owner request.
