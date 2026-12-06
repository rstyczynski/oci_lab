# E.5 design and test specification

Status: Accepted under YOLO

## PBI-034 design

[Setup](sprint_E.5_setup.md) maps acceptance to the native services. The
[walkthrough](sprint_E.5_increment_demo.md) contains the complete 22-stage
crash-only sequence from [execution brief](execution_brief.md). Its source hash
and selected historical stage numbers are retained in
[provenance](tests/source_provenance.json). Current outcomes belong to this
sprint, not the source experiment. The [manual](user_manual.md) describes the
unattended entry point and recovery boundaries.

Native API feasibility is established by the corrected E.4.1 execution at the
pinned OCI provider revision. Terraform creates the thirteen owned managed
resources and destroys residual topology; native FSDR executes Failover and
return Switchover. Explicit native reconciliation restores reverse protection.
No workload lifecycle replacement or method work is planned.

A small Bash driver extracts and syntax-checks the walkthrough blocks before
acquiring a lock, validates protected inputs, sources the blocks in order and
saves checkpoints after successful stages. It stops on nonzero results.
Ambiguous operations require native request/inventory reconciliation before
resuming the missing command in the same state. Do not retry whole mutating
stages blindly. Poll the exact accepted request and use native readiness.
The normal Failover plan is read before Refresh; Verify occurs only when needed.

### Testing Strategy

Test remains smoke, unit, integration; Regression remains none. This is a
focused Elaboration experiment with native glue. Reuse accepted assertions for
unchanged trust boundaries; avoid artificial failing skeletons. Run A1 once
before A2; run the fresh A3 only after local qualification. Repeat affected
checks when source commands, helper logic, pins or trust boundaries change.
No Phase B regression group is selected.

A1 uses `bash tests/smoke/test_transitions.sh` plus
`bash infra/lab/unattended-crash.sh --check`. It verifies Terraform formatting,
pinned-provider validation and native runner syntax without deploying.
A2 uses `python3 -B tests/unit/test_transition_evidence.py` for successful and
rejected owner/peer/role/state/execution correlation. These offline checks do
not prove guest recovery. Estimated local runtime is under two minutes.

A3 runs `bash infra/lab/unattended-crash.sh --execute` with the approved runtime
environment and protected fixture. Qualify its raw evidence through the crash
subset of `tests/integration/transition_evidence.py`, including exact teardown.
Estimate 60–75 minutes live, with no sprint time limit. Do not launch drill or
planned-round-trip cases, and do not require their evidence for this subset.

## Test Specification

SM-1 covers PBI-034 native-command and provider readiness, including all 22
noninteractive stages and protected-input checks before lock acquisition.
UT-1 covers PBI-034 evidence trust boundaries through the five existing tests and the added saved-plan guard case,
including wrong owner, swapped/invalid roles, wrong peer, settling groups,
wrong execution identity/type/plan and nonterminal execution states.

IT-1 requires a fresh approved private child with two ADs, inherited zone and
confirmed estimate. Verify source stop, exact standby marker and private
placement; distinct post-crash bytes after return; boot lineage, original
ACTIVE roles and fresh AVAILABLE opposite-AD replication; successful normal
Failover readiness; verified native log archive and exact cleanup. UTC operation
boundaries measure time to guest, restored protection and teardown separately.
All of these are required; YOLO's generic integration threshold cannot waive
PBI-034 acceptance. This covers UC-01/02/05/06 and FR-01/02/03/06/07/08.

The [test record](sprint_E.5_tests.md) retains exact commands, timestamped logs,
failures and sanitized receipts. Raw evidence stays outside Git. P9 handover
must inspect this delivered journey and its limitations before closure.

The fold-in saved-plan unit case adds native string/Boolean false and rejects public true, foreign owner/scope, update actions, public subnet/bucket and extra resources. It was added after the observed pre-apply rejection; the accepted criterion and architecture are unchanged.
