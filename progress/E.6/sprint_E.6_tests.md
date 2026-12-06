# E.6 test execution

## Outcome

A1 passed pinned-provider initialization, formatting/validation, native CLI readiness and all 17 main-stage syntax checks. All 24 published Bash blocks, including preparation and conditional recovery, passed syntax checks. A2 passed eight tests, including eight synthetic planned-evidence corruptions. A3 passed this fresh planned-only native journey and exact teardown. No generic YOLO threshold exception or flaky-test deferral was used. Regression none skipped all B gates.

The fresh E.6 lab completed both native planned Switchovers. The private standby guest returned all 37 source bytes; the private original-AD guest returned the distinct 52-byte value written after the outward move. Current boot lineage, original ACTIVE roles, strict replica freshness and both normal protection prechecks passed. All 50 native log objects (314872 bytes) were archived with verified sizes. Exact teardown restored the empty baseline, empty managed state, unchanged inherited zone and released lock.

The original main worker exited 0. Source-agent recovery and the read-only connection timeout remain in [bugs](sprint_E.6_bugs.md). These observations support one autonomous coordinator-led run with recorded repairs, without inferring an unassisted runner or independent-human result.

## Exact selection and reproduction

The [design](sprint_E.6_design.md#testing-strategy) owns coverage and the [test profile](../../docs/test-profile.md#e6-unattended-planned-qualification) maps native selectors. Smoke initializes the locked provider and checks CLI prerequisites. Driver --check extracts and syntax-checks the native blocks without cloud requests. Unit uses synthetic native responses. From the Git-discovered checkout root:

```bash
bash tests/smoke/test_transitions.sh
bash infra/lab/unattended-planned.sh --check
python3 -B tests/unit/test_transition_evidence.py
```

Expected results: native transition prerequisites PASS, 17 stages checked, eight tests OK. The [walkthrough](sprint_E.6_increment_demo.md#optional-unattended-execution) explains the sequencer before its --execute invocation. It uses approved OCI_CLI_PROFILE, OCI_LAB_SERVICE_NAME and OCI_LAB_FIXTURE runtime inputs. Actual raw responses remain protected outside Git.

The native checker performs no cloud mutation. Supply this completed run’s actual protected directory:

```bash
read -r -p 'Absolute path to completed protected E.6 evidence: ' E6_NATIVE_EVIDENCE
python3 -B tests/integration/transition_evidence.py journey "$E6_NATIVE_EVIDENCE" --planned-only
```

Expected output: PASS for planned outward/return, distinct exact data, private placement, restored protection, archive and exact teardown. The checker requires original native responses; no historical crash/drill records qualify this run. The complete synthetic planned fixture also passes without crash/drill files and rejects wrong execution plan, source bytes, public endpoint, wrong boot, equal replica time, residual inventory/state and truncated archive.

## Observed timing and limits

**Outward submission to verified guest:** 9 min 16 s.

**Return submission to verified guest:** 9 min 25 s.

**Return submission to restored protection:** 11 min 48 s.

**Archive through exact teardown:** 11 min 12 s.

**Whole native journey including recovery and cleanup:** 1 h 15 min 37 s.

Native Switchover start-to-end was 450.549 seconds outward and 449.986 seconds on return, excluding the later guest command service delay. OCI’s separate execution-duration-in-sec fields reported 463 and 455 seconds; their accounting differs from the timestamp subtraction and is retained without treating it as the same measure. Run Command creation-to-SUCCEEDED-update wait was 41.034 seconds outward and 62.639 seconds on return. Submission-to-exact-guest verification remains 556 and 565 seconds respectively and includes polling, metadata and byte comparison. These intervals are separate measurements; subtracting command wait from end-to-end time does not isolate native recovery. See [timing boundaries](tests/timing_breakdown.json). One marker workload in one region and two ADs establishes this observed native path with the retained coordinator recovery. It does not establish application consistency, continuous availability, independent human usability, production recovery objectives, invoice cost or the Lifecycle Architecture milestone.

## Artifacts

[Actual-evidence negative checks](tests/negative_evidence_checks.json) rejected ten corruptions of private copies; originals were unchanged. [Destroy-plan review](tests/destroy_plan_review.json), [archive/ledger review](tests/archive_and_ledger_review.json), [restored protection](tests/restored_protection_checkpoint.json), [return guest](tests/return_guest_checkpoint.json), [presentation qualification](tests/presentation_qualification.json) and [presentation validation](tests/presentation_validation.json) complete the verification record.

[Native journey](tests/native_journey.json), [native progress](tests/native_progress.log), [source diagnostic](tests/source_agent_diagnostic.json), [source recovery](tests/source_agent_recovery.json), [outward checkpoint](tests/outward_checkpoint.json), [distinct write](tests/distinct_write_checkpoint.json), [return-plan diagnostic](tests/return_plan_diagnostic.json), [create plan](tests/create_plan_review.json), [queued native checks](tests/queued_stage_review.json), [source provenance](tests/source_provenance.json), [all Bash syntax](tests/all_bash_syntax.json), [toolchain](tests/toolchain.json) and [native layout proof](tests/native_layout_proof.json) retain sanitized observations. Original OCI responses, IDs, logs, state/plans and auxiliary recovery-process results remain in protected external evidence.

[test_run_A1_driver_20261206_200154.log](test_run_A1_driver_20261206_200154.log)

[test_run_A1_driver_20261206_201621.log](test_run_A1_driver_20261206_201621.log)

[test_run_A1_driver_20261206_202325.log](test_run_A1_driver_20261206_202325.log)

[test_run_A1_smoke_20261206_200154.log](test_run_A1_smoke_20261206_200154.log)

[test_run_A2_unit_20261206_200154.log](test_run_A2_unit_20261206_200154.log)

[test_run_A2_unit_20261206_201621.log](test_run_A2_unit_20261206_201621.log)

[test_run_A3_integration_20261206_200156.log](test_run_A3_integration_20261206_200156.log)

[test_run_A3_negative_20261206_211902.log](test_run_A3_negative_20261206_211902.log)
