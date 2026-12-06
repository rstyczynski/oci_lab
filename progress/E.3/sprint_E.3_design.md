# Sprint E.3 design

Status: Accepted autonomously in YOLO mode on 2026-12-05.

Current interpretation on December 6 follows the explicit
[scope decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
and the integrated/post-failover refinements below. Security Zone enforcement
is excluded; private placement, readiness, forced primary loss, native recovery,
exact guest marker and exact cleanup remain mandatory. The
[current manifest](new_tests.manifest) selects two smoke scripts, seven unit
scripts and the native integration entry point twice. All those gates passed
on the repaired source; [tests](sprint_E.3_tests.md) owns results. The initial
pending/boundary statements below are retained design chronology, not current
operator instructions. Use the [native walkthrough](sprint_E.3_increment_demo.md)
for the direct user sequence. Handover/closure remain separate gates.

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

<a id="pbi-011-1"></a>

### PBI-011.1 — Qualify declarative FSDR topology

Parent: PBI-011. Bound the existing opt-in recovery configuration to the approved
same-region peer pair and explicit standby AD, private subnet mapping, replicated
boot group and private log bucket. Acceptance: pinned-provider validation and
mocked native assertions cover these boundaries and default-off isolation.
Dependencies: accepted E.1/E.2 infrastructure. Mock evidence qualifies configuration
only, not live service acceptance. Retain the prototype with default recovery off.

<a id="pbi-011-2"></a>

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

<a id="pbi-011-3"></a>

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

<a id="pbi-011-4"></a>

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

## Integrated crash and teardown design — resume

Accepted autonomously in YOLO mode on 2026-12-05 for PBI-011.2. Native FSDR
continues to own recovery sequencing. Reuse E.1's isolated run lifecycle and
its hook points, retaining E.3's exact create-plan guard. Extend the guard with
destroy-only validation of owned FSDR resources and delegation of declared
workload/storage destruction to the existing validators. Disable source group
replication through a targeted native Terraform plan that permits only that
owned group's in-place update and no changes to dependencies; this avoids
restoring FSDR-moved protection-group members through an ordinary apply.

Before destroy, snapshot owned protection-group membership and execution results,
refuse cleanup during active executions, archive every native log object with a
size check, and only then use native FSDR disassociation. This is a runtime FSDR
operation; Terraform still owns creation/deletion of declared groups and bucket.
Terminate only the nonbaseline recovered VM identified by owned group membership.
Identify its recovered group/boot through native membership and original replica
lineage; delete those native recovery resources after exact scope checks.
Unknown, ambiguous or incomplete lineage must block deletion and retain evidence.
The final inventory must equal the initial baseline, including both ADs and FSDR.

UT-4 selects tests/unit/test_e3_cleanup.py: destroy must reject wrong state identity,
foreign tags/compartment/peer group, replacement and unknown resources; targeted
replication-disable delegates only after stripping reviewed FSDR records. UT-5
selects tests/unit/test_e3_flow.sh with synthetic cloud calls: crash flow order,
strict marker comparison, precheck failure prevents primary STOP, STOPPED identity
check, recovered VM identity and cleanup archive/disassociation ordering. IT-1/IT-2
use run-e3.sh --execute, one attempt per invocation; both exact exits and clean
inventories remain mandatory. No recovery criterion is weakened by YOLO mode.

UT-6 selects tests/unit/test_e3_archive.sh: execute the real archive/disassociate
functions with synthetic native API responses. Verify every log is downloaded
and size-checked before any disassociation; reject an active native execution,
foreign group tags, incomplete log bytes and a newly appeared unarchived object.

## Fold-in BUG-2 — effective zone precondition

Accepted in YOLO mode after native inspection: E.3 must validate the effective
inherited recipe before provisioning. E.1's conditional probe exception does not
apply to E.3's UC-01/NFR-01. UT-7 selects tests/unit/test_e3_policy.py: the required
four distinct policy IDs must be covered by an ACTIVE recipe; reject the observed
weak-SSL-only recipe, partial coverage, inactive recipes and missing policy IDs.
The current native cleanup source stays frozen. Implement the pure policy check
independently, then connect it to e3_prepare after old-run reconciliation. A new
custom zone already validates its exact four controls through Terraform's guard.

The effective-recipe guard requires the four policy identities already resolved
by the shared preflight, but requires active coverage of deny_public_subnets for
this sprint's unconditional public-network denial proof. It does not impose
later database/load-balancer exercise gates. A recipe containing that control
alone passes this scoped check; the observed weak-SSL-only recipe fails.

<a id="pbi-011-5"></a>

### PBI-011.5 — Enforce the effective Security Zone prerequisite

Parent: PBI-011. Bounded outcome: fail E.3 before provisioning when the effective
inherited recipe cannot enforce UC-01/NFR-01 public-network rejection. Dependencies:
PBI-011.3's scope discovery and the observed BUG-2. Acceptance: UT-7 positive and
negative checks, fresh smoke/unit qualification and a read-only native preflight
rejection of the observed insufficient recipe with no Terraform apply. Integrating
this check shares the new runner/module source with still-incomplete PBI-011.2;
its completion does not qualify crash recovery. The inherited policy is preserved.

## Security Zone scope revision — 2026-12-05

The Product Owner explicitly removed Security Zone enforcement as a prerequisite
and acceptance criterion; see the [decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05).
This supersedes BUG-2's effective-recipe requirement and UT-7 for current E.3
qualification. PBI-011.5 retains its historical tested outcome, but its blocking
hook is removed. E.3 preserves inherited policy and existing scope discovery,
and replaces the landing-zone verification hook with private subnet/VNIC checks
and the exact primary guest smoke command. It never submits a public-subnet
probe. Terraform's private plan guards and scoped cleanup remain mandatory.
No policy is changed or disabled in OCI. Existing shared landing-zone code and
E.1/E.2 acceptance remain unchanged.

UT-5 extends the existing synthetic flow suite to run E.3's actual landing-zone
hook: successful private smoke with cloud-policy access rejected, wrong smoke
bytes fail, and failed private-subnet verification prevents guest execution.
Retain its expected red result before implementation. Remove superseded UT-7
from the current E.3 manifest; keep its pure validator and historical evidence.
Run ordered A1 smoke, A2 unit (all remaining current manifest selectors), then A3
two fresh sequential native attempts with original exits and exact inventories.
Regression remains none. This revision does not waive crash, recovery or cleanup.

## Fold-in BUG-4 — settle post-failover state before teardown

Accepted in YOLO mode after the scope-revised native run recovered its private
marker but teardown failed. OCI reported a successful Failover execution while
the destination DR group was PRIMARY/NEEDS_ATTENTION with a manual-restate detail.
Disassociation failed with peer-state rejection; the CLI waited only for SUCCEEDED
and therefore kept polling an already FAILED request. The waiter was stopped,
original exit 143 retained, and the child cleanup lock reacquired. This attempt
cannot count toward either unattended acceptance run.

Archive executions, membership and log bytes before any state change. For an
owned destination group in the exact manual-restate condition of the retained
successful Failover, submit native update-role with its current PRIMARY role and
fresh ETag. Require the exact native work request to succeed and reread ACTIVE
identity/peer before disassociation. Do not reset unknown attention conditions,
foreign groups, failed/active executions or a missing execution identity. This is
native cleanup preparation, not failback or reverse-protection configuration.
Oracle's [post-failover procedure](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/resetting-dr-configuration.html)
and [resource-state guidance](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/lifecylce-states-fsdr.html)
explain the state reset; live qualification must verify the CLI operation.

Every native cleanup work-request waiter must return on SUCCEEDED, FAILED,
CANCELED or NEEDS_ATTENTION, then explicitly validate success, operation type and
owned resource identity. A CLI exit zero on a requested failure state is not a
cleanup pass. UT-8 selects tests/unit/test_e3_restate.sh: successful guarded restate
and reread, already-active no reset, wrong ownership/peer/destination, absent or
failed Failover, unknown attention reason, failed reset, failed disassociation and
wrong work-request resource must reject. Extend UT-6's native response fixture to
include real state and successful disassociation work-request fields. Run fresh
ordered A1/A2 for changed source, then two new complete native attempts after exact
reconciliation of the failed attempt. No completed run is recovered retroactively.

### BUG-4 observed detail truncation

The next native attempt again recovered the exact private marker, then the new
cleanup guard rejected the native manual-restate detail. Original exit 1 is
retained and attempt 2 was not admitted. Inspection found a 255-character detail
ending mid-group identifier; the exact Failover execution/restate phrase was
intact. UT-8 now reproduces a truncated trailing group identity and rejects a
foreign execution in the reason. Match the intact exact execution/restate phrase;
full destination identity, scope, run tag, peer and successful execution remain
mandatory structured checks. Do not compare identity against truncated free text.
Reconcile this attempt under the child lock, then rerun A1/A2 and two fresh native
attempts. This is a fold-in correction, not an accepted partial teardown.
