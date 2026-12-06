# E.4 implementation

Status: Complete — PBI-018–021 verified, 2026-12-06.

## Delivered increment

The [accepted design](sprint_E.4_design.md) extends the existing private E.3
Terraform topology through direct native OCI operations. Terraform resources
were unchanged. OCI FSDR owns every plan and transition; Block Volume owns
replication, and Compute Run Command verifies guest data without public access.
The [walkthrough](sprint_E.4_increment_demo.md) contains the operating sequence
and matching [PowerPoint](sprint_E.4_increment_demo.pptx). The
[manual](user_manual.md) defines prerequisites and recovery boundaries.

## PBI-018 — fail back after crash failover

Done. A fresh lab reproduced crash recovery with an exact 37-byte marker.
Manual native post-failover preparation reconciled obsolete resources, configured
reverse replication and the movable member's return subnet, and prepared the
return plan. Native Switchover returned the distinct 44-byte post-crash write to
the original AD. Original ACTIVE roles and both normal protection prechecks
passed. Group identity remains stable as its role changes; the guest identity
changes with each recovery. A newly successful execution alone is insufficient:
the observer also waits for the exact mutual protection pair to settle ACTIVE.

## PBI-019 — run and stop a recovery drill

Done. Native Start Drill produced an isolated private standby guest while the
current primary continued to return the same exact marker. Roles remained
unchanged with native DR_DRILL_IN_PROGRESS. Stop Drill removed temporary
resources, restored ACTIVE readiness and passed the normal protection precheck.
The comparison preserves full inventories but excludes only persistent drplan
and drplanexecution metadata for the drill resource delta; all 30 other IDs
match exactly. The final teardown uses the complete inventory without that
projection.

## PBI-020 — planned switchover between availability domains

Done. Native planned outward Switchover succeeded, exchanged roles and returned
the exact 44-byte marker from the current member's private guest in the other AD.
Generated Switchover termination groups are disabled by default; stopped source
copies are retained until the explicitly reconciled final cleanup.

## PBI-021 — return after planned switchover

Done. A distinct 50-byte destination write was confirmed before waiting for a
strictly newer AVAILABLE reverse replica. Native return restored original
placement and ACTIVE roles, and the current original-AD guest returned those
exact bytes. Both normal Switchover and Failover prechecks succeeded after the
current reverse replica became ready. Already ACTIVE plans are reviewed directly;
Refresh and Verify run only when the actual native state requires them.

## Code and evidence artifacts

`tests/integration/transition_evidence.py` reads saved native evidence and checks
scope, mutual peers, plan/execution/type/owner correlations, current member and
boot lineage, private placement, exact markers, replica freshness, drill removal
and complete teardown. `tests/integration/check-transitions.sh` requires an
explicit protected evidence directory and performs no cloud mutation.
`tests/unit/test_transition_evidence.py` tests five synthetic trust boundaries;
`tests/smoke/test_transitions.sh` checks pinned provisioning prerequisites,
syntax and installed native command availability. The component manifest and
[new-test manifest](new_tests.manifest) register the selectors.

The [test record](sprint_E.4_tests.md) records A1/A2/A3 PASS with original logs.
The [native receipt](tests/native_journey_20261206.json) retains sanitized
correlations, measurements, archive counts and private-source hashes. All six
observed failures and recoveries are preserved in [issues](sprint_E.4_bugs.md).
There is no claim of an unattended successful run. Final cleanup archived 122
objects before disassociation, reconciled all four VM/group/boot lineages,
applied the independently reviewed ten-delete Terraform plan and verified exact
empty initial/final inventories, empty managed state and unchanged inherited
zone. The child lock was released. The [assessment](sprint_E.4_validation_assessment.md)
owns conclusions and limits; [handover](sprint_E.4_handover.md) owns P9 acceptance.
