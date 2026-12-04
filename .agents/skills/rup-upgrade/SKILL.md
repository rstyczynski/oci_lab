---
name: rup-upgrade
description: Assess or apply an upgrade of an existing project's RUP Strikes Back submodule and skills, with optional legacy patch cleanup, on Product Owner request.
---

# Upgrade an existing RUP Strikes Back project

Run from the downstream project root. Read its `AGENTS.md` and applicable
local policy. Upgrade only on an explicit Product Owner request. If a sprint
is active, prepare the assessment and obtain explicit approval to treat the
upgrade as a process change before applying it.

Preserve the project's legacy patch directory and bootstrap copies by default.
Run the cleanup steps only when the Product Owner explicitly requests legacy
patch cleanup. A request to review a cleanup plan does not authorize applying it.

## Identify and preview

1. Inspect the recorded gitlink, checked-out submodule, `.gitmodules`,
   installed skills and local policy. Distinguish committed baseline files
   from current local work. Verify the requested release tag in the trusted
   method remote, fetch it without changing the project's pin, and use that
   commit's guide for release-specific requirements. Use this skill for the
   legacy directory migration when requested.
2. Compare the old and target rules, commands and adapters. For each installed
   adapter, identify its actual source revision and compare that source, the
   installed copy and the target. Refresh stock copies and preview a three-way
   reconciliation for customized copies. Preserve explicit project refinements
   and intentional local choices.
3. **If cleanup was requested**, inventory the entire legacy
   `RUPStrikesBack.patch/` tree, including hidden, untracked and ignored
   entries. Preview a destination or removal
   reason for every entry. Integrate active local policy into root
   `RUP_patch.md` and durable preferences into root `USER_PREFERENCES.md`.
   A forwarding stub can be replaced by the policy it links to. If either root
   file already has substantive content, reconcile it with the legacy
   content and preserve each distinct rule or preference. Carry custom
   bootstrap or adapter behavior into its live destination. Give other
   project-owned files a suitable destination outside the legacy directory.
   Retire stock bootstrap prompts, overlays and duplicates only after
   identifying their source or verifying their live replacements.
4. Preview the new routing and reference edits, including removals when
   cleanup was requested. For a meaningful conflict, ambiguous provenance that affects a disposition,
   or an entry without a safe destination or removal reason, show the
   affected material and obtain a Product Owner decision before applying
   the upgrade.

## Apply and verify the upgrade

1. Apply the reviewed pin and adapter changes, and migrate content only
   if cleanup was requested. Reconcile `.gitmodules` with the target
   methodology branch when it tracks the old
   official branch. Preserve custom tracking settings unless approved.
   Use the pinned shared rules with the applicable local refinements.
   Keep the original legacy files in place during this step. Do not rerun
   the bootstrap overlay on an existing project.
2. For the cleanup path, update active references in `AGENTS.md`, installed
   skills, maintained documentation and executable checks. Make the live workflow discover
   both root files. Repair relative links from the moved content, and
   preserve anchors or update their incoming references. Use the applicable
   artifact procedures for reference changes in managed files. Preserve
   backlog and sprint decisions, progress state, archived evidence and
   unrelated work.
3. Confirm the gitlink points to the exact target and the live skills,
   policy, preferences, links and affected checks work. When cleanup was
   not requested, confirm the legacy directory and its files were preserved.
   For cleanup, compare the migrated content with the inventory and test
   discovery with the legacy files unavailable, for example in an isolated copy. If any
   check fails or an entry is unresolved, retain the original legacy files
   and report the blocker.
4. If cleanup was requested and verification passed, recheck the inventory
   against the original files and remove the verified legacy copies and empty
   subdirectories. Confirm there are no entries left in
   `RUPStrikesBack.patch/`, including hidden or ignored files, and no active
   references depend on it. An empty directory does not need a Git placeholder.
   If an entry was added or changed since verification, preserve it and
   report what prevents completion.
5. Review the scoped diff and report the old and new pins, migrated files,
   checks and any remaining decisions. Record the pin, adapters, migration
   and cleanup together according to the project's commit policy and the
   Product Owner's instructions. Publish only with explicit authorization.

When a project already uses the requested release, keep its pin. Reconcile
missing or outdated managed adapters and perform legacy cleanup only if
explicitly requested.
