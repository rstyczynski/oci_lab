# Sprint E.7 — Design and test specification

## PBI-037

Status: Accepted

Accepted autonomously under the explicit YOLO invocation. [Setup](sprint_E.7_setup.md) owns the contract; [walkthrough](sprint_E.7_increment_demo.md) owns native operating steps; [test profile](../../docs/test-profile.md) owns selectors.

### Requirement Summary

Prove an isolated recovery drill without interrupting the original private guest. Verify exact bytes from both guests through fresh create-only bucket reports, then Stop Drill, normal protection readiness and exact teardown. Keep native durations distinct from publication/observation waits.

### Feasibility Analysis

OCI FSDR owns START_DRILL/STOP_DRILL and prechecks, Terraform owns the private topology, and Block Volume owns replication. OCI Object Storage accepts signed instance-principal PutObject requests. The existing regional service gateway provides service access. [IAM syntax](https://docs.oracle.com/en-us/iaas/Content/Identity/Concepts/policysyntax.htm), [object policy conditions](https://docs.oracle.com/en-us/iaas/Content/Identity/Concepts/commonpolicies.htm) and [instance principals](https://docs.oracle.com/en-us/iaas/Content/Security/Reference/compute_security.htm) define the permission boundary. Live API acceptance remains to be verified.

### Design Overview and Technical Specification

Add an opt-in marker publisher to the existing lab module, default off. Terraform supplies cloud-init metadata containing a root-owned publisher, runtime settings and a systemd service enabled on every boot. The publisher uses the native OCI Python SDK with InstancePrincipalsSecurityTokenSigner and PutObject, if-none-match '*'. Restrict policy to OBJECT_CREATE, the private run bucket and proof prefix, instance principals in the approved child. Do not grant guest object read/list/overwrite/delete. Reuse the existing agent policy resource to avoid another lifecycle resource.

On every service start obtain the current identity and AD from IMDS v2. Create and fsync the unique run marker only in the configured original AD; fail on a missing marker in the other AD. Read local bytes afresh on every publication. Publish run, current instance ID, AD, observed UTC and base64 marker under proofs/run/instance/unique.json. The loop continues while the source stays up. Use an installed SDK interpreter or the image's native package repository; no public network or Run Command fallback is allowed for marker setup/verification.

The local verifier lists native bucket metadata, downloads candidate objects and compares identity/AD/run/bytes to independently discovered Compute IDs. Require creation times after the native Start Drill start, and a source seed checkpoint before a strictly newer replica sync. Retain accepted proof bytes and object metadata separately from FSDR logs. Record native execution/group timestamps and service duration, submission/start gap, group gaps, launch completion, first accepted proofs, both-verification checkpoint, Stop Drill completion, resource removal and readiness. Quiesce source before final object inventory/archive/deletion. No stale source seed qualifies during-drill availability.

### Error Handling

Fail closed on identity mismatch, missing marker, SDK/auth/upload errors or proof deadline. Inspect exact accepted native operation before any retry. Preserve ownership, state and lock. Stop Drill owns temporary recovery-stack removal. Exact inventory comparison excludes only persistent DR history; final teardown includes all owned resources and objects. A failed implementation experiment cannot satisfy PBI-037. Preserve failed receipts and repair within scope.

### Testing Strategy

#### Recommended Sprint Parameters

Keep Test smoke/unit/integration and Regression none. A1 checks Terraform formatting/validation and all native stage syntax. A2 exercises report trust and freshness offline, including stale, wrong run/identity/AD, byte mismatch, missing marker, and source-only seeding. A3 executes the published native drill in the approved fresh private lab and verifies all accepted criteria. Prior E.4/E.6 results provide patterns only. No regression partition or coverage reduction applies.

#### Unit Test Targets

Publisher seed/read behavior uses temporary local files and synthetic IMDS identities. Proof validation uses synthetic bodies/metadata; it must reject each trust-boundary corruption. Offline tests do not establish guest SDK availability, IAM acceptance or cloud behavior.

#### Integration Test Scenarios

One native Start Drill/Stop Drill sequence requires approved OCI access/cost scope, empty child, pinned provider and image package access. Runtime is unqualified; preserve configured 1800-second guest/service deadlines. Require both fresh reports, private placement, running original source, unchanged roles, native success, removed temporary resources, fresh protection readiness, native archive and exact final inventory. No Run Command is used for marker evidence.

#### Smoke Test Candidates

Reuse tests/smoke/test_transitions.sh for build and native syntax. Add the E.7 unattended sequence syntax checker after the walkthrough is revised. Missing publisher/stage implementation must fail the initial red check.

## Test Specification

SM-1: native Terraform initialization/format/validation and E.7 stage syntax, 100% required. UT-1: source-only seeding and local-file read; UT-2: valid report acceptance plus stale, wrong identity, wrong run, wrong AD and wrong bytes rejection. IT-1: one unattended fresh drill, exact fresh source/drill proofs, native timings, Stop Drill cleanup/readiness and exact teardown; all outcomes required. IT-2: retain malformed/stale report rejection evidence without altering original live receipts. PBI-037 traces to SM-1, UT-1/2 and IT-1/2.

## YOLO Mode Decisions

Reuse one bucket with separate proof prefix and native log objects. Keep publisher optional, preserving prior lab defaults. Retain private raw evidence outside Git and share only reviewed timing/results. A thin unattended stage sequencer may run the same copyable native walkthrough; it must not replace FSDR orchestration. No method-repository work is needed. Production retention is limited to this architectural prototype; independent human usability and general availability are unproven.

## Exact qualification selectors

SM-1 selects `bash tests/smoke/test_transitions.sh` and `bash tests/smoke/test_marker.sh`.
UT-1/UT-2 select `python3 -B tests/unit/test_marker_reports.py` and
`bash tests/unit/test_recovery.sh`; the latter includes the default-off and
opt-in native topology/policy checks. IT-1 executes the explained
`bash infra/lab/unattended-drill.sh --execute` under the approved runtime
configuration, then qualifies its completed private receipts with
`E7_NATIVE_EVIDENCE="$E7_NATIVE_EVIDENCE" bash tests/integration/check-drill.sh`.
IT-2 selects `python3 -B tests/integration/drill_negative_evidence.py "$E7_NATIVE_EVIDENCE"`
and must reject all six corrupted actual proof copies without changing originals.
The [test profile](../../docs/test-profile.md#e7-unattended-bucket-proof-drill-qualification)
and [manifest](new_tests.manifest) identify this native toolchain; no project
`tests/run.sh` exists. Earlier tests may be reused only for unchanged inputs,
with their observed logs identified in the final test record.

The native read-only evidence retention also includes the private bucket ACL,
source VNIC response and a second primary proof published after drill-data
comparison. These are checks of accepted privacy and simultaneous guest
availability, not new lifecycle scope. The original source-report parser
failure and same-lab recovery are retained in [bugs](sprint_E.7_bugs.md).
