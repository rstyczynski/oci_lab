---
name: rup-strikes-back
description: Run the RUP Strikes Back planning or sprint workflow, or handle maintainer review and releases of the shared method, on explicit request.
---

# RUP Strikes Back for Codex

Use this skill for an explicit RUP planning or sprint request, or a request to propose or release changes to the shared method.

## Upstream method contributions

Use [rup-register-patch](../rup-register-patch/SKILL.md) for proposal intake
and [rup-upgrade](../rup-upgrade/SKILL.md) for downstream method adoption.
For maintainer review, implementation, or release, follow the upstream
`CONTRIBUTING.md` from the designated methodology branch in a separate method
checkout or worktree.

Record the RUPStrikesBack maintainer's approval of the scope, version, and
branch point before creating a release branch or applying any proposal.
Obtain the maintainer's approval of the verified final commit before tagging
it. Intake or submission alone leaves the release pending.

## Sources of truth

Use these sources for downstream planning and sprint work at the project's
pinned method revision.

- `BACKLOG.md` defines Product Owner priorities and backlog-item acceptance signals.
- `PLAN.md` defines sprint selection, status, mode, and test/regression expectations.
- `RUPStrikesBack/.claude/commands/` and `RUPStrikesBack/rules/` are the canonical RUP Strikes Back agentic method.
- `RUPStrikesBack/rules/generic/codex_adoption.md` supplies the shared Codex iteration profile, sprint evidence and handover rules.
- Read project policy in the root `RUP_patch.md`. Read `USER_PREFERENCES.md` before drafting or revising narrative artifacts or a sprint review.

Read the applicable adapter reference and the canonical procedure it identifies before acting.

## Codex wrapper behavior

Codex acts as the cycle manager. The RUP roles are responsibilities and quality gates, not mandatory long-lived or parallel subagents. Use Codex subagents only for independent, bounded work that does not edit the same artifacts.

## Mandatory artifact routing

Before a RUP-managed artifact is changed, read the specialized skill for that
artifact in addition to this routing skill:

- `BACKLOG.md`: [rup-backlog](../rup-backlog/SKILL.md)
- `PLAN.md` or a sprint status: [rup-sprint](../rup-sprint/SKILL.md)
- `PROGRESS_BOARD.md`: [rup-progress](../rup-progress/SKILL.md)

For a request that changes more than one of these artifacts, read every
applicable specialized skill before editing. These skills are thin adapters to
the canonical procedures; they do not replace applicable project policy or the RUP
method.

Start a cycle only when the user explicitly requests it and exactly one sprint is marked `Status: Progress`. If no sprint is active, report the condition and ask the Product Owner to select one. Do not change a sprint’s status merely because it is discussed.

In `managed` mode, stop at every manager-defined Product Owner approval or material ambiguity. In `YOLO` mode, apply the local patch when present and document decisions as the method requires; never expand the user’s authority or bypass external-action approvals.

For planning, backlog, or sprint-status work, use [manager.md](references/manager.md) and, when present, the local patch without executing a sprint cycle unless asked. For execution, read the manager adapter and then only the phase adapters selected by the iteration profile:

- [contract-and-analysis.md](references/contract-and-analysis.md)
- [design-and-test.md](references/design-and-test.md)
- [construction.md](references/construction.md)
- [quality-and-wrap-up.md](references/quality-and-wrap-up.md)

## Scope boundary

Do not copy submodule `AGENTS.md`, `HUMANS.md`, or Claude commands into the project root. Do not treat source-repository instructions as authorization to push remotely, create external repositories, or change project scope.

## Project-wide bug override

Before reporting, triaging, assigning or closing a bug, read root BUGS.md and the project-wide bug policy in RUP_patch.md. BUGS.md is the sole authoritative defect register; use stable global IDs and discovery/assigned-sprint metadata. Do not create a duplicate PBI merely to assign an existing bug.
