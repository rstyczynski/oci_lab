# E.5 implementation brief — historical planning record

For a new manual execution, use the [complete E.5 walkthrough](sprint_E.5_increment_demo.md).
This brief records the implementation plan before E.5 was completed. Its
assembly directions, readiness state and estimates are historical; they are not
additional steps for the Product Owner demo. The [completion record](sprint_E.5_documentation.md)
owns the outcome.

[PLAN](../../PLAN.md#sprint-e5---validate-unattended-crash-failover-and-failback)
assigns [PBI-034](../../BACKLOG.md#pbi-034-validate-unattended-crash-failover-and-failback).
Run one fresh, approved private lab with one boot workload. Verify the exact
source marker in the recovered standby-AD guest, a distinct post-crash marker
after returning to the original AD, and restored roles and protection. Finish
with one exact lab teardown. Smoke, unit and integration are in scope.
Regression is disabled.

## Readiness checked on 2026-12-06

E.4.1 completed and released the child lock. A fresh read-only OCI preflight
confirmed the approved scope, two distinct ADs, the inherited Security Zone
and an empty starting inventory. The protected fixture fields are available.
Smoke passed with the pinned OCI provider, and all five evidence-validator
unit tests passed. The reference crash blocks passed syntax checks. E.5
remains Planned. Qualifying the noninteractive crash-only sequence and its
case-specific evidence check is the first execution task.

## Run instructions

1. **Qualify the scoped sequence up front.** Use the [corrected E.4.1 native
   commands](../E.4.1/sprint_E.4.1_increment_demo.md). Take the primary blocks
   from stages 1–17 and 23–27. Remove the pre-drill inventory at the end of
   stage 17. Stage 24 must use only initial, recovered and returned membership
   and boot lineage. The [current native walkthrough](sprint_E.5_increment_demo.md)
   contains the complete crash-mode ledger. Keep operator release/receipt
   mechanisms out of the unattended path. Do a local syntax and input check
   before acquiring the child lock. Use the existing smoke and unit commands
   in the [test profile](../../docs/test-profile.md#e41-simulated-operator-qualification)
   once for Phase A.
2. **Provision and run without approval pauses.** Supply the protected
   fixture, service name and OCI profile noninteractively. Take a new baseline,
   lock the approved child and verify the saved private create plan against
   the expected run tag and resource scope. Keep one protected state and
   checkpoint. On an ambiguous apply or submission, inspect native work
   requests and inventory, reconcile state and resume only the missing work.
   Poll the exact accepted execution ID. Keep the current attempt moving while
   underlying services settle.
3. **Advance on native readiness.** Match guest bytes and require the exact
   replica AVAILABLE and strictly newer than the completed write. Wait for
   the owned pair to settle in its expected roles after a successful execution.
   Read the normal Failover plan state before the stage 17 refresh. Refresh
   only when it needs refresh, Verify when it needs verification, and
   precheck the exact ACTIVE plan. If a standalone precheck fails, resolve the
   native reason before submitting a fresh precheck. Retain all original
   results.
4. **Archive and tear down promptly.** Use native Search's 1,000-record limit
   with the continuation check from the start. Archive and byte-check this
   run's native logs before disassociation. Check the crash-only deletion
   ledger and exact saved destroy plan programmatically, then proceed.
   Require exact starting/final inventory equality, empty managed state,
   unchanged inherited zone and lock release. Keep polling if the last
   replicas are still settling.
5. **Keep local work off the live critical path.** While OCI runs, prepare the
   evidence checks, handover materials and closeout. Reuse accepted native
   checks and assets. Use headless validation where it satisfies the relevant
   review requirements and reserve desktop checks for the portions that
   need them. Qualify the crash path plus exact teardown against this run's
   raw evidence. The existing full-journey checker expects drill and planned
   moves, so use its crash-specific assertions instead of requiring a second
   integration run. Record start-to-guest, return-to-protection and teardown
   time separately. Proceed through the required handover and audit with the
   completed result.

## Where time went

E.4 took **2h 30m 32s** live. It recovered from an ambiguous setup EOF, a
group-state observation race and a missing Verify after refresh. Its planned
return also had roughly 19 minutes between a rejected Refresh and runner
resumption, plus a separate premature precheck and rejected Retry.
[E.4 timing](../E.4/sprint_E.4_tests.md#what-explains-the-elapsed-time) ·
[E.4 repairs](../E.4/sprint_E.4_bugs.md)

E.4.1 took **2h 03m 35s** live. Setup through verified crash return and
restored protection took **47m 46s**. Drill and planned moves accounted for
**53m 51s** outside E.5's scope. Archive through exact teardown took
**20m 55s**, including **3m 19s** from the first inventory attempt to its
restart after Search paginated. Native replication, guest and delete waits
are genuine service time. Repeated presentation permission prompts also
appeared in the live transcript. Their time impact cannot be isolated from
the overlapping cloud work.
[E.4.1 timing receipt](../E.4.1/tests/native_journey.json) ·
[E.4.1 inventory repair](../E.4.1/sprint_E.4.1_bugs.md)

## ETA

Budget **60–75 minutes from live start to verified empty lab** and
**75–95 minutes from sprint start to closeout**, assuming the approved lab
is available and the crash-only commands are qualified up front. Use
**90 minutes** as the planning estimate. Report the first checkpoint ETA
after the create plan, then update it after protection is restored. OCI
settlement and a recoverable partial apply can push the estimate higher.
The sprint has no time limit.
