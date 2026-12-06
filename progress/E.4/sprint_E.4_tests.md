# E.4 functional test record

Status: PASS — all required Phase A gates and four acceptance cases verified,
2026-12-06. Regression: none; all Phase B gates skipped as recorded in
[PLAN](../../PLAN.md#sprint-e4---validate-failback-drills-and-planned-transitions).
The [accepted specification](sprint_E.4_design.md#test-specification) owns the
cases; the [test profile](../../docs/test-profile.md#e4-qualification) owns
selectors and toolchain. [Implementation](sprint_E.4_implementation.md) owns the
changes and [assessment](sprint_E.4_validation_assessment.md) their implications.

## Environment and execution

A fresh approved disposable child, inherited unchanged Security Zone, two ADs,
private subnets, OCI CLI 3.63.0 and pinned OCI provider 9.15.0 were used. The
actual VM shape was VM.Standard.E5.Flex, 1 OCPU and 8 GB RAM. Fixture values,
credentials, resource IDs, Terraform state/plans and original native responses
remain protected outside Git. The [native walkthrough](sprint_E.4_increment_demo.md)
owns configuration and direct commands, with every material stage's observed
result. Its one lab ran from 09:50:21 to cleanup verification at 12:20:53 UTC,
9032 seconds including waits and repairs. Original failures were retained.

## Gate A1 — smoke / SM-1

PASS, original exit 0. Selector `bash tests/smoke/test_transitions.sh` at
11:51:21 UTC checked pinned Terraform initialization/validation, existing native
prerequisites, new Bash/Python syntax, six native action/precheck help interfaces
and native plan Verify help. It did not perform a second deployment.

## Gate A2 — unit / UT-1 and UT-2

PASS, original exit 0. Selector
`python3 -B tests/unit/test_transition_evidence.py` at 11:51:21 UTC ran five
synthetic methods covering ownership/peer/role/readiness rejection, exact drill
substate and execution identity/type/plan/owner mismatch. UPDATING is rejected as
transition readiness. These tests establish checker behavior, not OCI acceptance.
Expected-red missing-module and missing-A3-environment failures remain retained.

## Gate A3 — native integration / IT-1–4

PASS, original exit 0, qualification at 12:22:28 UTC. After completing the actual
direct native journey and cleanup, selector
`E4_NATIVE_EVIDENCE="$E4_NATIVE_EVIDENCE" bash tests/integration/check-transitions.sh`
read the explicit protected evidence directory. It independently qualified the
saved actual API responses; it does not operate the cloud. The
[native receipt](tests/native_journey_20261206.json) records 16 successful required
native correlations and SHA256 hashes of the checked sources. Native archived
history contains 17 unique executions: 16 SUCCEEDED and the original FAILED
readiness precheck. Its replacement remains a separate successful execution.

### PBI-018 / IT-1 — crash return

PASS. Fresh native Failover after source STOP recovered the exact 37-byte marker.
Reverse preparation, newer replica and return precheck preceded return Switchover
(465 native seconds). Original ACTIVE roles, the current original-AD private
guest and exact distinct 44-byte post-crash marker passed. Both normal protection
prechecks passed after native plan preparation. Current VM boot membership,
volume group, native peer identity, expected subnet and AD were correlated.

### PBI-019 / IT-2 — drill

PASS. Start Drill took 247 native seconds; both current primary and private
drill guest independently returned the exact 44-byte marker while roles stayed
unchanged in DR_DRILL_IN_PROGRESS. Stop Drill took 331 seconds, removed the
temporary stack and restored normal readiness with a successful precheck. Full
inventories count 40 before and 45 after because native history persists; the
explicit non-history projection contains exactly the same 30 IDs in each.
Only drplan/drplanexecution metadata is excluded for this drill check.

### PBI-020 / IT-3 — planned outward

PASS. Native outward Switchover took 427 seconds. Roles exchanged correctly,
the current member's private destination guest/boot/AD/subnet matched and the
exact 44-byte marker returned. No public IPv4 or IPv6 connectivity was introduced.

### PBI-021 / IT-4 — planned return

PASS. The 50-byte destination write completed at 11:25:11.161089 UTC; native
AVAILABLE syncs at 11:17:56 and 11:22:45 were rejected as stale, and 11:27:57
qualified. Return Switchover took 455 seconds. Original placement/ACTIVE roles
and exact returned 50-byte guest data passed. The first normal readiness precheck
failed while the current reverse replica was PROVISIONING; native Retry returned
405 because prechecks require a new execution. After readiness, a new normal
Switchover precheck and Failover precheck passed. Original failed result and step
log remain archived; no workload move or marker write was repeated.

## Cleanup and preservation

PASS. Archived both protection-group snapshots, execution lists and 122 log
objects (759002 bytes), checking every object's downloaded size. Independent
scope/ownership and lineage review found four VMs (one RUNNING, three STOPPED),
four volume groups and four 47-GB boots before cleanup. Native Switchover source
termination groups were disabled by default. After native disassociation and
exact VM/storage cleanup, the saved Terraform plan contained ten deletes only,
reviewed against exact state IDs and scope before application. Apply reported
0 added, 0 changed, 10 destroyed. Full initial/final inventory is exactly empty,
managed state is empty, inherited zone identity/state is unchanged and the lock
is released. Delayed TERMINATING replicas were observed until absent. Historical
DELETED search records use the original inventory predicate; no criteria changed.

## Timing evidence for this run

Timing-only follow-up to the closed run. The [timing receipt](tests/timing_evidence_20261206.json)
retains source hashes, native timestamps, verification stamps and exact arithmetic;
the [runner progress log](tests/timing_runner_progress_20261206.log) retains the
stage boundaries. Times below are UTC on 2026-12-06. Whole-second wall figures
are rounded from the recorded timestamps. The Product Owner explicitly requested
these concise timing tables as an exception to the usual narrative format.

### Native service durations

These are OCI's `execution-duration-in-sec`, preserved verbatim from each
terminal native execution receipt. They exclude separate precheck executions
and external guest/replica verification. The adjacent creation/end timestamps
identify the native execution boundaries; the duration field is not recalculated
from `time-started`, which is a different native timestamp.

| Operation / retained receipt | `time-created` UTC | `time-ended` UTC | OCI duration, s |
| --- | --- | --- | ---: |
| Failover / `failover.json` | 10:08:19.763 | 10:11:03.954 | 164 |
| Crash-return Switchover / `return-execution.json` | 10:30:29.105 | 10:38:14.972 | 465 |
| Start Drill / `start-drill-execution.json` | 10:53:23.614 | 10:57:30.709 | 247 |
| Stop Drill / `stop-drill-execution.json` | 11:04:47.737 | 11:10:18.965 | 331 |
| Outward Switchover / `outward-execution.json` | 11:12:38.186 | 11:19:45.900 | 427 |
| Planned-return Switchover / `final-return-execution.json` | 11:49:49.066 | 11:57:24.150 | 455 |

### Measured wall-clock intervals

Native `time-created` is the available submission proxy, not a separately
instrumented client-send timestamp. Host verification stamps follow actual
assertions, rather than merely the native waiter reporting success.

| Interval | Explicit start UTC | Explicit end UTC | Wall time |
| --- | --- | --- | ---: |
| Crash source STOP initiation to exact recovered marker | `stop-started-at` 10:08:11 | `recovery-verified-at` 10:15:57 | 466 s / 7m 46s |
| Crash return to guest, roles and restored protection | `return-execution.json:time-created` 10:30:29.105 | `crash-return-verified-at` 10:48:30 | 1080.895 s ≈ 18m 1s |
| Planned outward to roles/private destination/exact marker verified | `outward-execution.json:time-created` 11:12:38.186 | `planned-outward-verified-at` 11:22:13 | 574.814 s ≈ 9m 35s |
| Planned return to original guest/roles and restored DR protection | `final-return-execution.json:time-created` 11:49:49.066 | `planned-return-verified-at` 12:04:58 | 908.934 s ≈ 15m 9s |
| Full integration runner stages 1–27 | `progress.log` stage 1 started 09:50:21 | stage 27 completed 12:20:53 | 9032 s / 2h 30m 32s |

The 909-second return boundary includes both application-marker verification
and restored DR protection. The guest Run Command service result was already
SUCCEEDED at 11:58:42.706, before the first normal Switchover precheck was
created at 11:58:50.976. There is no separate retained host exact-byte assertion
stamp between those events. Do not label 909 seconds as application outage.
The 466-second crash boundary measures a marker through the guest agent, not a
production application endpoint or traffic recovery objective.

### What explains the elapsed time

Prechecks are separate OCI executions: initial Failover 37 s; crash-return
Switchover 51 s; post-crash-return Switchover/Failover 50/38 s; Start Drill 49 s;
Stop Drill 54 s; post-drill protection 48 s; planned-return precheck 47 s.
After planned return, the first normal Switchover precheck FAILED in 50 s
(11:58:50.976–11:59:41.054). Its step log reported the current reverse replica
PROVISIONING. Native Retry returned HTTP 405 at 12:02:14.094982 because a failed
standalone precheck requires a new execution. After actual AVAILABLE readiness,
the fresh Switchover precheck ran 12:03:15.020–12:04:04.302 (OCI 49 s), then the
normal Failover precheck 12:04:09.368–12:04:50.084 (OCI 40 s). The combined
verification stamp is 12:04:58. The 264.044 s from failed-precheck creation to
fresh-precheck creation includes failure, diagnosis, readiness observation,
rejected Retry and runner resumption; it is not isolated replica provisioning
time. Native return end to combined verification is 453.850 s, about 7m 34s.

Replica freshness is another boundary. Stage 8's host observation window was
09:57:38–10:07:19 (581 s), while the qualifying native sync was 10:02:32,
293.905 s after the completed source write. Before crash return, the completed
write at 10:23:47.082407 preceded qualifying sync 10:25:21 by 93.918 s.
Before planned return, write 11:25:11.161089 preceded sync 11:27:57 by 165.839 s;
the older 11:17:56 and 11:22:45 syncs were correctly rejected. These last-sync
metadata deltas are not measured polling waits or times to first AVAILABLE.
The restored-protection snapshot eventually reports AVAILABLE with last sync
11:55:42 even though the earlier precheck observed PROVISIONING: last-sync time
alone does not establish when the replica became usable.

Guest service results use Run Command `time-created` to terminal `time-updated`:
crash-return read 10:41:15.986–10:43:17.446 (121.460 s), outward read
11:20:34.020–11:22:06.183 (92.163 s), planned-return read
11:58:01.322–11:58:42.706 (41.384 s). They measure command/agent execution,
not separate host verification or application boot time. The native receipt
and exact-byte checks establish the result; these timestamps only bound its
service execution.

Setup through reconciled apply was 09:50:21–09:55:36 (315 s), including the EOF,
absence checks and reviewed retry. Reverse preparation stages 14–15 took
10:16:22–10:29:30 (788 s), including cleanup, reverse replication, write,
freshness, plan and precheck. Crash return's longer verified interval includes
the observer settlement failure/resume and native Verify repair, with no second
workload transition. Drill start stage 18 took 10:49:46–11:02:19 (753 s), including
the Stop Drill plan-order rejection and observer reload as well as native start
and both guest checks. Stop Drill creation to readiness stamp took 406.263 s
(11:04:47.737–11:11:34), including normal precheck and resource comparison.

Planned-return preparation also includes an ACTIVE-plan Refresh rejection at
11:30:04.902994, followed by runner resumption at 11:48:53; that gap is outside
the 909-second return interval and must not be attributed to the 455-second
service execution or to replica sync. Unstamped repair/operator work cannot be
partitioned more finely from this log.

Archival stage 23 was 12:05:14–12:07:51 (157 s). Cleanup stages 25–27 were
12:08:31–12:20:53 (742 s), including native resource deletion, saved-plan review,
Terraform destroy and eventual inventory convergence. The first two post-destroy
inventories each still contained two resources. `final-3.json` is empty and
identical to `before.json` and `final.json`. The retained stage-27 source writes
`cleanup-verified-at` only after that comparison, empty state, unchanged zone
and lock release, at 12:20:53; the progress log completes stage 27 in the same
second. No later exact-baseline timestamp is needed or claimed, and no separate
UTC timestamps exist for each inventory attempt.

The four-hour E.4 figure was the full integration exercise planning budget.
The measured 2h 30m 32s covers the lab runner, including errors, repairs, waits,
archival and converged teardown. It excludes later A3 read-only qualification
(at 12:22:28), documentation and presentation QA. Intervals above overlap and
must not be added as independent components. The architecture
[Conclusions](sprint_E.4_validation_assessment.md#conclusions) separate workload
recovery, restored protection and whole-exercise time, and retain unknowns.

## Repairs and verification limits

[BUG-1–6](sprint_E.4_bugs.md) record the interrupted create, group settlement race,
required native Verify, Stop Drill creation order, ACTIVE Refresh rejection and
replica/precheck order. Each repair was qualified in the same actual lab without
rebaselining. The [recovery-example receipt](tests/recovery_example_qualification_20261206.json)
checks the actual absent-primary snapshots and saved two-create/eleven-noop
retry plan; checkpoint restoration was qualified locally after the failure, not
claimed as available in the original interrupted run. Original exits remain in
the native receipt, including the intentionally interrupted observer's misleading
last-read zero, which is not journey completion evidence.

This is one repaired native journey, not repeated unattended reliability,
production recovery targets, application consistency, invoice measurement or
independent-engineer acceptance. Manual post-failover Failover Refresh/Verify was
actually exercised; conditional SWITCHOVER Refresh/Verify branches were not
needed because those plans were ACTIVE. [Handover](sprint_E.4_handover.md) records
all-slide visual review and the qualified native presentation edit proof.

## Artifacts

The following retained logs preserve development progression and final selectors.
The newest final gate logs and receipts govern acceptance; older runs are
historical checkpoints, not substitute completion evidence.

[test_run_A1_smoke_20261206_0952.log](test_run_A1_smoke_20261206_0952.log).

[test_run_A1_smoke_20261206_100334.log](test_run_A1_smoke_20261206_100334.log).

[test_run_A1_smoke_20261206_104405.log](test_run_A1_smoke_20261206_104405.log).

[test_run_A1_smoke_20261206_115121.log](test_run_A1_smoke_20261206_115121.log).

[test_run_A2_unit_20261206_0955.log](test_run_A2_unit_20261206_0955.log).

[test_run_A2_unit_20261206_100334.log](test_run_A2_unit_20261206_100334.log).

[test_run_A2_unit_20261206_104405.log](test_run_A2_unit_20261206_104405.log).

[test_run_A2_unit_20261206_115121.log](test_run_A2_unit_20261206_115121.log).

[test_run_A3_integration_20261206_122228.log](test_run_A3_integration_20261206_122228.log).

[green_transition_evidence_20261206.log](tests/green_transition_evidence_20261206.log).

[integration_qualification_20261206_122228.json](tests/integration_qualification_20261206_122228.json).

[local_qualification_20261206_100334.json](tests/local_qualification_20261206_100334.json).

[local_qualification_20261206_104405.json](tests/local_qualification_20261206_104405.json).

[local_qualification_20261206_115121.json](tests/local_qualification_20261206_115121.json).

[native_crash_prerequisite_20261206.json](tests/native_crash_prerequisite_20261206.json).

[native_journey_20261206.json](tests/native_journey_20261206.json).

[native_presentation_layout_20261206.json](tests/native_presentation_layout_20261206.json).

[presentation_qualification_20261206.json](tests/presentation_qualification_20261206.json).

[recovery_example_qualification_20261206.json](tests/recovery_example_qualification_20261206.json).

[red_native_journey_20261206.log](tests/red_native_journey_20261206.log).

[red_transition_evidence_20261206.log](tests/red_transition_evidence_20261206.log).

[documentation_qualification_20261206.json](tests/documentation_qualification_20261206.json).

[Timing receipt](tests/timing_evidence_20261206.json).

[Runner timing log](tests/timing_runner_progress_20261206.log).

[Timing presentation qualification](tests/timing_presentation_qualification_20261206.json).

[Timing reporting audit](tests/timing_reporting_qualification_20261206.json).
