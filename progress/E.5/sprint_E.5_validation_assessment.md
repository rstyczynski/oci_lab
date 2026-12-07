# E.5 validation assessment

## Outcome

[PBI-034: Validate unattended crash failover and failback](../../BACKLOG.md#pbi-034-validate-unattended-crash-failover-and-failback) passed its fresh unattended crash-and-return experiment. All 37 source bytes matched in the standby guest; a distinct 44-byte value matched after native return to the original AD. Original roles, current boot lineage, fresh opposite-AD replication and normal Failover readiness passed. The same lab finished with exact teardown.

## Conclusions

Native Terraform, FSDR, Block Volume, Run Command and Object Storage retain their accepted responsibilities. Native Failover and return Switchover each ran once. Six correlated native executions, including the required readiness prechecks, succeeded. No drill or planned-round-trip transition was run.

Strict freshness gates held while replicas were AVAILABLE with syncs older than the completed writes. The final normal Failover plan reported NEEDS_ATTENTION/NEEDS_REFRESH; conditional Refresh and Verify succeeded before its ACTIVE-plan precheck. Native JSON inspection verified both recovered boots against their owned volume groups. These observations support the existing native architecture and state-based advancement.

Two local coordinator stops exposed a native Boolean/string representation mismatch and a missing fixture variable in a resume checkpoint. Both resumed the same state and baseline. The source Run Command plugin also reported a local socket refusal; one native SOFTRESET preceded successful execution of the original request and later RUNNING status. [Repairs](sprint_E.5_bugs.md) remain part of the result. No operator input or repeated recovery transition was required; this is not evidence of an untouched first attempt or reliable unattended operation across repeated runs.

All 36 native log objects (239651 bytes) were archived and byte-checked before disassociation. Deletion admitted two live guests, groups and boot volumes through native lineage, then applied the reviewed saved destroy plan. Initial and final inventories both contained zero identities, managed state was empty, the inherited zone was unchanged and the lock was released.

Waiting for OCI Run Command to report success added **3 min 44 s** to the time needed to verify the recovered guest, about **49%** of the **7 min 40 s** from source STOP to exact marker verification. Native FSDR Failover took **3 min 06 s** from service start to success, and OCI already reported the standby VM as RUNNING when the marker read was submitted. The receipts establish the delay from command creation to reported success. Its underlying cause remains undetermined. Later exercises should report native transition duration, Run Command wait and time to verified recovery so the architecture assessment can distinguish service execution from the verification path. [Timing evidence](sprint_E.5_tests.md#crash-recovery-timing-breakdown) · [Follow-up in PLAN](../../PLAN.md#sprint-e6---validate-unattended-planned-switchover-and-return)

## Timing and verification limits

**Live start to recovered guest:** 29 min 42 s.

**Source STOP to recovered guest:** 7 min 40 s.

**Return submission to verified original-AD guest:** 10 min 23 s.

**Return submission to restored protection:** 14 min 49 s.

**Return preparation to restored protection:** 27 min 34 s.

**Archive through exact teardown:** 10 min 15 s.

**Whole native journey including cleanup:** 1 h 7 min 35 s.

[Native receipt](tests/native_journey.json) owns exact UTC boundaries, unrounded seconds, native service durations and hashes. The total includes setup, coordinator repairs and service waiting. The sprint-invocation timestamp was unavailable; live start was 2026-12-06T17:33:31Z. No component-time saving or production recovery target is inferred.

This is one fresh private boot-volume marker workload in one region and two ADs, using Compute STOP to simulate loss. It establishes point-in-time native recovery and return under an autonomous coordinator, with the recorded repairs. It does not establish application consistency, continuous availability, independent human usability, production recovery objectives, invoice cost or the Lifecycle Architecture milestone. The source plugin socket failure’s underlying cause remains unproven.

## Registered remaining work

Sprint E.6 remains Planned: [PBI-035: Validate unattended planned switchover and return](../../BACKLOG.md#pbi-035-validate-unattended-planned-switchover-and-return).

Sprint E.7 remains Planned: [PBI-037: Validate unattended recovery drill and Stop Drill](../../BACKLOG.md#pbi-037-validate-unattended-recovery-drill-and-stop-drill).

Sprint E.8 remains Planned: [PBI-022: Recover an attached data block volume during failover](../../BACKLOG.md#pbi-022-recover-an-attached-data-block-volume-during-failover), [PBI-023: Recover OCI File Storage during failover](../../BACKLOG.md#pbi-023-recover-oci-file-storage-during-failover).

Sprint E.9 remains Planned: [PBI-024: Recover Base Database Service during failover](../../BACKLOG.md#pbi-024-recover-base-database-service-during-failover), [PBI-025: Recover the block volume, File Storage, and database together](../../BACKLOG.md#pbi-025-recover-the-block-volume-file-storage-and-database-together).

Sprint E.10 remains Planned: [PBI-026: Preserve the private application name across recovery transitions](../../BACKLOG.md#pbi-026-preserve-the-private-application-name-across-recovery-transitions), [PBI-027: Reach the active workload through a private load balancer](../../BACKLOG.md#pbi-027-reach-the-active-workload-through-a-private-load-balancer).

Sprint E.11 remains Planned: [PBI-028: Rehearse crash failover across OCI regions](../../BACKLOG.md#pbi-028-rehearse-crash-failover-across-oci-regions), [PBI-015: Assess the Lifecycle Architecture milestone](../../BACKLOG.md#pbi-015-assess-the-lifecycle-architecture-milestone), [PBI-016: Create the Construction plan](../../BACKLOG.md#pbi-016-create-the-construction-plan).

[PBI-029: Guide an engineer through the private cross-AD failover lab](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab) remains an earlier Proposed, unassigned item. No later item is delivered or activated here.

[Tests](sprint_E.5_tests.md) owns qualification and [handover](sprint_E.5_handover.md) presents these conclusions. The [SRS](../../docs/srs.md) owns requirements and [architecture](../../docs/architecture.md) owns native responsibilities.
