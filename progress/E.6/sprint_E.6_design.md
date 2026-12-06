# E.6 design and test specification

Status: Accepted under YOLO

## PBI-035 design

[Setup](sprint_E.6_setup.md) defines the contract. The [17-stage walkthrough](sprint_E.6_increment_demo.md) owns the direct native operations and [manual](user_manual.md) owns execution entry points. Native feasibility follows the retained E.4/E.4.1 planned-transition evidence using the pinned OCI tools. E.6 must qualify its own fresh lab. The topology and technology boundaries in [architecture](../../docs/architecture.md) remain unchanged.

A small Bash sequencer extracts and syntax-checks the walkthrough stages, validates protected runtime inputs before acquiring the child lock, and runs each stage in one shell without operator input. Its private checkpoints preserve scalar context and functions. It stops on the original failure. Recovery inspects accepted native request IDs and resumes missing work in the same fixture/state/baseline. No separate operator workflow, new lifecycle controller or blind stage retry is introduced. Retain the prototype as an Elaboration experiment only.

Extend the existing read-only evidence checker with a mutually exclusive planned-only journey selection. It qualifies actual source/write/read correlations, fresh replica identities, exact byte comparisons, both native Switchovers and prechecks, private placement and current boot-volume membership, original roles, restored normal protection, archive byte sizes and exact teardown. Existing full and crash-only selections remain available. Distinct markers and UTC submission/guest/protection/cleanup boundaries are required.

### Testing Strategy

Test smoke/unit/integration and Regression none are unchanged. A1 selects `bash tests/smoke/test_transitions.sh` and `bash infra/lab/unattended-planned.sh --check` for pinned-provider readiness and all 17 native stage syntax checks, with no deployment. A2 selects `python3 -B tests/unit/test_transition_evidence.py` for wrong owner/peer/role/state/execution correlation and saved-plan rejection boundaries. Add a planned-selector dispatch test before its implementation and qualify rejection of corrupt saved evidence after the live run. Offline assertions cannot qualify cloud recovery.

A3 executes `bash infra/lab/unattended-planned.sh --execute` using the existing approved protected runtime fixture, then `python3 -B tests/integration/transition_evidence.py journey "$E6_NATIVE_EVIDENCE" --planned-only` on its actual completed evidence directory. Expect up to an hour or more for cloud setup, replication, both moves and cleanup; this is an estimate, with no sprint time limit. Every PBI acceptance signal must pass; a generic integration percentage cannot waive them. Skip Phase B entirely. Re-run affected checks after source/helper/trust-boundary changes; do not repeat expensive native mutations solely for unchanged documentation.

## Test Specification

SM-1 maps PBI-035 to native provider/CLI readiness, protected input validation and 17 syntax-valid noninteractive blocks. UT-1 maps PBI-035 to the six existing synthetic trust-boundary tests and one new planned-selector test: planned-only dispatch must avoid crash/drill requirements while rejecting incompatible selection. First establish a failing selector test, then implement it. Exact selectors are retained in new_tests.manifest; there is no project tests/run.sh.

IT-1 requires an empty approved private child, two ADs, covering inherited zone, confirmed cost estimate and exclusive lock. Execute all stages once: source flushed marker and newer standby replica; outward native precheck/Switchover and exact private standby guest; distinct destination write and newer reverse replica; return native precheck/Switchover and exact original-AD guest; original settled ACTIVE roles, fresh current opposite-AD replication, normal Switchover and Failover readiness; byte-verified native log archive, exact deletion ledger and saved destroy plan; empty managed state, initial/final inventory equality, inherited zone unchanged and lock released. Record service and UTC boundary timings. This maps UC-01/04/05/07 and PBI-035; no crash or drill experiment is selected.

## YOLO decisions

Self-approve this focused reuse of native operations. Preserve the existing protected fixture’s approved scope; use runtime configuration only. Keep failures and repairs visible, without inventing human feedback or independent usability. [Tests](sprint_E.6_tests.md) owns results; P9 requires the current walkthrough, matching rendered deck and actual handover record before closure.

## Construction review refinements

Before stages 10/12 began, add direct native current boot-volume membership
assertions to the queued walkthrough blocks. They expose the existing lineage
criterion for manual inspection without the read-only checker. No cloud mutation
or acceptance change is added. Stage 7 also documents the conditional same-source
native reboot branch for the observed INVALID local plugin socket. The original
accepted command remains in flight. [Queued-stage review](tests/queued_stage_review.json)
and [bug record](sprint_E.6_bugs.md) retain scope and observations.

## Evidence-checker quality refinement

UT-2 adds one complete synthetic planned-only journey and corruptions of native
execution correlation, marker bytes, private placement, boot lineage, strict
replica freshness, exact inventory, empty state and archive size. This tests the
new acceptance guard itself while the live guest dependency settles. It does
not supply live acceptance evidence. A2 now expects eight tests. The new helper
must accept the complete synthetic native schema and reject each corruption.
