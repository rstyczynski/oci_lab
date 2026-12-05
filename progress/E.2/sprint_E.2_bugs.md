# E.2 bugs

## Current verification — final closure

A3 attempt 5 passed original exit 0 and exact cleanup, followed by B1/B2
and both B3 regression passes. Final E.2 B3 and live handover verified exact
marker recovery and [] cleanup at 09:04:59 UTC. BUG-01 through BUG-03 repairs are verified by the actual
source write, exact recovered read, native private boot and guarded Terraform
teardown. [Attempt-5 receipt](tests/A3_attempt5_receipt_20261205.json) and
[current tests](sprint_E.2_tests.md#current-gate-outcome) own the evidence.

BUG-04 remains an intermittent environmental symptom with unproved root cause.
Unchanged attempts 4 and 5 returned exact recovered markers without plugin
mutation. Native access is resolved; no old access question blocks execution.
Attempt 4 was interrupted later during teardown and separately reconciled;
attempt 5 provides the original whole-command pass. Do not execute old reset
inputs against removed instances or infer a repeatable agent fix.

The entries below preserve the failures and repair chronology. Their original
pending-access and running-state snapshots are historical; current outcomes
above supersede them. Full integration regression and actual live handover passed.

## BUG-01: Marker command unnecessarily requires sudo

Item: PBI-031. Severity: high. Status: fixed.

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
needed. The [test record](sprint_E.2_tests.md) owns results and cleanup state.

Verification: attempt 4 completed both the unprivileged source marker write
and exact standby read successfully, without sudoers changes or agent reset.
The [final receipt](tests/A3_attempt4_receipt_20261205.json) verifies exact bytes.
Its later launcher interruption affects formal gate exit, not the observed
privilege repair. The whole-command retry remains tracked separately.

## BUG-02: Provider delete does not disable group replication

Item: PBI-031. Severity: high. Status: fixed.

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
on the next live attempt. The [test record](sprint_E.2_tests.md) owns results.

Verification: attempt 2 automatically applied the guarded native Terraform
disable plan, removed its activated group/boot volume and source infrastructure,
and reached exact empty inventory equality at 00:28:15Z without manual cleanup.
Its A3 failure came from BUG-03, not this repaired teardown prerequisite.

## BUG-03: Compute CLI flattens VNIC launch options

Item: PBI-031. Severity: high. Status: fixed; full PBI qualification remains incomplete.

Attempt 2 proved a strictly newer replica sync and native activation with a
single verified boot member, then installed OCI CLI 3.63.0 rejected
--create-vnic-details before any launch request. Native source replication
disable subsequently applied successfully during automatic cleanup. The
repair uses --subnet-id and --assign-public-ip false for the same private
subnet. UT-5 now sends its actual captured launch arguments through installed
CLI --help, without a cloud request; the unsupported flag failed first and
the corrected invocation passed. Existing JSON assertions remain. Fresh
A1/A2 and a clean live retry are still required; no acceptance or scope changes.
See the [current test record](sprint_E.2_tests.md).

Verification: fresh A1/A2 passed and attempt 3 launched the actual private
standby from the exact activated boot member. Its VNIC and boot attachment
checks passed. The later recovered-marker timeout is BUG-04, not a launch
argument failure. Automatic cleanup also completed on that attempt.

## BUG-04: Standby guest Run Command plugin unavailable

Item: PBI-031. Severity: high. Status: open; root cause unproven.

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

The [agent receipt](tests/A3_attempt3_agent_diagnostic_20261205.json) records
observed outcomes. No claim is made that toggling would fix the root cause.
If access is enabled, inspect the current run first; never update a terminated
or replaced instance using saved inputs.

BUG-04 current outcome: attempt 3 exited 1 after the recovered-marker timeout.
Automatic cleanup reached cleanup-verified at 01:19:34Z with exact empty
inventory equality. Both downstream watchers stopped without running gates.
The current resume again encountered an environment rejection for native
instance-update help. No mutation or new cloud exercise was attempted. The
old standby is gone; discard its saved mutation inputs as execution candidates.
The retrieved console excerpt did not specify offset/length, so its ending at
dracut pre-mount does not prove a boot stall there. Full guest-log diagnosis
and an observed native recovery remain required before another qualification.

BUG-04 diagnostic continuation: explicit environment escalation admitted native
instance-update help and the bounded attempt-4 observer. The former default
execution denial is resolved for this diagnostic path. The source plugin is
RUNNING on attempt 4; the standby has not yet been reached and no reset has
been observed. Root cause and repeatable recovery remain unproved. See the
[current diagnostic evidence](tests/A3_attempt4_diagnostic_20261205.json).
