# E.5 test execution

## Result

A1 smoke passed with the pinned provider. All 22 unattended native stages and the additional recovery/checkpoint blocks passed syntax checks. A2 passed six tests, including wrong owner/peer/role/state/execution correlation and native saved-plan Boolean/string false with public/foreign/extra-resource rejection. A3 passed the fresh crash-only native journey and exact teardown. All assigned acceptance signals passed; no generic YOLO threshold exception or flaky-test deferral was used. B1/B2/B3 were skipped under Regression none.

Two local coordinator stops and one source-agent native reboot were recovered within the same lab. [Bugs](sprint_E.5_bugs.md) records original results and repairs. Native Failover and return each executed once. The historical E.4.1 complete-journey selector also remained compatible; [receipt](tests/checker_compatibility.json) identifies that historical source and its narrow claim, separate from fresh E.5 acceptance.

## Exact selection and reproduction

The existing smoke script validates Terraform and native CLI prerequisites. The driver check extracts and syntax-checks the published native blocks without deployment. The unit suite checks trust boundaries using synthetic native responses/plans. From the Git-discovered checkout root, the local selections are:

```bash
bash tests/smoke/test_transitions.sh
bash infra/lab/unattended-crash.sh --check
python3 -B tests/unit/test_transition_evidence.py
```

Expected results are smoke PASS, 22 checked stages and six passing tests. The [manual](user_manual.md) and [walkthrough](sprint_E.5_increment_demo.md) explain the live driver and protected runtime inputs before invocation. A3 used `bash infra/lab/unattended-crash.sh --execute` once, with scoped repair/resume in the same state.

The native evidence checker performs no OCI mutation. Set E5_NATIVE_EVIDENCE to this run’s actual protected completed evidence directory, then inspect the saved native responses with this exact crash subset:

```bash
python3 -B tests/integration/transition_evidence.py journey "$E5_NATIVE_EVIDENCE" --crash-only
```

Expected output is PASS for crash failover, distinct-data return, restored protection, archive and exact teardown. The checker verifies actual plans/executions, private guests, source/recovered/returned command bytes, owned peer roles, boot lineage and strict replica freshness. [Negative qualification](tests/negative_evidence_checks.json) rejected nine isolated corruptions of copies, including foreign owner, wrong plan, wrong markers, public endpoint, wrong boot, equal replica timestamp, extra final resource and truncated archive. Original raw evidence was unchanged. These are offline evidence checks, not nine extra cloud experiments.

## Observed outcome and timing

Source/recovered bytes: 37. Distinct post-crash/returned bytes: 44. Native executions: six successful, with one Failover and one return Switchover. Archive: 36 objects and 239651 verified bytes. Final inventory: zero identities, equal to the initial baseline. Final managed state: zero. Inherited zone unchanged; lock released.

**Live start to recovered guest:** 29 min 42 s.

**Source STOP to recovered guest:** 7 min 40 s.

**Return submission to verified original-AD guest:** 10 min 23 s.

**Return submission to restored protection:** 14 min 49 s.

**Return preparation to restored protection:** 27 min 34 s.

**Archive through exact teardown:** 10 min 15 s.

**Whole native journey including cleanup:** 1 h 7 min 35 s.

### Crash recovery timing breakdown

The historical run started the source STOP clock at 17:55:33 UTC. FSDR created the Failover execution at 17:55:41.792, started it at 17:55:55.236 and ended it at 17:59:00.807. Native execution took 185.571 s. The volume-group failover and Compute launch groups reported 76 s and 71 s respectively. [Native journey](tests/native_journey.json) · [Crash checkpoint](tests/crash_recovery_checkpoint.json)

The run confirmed the recovered VM was RUNNING before creating the OCI Run Command marker read at 17:59:20.652 UTC. The terminal execution receipt recorded SUCCEEDED with a last update at 18:03:04.924, giving 224.272 s from command creation to the success update. The byte comparison completed by 18:03:13, for 460 s from source STOP. These measurements come from the retained native `failover-final.json`, `recovered-instance.json`, `read-command.json`, `read-execution.json`, and the UTC checkpoint files. The command receipt does not identify which part of the Run Command path consumed that wait. [Stage log](tests/native_progress.log#L20) · [Walkthrough stages 10–13](sprint_E.5_increment_demo.md#stage-10-stop-the-source-and-execute-failover)

## Artifacts

[Final gate receipts](tests/final_gate_receipts.json), [destroy-plan review](tests/destroy_plan_review.json), [documentation repair](tests/documentation_guard_repair.json), [final documentation checks](tests/final_documentation_checks.json), [presentation notes](tests/notes_verification.json), [closure receipt](tests/closure_receipt.json) and [scoped index review](tests/scoped_index_review.json) complete the verification and closure record.

[test_run_A1_driver_20261206_173302.log](test_run_A1_driver_20261206_173302.log)

[test_run_A1_driver_20261206_173646.log](test_run_A1_driver_20261206_173646.log)

[test_run_A1_driver_20261206_184237.log](test_run_A1_driver_20261206_184237.log)

[test_run_A1_smoke_20261206_173238.log](test_run_A1_smoke_20261206_173238.log)

[test_run_A2_unit_20261206_173303.log](test_run_A2_unit_20261206_173303.log)

[test_run_A2_unit_20261206_173647.log](test_run_A2_unit_20261206_173647.log)

[test_run_A2_unit_20261206_184237.log](test_run_A2_unit_20261206_184237.log)

[test_run_A3_integration_20261206_173331.log](test_run_A3_integration_20261206_173331.log)

[test_run_A3_integration_20261206_184238.log](test_run_A3_integration_20261206_184238.log)

[Local gate receipts](tests/local_gates.json), [repair gate receipts](tests/local_repair_gates.json), [native journey](tests/native_journey.json), [native progress](tests/native_progress.log), [source provenance](tests/source_provenance.json), [queued refinements](tests/queued_stage_refinements.json), [create plan](tests/create_plan_review.json), [source agent diagnostic](tests/source_agent_diagnostic.json), [agent recovery](tests/source_agent_recovery.json), [freshness hold](tests/readiness_hold.json), [crash checkpoint](tests/crash_recovery_checkpoint.json), [reverse write](tests/reverse_write_checkpoint.json), [return guest](tests/return_guest_checkpoint.json), [restored protection](tests/restored_protection_checkpoint.json), [archive/ledger review](tests/archive_and_ledger_review.json), [checkpoint restoration](tests/checkpoint_restore.json) and [negative evidence checks](tests/negative_evidence_checks.json) retain sanitized results. Raw state, fixture, native IDs, logs and receipts remain protected outside Git.

## Manual walkthrough preparation review — 2026-12-06

The Product Owner intends to execute the E.5 native walkthrough directly.
The [followability review](tests/walkthrough_followability_review.json) records
local validation of preparation, the 22 ordered native stages, expected results,
cleanup/failure guidance and companion-document navigation. The optional
unattended driver still extracts and syntax-checks all 22 main stages; the
then-existing operator adapter compiled all 23 steps without a cloud call;
that redundant adapter has since been removed.
Six evidence-validator unit tests passed.

Only main stage 17 differs from the original executed-stage hashes: its native
plan-state expression now treats lifecycle ACTIVE with substate NONE (or absent)
as ready, while preserving NEEDS_REFRESH/NEEDS_VERIFICATION. Six local jq cases
cover ready, refresh, verify and non-active states. The then-existing operator adapter accepted the normalized expression and was
later removed with the redundant operator workflow.

The twenty-slide deck’s native journey and results retain their original review.
The later [roadmap cleanup](tests/presentation_roadmap_cleanup.json) changes only
slide 18 and its notes to remove duplicate operator follow-ups; all other parts
are byte-identical to the retained qualification and visual-review evidence. Its native journey excerpts map to walkthrough stages
1–22. Historical results and roadmap are explicitly scoped as the original E.5
snapshot. Package integrity and slide/notes structure were checked again; no
fresh render or native PowerPoint opening is claimed. No cloud execution,
Product Owner reproduction or new handover acceptance is claimed. The upcoming
manual run must record its own outcomes and assistance.
