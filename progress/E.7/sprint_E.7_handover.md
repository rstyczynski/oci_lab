# Sprint E.7 — Handover

## Live journey and YOLO decision

The developer operated the actual fresh private OCI lab in this chat under the
explicit autonomous invocation. The [native walkthrough](sprint_E.7_increment_demo.md),
[matching 28-slide presentation](sprint_E.7_increment_demo.pptx) and
[manual](user_manual.md) form the handover set. [PBI-037](../../BACKLOG.md#pbi-037-validate-unattended-recovery-drill-and-stop-drill)
owns acceptance; [tests](sprint_E.7_tests.md) owns observations.

The native Start Drill and Stop Drill each ran once. The primary and drill VMs
each read the marker from their own boot volume and published those bytes to a
private OCI Object Storage bucket. The verifier confirmed all 37 bytes for
each guest. The primary published another report after the drill guest's
marker comparison. Private Compute/bucket placement, original
protected membership and ACTIVE roles, fresh replica and normal protection
precheck passed. Stop Drill restored the exact non-history resource baseline.
All 43 native logs (245455 bytes) and 113 proof objects (37177 bytes) were
archived and byte-checked before scoped deletion. Exact empty inventory and
Terraform state, unchanged inherited zone and released lock passed at
22:25:30 UTC. [Native receipt](tests/native_run_receipt.json).

The first source proof read required a response-shape repair in the same lab.
The initial runner exited 5 and the resumed native sequence exited 0. A final
read-only wrapper quoting failure was repaired after teardown. No deployment
or native transition was repeated. Both failures and their corrected checks
remain visible in [bugs](sprint_E.7_bugs.md) and the [test logs](sprint_E.7_tests.md#artifacts).
No operator input was requested for selection, activation, phase transitions,
cloud execution or these ordinary recoveries.

The developer/documentor accepts the verified live handover and reviewed
materials under YOLO. No Product Owner attendance, questions, satisfaction,
independent human reproduction or separate human acceptance is inferred.
Formal documentation reconciliation and closure are recorded in the
[audit](sprint_E.7_documentation_audit.md) and [completion record](sprint_E.7_documentation.md).

## Conclusions and measurements

Marker verification through private Object Storage worked for both guests
in this drill. Each guest used the OCI SDK to publish the marker read from its
own boot volume. Source availability is established at the
recorded checkpoints. It does not establish continuous application availability
or a production recovery objective. [Assessment](sprint_E.7_validation_assessment.md)
explains the architecture implications and limits.

Start Drill timestamp elapsed was 229.164 seconds (OCI duration field 242).
Stop Drill timestamp elapsed was 289.895 seconds (OCI duration field 291).
First drill proof creation was 189.443 seconds after native start; both first
comparisons completed after 255.274353 seconds, or 271.135353 seconds from local
submission. Native group gaps and differing duration fields are retained with
no invented cause. After native Stop start, removal was observed at 325.409
seconds and readiness at 377.409 seconds. Archival/final teardown after
readiness took 629 seconds. [Full timing](tests/timing_breakdown.json).

## Material review

All 28 final slide renders were inspected, with unchanged renders matched by
SHA-256 to previously inspected images. The final package/layout/font/import
checks and all 28 notes passed. The canonical final PPTX opened in PowerPoint
without a repair prompt and remained byte-identical to the validated file.
A disposable current copy's architecture slide 5 and agenda slide 2 were
inspected natively. The attempted native title nudge produced no saved geometry
delta and is not claimed as a new propagation proof. Unchanged shared-layout
helper/bounds/style reuse the recorded E.6 native propagation proof; current
builder definitions were compared. The UI service disconnected before native
navigation to final result/closing slides; those slides were inspected as
full-size renders. [Presentation qualification](tests/presentation_qualification.json)
and [native layout evidence](tests/native_layout_proof.json) define the scope.

The established E.6 presentation supplied the Arial/teal hierarchy. All current
measurements, commands and conclusions are E.7 evidence. Each material operation
remains directly visible in the Markdown walkthrough; no integration harness
is needed to perform the manual journey. The pre-sprint instruction review is
historical and does not qualify the revised bucket sequence.

## Assigned outcome and existing later work

PBI-037 passed every accepted criterion; none is deferred. This is completion of
one architectural experiment, with human usability, other images/SDK bootstrap,
continuous workloads, invoice cost and clock calibration limits retained.
[PLAN](../../PLAN.md) and [progress board](../../PROGRESS_BOARD.md) own formal
status. The following is the handover roadmap snapshot.

E.8 remains Planned: [PBI-022: Recover an attached data block volume during failover](../../BACKLOG.md#pbi-022-recover-an-attached-data-block-volume-during-failover), [PBI-023: Recover OCI File Storage during failover](../../BACKLOG.md#pbi-023-recover-oci-file-storage-during-failover).

E.9 remains Planned: [PBI-024: Recover Base Database Service during failover](../../BACKLOG.md#pbi-024-recover-base-database-service-during-failover), [PBI-025: Recover the block volume, File Storage, and database together](../../BACKLOG.md#pbi-025-recover-the-block-volume-file-storage-and-database-together).

E.10 remains Planned: [PBI-026: Preserve the private application name across recovery transitions](../../BACKLOG.md#pbi-026-preserve-the-private-application-name-across-recovery-transitions), [PBI-027: Reach the active workload through a private load balancer](../../BACKLOG.md#pbi-027-reach-the-active-workload-through-a-private-load-balancer).

E.11 remains Planned: [PBI-028: Rehearse crash failover across OCI regions](../../BACKLOG.md#pbi-028-rehearse-crash-failover-across-oci-regions), [PBI-015: Assess the Lifecycle Architecture milestone](../../BACKLOG.md#pbi-015-assess-the-lifecycle-architecture-milestone), [PBI-016: Create the Construction plan](../../BACKLOG.md#pbi-016-create-the-construction-plan).

[PBI-029: Guide an engineer through the private cross-AD failover lab](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab) remains Proposed and unassigned. No root item or sprint child was registered. No later sprint was activated.
