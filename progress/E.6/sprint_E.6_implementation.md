# E.6 implementation and experiment

## PBI-035

The [design](sprint_E.6_design.md) delivers the [17-stage native walkthrough](sprint_E.6_increment_demo.md) and its optional [Bash sequencer](../../infra/lab/unattended-planned.sh). The sequencer validates protected inputs and source syntax, executes the published native blocks and saves private checkpoints. The [manual](user_manual.md) owns preparation and failure handling. Terraform owns topology/final residual destroy, FSDR both moves, Block Volume replication, Run Command guest bytes and Object Storage service logs. This is an Elaboration experiment, not a production recovery controller.

The [read-only checker](../../tests/integration/transition_evidence.py) adds mutually exclusive journey --planned-only while preserving full and crash-only selections. It checks native plan/submission/execution correlation, exact source/write/read bytes, current boot lineage/private placement, owned group roles, strict replica freshness, normal readiness, archive sizes and exact teardown. Eight [unit tests](../../tests/unit/test_transition_evidence.py) passed, including a complete synthetic planned fixture and eight corruptions. The selector test first failed before implementation as expected.

The fresh E.6 lab completed both native planned Switchovers. The private standby guest returned all 37 source bytes; the private original-AD guest returned the distinct 52-byte value written after the outward move. Current boot lineage, original ACTIVE roles, strict replica freshness and both normal protection prechecks passed. All 50 native log objects (314872 bytes) were archived with verified sizes. Exact teardown restored the empty baseline, empty managed state, unchanged inherited zone and released lock.

## Recovery and YOLO decisions

[BUG-1 and BUG-2](sprint_E.6_bugs.md) retain source plugin recovery and the read-only timeout. The original main worker completed with exit 0. An auxiliary plugin wait was stopped after exact source-command success; its interrupted result remains protected and was not substituted for the main worker result. No source write, plan creation or workload transition was duplicated. Complete original agent configuration was restored before the first move. Future stages received direct native boot-lineage and restored-configuration checks before they ran, recorded in [queued review](tests/queued_stage_review.json).

The accepted scope, fixture, ownership, baseline and state stayed consistent. No operator input, technology substitution, method change, remote push or later sprint activation occurred. [Tests](sprint_E.6_tests.md) owns qualification and [assessment](sprint_E.6_validation_assessment.md) owns conclusions.

## Retention and limits

Retain the native prototype and evidence for Elaboration. One marker workload in one region and two ADs establishes this observed native path with the retained coordinator recovery. It does not establish application consistency, continuous availability, independent human usability, production recovery objectives, invoice cost or the Lifecycle Architecture milestone.
