# E.6 handover

## Live journey and YOLO decision

The developer operated this actual fresh private OCI lab in the current chat under the Product Owner’s explicit autonomous execution request. The [complete native walkthrough](sprint_E.6_increment_demo.md), [matching twenty-slide presentation](sprint_E.6_increment_demo.pptx) and [manual](user_manual.md) form the handover set. [PBI-035: Validate unattended planned switchover and return](../../BACKLOG.md#pbi-035-validate-unattended-planned-switchover-and-return) owns acceptance; [tests](sprint_E.6_tests.md) owns observations.

The original main worker completed all 17 native stages with exit 0. Both planned Switchovers succeeded once. The outward private guest returned 37 exact source bytes; the private original-AD guest returned the distinct 52-byte write made after the outward move. Native ownership, current boot lineage, original ACTIVE roles, fresh opposite-AD replication and both normal protection prechecks passed. All 50 native logs, totaling 314872 verified bytes, were archived before disassociation. The exact ledger and saved destroy plan restored the empty baseline and managed state, preserved the inherited zone and released the child lock.

The live review exposed the initial INVALID Run Command plugin and its retained native recovery. A same-source reboot and a later disable request overlapped recovery; the original command succeeded, STOPPED was never observed and full original agent configuration was restored before transition. A read-only connection timeout during return preparation recovered without interrupting or repeating the original plan create. [Bugs](sprint_E.6_bugs.md) and protected native evidence preserve the observations and unproven cause.

The developer/documentor accepts the verified live handover and inspected materials under YOLO. No Product Owner attendance, questions, satisfaction, independent-human reproduction or additional human acceptance is inferred. No operator input was requested for selection, activation, phase transitions or cloud execution. Formal documentation reconciliation and closure are recorded separately in the [audit](sprint_E.6_documentation_audit.md) and [completion record](sprint_E.6_documentation.md).

## Conclusions and timing

Native FSDR supports this observed orderly boot-workload round trip. Exact data, placement, current lineage and restored protection each required their own check; native execution success alone did not establish them. The initial agent fault remains a reliability question. [Assessment](sprint_E.6_validation_assessment.md) gives architecture implications and limits.

The **planned switchover to standby took 7 min 31 s (450.549 s)**. The **planned switchback to the original AD took 7 min 30 s (449.986 s)**. Both durations run from native OCI execution start to plan completion. From source VM stop completion, the plans finished in **5 min 57 s outward** and **6 min 03 s on return**.

From source VM stop completion, destination VM launch took 2 min 54 s outward and 3 min 09 s on return. Exact guest data was verified after 7 min 27 s and 7 min 50 s, respectively.

For failover, start the recovery clock when the source VM finishes stopping. For an operator-initiated failback, use graceful OCI `SOFTSTOP` and start the clock when the operator initiates shutdown. In E.6, the return VM launch took **3 min 53 s** from the start of the built-in Compute stop step, including the stop itself. [Timing conclusions](sprint_E.6_validation_assessment.md#failover-and-failback-timing)

The [test record](sprint_E.6_tests.md#observed-timing-and-limits) and [timestamp evidence](tests/timing_breakdown.json) show the duration of each OCI step, from prechecks and source stop through replica restore, VM launch, reverse replication and protection group updates.

## Material review

All twenty final slides were rendered and inspected. Fourteen byte-identical previously inspected renders were reused, and slides 1, 12, 14 and 17–19 were freshly checked. Agenda, architecture, native commands/results, material failure, conclusions and Q&A are readable. Package/layout/font/import validation and all native notes passed. The canonical final PPTX opened in Microsoft PowerPoint without a repair prompt; result slide 17 and closing slide 20 were inspected. The delivery file was unchanged by native review.

A disposable draft proved native shared-layout title geometry propagation on slides 4 and 2. [Presentation qualification](tests/presentation_qualification.json) and [native layout proof](tests/native_layout_proof.json) identify the exact scope. The established [E.5 presentation](../E.5/sprint_E.5_increment_demo.pptx) supplied the Arial, teal palette and body-layout style; current commands, results and measurements are fresh E.6 evidence. Every material operation remains directly visible in the Markdown walkthrough; no integration harness is required to perform or inspect it.

## Assigned outcome and remaining work

PBI-035 has passed every assigned criterion; no criterion is deferred. [PLAN](../../PLAN.md) and the [progress board](../../PROGRESS_BOARD.md) record formal status. No sprint child or new root item was registered. The following is the handover roadmap snapshot; consult PLAN for later status changes.

E.7 remains Planned: [PBI-037: Validate unattended recovery drill and Stop Drill](../../BACKLOG.md#pbi-037-validate-unattended-recovery-drill-and-stop-drill).

E.8 remains Planned: [PBI-022: Recover an attached data block volume during failover](../../BACKLOG.md#pbi-022-recover-an-attached-data-block-volume-during-failover), [PBI-023: Recover OCI File Storage during failover](../../BACKLOG.md#pbi-023-recover-oci-file-storage-during-failover).

E.9 remains Planned: [PBI-024: Recover Base Database Service during failover](../../BACKLOG.md#pbi-024-recover-base-database-service-during-failover), [PBI-025: Recover the block volume, File Storage, and database together](../../BACKLOG.md#pbi-025-recover-the-block-volume-file-storage-and-database-together).

E.10 remains Planned: [PBI-026: Preserve the private application name across recovery transitions](../../BACKLOG.md#pbi-026-preserve-the-private-application-name-across-recovery-transitions), [PBI-027: Reach the active workload through a private load balancer](../../BACKLOG.md#pbi-027-reach-the-active-workload-through-a-private-load-balancer).

E.11 remains Planned: [PBI-028: Rehearse crash failover across OCI regions](../../BACKLOG.md#pbi-028-rehearse-crash-failover-across-oci-regions), [PBI-015: Assess the Lifecycle Architecture milestone](../../BACKLOG.md#pbi-015-assess-the-lifecycle-architecture-milestone), [PBI-016: Create the Construction plan](../../BACKLOG.md#pbi-016-create-the-construction-plan).

[PBI-029: Guide an engineer through the private cross-AD failover lab](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab) remains Proposed and unassigned. Independent human followability, application consistency, continuous availability, production recovery objectives and the Lifecycle Architecture milestone remain unproven. No later sprint is activated by this handover.

The updated recovery results were recalculated from the original native group receipts and exact-marker checkpoints. The revised slide 17 render was inspected and the other nineteen renders matched the reviewed deck byte for byte. The [presentation qualification](tests/presentation_qualification.json) records the current file hash and the review performed at closure.
