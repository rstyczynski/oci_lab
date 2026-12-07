# E.7.2 design

Status: Accepted under YOLO

[Setup](sprint_E.7.2_setup.md) owns scope; [BUG-025](../../BUGS.md#bug-025) owns the defect; [architecture](../../docs/architecture.md#native-technology-responsibilities) owns native boundaries. [Implementation](sprint_E.7.2_implementation.md) records delivery and [tests](sprint_E.7.2_tests.md) owns results.

## Correction

Retain one observer-side, run-bound first source proof, including complete accepted object/body, original run boundary, expected bytes, source identity and AD. Validate through the existing marker validator. Its native object creation time is a conservative post-fsync checkpoint, not a measured write time. Keep that immutable snapshot across later identical reports and coordinator resumes; derive marker-written and marker-completed-at from it. Reject changed context/boundary, altered derived checkpoint, missing original proof when a derived checkpoint exists, and invalid bytes/identity/freshness. Do not repair missing proof by choosing a later report. A newly initialized run scans the existing native listing in creation order from its pre-provisioning boundary. The first valid accepted proof is pinned before replica polling.

Use a small maintained marker_checkpoint.py adapter for retention/validation only. Keep the guest publisher unchanged. Publish a current six-stage walkthrough based on the qualified E.7.1 native sequence; preserve historical files. Point unattended-drill.sh at it and remove the recorder's post-stage-1 timestamp reset. The current walkthrough skips source recollection when the retained proof exists and calls the same retention adapter. Guest proof verification after native Start remains separate and unchanged. FSDR/Terraform/OCI retain all lifecycle operations.

### Testing Strategy

Test unit; Regression none. Phase A selects the new Checkpoints unittest class in tests/unit/test_marker_reports.py, with existing report-validation cases included in that class by direct calls where relevant. No A1/A3 or Phase B. Python/temp files only, no OCI SDK/client or secrets; expected duration seconds. Existing cloud/deployment, Terraform topology and cleanup checks are excluded because neither deployment nor lifecycle commands change. Repeat affected checks if report validation, context/schema, runner extraction or proof selection changes. Retained native evidence keeps its historical qualification; it does not qualify a fresh run or establish faster recovery.

## Test Specification

UT-1: one actual local fsynced write, multiple identical synthetic uploads; checkpoint stays at first proof, replica sync between first and later proof passes, old sync fails. Assert file unchanged. UT-2: a fresh process resumes using retained source proof despite later accepted reports; context reset and run/VM/AD/bytes corruption fail closed. UT-3: missing original proof with an existing derived checkpoint, altered checkpoint and invalid initial proof fail closed. UT-4: fresh recovered guest proof remains independently required; reject wrong run/VM/AD/bytes and stale reports. UT-5: current runner extracts the six current stages, preserves the original boundary, and invokes retention before readiness; syntax-check extracted blocks. All trace to BUG-025/PBI-037. Exact selector: python3 -B tests/unit/test_marker_reports.py Checkpoints. Register it in the recovery component and sprint manifests. Verify red before implementation.

## YOLO decisions

Self-approved this bounded correction. Preserve the existing guest schema and service operations; use observer retention rather than a new publisher/control plane. Missing/corrupt original evidence requires restoring the original protected record or starting a genuinely new run; never fabricate the first proof. Current walkthrough is the successor; historical timing and evidence stay untouched.
