# E.3 implementation

Status: implemented prototype with verified repaired-source A1/A2/A3. See the accepted
[design](sprint_E.3_design.md), current [tests](sprint_E.3_tests.md) and
[assessment](sprint_E.3_validation_assessment.md). The complete repaired-source
unattended pair has original exits 0/0 with exact recovery/cleanup and clean
rebuild. P9 and technical root-PBI reviews pass; completion and closure are recorded in
the documentation summary. The chronology below
retains earlier implementation boundaries; its historical pending/blocked
statements do not supersede this checkpoint or the current test record.

## PBI-011.1

Added explicit movable-instance destination AD in recovery.tf and native
Terraform mock tests for the peer pair, source VNIC/destination subnet,
replication destination, native Failover type, private log bucket and default-off
isolation. Added isolated unit wrapper and component registration. This is a
retained opt-in architectural prototype, not a production-ready recovery system.

## YOLO decisions

Use mock apply to resolve computed IDs without cloud provisioning; plan-only
assertions initially could not resolve member values. Preserve that diagnostic.
Keep E.1/E.2 runners unchanged: their guard allowlists intentionally exclude FSDR.
The E.3 integration runner must have independent expanded ownership checks before
any apply. Root backlog definitions and future sprint entries are unchanged.

## Outstanding execution

PBI-011.2 now has integrated execution and teardown code; live qualification is pending.
The earlier boundary and submission-only descriptions below are retained design history.
Then recheck protected fixture/access and estimate including FSDR member-hours
and logs. Run two complete attempts; capture original command exits, exact guest
markers, prechecks, STOPPED primary, execution details/logs, timestamps and equal
baseline inventories. Only then assess PBI-012 risks, refine SRS for PBI-013,
and stabilize the E.3 architecture for PBI-014. PBI-017 requires both attempts.
P9 manual, walkthrough/deck, rehearsal and live handover remain due. No automatic
completion or Product Owner reaction is inferred. No cloud resource was created
by this invocation's mock and smoke checks; no cleanup of existing cloud resources
was attempted. All work remains local; no remote push.

## PBI-011.3 — saved-plan readiness

Implemented separate e3_guard.py and read-only run-e3.sh. The guard checks four
FSDR additions, exact native references, scope/tags, private logs, peer region,
compute destination and plan type, then delegates the remaining storage/workload
plan to unchanged E.2/E.1 validators. The runner always forces the shared read-only
branch, inventories FSDR groups and rejects --execute/--runs. Native plan readiness
passed without provisioning. See [operating guide](user_manual.md) for exact
commands, protected evidence handling and the updated FSDR-inclusive cost basis.
The manifest remains intentionally incomplete for final A3 qualification.

## PBI-011.4 — native execution submission guards

The new e3_execution.sh helper only defines e3_execute_plan; the read-only runner
sources it but cannot invoke it. It validates plan identity/type/group/readiness,
submits only native precheck/failover, retains the returned ID, then correlates
ID/plan/group on every native GET. API errors, terminal failure, unknown states
and timeout stop explicitly, including when a Bash caller disables errexit.
The installed CLI help confirms action and option names. Synthetic shell tests
cover two success paths and nine rejection paths; no cloud execution occurred.

## Next implementation boundary

Connect marker write/strictly newer sync, native precheck, verified owned primary
STOP and STOPPED observation, native failover, moved-VM membership/private guest
verification and exact marker. Before enabling apply, implement complete teardown:
retain native execution/step results and Object Storage logs, snapshot both group's
members, reconcile recovery-created VM/group/boot identities without touching
baseline resources, disassociate the owned peer pair, disable source replication,
guard Terraform destroy, and require final inventory equality. The pinned provider's
[Delete implementation](https://github.com/oracle/terraform-provider-oci/blob/v9.15.0/internal/service/disaster_recovery/disaster_recovery_dr_protection_group_resource.go)
issues DeleteDrProtectionGroup directly; its native disassociate_trigger exists
on update. Review role/member drift after FSDR before designing any intermediate
Terraform apply, so cleanup never restores stale members. This is design research,
not a qualified cleanup path. No external blocker or new permission is established.

## Integrated PBI-011.2 implementation — 2026-12-05

run-e3.sh now permits --execute only with a protected fixture and FSDR-inclusive
estimate confirmation, and connects e3_recovery.sh to E.1's existing hooks.
The new module performs marker/freshness, native precheck, forced STOP/STOPPED,
FSDR execution, private recovered guest and exact marker checks. Cleanup archives
native execution/log evidence before disassociation, verifies recovered member
identity/lineage, deletes native recovery resources and archived objects, disables
source replication through a guarded targeted Terraform update and returns to
shared Terraform destroy plus exact final inventory. E.3 cleanup-plan validation
retains E.1/E.2's base guards; their original runner scope is unchanged.
Fresh A1 and A2 passed. The detached authorized two-attempt qualification sequence
has started; its original exits and protected native evidence are retained. The
second attempt runs only after original exit 0 from the first. No completion,
actual recovery, or teardown result is asserted until those receipts are verified.

## Resume after scope decision — 2026-12-05

The [Product Owner decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
removes Security Zone enforcement from E.3 acceptance. Continue in YOLO mode,
effective Speed NORMAL, Time limit none, smoke/unit/integration and no regression.
The E.3 runner removes the blocking recipe hook and overrides landing-zone
verification with private subnet/VNIC, owned primary and exact guest smoke checks.
Inherited policy, shared E.1/E.2 code, plan/cleanup guards and two-run recovery
acceptance are preserved. UT-5 covers the changed hook; historical UT-7 is no
longer selected for current acceptance. No remote push is authorized.

## BUG-4 fold-in — native post-failover teardown preparation

The scope-revised native attempt recovered the exact private guest marker, but
its disassociation work request failed on a peer NEEDS_ATTENTION state. Stopped
only the CLI polling that already failed request; original exit 143 prevents a
second unattended attempt. The exclusive child lock and complete archived logs
are retained for reconciliation. No recovery/cleanup success is inferred from
this partial result.

The new cleanup helper settles both peers after archiving and before any
first disassociation. It allows native same-role PRIMARY restate only for the
exact owned destination, successful Failover execution and explicit manual-restate
condition, using a fresh ETag. It then verifies ACTIVE scope/peer. Cleanup native
waiters return on terminal failures and require SUCCEEDED, exact operation type
and resource identity independently of CLI exit. UT-8 and extended UT-6 cover
the boundary with synthetic native responses. Fresh local gates and two new full
native attempts remain due. Corrected stale source comments while changing this
component; no additional product behavior is implied.

## BUG-4 detail-truncation repair and first complete result

The next native retry recovered its marker but exited 1 when the guard compared
an ID against native lifecycle detail truncated at 255 characters. The repaired
helper matches the intact exact execution/manual-restate phrase and checks full
structured destination, owner, run tag, peer and successful execution identities.
UT-8 includes that native truncation case and rejects foreign execution text.
Ordered A1/A2 passed on the corrected source. After exact reconciliation, the
fresh first attempt completed automatically at 23:35:57 UTC, original exit 0,
including successful native restate/disassociation, marker match, empty state and
baseline equality. The second runs only after that zero exit and source-hash check.
Neither earlier failed recovery is counted retroactively.

## Current assigned-item review

PBI-011.2's two unattended attempts now pass in full; the
[criterion receipt](tests/unattended_qualification_20261206.json) maps each native
outcome, distinct fresh identities and exact cleanup to retained evidence.
PBI-011's prototype therefore exercises its intended UC-01/02/05 paths, with
smoke/unit negatives and native recovery proof. PBI-017's specified two-run
technical acceptance passes. PBI-012 and PBI-014's evidence/risk and baseline
reviews pass in the [assessment](sprint_E.3_validation_assessment.md); PBI-013's
requirements refinement completed in 86a5bf8. Their P8 completion audit/commits,
direct native P9 handover and final documentation acceptance remain separate.
No initial-release representative-engineer or Lifecycle Architecture decision
is implied.

## PBI-011 — executable prototype review

The [native Terraform topology](../../infra/lab/recovery.tf),
[execution entry point](../../tests/integration/run-e3.sh) and
[recovery/cleanup helper](../../tests/integration/e3_recovery.sh) implement the
accepted [children](sprint_E.3_design.md#pbi-011-1). Readiness, forced loss,
native recovery, independent private guest/data checks and scoped teardown are
executable. The current [two-run receipt](tests/unattended_qualification_20261206.json)
verifies the intended architectural paths; this is an opt-in prototype.

## PBI-012 — assumptions/use-case review

The [assessment](sprint_E.3_validation_assessment.md#pbi-012--assumptions-and-use-case-evidence)
links UC-01/02/05 and each significant risk to native or synthetic evidence and
explicit remaining work. Both complete automatic runs and the corrected direct
handover support the review without claiming production or independent-user proof.

## PBI-013 — requirements refinement review

The [SRS](../../docs/srs.md) and [scope decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
preserve the accepted private recovery/cleanup criteria while excluding Security
Zone enforcement for E.3. Commit 86a5bf8 accepted that refinement; subsequent
native observations now refine established sandbox/recovery assumptions.

## PBI-014 — baseline review

The [architecture](../../docs/architecture.md#e3-validated-prototype-baseline) and
[technical review](sprint_E.3_validation_assessment.md#technical-acceptance-review--2026-12-06)
retain native ownership, exact cleanup constraints and remaining release risks.
Direct provider resources are verified; optional module adoption is unassessed.
The baseline does not decide Lifecycle Architecture or Construction.

## PBI-017 — repeatable exercise review

Two original zero exits with clean rebuild, exact private guest marker and exact
teardown meet its specified technical acceptance. The developer's corrected
[native walkthrough](sprint_E.3_increment_demo.md) and [handover](sprint_E.3_handover.md)
expose every material operation independently of the test harness. The manual
session's retained local correction is not a third unattended pass. No independent
engineer reaction or followability study is claimed.
