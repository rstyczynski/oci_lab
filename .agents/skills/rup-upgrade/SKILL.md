---
name: rup-upgrade
description: Assess or apply an upgrade of an existing project's RUP Strikes Back submodule and installed skills to a specified release on Product Owner request.
---

# Upgrade an existing RUP Strikes Back project

Run from the downstream project root. Read its `AGENTS.md` and applicable local RUP policy. Upgrade only on an explicit Product Owner request. If a sprint is active, prepare the assessment and obtain explicit approval to treat the upgrade as a process change before applying it.

1. **Identify the current and target revisions.** Inspect the parent repository's recorded gitlink, the submodule checkout, `.gitmodules`, installed adapters, and local wrapper. Distinguish uncommitted changes from the current revision. Verify the requested release tag in the trusted method remote and resolve it to the exact commit. Fetch that tag without advancing the project pin. Use the target release's `UPGRADE.md` for release-specific migration instructions.
2. **Prepare the upgrade.** Compare the old and target method, including rules, commands, bootstrap adapters, and installation routing. Compare installed adapter copies with the old and target bundled versions. Refresh unchanged managed copies, add new adapters, and integrate compatible project customizations. For a meaningful conflict or ambiguous provenance, show the affected text and obtain a decision before applying any upgrade. Keep project policy, preferences, and unrelated work. If the project keeps its own bootstrap copies, reconcile the relevant adapters and routing there too so a later bootstrap can install the same skill versions.
3. **Apply the reviewed changes together.** Update the `RUPStrikesBack` submodule checkout and parent gitlink to the resolved release commit. If the target guide names a methodology branch and the project tracks the old official branch, reconcile that setting in `.gitmodules`. Preserve custom tracking settings unless the Product Owner approves changing them. Update only the affected installed adapters and routing. Do not apply the bootstrap overlay to an existing project.
4. **Verify and report.** Confirm the gitlink points to the exact release commit, skill links resolve, required local overrides still apply, and project backlog, sprint plan, and progress board remain unchanged. Review the scoped downstream diff and run relevant project checks. Report the old and new pins, files changed, checks, and any pending work. Record the pin and adapter changes together according to the project's commit policy and the Product Owner's instructions. Publish only with explicit authorization.

When a project already uses the requested release, reconcile only missing or outdated managed adapters. If preparation cannot resolve the target or protect local changes, report the blocker with the project pin unchanged.
