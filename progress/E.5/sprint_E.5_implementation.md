# E.5 implementation and experiment

## PBI-034

The [design](sprint_E.5_design.md) produced a focused Elaboration experiment. The [complete native walkthrough](sprint_E.5_increment_demo.md) has 22 stages. The small [Bash driver](../../infra/lab/unattended-crash.sh) extracts and syntax-checks them, validates protected inputs, sources the native commands and checkpoints successful stages. Terraform owns initial topology/final residual destroy, FSDR owns transitions, Block Volume owns replication, Run Command owns guest operations and Object Storage owns native logs. No production recovery control plane or method change was introduced.

The [native checker](../../tests/integration/transition_evidence.py) adds `journey --crash-only` while preserving the complete-journey selector. The [six-test unit suite](../../tests/unit/test_transition_evidence.py) includes the observed saved-plan representation defect. Direct native lineage inspection was added to the queued walkthrough before that stage ran; the published main blocks exactly match this run’s executed blocks. The normal-plan preparation uses its actual lifecycle substate for conditional Refresh/Verify.

One fresh lab verified 37 source bytes in the standby AD, then 44 distinct post-crash bytes in the original AD. Original ACTIVE roles, fresh current protection and normal readiness passed. After 36 byte-checked archived logs, native identity ledgers and the exact saved destroy plan restored the empty baseline and released the lock. [Tests](sprint_E.5_tests.md) owns exact observations and [assessment](sprint_E.5_validation_assessment.md) owns conclusions.

## Repairs and YOLO decisions

[BUG-1 through BUG-4](sprint_E.5_bugs.md) retain the local guard/checkpoint repairs, the pre-execution substate correction and source-agent recovery. The coordinator resumed only missing work, kept the original state/baseline and accepted request, and used no operator input. The first representation rejection occurred before apply. The verified apply was not repeated, and native Failover/return were not repeated. The optional driver remains a thin native-command sequencer; its failure recovery is explicit in the walkthrough and manual.

Keep this prototype and its evidence as the Elaboration validation asset. No production-readiness or reliability claim follows. Future operator helpers and sprint artifacts remain outside this implementation; the known E.5.1 type guard needs qualification in its already planned work. No remote push is authorized or performed.

## Limits

This is one fresh private boot-volume marker workload in one region and two ADs, using Compute STOP to simulate loss. It establishes point-in-time native recovery and return under an autonomous coordinator, with the recorded repairs. It does not establish application consistency, continuous availability, independent human usability, production recovery objectives, invoice cost or the Lifecycle Architecture milestone. The source plugin socket failure’s underlying cause remains unproven.
