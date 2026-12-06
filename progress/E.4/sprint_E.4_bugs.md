# E.4 issues and repairs

## BUG-1 — connection closed during native protection-group creation

Item: PBI-018. Severity: high. Status: fixed through native reconciliation.

At the first native setup apply, Terraform reported an EOF from the FSDR
CreateDrProtectionGroup POST after eleven managed resources had been created.
The original direct session returned exit 1. No source STOP or Failover had
started. The accepted request's outcome was ambiguous, so dependent steps were
stopped and native owned-group inventory/state reconciliation began before any
retry. The cause of the closed connection has not been isolated; it is not
classified as flaky without successful unchanged retry. Protected state,
responses and session logs remain available; the exclusive child lock was held
until verified cleanup, then released. No duplicate
submission or automatic success claim is made. The
[test record](sprint_E.4_tests.md) owns subsequent observed outcomes.

The retry inspected the same native scope twice, found no accepted primary group,
and applied a reviewed plan containing only the missing group and Failover plan.
Private provisioning and native crash recovery subsequently succeeded, with
[exact marker/correlation evidence](tests/native_crash_prerequisite_20261206.json).
The network cause remains unisolated; no service reliability improvement or
unattended success is inferred from this repair.

## BUG-2 — group settlement trails successful native execution

Item: PBI-018. Severity: medium. Status: fixed; settled groups and subsequent transitions verified.

The return Switchover reported SUCCEEDED, while the immediate reads of both
owned groups still reported UPDATING and an execution-in-progress detail. Their
roles had already returned correctly. The immediate ACTIVE assertion failed and
the original session exited 1. This was an observation race, not a failed
Switchover. The original snapshots and successful execution are retained.

The repair polls only the same owned mutual group pair, with a bounded deadline,
until the required roles, lifecycle and substate settle. Unexpected ownership or
terminal error fails closed. It does not update roles, reset state or submit
another execution. Native group GET has no installed CLI waiter. Resumption
reobserved ACTIVE groups and continued the existing returned guest check.
The same narrow check now precedes subsequent drill and planned-move assertions.

## BUG-3 — refreshed plan requires native Verify

Item: PBI-018. Severity: medium. Status: fixed through native Verify and successful precheck.

After the successful crash return and Switchover readiness check, the refreshed
normal Failover plan reported NEEDS_ATTENTION/NEEDS_VERIFICATION. Its attempted
precheck returned HTTP 409 IncorrectState, and the session exited 1. No rejected
precheck execution or additional workload transition was accepted.

Oracle's [Verify procedure](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/verify-plan.html)
requires reviewing and verifying each refreshed plan, even when refresh changes
no groups. The reviewed Failover plan retained the three expected built-in groups
(prechecks, Volume Groups Failover and Compute Launch). The repair submits native
Verify with its fresh ETag, observes the exact plan ACTIVE, then resumes the
precheck. All subsequent refreshes now include this explicit step. Original
refreshed snapshot, rejected response and session exit remain private evidence.

## BUG-4 — Stop Drill plan creation precedes its native precondition

Item: PBI-019. Severity: medium. Status: fixed; native drill, Stop Drill cleanup and readiness passed.

START_DRILL plan creation succeeded. Attempting to create STOP_DRILL while the
groups were ACTIVE returned HTTP 400 InvalidParameter, without starting a drill.
The session returned exit 1. OCI requires an actual running drill before creating
its Stop Drill plan. The corrected sequence resumes from the existing Start Drill
plan and creates Stop Drill only after successful Start Drill and guest checks.
The [Oracle procedure](https://docs.oracle.com/en/learn/full-stack-dr-quickvm-dr/)
confirms this ordering. No duplicate Start Drill plan or execution is submitted.

The same review found that native Search includes DR plans and execution history.
Those records legitimately grow during a drill and persist afterward. Compare
every other resource identity exactly before/after Stop Drill; preserve both full
inventories and verify that the projection excludes only those two history types.
Final teardown still requires exact full initial/final inventory equality. This
corrects the evidence method without weakening temporary-stack cleanup.

The installed OCI SDK model's exact drill substate is `DR_DRILL_IN_PROGRESS`.
The initial checker draft used the unprefixed human-readable token; corrected
the guide, checker and synthetic fixtures to the native model before accepting
any drill evidence. The narrow observer is reloaded after the current native
Start Drill execution, without repeating that service execution.

## BUG-5 — an already ACTIVE plan rejects refresh

Item: PBI-021. Severity: medium. Status: fixed; ACTIVE-plan precheck, return and final readiness passed.

The destination write returned all 50 bytes and its reverse replica reached
11:27:57 UTC, newer than the 11:25:11 UTC write confirmation. The subsequent
unconditional return-plan refresh returned HTTP 400 InvalidParameter because
the plan was already ACTIVE. The session returned exit 1; the rejected call
changed no plan or workload and no return execution was submitted.

The existing plan was reread and its expected nine built-in groups reviewed.
[Oracle's refresh rules](https://docs.oracle.com/en/cloud/iaas/disaster-recovery/cssgm/refresh-plan.html)
permit refresh for NEEDS_ATTENTION/NEEDS_REFRESH. The corrected procedure reads
native state first: refresh only NEEDS_REFRESH, review and Verify only
NEEDS_VERIFICATION, then require the exact owned plan ACTIVE before precheck.
An already ACTIVE plan proceeds through review/precheck directly. This preserves
the mandatory Verify after every actual refresh. The same guard now applies to
the final two normal-plan readiness checks. The verified write and newer replica
were reused without another write or workload move.

## BUG-6 — readiness precheck precedes reverse-replica availability

Item: PBI-021. Severity: medium. Status: fixed; actual replica readiness and both normal prechecks passed.

The planned return succeeded in 455 native seconds. Original ACTIVE roles and
the original-AD private guest's exact 50-byte response passed. The normal
Switchover precheck then failed its volume-group step: the native step log
reported the current reverse replica PROVISIONING. Availability must be observed
before protection prechecks, even after successful Switchover and guest checks.

The guide now waits for the exact current replica AVAILABLE and strictly newer
than the final write before either normal precheck. The first attempted native
Retry returned HTTP 405 MethodNotAllowed: OCI does not permit Retry for a failed
precheck and requires a new precheck execution. Both original failures and the
step log remain private evidence. After actual replica readiness, a new native
precheck was submitted against the same plan; no workload transition, marker
write or failed-history deletion was repeated. The final test record owns its
outcome.
