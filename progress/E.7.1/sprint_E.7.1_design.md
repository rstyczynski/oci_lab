# Sprint E.7.1 — Design

## PBI-037

Status: Accepted

YOLO design self-approved on 2026-12-07. The architecture question is whether the qualified private-bucket proof path supports one reproducible minimal Start Drill/Stop Drill exercise with distinct readiness, native-operation and verification measurements. End the experiment after exact proofs, normal readiness and exact teardown, or retain a resumable checkpoint on a specific blocker.

Reuse the E.7 Terraform topology, native FSDR plans/prechecks, local marker publisher and read-only bucket comparison. Source writes/fsyncs a unique marker on its boot volume; standby must sync after that checkpoint. The isolated guest reads the replicated local file. Instance principals can create proof objects; they cannot obtain marker bytes from the bucket. Match both reports to independently discovered VM identities, ADs, run and fresh service timestamps. Preserve private placement, scope lock, exact baseline and reviewed plan boundaries. Retain protected originals and sanitized receipts.

Deliver one shorter walkthrough containing the actual native operations and expected observations, an operating reference and the P9 presentation/handover. Preserve qualified setup and cleanup code, consolidate the journey into fewer chapters, and remove E.7 historical discussion and auxiliary negative-test directions. Native OCI and Terraform continue to own operations. Readiness polling logs only its deciding lifecycle/sync/checkpoint values, with UTC timestamps, within the original timeout. Do not retry an ambiguous submission without inspection.

### Testing Strategy

Test none; Regression none, unchanged. No production code change, test skeletons, separate suites, negative report mutations or Phase A/B gates. Acceptance is one fresh unattended live experiment plus document syntax/link and presentation review. Existing E.7 qualification is reuse evidence for unchanged setup, publisher and native operation code, not fresh E.7.1 acceptance. Each required live outcome must pass; an 80 percent integration threshold cannot waive this experiment criterion.

## Test Specification

The fresh live sequence maps PBI-037 to: approved empty/private setup and exact source proof; strictly newer standby sync; one Start Drill and exact fresh reports from primary and isolated standby; one Stop Drill, temporary inventory equality and normal protection precheck; native/proof archival and exact final inventory/state equality. Retain operation submission/native start/end, replica poll timestamps/deciding values and proof verification checkpoints. Timestamped execution history and a sanitized receipt own outcomes. No tests manifest is needed because no automated levels are selected.

## YOLO Mode Decisions

Keep scope and publisher behavior unchanged. Reuse qualified guards even where they lengthen executable appendices; shorten the main journey through consolidation, not by weakening deletion or data checks. Run one fresh experiment and use its actual outputs in the handover, avoiding repeated inference or cloud provisioning for editorial changes. See [setup](sprint_E.7.1_setup.md) and [walkthrough](sprint_E.7.1_increment_demo.md).
