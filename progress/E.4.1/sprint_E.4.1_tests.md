# E.4.1 test and experiment results

## Current qualification

PBI-032 passed its Product Owner-amended simulated-operator criterion. The
[design](sprint_E.4.1_design.md) owns coverage and the
[assessment](sprint_E.4.1_validation_assessment.md) owns conclusions.
A1 smoke and A2 unit passed with zero retries. A2 ran five tests. A3 passed
all four fresh native cases and exact teardown after one guarded inventory
repair. The original session exited 1 before archival; the resumed final
session exited 0.
Regression none skipped B1/B2/B3. No flaky test was deferred.

The local gates used the exact native commands in the
[project test profile](../../docs/test-profile.md#e41-simulated-operator-qualification):
`bash tests/smoke/test_transitions.sh` and
`python3 -B tests/unit/test_transition_evidence.py`.
The stock `tests/run.sh` path is absent; the initial unstarted invocation is
explicitly retained as NOT RUN, not a failed product test. The manifest selects
these existing assertions once in Phase A. No production code changed.

A3 executed the complete [native walkthrough](sprint_E.4.1_increment_demo.md)
from a new empty approved private lab, then ran
`E4_NATIVE_EVIDENCE="$E4_NATIVE_EVIDENCE" bash tests/integration/check-transitions.sh`
against its new protected evidence directory. The environment variable is the
existing interface name; historical E.4 responses did not qualify this run.
[Integration receipt](tests/qualification_integration.json) identifies the exact
command, tested source and exit. Native API responses, state, fixture, original
stage logs and service logs remain protected outside Git.

## PBI-032 acceptance

IT-1 verified the original-AD returned guest's 44-byte post-crash marker,
original mutual ACTIVE roles, current boot lineage, fresh opposite-AD replica,
and successful normal Switchover and Failover prechecks.
[Crash-return qualification](tests/crash_return_qualification.json).

IT-2 verified both private guests' exact 44-byte responses during active drill
with unchanged roles. Native Stop Drill terminated its guest, restored all 30
non-history identities exactly, and passed normal readiness. No manual deletion
qualified this result. [Drill qualification](tests/drill_qualification.json).

IT-3 verified the planned outward guest, private destination placement,
exchanged roles and exact marker. The following reverse preparation verified
new data, fresh reverse sync and the return precheck. IT-4 verified the planned
return's newest 50-byte marker, original placement/roles and renewed normal
protection. [Planned qualification](tests/planned_qualification.json).

Shared cleanup archived 115 native log objects
(719928 bytes) with exact size checks before disassociation.
Only reviewed owned guests, groups, boot volumes and archived log objects were
removed. The saved Terraform destroy plan contained only admitted deletions or
no-ops. Initial and final full inventories each contained zero identities and
matched exactly. Managed state was empty, the inherited zone was unchanged,
and the exclusive lock was released. [Native receipt](tests/native_journey.json).

## Measured intervals

**Crash STOP to recovered marker:** 7 min 47 s.

**Crash return submission to exact guest verification:** 9 min 9 s.

**Crash return submission to verified protection:** 12 min 42 s.

**Start Drill submission to both guest checks:** 8 min 4 s.

**Stop Drill submission to restored readiness:** 7 min 5 s.

**Outward planned move submission to exact guest verification:** 9 min 59 s.

**Outward submission to verified reverse readiness:** 21 min 31 s.

**Planned return submission to exact guest verification:** 10 min 12 s.

**Planned return submission to verified protection:** 12 min 35 s.

**Whole native journey including exact cleanup:** 2 h 3 min 35 s.

Transition intervals use native time-created as a submission proxy and UTC host
marker/protection assertions as endpoints. It is not a client request-send
stamp. Host stamps have one-second resolution. Reverse readiness after the
outward move includes a new guest write, replica wait, inspection pause and
return precheck. Intervals overlap and must not be added. Native service
durations are retained separately in the receipt. Whole-journey time excludes
later read-only qualification, documentation and slide QA. These are one lab's
observations, not production recovery objectives or an invoice measurement.

## Assistance, repairs and limits

[BUG-1](sprint_E.4.1_bugs.md) records the first archival inventory stop: OCI
Search returned 100 records and a continuation page. The completeness guard
failed closed before disassociation or deletion. The operator preserved the
response and original exit, raised the native limit to 1,000 while retaining
the continuation guard, and resumed the same lab/checkpoint. Resumed inventory,
archive and exact cleanup passed. No workload transition was repeated. This
was an additional repair required by the published instructions.

The simulated operator used the published optional sidecar diagnostic while
initial freshness held STOP, plus read-only agent and old-source observations.
The qualifying sync timestamp preceded the sidecar submission, and its last
retained read was ACCEPTED; no successful output or causal sync effect is
claimed. No agent setting, IAM grant or native lifecycle repair was needed.

Observer-only corrections handled the absent stock runner, nullable/being-
refreshed JSON status reads, and a caret selection during a disposable slide
layout check. Original native operations and exits were preserved. In-block
inspection used published native assertions; Codex inspected the explicit
review boundaries. This simulated execution does not supply independent human
judgment or establish naive-engineer usability. Conditional transport recovery
and unnecessary native Refresh branches were not freshly exercised; their
historical qualification is explicitly labeled in the walkthrough.

## Conclusions

All four native boot-volume paths and exact cleanup reproduced successfully
under the amended simulation criterion. The evidence supports the corrected
native sequence and service ownership boundaries. It does not establish
continuous availability, application consistency, repeated reliability,
production recovery targets, later storage/network cases or Lifecycle
Architecture acceptance. [Assessment](sprint_E.4.1_validation_assessment.md).

## Artifacts

Timestamped gate logs and retained preparation logs:

[preflight_smoke_20261206_134449.log](preflight_smoke_20261206_134449.log).

[preflight_unit_20261206_134449.log](preflight_unit_20261206_134449.log).

[test_run_A1_smoke_20261206_143528.log](test_run_A1_smoke_20261206_143528.log).

[test_run_A1_smoke_20261206_143537.log](test_run_A1_smoke_20261206_143537.log).

[test_run_A2_unit_20261206_143537.log](test_run_A2_unit_20261206_143537.log).

[test_run_A3_integration_20261206_165256.log](test_run_A3_integration_20261206_165256.log).

Sanitized receipts (original raw evidence remains protected):

[access_preflight.json](tests/access_preflight.json).

[cleanup_ledger_review.json](tests/cleanup_ledger_review.json).

[crash_return_qualification.json](tests/crash_return_qualification.json).

[crash_return_roles.json](tests/crash_return_roles.json).

[create_plan_review.json](tests/create_plan_review.json).

[destroy_plan_review.json](tests/destroy_plan_review.json).

[documentation_checks.json](tests/documentation_checks.json).

[drill_qualification.json](tests/drill_qualification.json).

[drill_running_qualification.json](tests/drill_running_qualification.json).

[final_documentation_checks.json](tests/final_documentation_checks.json).

[final_walkthrough_checks.json](tests/final_walkthrough_checks.json).

[inventory_pagination_repair.json](tests/inventory_pagination_repair.json).

[local_preflight.json](tests/local_preflight.json).

[native_journey.json](tests/native_journey.json).

[native_layout_proof.json](tests/native_layout_proof.json).

[planned_outward_qualification.json](tests/planned_outward_qualification.json).

[planned_qualification.json](tests/planned_qualification.json).

[preflight.json](tests/preflight.json).

[presentation_qualification.json](tests/presentation_qualification.json).

[presentation_visual_review.json](tests/presentation_visual_review.json).

[qualification_integration.json](tests/qualification_integration.json).

[qualification_local.json](tests/qualification_local.json).

[readiness_hold.json](tests/readiness_hold.json).

[recovered_agent_diagnostic.json](tests/recovered_agent_diagnostic.json).

[Native UTC stage log](tests/native_progress.log).
