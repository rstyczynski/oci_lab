# E.4 functional test record

Status: PASS — all required Phase A gates and four acceptance cases verified,
2026-12-06. Regression: none; all Phase B gates skipped as recorded in
[PLAN](../../PLAN.md#sprint-e4---validate-failback-drills-and-planned-transitions).
The [accepted specification](sprint_E.4_design.md#test-specification) owns the
cases; the [test profile](../../docs/test-profile.md#e4-qualification) owns
selectors and toolchain. [Implementation](sprint_E.4_implementation.md) owns the
changes and [assessment](sprint_E.4_validation_assessment.md) their implications.

## Environment and execution

A fresh approved disposable child, inherited unchanged Security Zone, two ADs,
private subnets, OCI CLI 3.63.0 and pinned OCI provider 9.15.0 were used. The
actual VM shape was VM.Standard.E5.Flex, 1 OCPU and 8 GB RAM. Fixture values,
credentials, resource IDs, Terraform state/plans and original native responses
remain protected outside Git. The [native walkthrough](sprint_E.4_increment_demo.md)
owns configuration and direct commands, with every material stage's observed
result. Its one lab ran from 09:50:21 to cleanup verification at 12:20:53 UTC,
9032 seconds including waits and repairs. Original failures were retained.

## Gate A1 — smoke / SM-1

PASS, original exit 0. Selector `bash tests/smoke/test_transitions.sh` at
11:51:21 UTC checked pinned Terraform initialization/validation, existing native
prerequisites, new Bash/Python syntax, six native action/precheck help interfaces
and native plan Verify help. It did not perform a second deployment.

## Gate A2 — unit / UT-1 and UT-2

PASS, original exit 0. Selector
`python3 -B tests/unit/test_transition_evidence.py` at 11:51:21 UTC ran five
synthetic methods covering ownership/peer/role/readiness rejection, exact drill
substate and execution identity/type/plan/owner mismatch. UPDATING is rejected as
transition readiness. These tests establish checker behavior, not OCI acceptance.
Expected-red missing-module and missing-A3-environment failures remain retained.

## Gate A3 — native integration / IT-1–4

PASS, original exit 0, qualification at 12:22:28 UTC. After completing the actual
direct native journey and cleanup, selector
`E4_NATIVE_EVIDENCE="$E4_NATIVE_EVIDENCE" bash tests/integration/check-transitions.sh`
read the explicit protected evidence directory. It independently qualified the
saved actual API responses; it does not operate the cloud. The
[native receipt](tests/native_journey_20261206.json) records 16 successful required
native correlations and SHA256 hashes of the checked sources. Native archived
history contains 17 unique executions: 16 SUCCEEDED and the original FAILED
readiness precheck. Its replacement remains a separate successful execution.

### PBI-018 / IT-1 — crash return

PASS. Fresh native Failover after source STOP recovered the exact 37-byte marker.
Reverse preparation, newer replica and return precheck preceded return Switchover
(465 native seconds). Original ACTIVE roles, the current original-AD private
guest and exact distinct 44-byte post-crash marker passed. Both normal protection
prechecks passed after native plan preparation. Current VM boot membership,
volume group, native peer identity, expected subnet and AD were correlated.

### PBI-019 / IT-2 — drill

PASS. Start Drill took 247 native seconds; both current primary and private
drill guest independently returned the exact 44-byte marker while roles stayed
unchanged in DR_DRILL_IN_PROGRESS. Stop Drill took 331 seconds, removed the
temporary stack and restored normal readiness with a successful precheck. Full
inventories count 40 before and 45 after because native history persists; the
explicit non-history projection contains exactly the same 30 IDs in each.
Only drplan/drplanexecution metadata is excluded for this drill check.

### PBI-020 / IT-3 — planned outward

PASS. Native outward Switchover took 427 seconds. Roles exchanged correctly,
the current member's private destination guest/boot/AD/subnet matched and the
exact 44-byte marker returned. No public IPv4 or IPv6 connectivity was introduced.

### PBI-021 / IT-4 — planned return

PASS. The 50-byte destination write completed at 11:25:11.161089 UTC; native
AVAILABLE syncs at 11:17:56 and 11:22:45 were rejected as stale, and 11:27:57
qualified. Return Switchover took 455 seconds. Original placement/ACTIVE roles
and exact returned 50-byte guest data passed. The first normal readiness precheck
failed while the current reverse replica was PROVISIONING; native Retry returned
405 because prechecks require a new execution. After readiness, a new normal
Switchover precheck and Failover precheck passed. Original failed result and step
log remain archived; no workload move or marker write was repeated.

## Cleanup and preservation

PASS. Archived both protection-group snapshots, execution lists and 122 log
objects (759002 bytes), checking every object's downloaded size. Independent
scope/ownership and lineage review found four VMs (one RUNNING, three STOPPED),
four volume groups and four 47-GB boots before cleanup. Native Switchover source
termination groups were disabled by default. After native disassociation and
exact VM/storage cleanup, the saved Terraform plan contained ten deletes only,
reviewed against exact state IDs and scope before application. Apply reported
0 added, 0 changed, 10 destroyed. Full initial/final inventory is exactly empty,
managed state is empty, inherited zone identity/state is unchanged and the lock
is released. Delayed TERMINATING replicas were observed until absent. Historical
DELETED search records use the original inventory predicate; no criteria changed.

## Repairs and verification limits

[BUG-1–6](sprint_E.4_bugs.md) record the interrupted create, group settlement race,
required native Verify, Stop Drill creation order, ACTIVE Refresh rejection and
replica/precheck order. Each repair was qualified in the same actual lab without
rebaselining. The [recovery-example receipt](tests/recovery_example_qualification_20261206.json)
checks the actual absent-primary snapshots and saved two-create/eleven-noop
retry plan; checkpoint restoration was qualified locally after the failure, not
claimed as available in the original interrupted run. Original exits remain in
the native receipt, including the intentionally interrupted observer's misleading
last-read zero, which is not journey completion evidence.

This is one repaired native journey, not repeated unattended reliability,
production recovery targets, application consistency, invoice measurement or
independent-engineer acceptance. Manual post-failover Failover Refresh/Verify was
actually exercised; conditional SWITCHOVER Refresh/Verify branches were not
needed because those plans were ACTIVE. [Handover](sprint_E.4_handover.md) records
all-slide visual review and the qualified native presentation edit proof.

## Artifacts

The following retained logs preserve development progression and final selectors.
The newest final gate logs and receipts govern acceptance; older runs are
historical checkpoints, not substitute completion evidence.

[test_run_A1_smoke_20261206_0952.log](test_run_A1_smoke_20261206_0952.log).

[test_run_A1_smoke_20261206_100334.log](test_run_A1_smoke_20261206_100334.log).

[test_run_A1_smoke_20261206_104405.log](test_run_A1_smoke_20261206_104405.log).

[test_run_A1_smoke_20261206_115121.log](test_run_A1_smoke_20261206_115121.log).

[test_run_A2_unit_20261206_0955.log](test_run_A2_unit_20261206_0955.log).

[test_run_A2_unit_20261206_100334.log](test_run_A2_unit_20261206_100334.log).

[test_run_A2_unit_20261206_104405.log](test_run_A2_unit_20261206_104405.log).

[test_run_A2_unit_20261206_115121.log](test_run_A2_unit_20261206_115121.log).

[test_run_A3_integration_20261206_122228.log](test_run_A3_integration_20261206_122228.log).

[green_transition_evidence_20261206.log](tests/green_transition_evidence_20261206.log).

[integration_qualification_20261206_122228.json](tests/integration_qualification_20261206_122228.json).

[local_qualification_20261206_100334.json](tests/local_qualification_20261206_100334.json).

[local_qualification_20261206_104405.json](tests/local_qualification_20261206_104405.json).

[local_qualification_20261206_115121.json](tests/local_qualification_20261206_115121.json).

[native_crash_prerequisite_20261206.json](tests/native_crash_prerequisite_20261206.json).

[native_journey_20261206.json](tests/native_journey_20261206.json).

[native_presentation_layout_20261206.json](tests/native_presentation_layout_20261206.json).

[presentation_qualification_20261206.json](tests/presentation_qualification_20261206.json).

[recovery_example_qualification_20261206.json](tests/recovery_example_qualification_20261206.json).

[red_native_journey_20261206.log](tests/red_native_journey_20261206.log).

[red_transition_evidence_20261206.log](tests/red_transition_evidence_20261206.log).

[documentation_qualification_20261206.json](tests/documentation_qualification_20261206.json).
