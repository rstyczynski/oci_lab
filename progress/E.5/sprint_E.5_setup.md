# E.5 setup

The contract below records the initial activation checkpoint. The [completion record](sprint_E.5_documentation.md) owns the current verified outcome.

## Contract

The Product Owner explicitly requested E.5 execution and authorized activation
when Planned with no other sprint active. Those conditions were verified and
PLAN is now Progress. Mode remains YOLO, Speed NORMAL, Time limit none,
Test smoke/unit/integration and Regression none. PBI-034 is the only assigned
item. E.4.1 is closed with exact teardown recorded.

AGENTS, the installed cycle/sprint/progress adapters, canonical manager and
phase procedures at method revision 34bcb07491218282e8c10ea0037832a0d086743d
(2.7.0), shared Codex rules, [local policy](../../RUP_patch.md) and
[preferences](../../USER_PREFERENCES.md) govern execution. This is an
Elaboration prototype experiment, not production implementation. P8 combines
the completed increment rather than phase-only commits. No remote push or method
upgrade is authorized. No applicable policy requires session-history export.
Measured model token counts are unavailable.

Existing uncommitted backlog, plan, board, local-policy and future operator
materials are supplied Product Owner input. Preserve them; change only E.5's
entries and in-scope shared operating/checking code. Native IDs, credentials,
fixture, state and logs remain in protected local evidence outside Git.

## Analysis

[PBI-034](../../BACKLOG.md#pbi-034-validate-unattended-crash-failover-and-failback)
requires a fresh unattended crash recovery and return with exact guest bytes,
restored roles/protection, timing and exact cleanup. The
[execution brief](execution_brief.md) selects corrected E.4.1 native stages
1–17 and 23–27. The [SRS](../../docs/srs.md) owns UC-01, UC-02, UC-05 and UC-06;
[architecture](../../docs/architecture.md) assigns topology to Terraform,
transitions to FSDR, replication to Block Volume and guest checks to Run Command.

The protected fixture and prior runtime configuration are available. Revalidate
scope, two ADs, inherited zone and an empty baseline live before provisioning.
Use one state and exclusive child lock. Native readiness and exact accepted
execution IDs control advancement. Existing evidence supports feasibility;
it cannot satisfy this sprint's new live experiment.

## Acceptance mapping and decisions

Source marker bytes must match the private standby guest after forced source
stop and successful native Failover. A distinct write on the recovered guest
must pass through an AVAILABLE reverse replica newer than its completed write
and match the original-AD guest after native return Switchover. Both peer roles
must settle ACTIVE; the current boot must belong to the protected volume group,
with a fresh opposite-AD replica and normal Failover precheck.

Archive this run's native log bytes before disassociation. Admit deletion only
from initial/recovered/returned owned membership and boot lineage. Review the
saved exact destroy plan, then require initial/final inventory equality, empty
managed state, unchanged inherited zone and lock release. Retain UTC boundaries
for source stop, guest verification, return/protection and teardown separately.

YOLO decisions: select the authorized crash subset; remove drill-only inventory;
reuse existing smoke/unit checks; make normal plan Refresh/Verify conditional on
native state; use a small unattended native-command driver with protected stage
checkpoints. No operator receipts or new control plane are introduced. All
required outcomes remain pending live evidence. [Design](sprint_E.5_design.md)
owns execution detail and [tests](sprint_E.5_tests.md) owns observed results.
