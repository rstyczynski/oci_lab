# Sprint E.7 — Setup

## Contract

The Product Owner explicitly authorized activation and execution on 2026-12-06. E.7 was Planned, no sprint was Progress, and PBI-037 is assigned only here. Activated using the pinned method's sprint-start procedure. Mode remains YOLO, Speed NORMAL, Time limit none, Test smoke/unit/integration, Regression none. The explicit invocation supersedes the older local requirement for the owner to edit status manually.

AGENTS, local policy and preferences, installed adapters and canonical manager/rules at method commit 34bcb07491218282e8c10ea0037832a0d086743d govern execution. Codex performs roles serially. Only E.7 and required shared product files may change. Existing uncommitted changes and session lock files are preserved. No method upgrade, remote push or unrelated cloud mutation is authorized. Sensitive fixtures, credentials, native responses and state remain in protected local storage. Exact token accounting is unavailable.

## Analysis at entry (historical)

[PBI-037](../../BACKLOG.md#pbi-037-validate-unattended-recovery-drill-and-stop-drill) requires one fresh private unattended Start Drill/Stop Drill journey, exact local marker reports from both live guests, native and verification timing, restored protection and exact teardown. [Walkthrough](sprint_E.7_increment_demo.md) contains the owner-approved bucket verification direction and an earlier Run Command sequence which is not yet qualified for E.7. [Manual](user_manual.md) identifies protected fixture prerequisites. E.6 implementation and test profile supply native provisioning, replication, log archival and cleanup patterns; E.4 supplies the native drill sequence. Prior runs do not qualify E.7.

## YOLO Mode Decisions

Retain the native Terraform/OCI ownership boundaries. Add only guest publication and read-only evidence checks; FSDR owns drill orchestration. Use the existing approved fixture and cost scope. Source marker creation must be restricted to the original AD and recovered guests must fail closed on missing local bytes. Require fresh bucket creation metadata after native drill start and compare independently discovered guest identities. Inspect access prerequisites before provisioning. No assumption of available IAM privileges or guest SDK is accepted as evidence.

## Entry checkpoint (historical)

Verify protected inputs and prerequisites, then complete accepted design/test specifications before implementation. These were pending at entry. The current [test record](sprint_E.7_tests.md) and [completion record](sprint_E.7_documentation.md) own final outcomes.
