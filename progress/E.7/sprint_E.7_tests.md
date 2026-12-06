# Sprint E.7 — Test execution

## Configuration and results

PBI-037 passed every accepted criterion in one fresh approved private lab.
YOLO/NORMAL, no sprint time limit, Test smoke/unit/integration and Regression
none are unchanged. No integration-threshold exception was used. B1/B2/B3
were skipped as configured.

A1 passed native provider initialization, formatting/validation, transition
CLI availability and all sixteen stage blocks. The final marker smoke also
syntax-checked every Bash wrapper separately and parsed all new Python modules.
A2 passed two Python test methods covering source-only seeding and six report
corruptions, plus three mocked Terraform cases including the opt-in policy and
startup metadata. These offline checks do not qualify cloud behavior.

A3 passed the original native responses and exact teardown. Both private guests
returned fresh exact 37-byte local reports, and a further source report was
published after the drill guest comparison. Native plan/submission/execution
correlation, current protected membership, private guests/bucket, original roles,
replica freshness, normal precheck, separate byte-checked archives and exact
empty inventory/state all passed. All six corruptions of copies of actual proofs
were rejected; originals were unchanged. [Native receipt](tests/native_run_receipt.json)
and [negative cases](tests/negative_actual_proofs.json) retain reviewed results.

## Repairs and limits

The initial native sequencer exited 5 at a read-only source proof parse. The
same lab resumed and exited 0 after a response-shape repair; no provisioning
or native transition was repeated. Supplementary native reads retained source
VNIC/bucket responses and concurrent primary proof. The first final qualifier
wrapper invocation then failed Bash parsing; its quoting and the smoke wrapper
syntax selection were repaired. Final smoke and read-only A3 passed without
another cloud run. [Bugs](sprint_E.7_bugs.md) retains both failures.

The expected design red unit check failed before the publisher module existed.
Unchanged native initialization and mocked-topology checks are reused from their
linked logs against unchanged source; the deployed publisher's exact source
hashes are retained in [qualification](tests/deployed_publisher_qualification.json).
No human usability, continuous application availability, production recovery
objective, guest read-denial probe or clock calibration is inferred.

## Reproduce the checks

The [test profile](../../docs/test-profile.md#e7-unattended-bucket-proof-drill-qualification)
and [accepted specification](sprint_E.7_design.md#exact-qualification-selectors)
own selection. The transition smoke checks pinned native prerequisites. Marker
smoke checks the current native stage extraction and each wrapper's syntax.
The Python suite uses temporary local files and synthetic report metadata;
Terraform uses mocked OCI resources, including the default-off invariant.

```bash
cd "$(git rev-parse --show-toplevel)"
bash tests/smoke/test_transitions.sh
bash tests/smoke/test_marker.sh
python3 -B tests/unit/test_marker_reports.py
bash tests/unit/test_recovery.sh
```

Expected: PASS messages, two Python methods OK, three mocked Terraform runs
passed. Real integration additionally requires the approved runtime preparation
in the [walkthrough](sprint_E.7_increment_demo.md#optional-unattended-execution).
It executes the sixteen native stages and exact teardown. Do not start a fresh
lab to recheck existing receipts.

### Read-only final qualification

Set E7_NATIVE_EVIDENCE to this completed run's protected raw directory printed
by the walkthrough. The shell wrapper calls the native receipt checker; it
makes no OCI request. The negative checker copies local evidence into a private
temporary directory, changes one report field at a time and requires rejection.
The timing calculator reads native execution/group and proof timestamps only.

```bash
read -r -p 'Completed protected native evidence directory: ' E7_NATIVE_EVIDENCE
export E7_NATIVE_EVIDENCE
bash tests/integration/check-drill.sh
python3 -B tests/integration/drill_negative_evidence.py "$E7_NATIVE_EVIDENCE"
python3 -B tests/integration/drill_timing.py "$E7_NATIVE_EVIDENCE"
```

Expected: complete native qualification PASS, six REJECTED corruptions, and
separately labeled UTC timing calculations. [Native session history](tests/native_session_history.log)
retains the initial failure and completed resume.

## Observed timing and limits

The [complete calculations](tests/timing_breakdown.json) preserve source UTC
precision. Start Drill timestamp duration was 229.164 seconds versus OCI's
242-second field. Stop Drill timestamp duration was 289.895 seconds versus
its 291-second field. Their discrepancy is unexplained; neither field is
silently substituted for the other. Local submission-to-native-start was
15.861 seconds for Start and 3.591 seconds for Stop, with one-second local
submission precision.

Native launch completed 207.548 seconds after Start Drill start. First accepted
primary/drill object creation occurred at 1.094 and 189.443 seconds. Both exact
comparisons completed after 255.274353 seconds from native start and
271.135353 seconds from local submission. Publication, bucket availability and
local observation are separate: the drill object's creation-to-acceptance gap
was 65.831353 seconds, including waiting for native completion and placement
checks. An additional exact primary object was created at 22:06:11.689 UTC,
after the drill-data comparison, and accepted at 22:07:19.767343 UTC, before
Stop Drill started. Cross-clock observations are not calibrated latency tests.

Temporary resource removal was confirmed 325.409 seconds after native Stop
Drill start, normal readiness at 377.409 seconds, and final empty teardown at
22:25:30 UTC. Archival and teardown after readiness took 629 seconds. Whole
journey: 2157 seconds, including initial provisioning/replication and repair.

### Native groups and gaps

Start Drill: timestamp durations and preceding gaps, in seconds.

Prechecks - Built In: 22.477 elapsed, OCI field 22, preceding gap 8.848.

Volume Groups - Restore for Start Drill: 79.85 elapsed, OCI field 79, preceding gap 9.791.

Compute Instances - Launch: 73.755 elapsed, OCI field 73, preceding gap 12.827.

After the final group: 21.616 seconds. Full group/edge gaps: 53.082 seconds.

Stop Drill: timestamp durations and preceding gaps, in seconds.

Prechecks - Built In: 14.793 elapsed, OCI field 14, preceding gap 11.195.

Compute Instances - Stop: 11.16 elapsed, OCI field 11, preceding gap 18.172.

Compute Instances - Terminate: 83.559 elapsed, OCI field 83, preceding gap 20.434.

Compute Instances - Remove from DR Protection Group: 18.174 elapsed, OCI field 18, preceding gap 9.035.

Volume Groups - Terminate: 14.684 elapsed, OCI field 14, preceding gap 13.952.

Volume Groups - Remove from DR Protection Group: 11.122 elapsed, OCI field 11, preceding gap 17.192.

After the final group: 46.423 seconds. Full group/edge gaps: 136.403 seconds.

Start's gaps through launch total 31.466 seconds. Native gap causes are not
established. [Assessment](sprint_E.7_validation_assessment.md) explains what the
measurements support and what remains uncertain.

## Artifacts

[test_run_A1_smoke_20261206_214820.log](test_run_A1_smoke_20261206_214820.log) records the observed scoped check output.

[test_run_A1_smoke_marker_20261206_214926.log](test_run_A1_smoke_marker_20261206_214926.log) records the observed scoped check output.

[test_run_A1_smoke_marker_final_20261206_215337.log](test_run_A1_smoke_marker_final_20261206_215337.log) records the observed scoped check output.

[test_run_A1_smoke_marker_qualified_20261206_222422.log](test_run_A1_smoke_marker_qualified_20261206_222422.log) records the observed scoped check output.

[test_run_A1_smoke_wrapper_fix_20261206_222606.log](test_run_A1_smoke_wrapper_fix_20261206_222606.log) records the observed scoped check output.

[test_run_A2_unit_20261206_214845.log](test_run_A2_unit_20261206_214845.log) records the observed scoped check output.

[test_run_A2_unit_final_20261206_215337.log](test_run_A2_unit_final_20261206_215337.log) records the observed scoped check output.

[test_run_A2_unit_topology_20261206_214908.log](test_run_A2_unit_topology_20261206_214908.log) records the observed scoped check output.

[test_run_A3_integration_20261206_222548.log](test_run_A3_integration_20261206_222548.log) records the retained wrapper failure.

[test_run_A3_integration_20261206_222606.log](test_run_A3_integration_20261206_222606.log) records the observed scoped check output.

[Expected red unit check](tests/design_red_unit.log), [native receipt](tests/native_run_receipt.json),
[native session history](tests/native_session_history.log), [timing](tests/timing_breakdown.json),
[actual-proof corruptions](tests/negative_actual_proofs.json), [deployed publisher](tests/deployed_publisher_qualification.json),
[initial source checkpoint](tests/source_checkpoint.json) and [policy review](tests/inherited_policy_review.json)
are sanitized shared evidence. Sensitive raw responses, fixture, IDs, state,
saved plans and original stage logs remain private. Presentation and final
documentation qualification are linked from the [handover](sprint_E.7_handover.md)
and [audit](sprint_E.7_documentation_audit.md).
