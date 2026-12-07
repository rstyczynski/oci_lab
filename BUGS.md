# Project bugs

This is the single authoritative defect register for the entire project.
Use stable global BUG IDs in plans, progress tracking and reports. The discovery
sprint and assigned corrective sprint are metadata, not part of a bug’s ID.
[Local policy](RUP_patch.md#project-wide-bug-register) defines reporting,
assignment, closure and migration. [PLAN](PLAN.md) owns sprint scheduling;
[BACKLOG](BACKLOG.md) owns product items; [progress board](PROGRESS_BOARD.md)
tracks scheduled execution. Historical native receipts remain unchanged.

## Allocation and migration

Next bug ID: BUG-026.

On 2026-12-07, 25 existing defect records were migrated in existing sprint order
and original numeric bug order. This deterministic allocation is not a claim
about the exact time each bug was discovered. IDs are never reused or renumbered.
Sprint-local aliases below preserve old links; those files now contain references
only. They are not separate editable bug registers. Similar symptoms were not
merged without a proven common cause.

Current fields below carry the migrated recorded status. Investigation sections
retain historical checkpoints, including earlier pending/failed outcomes. An
open historical cause remains open even if a later workaround let a run pass.
The superseded scope-probe defect is closed by the recorded Product Owner scope
decision, not relabeled as an implemented fix. No code fix or new cloud run was
performed by this registry migration.

<a id="bug-001"></a>

## BUG-001: Marker command unnecessarily requires sudo

**Status:** fixed

**Severity:** high

**Affected item:** PBI-031

**Discovered in:** E.2

**Assigned sprint:** E.2

**Legacy alias:** E.2 BUG-01 ([original reference](progress/E.2/sprint_E.2_bugs.md#bug-01-marker-command-unnecessarily-requires-sudo))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-031. Severity: high. Status: fixed.

The first A3 attempt reached actual source Run Command smoke, then marker
write failed with exit code 1 and a sudo password/terminal error. The source
image has no passwordless administrator permission for ocarun. The native
marker path /var/tmp is writable by that user, so administrator privileges
are unnecessary. The correction removes sudo from write and recovered read,
preserves umask 077 and sync, and adds assertions to the existing UT-5 marker
checks. The test failed before this correction. New A1/A2 and a clean live
A3 retry must verify the repair before the bug is called fixed.

Oracle's [Run Command privileges](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm)
document ocarun execution and the separate administrator configuration. No
sudoers modification, alternate access technology or requirement change is
needed. The [test record](progress/E.2/sprint_E.2_tests.md) owns results and cleanup state.

Verification: attempt 4 completed both the unprivileged source marker write
and exact standby read successfully, without sudoers changes or agent reset.
The [final receipt](progress/E.2/tests/A3_attempt4_receipt_20261205.json) verifies exact bytes.
Its later launcher interruption affects formal gate exit, not the observed
privilege repair. The whole-command retry remains tracked separately.


<a id="bug-002"></a>

## BUG-002: Provider delete does not disable group replication

**Status:** fixed

**Severity:** high

**Affected item:** PBI-031

**Discovered in:** E.2

**Assigned sprint:** E.2

**Legacy alias:** E.2 BUG-02 ([original reference](progress/E.2/sprint_E.2_bugs.md#bug-02-provider-delete-does-not-disable-group-replication))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-031. Severity: high. Status: fixed.

Failure cleanup returned 409 Conflict: the volume group cannot be deleted
while replication is enabled. Provider 9.15.0's Delete method calls native
DeleteVolumeGroup directly. The [vendor issue](https://github.com/oracle/terraform-provider-oci/issues/2548)
reports that same behavior. The [native update contract](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/bv/volume-group/update.html)
supports removing replica destinations and requires the complete member list.

Owned-state recovery verified the source group identity, run tag, compartment,
AD and absence from baseline before another native delete confirmed 409. An
attempt to disable replication with an empty member list returned 400, at
least one volume required, and made no change. Repeating the native update
with the original sole member, empty replica destinations and
preserve-volume-replica false returned UPDATE_PENDING. The original process
exited 1 and reported incomplete cleanup. A new cleanup-only invocation
reacquired the same child lock and resumed the existing guarded teardown.
Its final outcome and baseline equality remain pending.

Before another exercise, specify and test a Terraform-owned replication-disable
update before destroy, preserving group membership and scope. This uses the
selected native technology; it does not authorize a competing lifecycle engine
or a provider upgrade. Preserve acceptance criteria and prove unattended cleanup
on the next live attempt. The [test record](progress/E.2/sprint_E.2_tests.md) owns results.

Verification: attempt 2 automatically applied the guarded native Terraform
disable plan, removed its activated group/boot volume and source infrastructure,
and reached exact empty inventory equality at 00:28:15Z without manual cleanup.
Its A3 failure came from [BUG-003](#bug-003), not this repaired teardown prerequisite.


<a id="bug-003"></a>

## BUG-003: Compute CLI flattens VNIC launch options

**Status:** fixed

**Severity:** high

**Affected item:** PBI-031

**Discovered in:** E.2

**Assigned sprint:** E.2

**Legacy alias:** E.2 BUG-03 ([original reference](progress/E.2/sprint_E.2_bugs.md#bug-03-compute-cli-flattens-vnic-launch-options))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-031. Severity: high. Status: fixed; full PBI qualification remains incomplete.

Attempt 2 proved a strictly newer replica sync and native activation with a
single verified boot member, then installed OCI CLI 3.63.0 rejected
--create-vnic-details before any launch request. Native source replication
disable subsequently applied successfully during automatic cleanup. The
repair uses --subnet-id and --assign-public-ip false for the same private
subnet. UT-5 now sends its actual captured launch arguments through installed
CLI --help, without a cloud request; the unsupported flag failed first and
the corrected invocation passed. Existing JSON assertions remain. Fresh
A1/A2 and a clean live retry are still required; no acceptance or scope changes.
See the [current test record](progress/E.2/sprint_E.2_tests.md).

Verification: fresh A1/A2 passed and attempt 3 launched the actual private
standby from the exact activated boot member. Its VNIC and boot attachment
checks passed. The later recovered-marker timeout is [BUG-004](#bug-004), not a launch
argument failure. Automatic cleanup also completed on that attempt.


<a id="bug-004"></a>

## BUG-004: Standby guest Run Command plugin unavailable

**Status:** open

**Severity:** high

**Affected item:** PBI-031

**Discovered in:** E.2

**Assigned sprint:** Unassigned

**Legacy alias:** E.2 BUG-04 ([original reference](progress/E.2/sprint_E.2_bugs.md#bug-04-standby-guest-run-command-plugin-unavailable))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-031. Severity: high. Status: open; root cause unproven.

Attempt 3 completed native activation, private standby Compute RUNNING and
exact activated-boot attachment. Native plugin details nevertheless report
INVALID with a local Unix socket connection-refused error; source plugin is
RUNNING. The source and standby launch modes and boot/network options match.
Captured serial console ends during dracut pre-mount, so API RUNNING alone
does not prove guest readiness. Exact recovered marker remains unverified.

A bounded standby-only native disable/enable was selected as a diagnostic
repair under existing scope. Exact instance name, ownership tag, RUNNING state
and original plugin configuration were checked before preparing private
inputs. The environment rejected the DISABLED update before execution, as it
had rejected the preceding update help command. No configuration changed and
no alternate execution path bypassed the rejection. Scoped update access was
requested asynchronously. The current bounded test and automatic teardown
continue. Serial-console capture/retrieval succeeded and the exact temporary
cloud history was deleted successfully; raw boot text stays protected.

The [agent receipt](progress/E.2/tests/A3_attempt3_agent_diagnostic_20261205.json) records
observed outcomes. No claim is made that toggling would fix the root cause.
If access is enabled, inspect the current run first; never update a terminated
or replaced instance using saved inputs.

[BUG-004](#bug-004) current outcome: attempt 3 exited 1 after the recovered-marker timeout.
Automatic cleanup reached cleanup-verified at 01:19:34Z with exact empty
inventory equality. Both downstream watchers stopped without running gates.
The current resume again encountered an environment rejection for native
instance-update help. No mutation or new cloud exercise was attempted. The
old standby is gone; discard its saved mutation inputs as execution candidates.
The retrieved console excerpt did not specify offset/length, so its ending at
dracut pre-mount does not prove a boot stall there. Full guest-log diagnosis
and an observed native recovery remain required before another qualification.

[BUG-004](#bug-004) diagnostic continuation: explicit environment escalation admitted native
instance-update help and the bounded attempt-4 observer. The former default
execution denial is resolved for this diagnostic path. The source plugin is
RUNNING on attempt 4; the standby has not yet been reached and no reset has
been observed. Root cause and repeatable recovery remain unproved. See the
[current diagnostic evidence](progress/E.2/tests/A3_attempt4_diagnostic_20261205.json).


<a id="bug-005"></a>

## BUG-005: Moving-instance destination AD unspecified

**Status:** fixed

**Severity:** high

**Affected item:** PBI-011.1

**Discovered in:** E.3

**Assigned sprint:** E.3

**Legacy alias:** E.3 BUG-1 ([original reference](progress/E.3/sprint_E.3_bugs.md#bug-1-moving-instance-destination-ad-unspecified))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-011.1. Severity: high. Status: fixed. Verified by final A1 and A2 logs in the test record.
> The [red mock apply](progress/E.3/tests/red_topology_apply.log) failed the explicit standby AD
> assertion while default-off passed. recovery.tf mapped a subnet but omitted
> `destination_availability_domain`. Set it to the approved standby AD. This fixes
> a configuration gap; no live FSDR failure or recovery is claimed.
> The first [plan-only attempt](progress/E.3/tests/red_topology.log) could not resolve computed
> member values; revised only the recovery test to mocked apply, which creates no
> OCI resources, to compare the actual constructed topology.


<a id="bug-006"></a>

## BUG-006: E.1's conditional recipe probe was reused for unconditional E.3 acceptance

**Status:** closed

**Resolution:** Superseded by the [Product Owner’s explicit scope decision](progress/E.3/sprint_E.3_openquestions.md#product-owner-decision--2026-12-05); no implemented fix is claimed.

**Severity:** high

**Affected item:** PBI-011.2

**Discovered in:** E.3

**Assigned sprint:** E.3

**Legacy alias:** E.3 BUG-2 ([original reference](progress/E.3/sprint_E.3_bugs.md#bug-2-e1s-conditional-recipe-probe-was-reused-for-unconditional-e3-acceptance))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-011.2. Severity: high. Status: superseded by the explicit
> [Product Owner scope decision](progress/E.3/sprint_E.3_openquestions.md#product-owner-decision--2026-12-05).
> The following paragraph preserves the earlier checkpoint; it is not a current
> policy-change or approval request. Private placement remains mandatory.
> The first live E.3 run observed an ACTIVE inherited recipe containing only
> `deny load_balancer_with_weak_SSL_communication` and recorded
> subnet-denial-policy-absent. E.1 permitted that case; UC-01/NFR-01/PBI-017 do not
> waive enforcement for E.3. Qualification was terminated before primary STOP;
> owned native failure cleanup is being verified. The shared recipe was preserved.
> The in-scope fix adds a pre-apply check of effective inherited private-access
> controls. Pure positive/negative policy tests pass; the live read-only rejection
> must be verified after teardown. The [external policy decision](progress/E.3/sprint_E.3_openquestions.md)
> remains required even after the code fix: no check can enable absent shared policy.


<a id="bug-007"></a>

## BUG-007: Native Object Storage CLI list envelope differs from synthetic fixture

**Status:** fixed

**Severity:** high

**Affected item:** PBI-011.2

**Discovered in:** E.3

**Assigned sprint:** E.3

**Legacy alias:** E.3 BUG-3 ([original reference](progress/E.3/sprint_E.3_bugs.md#bug-3-native-object-storage-cli-list-envelope-differs-from-synthetic-fixture))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-011.2. Severity: high. Status: fixed.
> The canceled native run's empty object list was `{"prefixes":[]}`. Review found
> that nonempty native --all responses use a data array, while the initial synthetic
> fixture used data.objects. Added strict normalization of native data arrays,
> wrapped objects and the observed empty response to an objects array. Unknown
> shapes or missing object metadata fail closed; name/size fields are requested
> explicitly. Native execution had not begun and the bucket was empty, so this
> run had no FSDR log objects to lose. Updated archive tests cover native-empty,
> native-array and wrapped responses before final A1/A2. Live archive correctness
> with real execution logs was subsequently verified in both complete repaired-source
> attempts: six logs/50,979 bytes each, archived before native state changes.


<a id="bug-008"></a>

## BUG-008: Post-failover group state and terminal cleanup work requests

**Status:** fixed

**Severity:** high

**Affected item:** PBI-011.2

**Discovered in:** E.3

**Assigned sprint:** E.3

**Legacy alias:** E.3 BUG-4 ([original reference](progress/E.3/sprint_E.3_bugs.md#bug-4-post-failover-group-state-and-terminal-cleanup-work-requests))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-011.2. Severity: high. Status: fixed; both repaired-source unattended attempts passed.
> The following chronology retains the failures and repair; current verification is below.
> The scope-revised attempt passed precheck, STOP, native Failover and exact private
> guest marker, then disassociation failed because its peer required manual restate.
> The success-only CLI waiter hid the terminal failure until read-only inspection.
> Original exit 143 is retained after stopping only that failed request's waiter;
> no second attempt started. Six logs totaling 50,720 bytes were archived before
> state changes. A later successful native role-update request and ACTIVE destination
> were observed; the initiating actor is not established by that observation. Our
> same-role request using an older ETag returned 412, and a fresh read prevented an
> unnecessary retry because the group was already ACTIVE. Cleanup reconciliation,
> a guard for this exact post-failover condition and explicit terminal-state handling
> are required before two new unattended attempts.

The first repair's native retry passed recovery but rejected the manual-restate
reason at cleanup, returning original exit 1. The native detail was exactly 255
characters and ended inside its group identifier. Full execution identity and the
manual-restate phrase were intact; the guard incorrectly expected a second full
identifier in that free text. The new red/green UT-8 case reproduces truncation
and rejects a foreign execution reason. Full group/run/compartment/peer checks
remain structured and exact. Fresh A1/A2 at 22:58:09 UTC passed. During scoped
reconciliation, the corrected native same-role update returned SUCCEEDED and the
group reread ACTIVE. Automatic two-attempt qualification remains due.

### [BUG-008](#bug-008) current verification — 2026-12-06

The [final A3 pair](progress/E.3/tests/unattended_qualification_20261206.json) passed original
exits 0/0 on unchanged repaired source, including successful owned native restate,
both-peer ACTIVE checks, successful disassociation, archive byte checks, recovered
resource cleanup, source replication disable, empty state and exact baseline
comparison after each. The two failed original exits remain 143 and 1; both were
exactly reconciled before new admission and are not counted as passes. Runtime
variation is not attributed to the repair or host idle-sleep prevention. No open
product defect remains from these four fold-in findings; final handover still
has its own quality gate.


<a id="bug-009"></a>

## BUG-009: Embedded Python indentation in the direct native walkthrough

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-017

**Discovered in:** E.3

**Assigned sprint:** E.3

**Legacy alias:** E.3 BUG-5 ([original reference](progress/E.3/sprint_E.3_bugs.md#bug-5-embedded-python-indentation-in-the-direct-native-walkthrough))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-017 handover material. Severity: medium. Status: fixed and verified in the completed corrected native journey. Native replica metadata was valid, but the
> walkthrough's multiline Python comparison inherited four spaces after its
> unindented import line and raised IndentationError. Bash syntax checks did not
> compile embedded Python. No source STOP or Failover had been submitted.
> The local read-only poll was interrupted; its original shell exit is 130 and
> its log is preserved. The child lock and native resources were retained.

Unindented the Python body, compiled every embedded Python command and checked
the actual newer timestamp and an older/equal boundary. Restored only shell
variables/functions from retained native inputs/outputs, independently reread
the exact owned source RUNNING, and reran the corrected direct block successfully
at 00:35:34 UTC. The [comparison receipt](progress/E.3/tests/native_timestamp_comparison_20261206.json)
retains compilation, boundary checks and original failed-log hashes. The A1/A2/A3 product source was unchanged and its two original
zero exits remain valid. The corrected native journey subsequently completed all 21 blocks, exact guest
marker and empty state/baseline; its resumed shell exited 0. The interrupted
manual session is not an unattended pass.


<a id="bug-010"></a>

## BUG-010: connection closed during native protection-group creation

**Status:** fixed

**Severity:** high

**Affected item:** PBI-018

**Discovered in:** E.4

**Assigned sprint:** E.4

**Legacy alias:** E.4 BUG-1 ([original reference](progress/E.4/sprint_E.4_bugs.md#bug-1--connection-closed-during-native-protection-group-creation))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-018. Severity: high. Status: fixed through native reconciliation.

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
[test record](progress/E.4/sprint_E.4_tests.md) owns subsequent observed outcomes.

The retry inspected the same native scope twice, found no accepted primary group,
and applied a reviewed plan containing only the missing group and Failover plan.
Private provisioning and native crash recovery subsequently succeeded, with
[exact marker/correlation evidence](progress/E.4/tests/native_crash_prerequisite_20261206.json).
The network cause remains unisolated; no service reliability improvement or
unattended success is inferred from this repair.


<a id="bug-011"></a>

## BUG-011: group settlement trails successful native execution

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-018

**Discovered in:** E.4

**Assigned sprint:** E.4

**Legacy alias:** E.4 BUG-2 ([original reference](progress/E.4/sprint_E.4_bugs.md#bug-2--group-settlement-trails-successful-native-execution))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-018. Severity: medium. Status: fixed; settled groups and subsequent transitions verified.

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


<a id="bug-012"></a>

## BUG-012: refreshed plan requires native Verify

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-018

**Discovered in:** E.4

**Assigned sprint:** E.4

**Legacy alias:** E.4 BUG-3 ([original reference](progress/E.4/sprint_E.4_bugs.md#bug-3--refreshed-plan-requires-native-verify))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-018. Severity: medium. Status: fixed through native Verify and successful precheck.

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


<a id="bug-013"></a>

## BUG-013: Stop Drill plan creation precedes its native precondition

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-019

**Discovered in:** E.4

**Assigned sprint:** E.4

**Legacy alias:** E.4 BUG-4 ([original reference](progress/E.4/sprint_E.4_bugs.md#bug-4--stop-drill-plan-creation-precedes-its-native-precondition))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-019. Severity: medium. Status: fixed; native drill, Stop Drill cleanup and readiness passed.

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


<a id="bug-014"></a>

## BUG-014: an already ACTIVE plan rejects refresh

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-021

**Discovered in:** E.4

**Assigned sprint:** E.4

**Legacy alias:** E.4 BUG-5 ([original reference](progress/E.4/sprint_E.4_bugs.md#bug-5--an-already-active-plan-rejects-refresh))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-021. Severity: medium. Status: fixed; ACTIVE-plan precheck, return and final readiness passed.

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


<a id="bug-015"></a>

## BUG-015: readiness precheck precedes reverse-replica availability

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-021

**Discovered in:** E.4

**Assigned sprint:** E.4

**Legacy alias:** E.4 BUG-6 ([original reference](progress/E.4/sprint_E.4_bugs.md#bug-6--readiness-precheck-precedes-reverse-replica-availability))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-021. Severity: medium. Status: fixed; actual replica readiness and both normal prechecks passed.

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


<a id="bug-016"></a>

## BUG-016: The native Search inventory reaches its 100-record limit

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-032

**Discovered in:** E.4.1

**Assigned sprint:** E.4.1

**Legacy alias:** E.4.1 BUG-1 ([original reference](progress/E.4.1/sprint_E.4.1_bugs.md#bug-1-the-native-search-inventory-reaches-its-100-record-limit))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> **Item:** PBI-032. **Severity:** medium. **Status:** fixed (fresh inventory, archival, exact cleanup and A3 verified).

The first stage 23 attempt stopped with exit 1 during its before-cleanup
inventory. OCI Search returned exactly 100 historical/current records and a
continuation page. The completeness assertion correctly failed before archival,
disassociation or deletion; all workload transitions and protection checks had
already passed. The original response and partial inventory remain protected,
and the original session exit is retained.

The current [walkthrough](progress/E.4.1/sprint_E.4.1_increment_demo.md) now uses the installed
CLI-supported native limit of 1,000, preserving the no-continuation assertion.
Inventories above that limit still fail closed and need native pagination;
truncation cannot qualify teardown. The same run, original baseline, fixture,
state and lock were restored from its protected checkpoint; no workload
transition was repeated. This bounded documentation/inventory fix folds into
PBI-032 and does not change architecture or product scope.

[Repair receipt](progress/E.4.1/tests/inventory_pagination_repair.json) records the observed
failure and decision. Resumed inventory contained all 115 records without
continuation; 115 log objects passed byte checks, exact cleanup passed and final
A3 exited 0. The
[implementation record](progress/E.4.1/sprint_E.4.1_implementation.md) and
[test record](progress/E.4.1/sprint_E.4.1_tests.md) own integration and final outcomes.


<a id="bug-017"></a>

## BUG-017: Saved-plan Boolean representation

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-034

**Discovered in:** E.5

**Assigned sprint:** E.5

**Legacy alias:** E.5 BUG-1 ([original reference](progress/E.5/sprint_E.5_bugs.md#bug-1-saved-plan-boolean-representation))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-034. Severity: medium. Status: fixed.

The first create-plan review rejected an otherwise scoped thirteen-create plan
before any apply. The provider serializes the primary VNIC `assign_public_ip`
as the string `"false"`; the reused helper compared it with JSON false.
The E.5 walkthrough now compares its string representation with `"false"`,
rejecting public true while supporting the native schema. The same saved plan
passed after the repair and was applied without a new baseline, state or lock.
The original stage-04 log and initial-session exit remain protected. Local
negative plan checks and the fresh native guest checks verify the boundary.
This was an autonomous coordinator repair, with no operator input.

The separate future operator helper was removed at the Product Owner’s request.
The native E.5 walkthrough retains the corrected type comparison above.


<a id="bug-018"></a>

## BUG-018: Native plan readiness substate

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-034

**Discovered in:** E.5

**Assigned sprint:** E.5

**Legacy alias:** E.5 BUG-2 ([original reference](progress/E.5/sprint_E.5_bugs.md#bug-2-native-plan-readiness-substate))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-034. Severity: medium. Status: fixed before execution.

SDK inspection during live setup found that NEEDS_REFRESH/NEEDS_VERIFICATION
are lifecycle substates. The initial local adaptation tested lifecycle-state.
Both the current walkthrough and queued protected stage 17 were corrected
before that stage executed. The installed native SDK constants and syntax
checks supported the correction; the live normal-plan precheck was still pending at that checkpoint.
No rejected cloud Refresh or Verify occurred from this local defect.

The queued native substate correction was exercised successfully: the returned normal plan reported NEEDS_ATTENTION/NEEDS_REFRESH, Refresh and Verify succeeded, and the final ACTIVE-plan Failover precheck passed before archival. Both native boot-lineage inspections also passed before cleanup.


<a id="bug-019"></a>

## BUG-019: Resumed coordinator omitted a required checkpoint input

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-034

**Discovered in:** E.5

**Assigned sprint:** E.5

**Legacy alias:** E.5 BUG-3 ([original reference](progress/E.5/sprint_E.5_bugs.md#bug-3-resumed-coordinator-omitted-a-required-checkpoint-input))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-034. Severity: medium. Status: fixed.

All thirteen resources and private endpoint/membership assertions passed in
stage 5. The local resume wrapper then failed while saving its checkpoint
because OCI_LAB_FIXTURE had not been restored from the native fixture variable. The observed shell error was `declare: OCI_LAB_FIXTURE: not found`.
The coordinator restored that runtime variable, inspected the completed native
apply and resumed at source-marker write. No apply, transition or baseline was
repeated. Stage 5's native-success evidence and original coordinator exit remain
protected. Checkpoints now also source the native pre-apply settings before
restoring later variables. The fresh source write/replication and later stages
verify continued execution. This is coordinator assistance without operator input.

Final documentation syntax validation also caught an apostrophe in the checkpoint branch’s required-variable message. The message was corrected, and all 24 Bash blocks plus the actual checkpoint restoration were rechecked before closure.


<a id="bug-020"></a>

## BUG-020: Source Run Command plugin socket refused connection

**Status:** fixed

**Severity:** high

**Affected item:** PBI-034

**Discovered in:** E.5

**Assigned sprint:** E.5

**Legacy alias:** E.5 BUG-4 ([original reference](progress/E.5/sprint_E.5_bugs.md#bug-4-source-run-command-plugin-socket-refused-connection))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-034. Severity: high. Status: fixed.

The initial source-marker request stayed ACCEPTED. A read-only native plugin
query reported Compute Instance Run Command INVALID with a refused connection
to its local Oracle Cloud Agent plugin socket. Other monitoring plugins were
RUNNING. The observed message identifies the failed local connection; the cause
of the plugin process failure is unproven. No source STOP or recovery execution
had begun. The diagnostic remains in protected raw evidence, with a
[sanitized receipt](progress/E.5/tests/source_agent_diagnostic.json).

After observing the initial enablement window, the coordinator verified the
owned running source and exact still-ACCEPTED marker request, then submitted one
native SOFTRESET on that same VM before marker verification. No replacement VM,
lab, state, marker request or baseline was created. Native plugin enablement
propagation and restart guidance informed the repair boundary:
[Oracle Cloud Agent](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/manage-plugins.htm)
and [agent troubleshooting](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/manage-plugins-troubleshooting.htm).
The same marker request and agent status continued to be polled. Repair outcome
and its contribution to total time were still pending at that checkpoint.

The same original marker request succeeded at the source verification checkpoint at 17:48:20Z after the scoped reboot. All 37 bytes matched. The native plugin status still lagged that successful guest execution, so status health is not inferred solely from its cached report. [Recovery receipt](progress/E.5/tests/source_agent_recovery.json) retains exact boundaries. A newer-than-write replica remains required before STOP; post-recovery guest checks remain required.

The later native plugin observation reported RUNNING at 17:49:48Z. Both the original command and native plugin health therefore recovered in the same VM. This supports recovery from the observed fault; it does not establish its underlying cause or repeatability.


<a id="bug-021"></a>

## BUG-021: Source Run Command plugin socket connection refusal

**Status:** fixed

**Severity:** high

**Affected item:** PBI-035

**Discovered in:** E.6

**Assigned sprint:** E.6

**Legacy alias:** E.6 BUG-1 ([original reference](progress/E.6/sprint_E.6_bugs.md#bug-1-source-run-command-plugin-socket-connection-refusal))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-035. Severity: high. Status: fixed.

The original source marker request remained ACCEPTED after provisioning. The first read-only plugin query reported that the plugin had not registered; a later native response reported INVALID with a refused local Oracle Cloud Agent plugin socket. This repeats the observed E.5 symptom, but the underlying cause remains unproven. No Switchover had begun.

The published stage 7 recovery branch verifies the exact owned original-AD RUNNING VM, original ACCEPTED request and absence of marker completion/outward submission, then performs one native SOFTRESET of that same VM. This is a fold-in recovery using existing scoped authorization, without changing scope, fixture, state, marker request or baseline. Original native responses and recovery boundaries remain protected. At that checkpoint, exact source bytes and later data/protection checks were still pending.

The source reboot completed RUNNING at 20:08:46 UTC, but a post-reboot heartbeat
still reported INVALID with a different refused local plugin socket. Monitoring
plugins reported RUNNING. After allowing the documented plugin settling window,
the coordinator selected native per-plugin disable/enable through UpdateInstance,
preserving and restoring the complete original agent configuration with ETag
checks. The original guest command remains the only source write request.
The initial recovery decision required native STOPPED and subsequent source-byte verification; recovery was then pending. The later exact-command-success branch below superseded that wait. Oracle’s native plugin-management
documentation supports this operation; it does not establish this fault’s cause.

The original marker succeeded at 20:20:10.792134 UTC, with all 37 source bytes
exact. The next plugin heartbeat reported RUNNING. Native STOPPED was never
observed during the disable wait, so the coordinator stopped that local polling
process and immediately restored the full original agent configuration through
an ETag-guarded update. Exact configuration comparison passed before any
Switchover. Source reboot and disable request overlap this recovery; the evidence
does not isolate which action, if either, caused it. No duplicate marker or
workload transition was submitted. The published conditional branch now also
ends its wait on exact success of the original command, then restores settings.
The queued stage 9 verifies exact restored configuration and RUNNING plugin
before any transition. All subsequent data/protection checks and exact cleanup passed in the completed run. Fixed describes the recovered test obstruction; the plugin fault’s cause and reliable repair remain unproven.


<a id="bug-022"></a>

## BUG-022: Read-only return-plan diagnostic connection timeout

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-035

**Discovered in:** E.6

**Assigned sprint:** E.6

**Legacy alias:** E.6 BUG-2 ([original reference](progress/E.6/sprint_E.6_bugs.md#bug-2-read-only-return-plan-diagnostic-connection-timeout))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-035. Severity: medium. Status: fixed.

A read-only matching-plan query returned ConnectTimeout at 20:43:02 UTC while
the original Create DR Plan CLI wait was still active. The same read-only query
retried outside the sandbox found one ACTIVE matching Switchover plan. A native
resource-filtered work-request query then succeeded and proved CREATE_DR_PLAN
finished SUCCEEDED at 20:39:07.322 UTC. During reconciliation the original CLI
wait completed and the untouched worker advanced to its original distinct-write
request. No process stop, repeat creation or duplicate transition occurred.
The evidence does not establish whether the first connection timeout came from
transient connectivity or the sandbox boundary. Original stderr and native
responses remain protected; subsequent native reads recovered. This diagnostic
failure does not waive later guest/data/protection or exact-cleanup criteria.


<a id="bug-023"></a>

## BUG-023: Object list response can be an array

**Status:** fixed

**Severity:** high

**Affected item:** PBI-037

**Discovered in:** E.7

**Assigned sprint:** E.7

**Legacy alias:** E.7 BUG-1 ([original reference](progress/E.7/sprint_E.7_bugs.md#bug-1-object-list-response-can-be-an-array))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-037. Severity: high. Status: fixed and verified.

The first source proof observation stopped with jq `Cannot index array with string ("objects")` after successful provisioning. OCI CLI returned `.data` as an array; the draft proof loop expected `.data.objects`. The walkthrough and archive/delete list projections now accept both native response forms, matching the established native log handling. The original failed block/log and live state are retained privately. Resume at stage 6, which only reads reports and writes local evidence. No provisioning or native drill request is repeated. The repaired source read, native journey and final A3 qualification passed.


<a id="bug-024"></a>

## BUG-024: Read-only qualifier wrapper quoting

**Status:** fixed

**Severity:** high

**Affected item:** PBI-037

**Discovered in:** E.7

**Assigned sprint:** E.7

**Legacy alias:** E.7 BUG-2 ([original reference](progress/E.7/sprint_E.7_bugs.md#bug-2-read-only-qualifier-wrapper-quoting))

### Investigation, correction and verification evidence

**Original checkpoint metadata (historical):**

> Item: PBI-037. Severity: high. Status: fixed and verified.

The first post-teardown A3 wrapper invocation failed Bash parsing because an
apostrophe in its required-environment error word was unbalanced inside parameter
expansion. The native run had already completed with resumed exit 0 and exact
teardown. Removed the apostrophe. The smoke check now syntax-checks each Bash
file separately; passing multiple files to `bash -n` had checked only the first
file. Smoke and read-only qualification passed against the original completed
receipts. No cloud operation is repeated and the failing A3 log is retained.


<a id="bug-025"></a>

## BUG-025: Replica freshness checkpoint can select a later report of an unchanged marker

**Reported:** 2026-12-07

**Status:** fixed

**Severity:** medium

**Affected item:** PBI-037

**Discovered in:** E.7.1

**Assigned sprint:** E.7.2

**Legacy alias:** E.7.1 BUG-1 ([original reference](progress/E.7.1/sprint_E.7.1_bugs.md#bug-1-replica-freshness-checkpoint-can-select-a-later-report-of-an-unchanged-marker))

### Investigation, correction and verification evidence

### Symptom

The [stage-2 freshness gate](progress/E.7.1/sprint_E.7.1_increment_demo.md#stage-2-verify-the-source-and-wait-for-replication)
uses the accepted source report object’s `time-created` as `marker-completed-at`.
The report can be a later observation of the same marker, rather than the first
post-write proof. The gate can consequently wait for a sync newer than an
unnecessarily late checkpoint even when a prior recovery point could satisfy
the original marker-write requirement.

The [poll record](progress/E.7.1/tests/replica_readiness.jsonl) shows a 468-second readiness wait:
the replica was first observed AVAILABLE at 07:24:04 UTC with last sync 07:21:02,
before the selected 07:22:09.123 checkpoint. At 07:29:58, the poller first observed
last sync 07:26:04 and advanced. [Timing evidence](progress/E.7.1/tests/timing_breakdown.json)
retains the original boundaries. The record establishes the gate’s behavior;
it does not establish that the earlier replica contained the marker, that OCI
metadata was stale, or how much of this run’s wait the defect caused.

### Root cause

The [publisher](infra/lab/marker_publisher.py) correctly creates and fsyncs
one unique local marker when absent in the original AD. It then reads that file
and publishes a new observation approximately every 15 seconds without rewriting
it. Each observation gets a new Object Storage creation timestamp.

The observer selects the earliest valid report after `live-started-at`, then
uses that report’s creation time as the replication threshold. This conflates
freshness of an observation with the immutable original marker write. The
[recorded timestamp reset](progress/E.7.1/sprint_E.7.1_tests.md#timing-and-interpretation) after
consolidated stage 1 can also exclude earlier valid reports and make a later
unchanged report the selected checkpoint. The current schema does not bind
selection to a retained first proof for the original durable write.

### Reproduction of the selection defect

Use one marker write only. Consider these illustrative service-time boundaries:

1. The marker is written/fsynced, then its first valid proof object is created at 07:20.
2. A completed replica sync reports 07:21, newer than that first proof.
3. The publisher uploads the same bytes again at 07:22.
4. An observer cutoff after the first proof selects the 07:22 report.
5. The current gate rejects the 07:21 sync because it compares against 07:22.

The metadata can be accurate in this example. The unnecessarily late report
selection causes the additional wait. This is a deterministic logic example,
not an assertion that those events occurred in the completed experiment.

### Fix

Implemented in E.7.2: [marker_checkpoint.py](infra/lab/marker_checkpoint.py) retains the full first accepted post-write source proof and its original run/source/AD/expected-bytes/boundary context. Later unchanged reports and fresh-process resumes reuse the immutable original. Missing/corrupt original proof with derived checkpoints, altered context and conflicting derived values fail closed. The [current walkthrough](progress/E.7.2/sprint_E.7.2_increment_demo.md) searches from the original pre-provisioning boundary and preserves independent fresh recovered-guest identity/data checks. The maintained recorder now uses its six native stages and no longer resets that boundary after provisioning. The guest publisher still writes/fsyncs only once.

### Verification

[Focused A2 evidence](progress/E.7.2/sprint_E.7.2_tests.md) passes five tests covering repeated identical reports, a sync between first/later proofs, fresh-process resume, exact bytes, identity/freshness failures, missing original evidence and runner extraction. The [direct helper demonstration](progress/E.7.2/tests/live_demo_20261207_102439.log) shows retained 07:20 after a synthetic 07:22 report and rejects a reset boundary. These are local/synthetic service inputs; no new native run or measured time saving is claimed. Original native E.7.1 evidence is preserved, including exact recovered guest data and teardown. Its earlier recovery point's contents remain unknown. [Assessment](progress/E.7.2/sprint_E.7.2_validation_assessment.md) owns conclusions and limits.

### Follow-up assignment

BUG-025 is verified fixed in E.7.2 under existing affected PBI-037; no new PBI was created. E.7.1 remains Done. [PLAN](PLAN.md#sprint-e72---correct-the-drill-marker-freshness-checkpoint) and the [completion record](progress/E.7.2/sprint_E.7.2_documentation.md) own execution/closure. The project-wide register owns this defect's status and metadata.

## Migrated source summaries

These are historical source-file summaries, not additional bug records.

### E.2 source summary

## Current verification — final closure

A3 attempt 5 passed original exit 0 and exact cleanup, followed by B1/B2
and both B3 regression passes. Final E.2 B3 and live handover verified exact
marker recovery and [] cleanup at 09:04:59 UTC. [BUG-001](#bug-001) through [BUG-003](#bug-003) repairs are verified by the actual
source write, exact recovered read, native private boot and guarded Terraform
teardown. [Attempt-5 receipt](progress/E.2/tests/A3_attempt5_receipt_20261205.json) and
[current tests](progress/E.2/sprint_E.2_tests.md#current-gate-outcome) own the evidence.

[BUG-004](#bug-004) remains an intermittent environmental symptom with unproved root cause.
Unchanged attempts 4 and 5 returned exact recovered markers without plugin
mutation. Native access is resolved; no old access question blocks execution.
Attempt 4 was interrupted later during teardown and separately reconciled;
attempt 5 provides the original whole-command pass. Do not execute old reset
inputs against removed instances or infer a repeatable agent fix.

The entries below preserve the failures and repair chronology. Their original
pending-access and running-state snapshots are historical; current outcomes
above supersede them. Full integration regression and actual live handover passed.

### E.6 source summary

[PBI-035](BACKLOG.md#pbi-035-validate-unattended-planned-switchover-and-return) owns acceptance; [tests](progress/E.6/sprint_E.6_tests.md) owns qualification and [walkthrough](progress/E.6/sprint_E.6_increment_demo.md) owns native recovery commands.
