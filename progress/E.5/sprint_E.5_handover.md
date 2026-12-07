# E.5 handover

## Original live journey and decision

The developer operated this actual fresh OCI lab in the current chat under YOLO, without operator input. The [native walkthrough](sprint_E.5_increment_demo.md), [matching twenty-slide presentation](sprint_E.5_increment_demo.pptx) and [manual](user_manual.md) form the handover set. [PBI-034: Validate unattended crash failover and failback](../../BACKLOG.md#pbi-034-validate-unattended-crash-failover-and-failback) owns the criterion; [tests](sprint_E.5_tests.md) owns evidence.

The live journey reviewed thirteen private creates, recovered 37 exact bytes after source STOP, wrote a distinct 44-byte value, returned it to the original AD, restored original ACTIVE roles and fresh protection, passed normal readiness, archived native logs and restored the exact empty baseline. Two local coordinator stops and one source-agent native reboot were repaired in the same lab, with no repeated transition. The native freshness gates visibly held on older syncs; the invalid source-agent socket and later recovery are the material limitation demonstrated.

The Product Owner’s actual recorded direction was to execute autonomously in YOLO and resolve ordinary decisions without further confirmation. No additional questions, attendance, satisfaction or independent-human reproduction are inferred. The developer/documentor accepts the verified live handover and inspected materials under YOLO. Final documentation reconciliation and formal closure are recorded separately in the [audit](sprint_E.5_documentation_audit.md) and [completion record](sprint_E.5_documentation.md).

## Conclusions and measurement

The native architecture completed the requested point-in-time boot-workload journey. State-based advancement, exact markers, current boot lineage and native identity cleanup remained necessary; service execution success alone did not establish guest data or restored protection. The initial agent fault exposes a reliability question beyond this one successful coordinator-led run.

**Live start to recovered guest:** 29 min 42 s.

**Source STOP to recovered guest:** 7 min 40 s.

Native Failover ran for **3 min 06 s**. Waiting for OCI Run Command to report success on the already running standby VM took **3 min 44 s**, about **49%** of the observed time to verify the guest. The cause of the delay remains undetermined. The later sprint plans carry forward separate measurements for native transitions and workload verification. [Timing evidence](sprint_E.5_tests.md#crash-recovery-timing-breakdown) · [Current sprint plan](../../PLAN.md#sprint-e6---validate-unattended-planned-switchover-and-return)

**Return submission to verified original-AD guest:** 10 min 23 s.

**Return submission to restored protection:** 14 min 49 s.

**Return preparation to restored protection:** 27 min 34 s.

**Archive through exact teardown:** 10 min 15 s.

**Whole native journey including cleanup:** 1 h 7 min 35 s.

This is one fresh private boot-volume marker workload in one region and two ADs, using Compute STOP to simulate loss. It establishes point-in-time native recovery and return under an autonomous coordinator, with the recorded repairs. It does not establish application consistency, continuous availability, independent human usability, production recovery objectives, invoice cost or the Lifecycle Architecture milestone. The source plugin socket failure’s underlying cause remains unproven.

## Material review

All twenty final slides were rendered and inspected, reusing only byte-identical previously inspected renders. Changed native command, result and closing slides were checked. Package/layout/font/import checks and native notes passed; the [original qualification receipt](tests/presentation_qualification.json) records the closure file. Native PowerPoint opened the draft and a disposable shared-title geometry change propagated to two inspected slides. [Native layout proof](tests/native_layout_proof.json) retains scope and limits; the delivery file was unchanged by that test. The complete native commands and inspected outputs allow the journey without an integration harness. The [E.4.1 deck](../E.4.1/sprint_E.4.1_increment_demo.pptx) supplied the established Arial, teal palette and body-layout style; current commands, results and measurements are E.5 evidence.

## Original delivery and roadmap snapshot

PBI-034 is Done after every assigned criterion, the accepted handover and final audit; PLAN and the progress board record closure. No assigned criterion is deferred. The following preserves the original E.5 handover roadmap snapshot; consult [PLAN](../../PLAN.md) for current statuses:

Sprint E.6 remains Planned: [PBI-035: Validate unattended planned switchover and return](../../BACKLOG.md#pbi-035-validate-unattended-planned-switchover-and-return).

Sprint E.7 remains Planned: [PBI-037: Validate unattended recovery drill and Stop Drill](../../BACKLOG.md#pbi-037-validate-unattended-recovery-drill-and-stop-drill).

Sprint E.8 remains Planned: [PBI-022: Recover an attached data block volume during failover](../../BACKLOG.md#pbi-022-recover-an-attached-data-block-volume-during-failover), [PBI-023: Recover OCI File Storage during failover](../../BACKLOG.md#pbi-023-recover-oci-file-storage-during-failover).

Sprint E.9 remains Planned: [PBI-024: Recover Base Database Service during failover](../../BACKLOG.md#pbi-024-recover-base-database-service-during-failover), [PBI-025: Recover the block volume, File Storage, and database together](../../BACKLOG.md#pbi-025-recover-the-block-volume-file-storage-and-database-together).

Sprint E.10 remains Planned: [PBI-026: Preserve the private application name across recovery transitions](../../BACKLOG.md#pbi-026-preserve-the-private-application-name-across-recovery-transitions), [PBI-027: Reach the active workload through a private load balancer](../../BACKLOG.md#pbi-027-reach-the-active-workload-through-a-private-load-balancer).

Sprint E.11 remains Planned: [PBI-028: Rehearse crash failover across OCI regions](../../BACKLOG.md#pbi-028-rehearse-crash-failover-across-oci-regions), [PBI-015: Assess the Lifecycle Architecture milestone](../../BACKLOG.md#pbi-015-assess-the-lifecycle-architecture-milestone), [PBI-016: Create the Construction plan](../../BACKLOG.md#pbi-016-create-the-construction-plan).

[PBI-029: Guide an engineer through the private cross-AD failover lab](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab) remains an earlier Proposed, unassigned item. No later item is delivered or activated here.

## Product Owner walkthrough review — 2026-12-06

The Product Owner will run the [E.5 walkthrough](sprint_E.5_increment_demo.md)
directly. It is the regular independent-followability and demo procedure; a
second operator runbook is not needed. Preparation now explains the checkout,
Bash session, approved profile/service/fixture, local privacy checks, existing-run
exclusion and exact success/failure boundaries. Each of the 22 native stages
already states its operation, expected result and slide mapping. Stage 17 now
accepts native ACTIVE/NONE readiness while retaining conditional Refresh/Verify.

The companion twenty-slide deck retains the original native journey and results;
its [roadmap cleanup receipt](tests/presentation_roadmap_cleanup.json) records the
removal of duplicate operator follow-ups from slide 18 and its notes. The later
timing review revised slides 16 and 17 and their notes using the saved native
receipts. All twenty slides rendered, and only slides 16 and 17 changed visually.
The revised deck passed package, layout and import checks.
Slides 7–12 explain the same stages; the walkthrough is the copy/paste authority.
Slides 13–19 describe the original run, measured outcomes, limitations and roadmap
snapshot. Do not interpret that snapshot as current sprint status or those timings
as a result for the upcoming manual run.

Static preparation review and the checks in the
[walkthrough review receipt](tests/walkthrough_followability_review.json) validate
the published instructions locally. No new cloud journey or Product Owner
acceptance is claimed. After the actual run, record the observed starting state,
completed stages, exact guest data/roles/protection, cleanup outcome, elapsed
times, questions, unclear wording and assistance here. Any failure remains part
of that record; prior automated evidence cannot substitute for your result.
