# Project-wide bug management

## One authoritative register

Maintain root BUGS.md as the single authoritative defect register for the entire
project. Create it during bootstrap or on the first defect report in an existing
project. Read and update it for report, triage, assignment, fix verification and
closure. Sprint records link to bugs and retain execution evidence; do not keep
independently editable sprint-local copies of status, ownership or investigation.

## Identity and record

Allocate stable project-wide IDs BUG-001, BUG-002 and so on. The sprint is not
part of the ID. Read the next allocation marker and actual maximum immediately
before adding a record; never renumber or reuse allocated IDs. Reconcile concurrent
allocations before committing. Search existing defects before creating another;
similar symptoms do not establish the same root cause or justify merging records.

Each record includes title, severity, affected PBI when known, discovery sprint,
assigned sprint or Unassigned, symptom, cause and confidence, correction/proposal,
verification evidence, and status. Unknown values stay explicit. Use a stable
explicit anchor based on the ID, so changing a title does not break references.
Statuses: open; fixed (verified correction); closed (explicit disposition such as
duplicate, superseded or rejected); promoted (justified separate PBI with link).
Assignment alone does not close a bug. A workaround or accepted run does not
establish that an intermittent cause has been fixed. Preserve failed outcomes.

## Fold-in and promotion

The default remains a bug fix under the existing affected PBI. A bug is already
a work item; creating a new PBI is not required merely to schedule its correction.
Promote only for actual scope expansion, cross-cutting product work or an explicit
deferral decision that requires a separately prioritized product item. Record the
rationale, Product Owner decision and PBI link; do not auto-promote a defect solely
because its discovery sprint is Done. A promoted record stays in BUGS.md.

## Direct sprint assignment

PLAN.md may list existing global IDs under `Bug Fixes:` alongside its ordinary
`Backlog Items:`. A bug-only sprint states that no new product backlog item is
added. Retain the affected PBI as traceability, not as an invented new product
requirement. Every assigned bug must exist in BUGS.md; update its assigned sprint.
Reject assignment to two active corrective sprints at once. Preserve all prior
sprint evidence and identifiers.

Keep the progress board's four columns. A directly assigned bug uses its linked
global ID in the item column. The board tracks the sprint's execution phase;
BUGS.md remains authoritative for defect status and assignment. Update both where
an operation changes both. Bug discovery/assignment does not start a sprint.

A bug found after closure retains its discovery metadata and gets corrective
work in a new authorized sprint. Keep the origin sprint Done. This policy adds
no automatic Done-to-Progress transition. At corrective closure, verify each bug
fixed, explicitly close it with a disposition, justifiably promote it, or retain
it open with an explicit deferral/reassignment and Product Owner decision. Never
silently mark a bug fixed to satisfy a closure checklist.

## Fix and verification

Record the original failure, correct it within authorized scope, run the focused
checks and required downstream gates, then link actual evidence in BUGS.md.
Separate local logic checks, live qualification, mitigations and unknown causes.
Apply project quality/deployment authorization normally; registration is not a
fix or permission for an unrequested external action.

## Migration

Inventory every legacy defect and source heading before allocation. Allocate a
stable global ID for every distinct recorded defect in a documented deterministic
order. Preserve original IDs as aliases and origin/assignment as separate fields;
do not infer chronology, merge causes, close historical open items or redo native
experiments just to migrate documentation. Preserve full investigations and their
relative evidence links, and all raw receipts and Git history.

Rebase links when moving text into BUGS.md. Legacy files may remain only as
reference-only redirects preserving heading anchors for old reports/slides.
New work uses global IDs and root BUGS.md. Update instructions, adapters, bootstrap,
PLAN and board references together. Validate duplicate IDs, next allocation,
status/assignment consistency, source-count parity and all legacy/evidence links.

## Entry template

```markdown
<a id="bug-001"></a>

## BUG-001: Short defect title

**Status:** open
**Severity:** medium
**Affected item:** PBI-001 or Unknown
**Discovered in:** sprint ID or Unassigned
**Assigned sprint:** sprint ID or Unassigned

### Symptom

Observed behavior and evidence.

### Cause and confidence

Confirmed cause, hypothesis, or Unknown.

### Correction

Proposed or implemented change; state which.

### Verification

Actual results and evidence, or Pending.
```
