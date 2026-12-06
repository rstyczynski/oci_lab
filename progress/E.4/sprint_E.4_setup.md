# E.4 setup

## Contract

Sprint E.4 is the explicitly authorized Elaboration experiment for
[PBI-018–021](../../BACKLOG.md#pbi-018-fail-back-after-crash-failover).
[PLAN](../../PLAN.md#sprint-e4---validate-failback-drills-and-planned-transitions)
remains YOLO, NORMAL speed, no time limit, Test smoke/unit/integration and
Regression none. The 2026-12-06 invocation authorizes activation and scoped live
tests without internal approval pauses. The sprint-start procedure changed
Planned to Progress with no competing active sprint. Pre-existing uncommitted
PLAN changes selecting this profile are preserved.

The pinned method is 2.7.0, commit
34bcb07491218282e8c10ea0037832a0d086743d. AGENTS, installed manager/phase and
artifact adapters, canonical manager, contractor, analyst, designer, constructor,
generic cooperation, Git, sprint, test and bug rules were reviewed with
[RUP_patch](../../RUP_patch.md) and [preferences](../../USER_PREFERENCES.md).
There are no Terraform-specific method rules. Codex performs the roles serially.
Local P8 commits apply to completed increments; no remote push or method change
is authorized. Sensitive configuration, plans/state and native API outputs stay
outside Git. No policy requires session-history export. Tool token accounting is
not exposed; no estimated token counts are presented as measured statistics.

## Analysis

[PBI-018](../../BACKLOG.md#pbi-018-fail-back-after-crash-failover) requires an
actual return after crash, original roles and protection readiness. Reuse E.3's
private topology, marker/Run Command checks, ownership and inventory boundaries.
E.3's completed evidence has exact teardown, so a new isolated lab is required.
Post-failover state reset alone did not establish reverse protection.

[PBI-019](../../BACKLOG.md#pbi-019-run-and-stop-a-recovery-drill) requires
simultaneous primary and isolated standby guest responses, native Stop Drill
resource removal and readiness. Neither a plan's existence nor a synthetic
execution response establishes this outcome.

[PBI-020](../../BACKLOG.md#pbi-020-perform-a-planned-switchover-between-availability-domains)
requires a native planned move and destination guest/role checks.
[PBI-021](../../BACKLOG.md#pbi-021-return-after-planned-switchover) requires a
second planned move, original placement/roles and renewed protection readiness.
The [SRS](../../docs/srs.md#uc-06-fail-back-after-crash-failover) owns these
actor journeys; the [architecture](../../docs/architecture.md) owns technology
responsibilities and the [test profile](../../docs/test-profile.md) the toolchain.

## YOLO Mode Decisions

Use one disposable lab for the crash/return, drill, outward planned move and
return sequence when native readiness allows it. This reduces repeated setup
without weakening any criterion. OCI FSDR owns plans and transitions; OCI Block
Volume owns reverse replication; Terraform owns initial topology and final
reconciliation. Small checks validate identity, readiness and evidence only.
Security Zone enforcement remains outside this recovery experiment; inherited
policy is preserved and private networking is mandatory, consistent with E.3.

Oracle's [post-failover reset procedure](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/resetting-dr-configuration.html)
requires old-resource reconciliation, reverse replication and refreshed/verified
plans. Its [plan types](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/dr-plans-type.html)
require native Stop Drill before further transitions. Installed CLI help confirms
switchover and drill execution commands. Native service feasibility and exact
reverse member fields were validation work in the [design](sprint_E.4_design.md);
the final [test record](sprint_E.4_tests.md) owns the observed accepted interfaces.

No product requirement, technology or acceptance criterion is weakened. A native
technology mismatch must be reported under P1.4 before any replacement is built.
