# Sprint E.2 test results

<a id="latest-formal-attempt-5--cleanup-pending"></a>
<a id="current-verified-recovery-and-formal-retry--2026-12-05"></a>
<a id="native-diagnostic-continuation--2026-12-05-0734-utc"></a>
<a id="current-outcome--2026-12-05"></a>
<a id="current-acceptance-trace-for-pbi-031"></a>
<a id="current-authorized-execution--2026-12-05"></a>

## Current gate outcome

E.2 and assigned PBI-031 are Done after verified gates, live handover and
Phase 5 material acceptance. Recorded mode remains YOLO. All required gates passed on unchanged source: A1 smoke,
A2 unit, original whole-command A3, full B1 smoke, full B2 unit and both B3 live
selections. No selector or acceptance criterion was dropped. Current method is
2.6.1 at 54556d07243e0d6a71c5bd598e47136d7b8e14a0, adopted by external project
commit 12eba28 with unchanged product/test hashes.

A3 attempt 5 exited 0 with exact cleanup at 08:29:21 UTC. E.1 B3 exited 0 after
exact guest output and cleanup at 08:44:27 UTC. Final E.2 B3 exited 0 at
09:05:01 UTC, with exact cleanup verified at 09:04:59 UTC. Its
[independent receipt](tests/B3_E2_receipt_20261205.json) verifies every PBI-031
criterion, original exit, [] baseline equality, zero Terraform objects and
unchanged source hashes. The [live gate log](tests/test_run_B3_integration_E2_20261205_084534.log)
retains actual stage times.

The actual developer-led live review started at 08:45:34 UTC after fresh
preflight and an unattended technical rehearsal. The developer inspected actual
native plan, private placement, strict newer sync, source state, activation
lineage, exact boot attachment, recovered 37-byte marker and final cleanup in
this chat. The [live ledger](tests/live_handover_observations_20261205.json)
and [handover](sprint_E.2_handover.md) record actions and the opportunity for
inspection/questions/repeats. No Product Owner response or satisfaction is
invented. Final handover material QA, P8 and Phase 5 summary/traceability passed.
Canonical closure is recorded; the coherent local completion commit is the
durable publication marker. The earlier running narrative is
[retained here](tests/quality_running_snapshot_20261205_090510.txt).

## Exact gate selections

The [design](sprint_E.2_design.md#testing-strategy) owns SM-1, UT-1 through
UT-5, IT-1/IT-2 and their traceability. The [test profile](../../docs/test-profile.md#regression-and-review)
maps generic gates to these native commands; no sample tests/run.sh wrapper
or reduced regression scope is substituted.

1. A1: `bash tests/smoke/test_e2.sh`, including E.1 smoke, native format/validate,
   runner syntax/help and Python in-memory compilation.
2. A2: `terraform -chdir=infra/lab test -filter=tests/replication.tftest.hcl -no-color`,
   `python3 -B tests/unit/test_e2_guard.py`, `python3 -B tests/unit/test_e2_plan.py`
   and `bash tests/unit/test_e2_lifecycle.sh`.
3. A3: `bash tests/integration/run-e2.sh --fixture "$E2_FIXTURE" --execute`.
4. B1: `bash tests/smoke/test_e2.sh`, including E.1 smoke.
5. B2: `terraform -chdir=infra/lab test -no-color` (both Terraform files),
   both E.1/E.2 Python guard suites, the E.2 saved-plan suite and both Bash
   lifecycle suites, using the exact paths above and their E.1 counterparts.
6. B3: `bash tests/integration/run-e1.sh --fixture "$E2_FIXTURE" --runs 1`
   and the E.2 --execute selection, with exact cleanup between exercises.

The protected fixture is staged as described in the [operating guide](user_manual.md#stage-a-protected-fixture).
Existing PO authorization covers the scoped deployment, retries and cleanup.
Native API actions stay in the approved disposable child, Frankfurt AD-1/AD-2,
with private networking and the inherited active Security Zone. The recipe
lacks the conditional public-subnet-denial policy, so that probe is explicitly
recorded as absent; private placement remains mandatory and verified.

## Acceptance trace for PBI-031

[PBI-031](../../BACKLOG.md#pbi-031-validate-cross-ad-volume-group-replication-and-activation)
owns acceptance. The [native runner](../../tests/integration/run-e2.sh)
implements the journey through e2_verify/e2_cleanup, while
[e2_guard.py](../../tests/integration/e2_guard.py) validates native identities,
precision-preserving freshness and allowed saved-plan actions. Terraform owns
source provisioning and teardown, including native replication-disable before
destroy; OCI Block Volume owns activation and Compute owns the temporary VM.
These checks support the accepted [native architecture](../../docs/architecture.md#native-technology-responsibilities).

UT-1 covers storage-only cross-AD planning, no FSDR resources, outputs and the
cleanup-only replication flags. UT-2 preserves E.1 defaults, private placement,
inherited-zone protection and invalid-input handling. UT-3/UT-4 cover evidence
and exact saved-plan identity/action restrictions. UT-5 covers lifecycle,
source samples, native launch arguments, exact-marker mismatch, stale sync,
explicit-execution refusal and cleanup. Synthetic responses are unit evidence;
only actual IT-1/IT-2 exercise the cloud.

The [attempt-4 receipt](tests/A3_attempt4_receipt_20261205.json) independently
verifies every native recovery criterion and exact resumed cleanup. Its source
marker completed at 07:46:35 UTC; newer sync, AVAILABLE activation with one
verified boot member, private attached standby and exact guest output passed.
All three source samples were RUNNING. Launcher interruption lost the original
whole-command exit during source destroy, so it remains an interrupted gate,
with cleanup reconciliation verified at 08:07:57 UTC, exact [] inventories and
zero Terraform resources. No original exit 0 is invented.

Attempt 5 repeats the unchanged native journey for a whole-command result.
Marker completion 08:15:46.682852 UTC precedes native sync 08:16:23 UTC.
Activation/boot identity, private placement, exact recovered bytes and all
three source observations passed. The current receipt additionally verifies
the original exit 0 and exact cleanup at 08:29:21 UTC. Full integration
regression subsequently passed; the final current export native check passed. FSDR crash failover
remains E.3 scope; sampled RUNNING states do not prove uninterrupted guest
availability or a production recovery SLO.

## Failed attempts and repairs

The [bug record](sprint_E.2_bugs.md) owns the detailed failures and corrections.
Attempt 1 passed source smoke but failed marker write because ocarun lacked
passwordless sudo. The correction writes and reads /var/tmp/oci-lab-e2-marker
as that same command user, retaining umask 077 and sync. Expected-red unit
assertions preceded the repair; actual source and recovered reads subsequently
passed without sudoers changes.

First-run cleanup exposed provider 9.15.0's 409 replication-enabled group
delete prerequisite. An empty-member update returned 400. Exact-owned native
reconciliation preserving the sole boot member disabled replication; guarded
cleanup then restored the baseline. The repeatable repair uses Terraform's
native replica-deletion/preserve flags and a saved-plan guard allowing only
that same group update. Attempts 2 and 3 subsequently completed automatic
teardown without manual source lifecycle replacement.

Attempt 2 proved newer sync and native activation, but OCI CLI 3.63.0 rejected
--create-vnic-details before a launch request. The actual captured launch
arguments now pass the installed CLI's help-only parser with --subnet-id and
--assign-public-ip false. Fresh A1/A2 passed and later live runs verified the
private VM and exact activated boot attachment.

Attempt 3 timed out on recovered-marker Run Command; native plugin details
reported INVALID with a local Unix socket connection-refused error. Source
plugin was RUNNING. Automatic cleanup restored exact empty inventories. Root
cause remains unproved. Unchanged attempts 4 and 5 returned exact recovered
markers without plugin mutation, showing that the symptom is intermittent;
no reset repair or reliability guarantee is claimed.

Initial native instance-update execution was rejected by the environment,
including help. Explicit environment escalation later admitted help and a
bounded exact-owned standby diagnostic observer. Its early attempt-4 plugin
get returned 400 plugin not present and it stopped before capture/reset.
No alternate execution path bypassed an unresolved rejection. No agent reset
was used in either successful marker read. The earlier attempt-3 console
excerpt was retrieved without explicit offset/length and cannot locate a boot
stall; its temporary cloud history was deleted. Raw responses remain private.

The launcher interrupted attempt 4 during source teardown after marker success.
Process inventory established no live runner/Terraform before stale empty lock
reconciliation and guarded cleanup-only resume. A detached supervisor now
retains actual native runner exits across chat continuation and gates later
selections on those results. No separate PO phase/deployment approval was
created by earlier saved runner requests.

## Flaky failures

A3 attempt 3's standby Run Command timed out with a native plugin socket refusal.
Unchanged attempts 4 and 5 later returned exact recovered markers without reset;
attempt 5 also passed the full original command and cleanup. The same final B3
source recovered exact bytes on exercise 6. This is documented as intermittent
under the canonical failure-classification rule; no proven root cause or isolated
agent repair is claimed. No acceptance criterion is waived. E.1 B3's initial
ACCEPTED/INVALID observations were a delay within a run that ultimately passed,
not an additional completed gate failure. Exercise 6 subsequently passed original exit 0 and exact cleanup at
09:04:59 UTC.

## Evidence and verification limits

The [walkthrough](sprint_E.2_increment_demo.md) inspection commands were
[executed against actual retained evidence](tests/walkthrough_inspection_20261205_081633.log):
timestamps, three source states and exact marker/baseline comparisons all exited
0. This verifies copyable guidance, not a new live gate. The
[native PowerPoint inspection](tests/native_presentation_inspection_20261205.json)
verifies actual open and shared title-geometry propagation on a private test
copy; the canonical draft hash is unchanged. The [presentation receipt](tests/handover_presentation_validation_20261205.json)
records all static renders, notes and package/import checks. Final outcome material updates, technical rehearsal and actual live
developer-led handover passed. Native deck inspection is not the product handover.

Public artifacts contain sanitized outcomes and source hashes. Fixture, API
responses, native plans/state and operator logs stay in protected temporary
storage. The [same-day cost calculation](tests/cost_scope_update_20261205.json)
uses conservative unchanged resource/runtime assumptions for six total E.2
exercises including regression plus one E.1 exercise: approximately USD 0.695,
rounded USD 1 planning. This is not actual billing or a PO-imposed hard cap.
No source technology, public-network access or acceptance substitution was
introduced. No remote write occurred and no session-history archive rule applies.

## Artifacts

Latest applicable local green gates:

- [A1 smoke](tests/test_run_A1_smoke_20261205_002646.log).
- [A2 unit](tests/test_run_A2_unit_20261205_002646.log).
- [Attempt-4 native recovery and reconciled cleanup](tests/A3_attempt4_receipt_20261205.json).
- [Attempt-5 native receipt](tests/A3_attempt5_receipt_20261205.json).
- [Detached A3/B1/B2/E.1 quality pipeline](tests/qualified_pipeline_20261205.json).
- [E.1 regression receipt PASS](tests/B3_E1_receipt_20261205.json).
- [Final E.2 B3 live gate PASS](tests/test_run_B3_integration_E2_20261205_084534.log).
- [Fresh handover preflight](tests/handover_preflight_20261205_084444.log).
- [Contemporaneous live handover observations](tests/live_handover_observations_20261205.json).
- [B1 smoke regression PASS](tests/test_run_B1_smoke_20261205_082921.log).
- [B2 full unit regression PASS](tests/test_run_B2_unit_20261205_082942.log).
- [B3 E.1 live selection PASS](tests/test_run_B3_integration_E1_20261205_082948.log).
- [Native diagnostic scope and bounds](tests/native_diagnostic_scope_20261205.json).

Retained gate/development execution logs (each file records its actual status;
filenames alone do not imply a pass):

- [test_run_A1_smoke_20261204_231147.log](tests/test_run_A1_smoke_20261204_231147.log).
- [test_run_A1_smoke_20261204_231953.log](tests/test_run_A1_smoke_20261204_231953.log).
- [test_run_A1_smoke_20261204_233502.log](tests/test_run_A1_smoke_20261204_233502.log).
- [test_run_A1_smoke_20261204_235107.log](tests/test_run_A1_smoke_20261204_235107.log).
- [test_run_A1_smoke_20261205_000109.log](tests/test_run_A1_smoke_20261205_000109.log).
- [test_run_A1_smoke_20261205_000943.log](tests/test_run_A1_smoke_20261205_000943.log).
- [test_run_A1_smoke_20261205_001038.log](tests/test_run_A1_smoke_20261205_001038.log).
- [test_run_A1_smoke_20261205_001149.log](tests/test_run_A1_smoke_20261205_001149.log).
- [test_run_A1_smoke_20261205_002646.log](tests/test_run_A1_smoke_20261205_002646.log).
- [test_run_A2_unit_20261204_231147.log](tests/test_run_A2_unit_20261204_231147.log).
- [test_run_A2_unit_20261204_231953.log](tests/test_run_A2_unit_20261204_231953.log).
- [test_run_A2_unit_20261204_233605.log](tests/test_run_A2_unit_20261204_233605.log).
- [test_run_A2_unit_20261204_235107.log](tests/test_run_A2_unit_20261204_235107.log).
- [test_run_A2_unit_20261205_000109.log](tests/test_run_A2_unit_20261205_000109.log).
- [test_run_A2_unit_20261205_001038.log](tests/test_run_A2_unit_20261205_001038.log).
- [test_run_A2_unit_20261205_001149.log](tests/test_run_A2_unit_20261205_001149.log).
- [test_run_A2_unit_20261205_002646.log](tests/test_run_A2_unit_20261205_002646.log).
- [test_run_A3_integration_20261204_235217.log](tests/test_run_A3_integration_20261204_235217.log).
- [test_run_A3_integration_20261205_001303.log](tests/test_run_A3_integration_20261205_001303.log).
- [test_run_A3_integration_20261205_003112.log](tests/test_run_A3_integration_20261205_003112.log).
- [test_run_A3_integration_20261205_073552.log](tests/test_run_A3_integration_20261205_073552.log).
- [test_run_A3_integration_20261205_080855.log](tests/test_run_A3_integration_20261205_080855.log).
- [test_run_compatibility_20261204_231147.log](tests/test_run_compatibility_20261204_231147.log).
- [test_run_compatibility_20261204_231953.log](tests/test_run_compatibility_20261204_231953.log).
- [test_run_compatibility_20261204_233947.log](tests/test_run_compatibility_20261204_233947.log).
- [test_run_compatibility_20261205_001038.log](tests/test_run_compatibility_20261205_001038.log).
- [test_run_compatibility_20261205_001149.log](tests/test_run_compatibility_20261205_001149.log).

Expected-red, parser, native-plan, price, documentation-check and presentation
receipts remain under [tests](tests/). The [archived narrative](tests/test_record_history_20261205_082804.txt)
preserves the earlier observations verbatim with their original-location path
context. Current gate decisions are above and in the live pipeline pointers.

## Historical narrative anchors

Legacy links below resolve to this consolidated account. Consult the current
outcome and the retained history rather than applying old permission requests
or running-state snapshots as new requirements.

<a id="access-and-diagnostic-limits"></a>
<a id="artifacts--current-outcome"></a>
<a id="historical-runner-resume-qualification-snapshot"></a>
<a id="historical-acceptance-trace-before-live-execution"></a>
<a id="artifacts--current-runner-resume"></a>
<a id="results"></a>
<a id="acceptance-coverage"></a>
<a id="yolo-resume-verification--2026-12-05-local-date"></a>
<a id="artifacts--resume"></a>
<a id="artifacts--current-authorized-execution"></a>
<a id="marker-privilege-correction-and-current-cleanup--2026-12-05"></a>
<a id="artifacts--privilege-correction"></a>
<a id="cleanup-reconciliation--2026-12-05"></a>
<a id="native-teardown-correction-and-clean-retry--2026-12-05"></a>
<a id="artifacts--native-teardown-correction"></a>
<a id="marker-verified-and-native-disable-plan-audit--2026-12-05"></a>
<a id="artifacts--current-wait-and-audit"></a>
<a id="native-activation-verified-installed-cli-launch-repaired--2026-12-05"></a>
<a id="third-live-attempt-after-verified-cleanup--2026-12-05"></a>
<a id="private-standby-boot-verified--third-attempt"></a>
<a id="standby-plugin-diagnosis-on-attempt-3"></a>
