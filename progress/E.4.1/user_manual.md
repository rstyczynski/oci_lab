# E.4.1 operating reference

## Supported experiment

The [complete walkthrough](sprint_E.4.1_increment_demo.md) owns the direct native
commands for a fresh crash recovery/return, isolated Start/Stop Drill and planned
round trip. Its [presentation](sprint_E.4.1_increment_demo.pptx) supports handover.
The [design](sprint_E.4.1_design.md) maps [PBI-032](../../BACKLOG.md#pbi-032-independently-validate-the-corrected-e4-walkthrough)
to required evidence. [Tests](sprint_E.4.1_tests.md) own observed results.

The Product Owner authorized a simulated independent operator. Codex follows the
published sequence and records departures and assistance. This provides a fresh
reproducibility experiment and does not establish human usability.

## Prerequisites and runtime configuration

Use the pinned [toolchain and test profile](../../docs/test-profile.md), approved
API-key profile and protected fixture, two ADs and an empty disposable private
child. The inherited Security Zone remains untouched. Follow walkthrough stage 1
for runtime configuration, a new run identity, protected evidence/state and the
exclusive lock. The code command must be on PATH for inspection. Current sprint
authorization covers scoped execution; no extra phase or deployment confirmation
is needed. The existing four-hour planning estimate is recorded in the fixture.

Keep all dependent commands in one configured Bash session. Retain the initial
inventory and native response before any repair. If a submission response is
ambiguous, discover its actual native state before resubmitting. A completed
execution may precede settled group reads. Use only the documented exact-identity
waits, actual plan Refresh/Verify conditions and replica readiness.

## Cleanup and recovery

Stages 23–27 archive all native logs before disassociation, reconcile every live
VM, group and boot against known lineage, remove only owned resources, inspect
the saved Terraform destroy plan and require exact baseline restoration before
lock release. Do not apply ordinary Terraform convergence after FSDR movement.
Stop dependent transitions on failed identity/data checks and retain the current
serving guest until the failure is reconciled. The walkthrough includes bounded
conditional recovery branches. The sprint test record identifies which were
actually used and any additional repair.

The current native Search query requests at most 1,000 records and rejects a
continuation page. BUG-1 corrected the original 100-record limit during this
run. If a later run exceeds 1,000, retain its response and implement complete
native pagination before accepting inventory or teardown; never ignore the
completeness guard. Native service lists and lineage checks remain required.
