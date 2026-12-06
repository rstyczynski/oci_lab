# E.5 defects and repairs

## BUG-1: Saved-plan Boolean representation

Item: PBI-034. Severity: medium. Status: fixed.

The first create-plan review rejected an otherwise scoped thirteen-create plan
before any apply. The provider serializes the primary VNIC `assign_public_ip`
as the string `"false"`; the reused helper compared it with JSON false.
The E.5 walkthrough now compares its string representation with `"false"`,
rejecting public true while supporting the native schema. The same saved plan
passed after the repair and was applied without a new baseline, state or lock.
The original stage-04 log and initial-session exit remain protected. Local
negative plan checks and the fresh native guest checks verify the boundary.
This was an autonomous coordinator repair, with no operator input.

The supplied future operator helper still contains the original Boolean-only
comparison. It is not the E.5 unattended entry point and was left unchanged under
the current-sprint boundary. Before executing already planned PBI-033 in E.5.1,
qualify that helper and apply the same type correction there. This is a known
preparation task within the existing planned operator item, not an accepted
E.5.1 result or a newly assigned backlog item.

## BUG-2: Native plan readiness substate

Item: PBI-034. Severity: medium. Status: fixed before execution.

SDK inspection during live setup found that NEEDS_REFRESH/NEEDS_VERIFICATION
are lifecycle substates. The initial local adaptation tested lifecycle-state.
Both the current walkthrough and queued protected stage 17 were corrected
before that stage executed. The installed native SDK constants and syntax
checks supported the correction; the live normal-plan precheck was still pending at that checkpoint.
No rejected cloud Refresh or Verify occurred from this local defect.

The queued native substate correction was exercised successfully: the returned normal plan reported NEEDS_ATTENTION/NEEDS_REFRESH, Refresh and Verify succeeded, and the final ACTIVE-plan Failover precheck passed before archival. Both native boot-lineage inspections also passed before cleanup.

## BUG-3: Resumed coordinator omitted a required checkpoint input

Item: PBI-034. Severity: medium. Status: fixed.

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

## BUG-4: Source Run Command plugin socket refused connection

Item: PBI-034. Severity: high. Status: fixed.

The initial source-marker request stayed ACCEPTED. A read-only native plugin
query reported Compute Instance Run Command INVALID with a refused connection
to its local Oracle Cloud Agent plugin socket. Other monitoring plugins were
RUNNING. The observed message identifies the failed local connection; the cause
of the plugin process failure is unproven. No source STOP or recovery execution
had begun. The diagnostic remains in protected raw evidence, with a
[sanitized receipt](tests/source_agent_diagnostic.json).

After observing the initial enablement window, the coordinator verified the
owned running source and exact still-ACCEPTED marker request, then submitted one
native SOFTRESET on that same VM before marker verification. No replacement VM,
lab, state, marker request or baseline was created. Native plugin enablement
propagation and restart guidance informed the repair boundary:
[Oracle Cloud Agent](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/manage-plugins.htm)
and [agent troubleshooting](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/manage-plugins-troubleshooting.htm).
The same marker request and agent status continued to be polled. Repair outcome
and its contribution to total time were still pending at that checkpoint.

The same original marker request succeeded at the source verification checkpoint at 17:48:20Z after the scoped reboot. All 37 bytes matched. The native plugin status still lagged that successful guest execution, so status health is not inferred solely from its cached report. [Recovery receipt](tests/source_agent_recovery.json) retains exact boundaries. A newer-than-write replica remains required before STOP; post-recovery guest checks remain required.

The later native plugin observation reported RUNNING at 17:49:48Z. Both the original command and native plugin health therefore recovered in the same VM. This supports recovery from the observed fault; it does not establish its underlying cause or repeatability.
