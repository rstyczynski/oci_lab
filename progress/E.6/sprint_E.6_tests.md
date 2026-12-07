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

The **planned switchover to standby took 7 min 31 s (450.549 s)**. The **planned switchback to the original AD took 7 min 30 s (449.986 s)**. Both durations run from native OCI execution start to plan completion. From source VM stop completion, the plans finished in **5 min 57 s outward** and **6 min 03 s on return**.

**What the OCI plans did.** In plan order, the switchover spent 12 s on built-in prechecks, 51 s stopping the source VM, 77 s restoring the boot volume from the standby replica, and 71 s launching the destination VM. OCI then spent 80 s reversing volume replication and 28 s removing the old compute and volume group members from the protection group. The switchback spent 16 s, 44 s, 70 s, 79 s, 74 s and 44 s on those same steps. OCI time before, between and after those steps added 132 s outward and 123 s on return. Figures are rounded to the nearest second. The [timing evidence](tests/timing_breakdown.json) retains the exact values.

Recovery checkpoints below use the OCI **Compute Instances - Stop** group’s completion for each move.

**Outward.** Destination VM launch completed after **174.319 s (2 min 54 s)**, including **26.317 s** in OCI gaps. Exact guest data was verified after **about 447 s (7 min 27 s)**.

**Return.** Destination VM launch completed after **188.753 s (3 min 09 s)**, including **39.808 s** in OCI gaps. Exact guest data was verified after **about 470 s (7 min 50 s)**.

The gaps within the recovery window were **10.866 s outward / 17.852 s return** from the stop group ending to the volume-group restore starting, and **15.451 s outward / 21.956 s return** from the restore ending to VM launch starting. Across each complete native plan, gaps accounted for **131.815 s outward / 123.298 s return**, including the intervals before the first and after the last timestamped group. OCI’s timestamps establish the intervals. Internal activity during them is unknown. The [timing evidence](tests/timing_breakdown.json) lists each interval.

OCI’s separate duration field reported 463 s and 455 s. The later Run Command wait, from creation to the success update, was 41.034 s outward and 62.639 s on return. Local submission-to-guest timing was 556 s outward and 565 s on return. Return submission to restored protection took 708 s. Archive through teardown took 672 s, and the whole run took 4,537 s including initial agent recovery and freshness waits.

Guest verification uses a whole-second checkpoint captured after the exact byte comparison. The check ran after plan completion, so the first instant the guest could serve the data and application downtime remain unknown. The result covers one marker workload in one region and two ADs with coordinator recovery. Application consistency, continuous availability, independent human usability, production recovery objectives, invoice cost and the Lifecycle Architecture milestone remain outside the evidence.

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
