# Sprint E.3 design

Status: Accepted autonomously in YOLO mode on 2026-12-05.

[Setup](sprint_E.3_setup.md) owns scope and authorization;
[architecture](../../docs/architecture.md) owns native service responsibilities;
[test profile](../../docs/test-profile.md) owns command conventions.

## Feasibility and ownership

[Oracle protection-group overview](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/overview-protection-groups.html)
explicitly supports same-region cross-AD pairing. Terraform's pinned OCI provider
owns source infrastructure, paired groups and Failover plan. Native FSDR owns
activation and moving-instance creation. Shell must not replace these actions.
The [provider reference](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/disaster_recovery_dr_protection_group.html)
exposes destination_availability_domain and VNIC mappings. Qualify against the
installed 9.15.0 schema, since latest web documentation alone is insufficient.

## PBI-011 decomposition

### PBI-011.1 — Qualify declarative FSDR topology

Parent: PBI-011. Bound the existing opt-in recovery configuration to the approved
same-region peer pair and explicit standby AD, private subnet mapping, replicated
boot group and private log bucket. Acceptance: pinned-provider validation and
mocked native assertions cover these boundaries and default-off isolation.
Dependencies: accepted E.1/E.2 infrastructure. Mock evidence qualifies configuration
only, not live service acceptance. Retain the prototype with default recovery off.

### PBI-011.2 — Execute native failover with guarded teardown

Parent: PBI-011. Add the executable FSDR test path: verify scope/ownership and
estimate, snapshot inventory, provision, write/sync marker, require newer replica
sync, pass prechecks, force primary STOP, confirm STOPPED, execute native Failover,
retain execution and step logs, discover the moved VM through group membership,
verify private AD/subnet, guest command and exact marker, then teardown and compare
inventory. Dependencies: PBI-011.1. Acceptance: two unattended successful attempts
separated by clean rebuild; preserve execution logs before disassociation and
account for all recovery-created resources. Neither E.2's activation nor its
standby launch substitutes for FSDR. No live apply before these guards exist.

## Testing Strategy

### Recommended Sprint Parameters

Test: smoke, unit, integration. Regression: none, unchanged under local P1.
A1 checks native formatting/validation; A2 mocks topology boundaries; A3 qualifies
actual FSDR execution twice. No Phase B checks. First qualify PBI-011.1 locally;
PBI-011.2 and final A3 remain pending until implemented. Changes to provisioning,
provider pin or cleanup invalidate affected evidence.

### Unit Test Targets

Native Terraform mock apply/plan tests assert opt-in FSDR resources, explicit destination AD,
same-region pairing, destination subnet mapping, private logs, Failover type and
default-off behavior. Negative coverage includes accidental resource activation
and missing/wrong placement. No cloud API calls in this group.

### Integration Test Scenarios

IT-1 and IT-2 each require the protected approved child/AD fixture, OCI access,
FSDR service IAM and an updated compute/storage/FSDR/log estimate. Each must verify
Security Zone enforcement, readiness, forced primary loss, native execution,
private guest marker and exact cleanup. Allow approximately one hour per attempt
for planning; no timing claim is measured yet. Failed readiness blocks crash.

### Smoke Test Candidates

SM-1: pinned-provider init, recursive fmt and validate. Expected under a minute
with cached provider; catches unsupported configuration before deployment.

## Test Specification

SM-1 selects bash tests/smoke/test_e1.sh, reusing native configuration validation.
UT-1 selects terraform -chdir=infra/lab test -filter=tests/recovery.tftest.hcl -no-color.
The new mocked file uses mock apply for computed references, plan for default-off.
It contains runnable assertions before the placement fix; retain
its failing output before implementation and rerun afterward.
IT-1/IT-2 target tests/integration/run-e3.sh (pending implementation; not runnable).

PBI-011.1 maps to SM-1/UT-1; PBI-011.2, PBI-011 and PBI-017 map to IT-1/IT-2.
PBI-012 maps to the risk assessment after these results; PBI-013 to evidence-linked
SRS refinement; PBI-014 to the architecture assessment. Review checks remain due.
The manifest lists implemented local selectors only; it is incomplete for final
sprint qualification until native integration is implemented and registered.

## Resume refinement — saved-plan readiness

Accepted autonomously on 2026-12-05. Add PBI-011.3, a bounded prerequisite
of the still-designed PBI-011.2: qualify the FSDR saved create plan and
read-only service inventory. Parent: PBI-011. Dependencies: PBI-011.1.
Acceptance: reject foreign resources/actions/placement/mappings, retain the
E.1/E.2 scope checks through delegation, pass offline mutation tests, and
execute read-only plan qualification on the approved sandbox fixture.
This added child does not change PBI-011.2's two-run acceptance criteria.

UT-2 selects `python3 -B tests/unit/test_e3_plan.py`: synthetic saved-plan
cases cover the exact FSDR additions, same-region pairing, ownership, private
logs, moving-instance AD/subnet/VNIC mappings, wrong provider, unexpected
resources/actions and delegation of unchanged E.1/E.2 checks. SM-2 selects
`bash tests/smoke/test_e3.sh`: existing native configuration smoke plus new
Python/Bash syntax and action parsing. Readiness selects
`bash tests/integration/run-e3.sh --fixture "$E3_FIXTURE" --plan-only`;
this reads OCI and saves/validates a native plan without apply. It is not A3.
Until guarded FSDR execution/teardown exists, `--execute` must fail closed.
The [CLI group-list reference](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/disaster-recovery/dr-protection-group/list.html)
owns the native inventory operation. Verify installed CLI options through help.

## Native execution guard refinement

Accepted in YOLO mode on 2026-12-05 for PBI-011.2. Before any mutation,
re-read the native plan and require its exact ID, standby protection group,
FAILOVER type and ACTIVE state. Submit precheck/failover without a CLI work-request
wait, retain the execution ID immediately, then poll that exact native execution.
Require plan/group/ID correlation on every poll; terminal failure/attention/cancel
must fail, and timeout remains bounded by the fixture guest_timeout. The wrapper
must remain read-only until crash, moved-resource verification and full teardown
are connected and qualified.

UT-3 targets tests/unit/test_e3_execution.sh with synthetic native responses:
precheck/failover success, failed execution, mismatched execution plan/group,
unexpected submit action, mismatched pre-submit plan and polling timeout.
Use shell function overrides for cloud calls and fixture outputs; no OCI mutation
is allowed in these tests. The native CLI help verifies --plan-id and accepted
operation names. The [execution API reference](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/disaster-recovery/dr-plan-execution/create-failover.html)
describes submission; this helper does not replace FSDR's recovery sequencing.

### PBI-011.4 — Qualify native execution submission guards

Parent: PBI-011. Bounded outcome: identity-checked native precheck/failover
submission and polling helper, kept disconnected from the mutation entry point.
Dependencies: PBI-011.3's exact plan identities. Acceptance: UT-3's success and
negative cases pass; current installed CLI help confirms action and option names;
source review verifies the read-only runner cannot call the helper. PBI-011.2
integrates this qualified helper with forced crash, guest checks, archived logs
and complete teardown. This child does not qualify native execution or A3.

For PBI-011.4, SM-3 selects `bash tests/smoke/test_e3_execution.sh` for the
new Bash helper and read-only entry-point syntax/help/rejection checks. Reuse
02a2834's native configuration qualification only for unchanged Terraform;
verify no infra/lab diff before this child's commit. The redundant native smoke
rerun was interrupted during provider download without reaching validation; it
is not counted as a pass. Ordered child qualification is SM-3 then UT-3; the full
sprint manifest remains the union and A3 remains required. This is a focused
child check, not a new regression gate or a claim that the sprint gates passed.
