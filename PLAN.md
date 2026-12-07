# Sprint Plan

## Sprint 0 - Vision and initial plan

Status: Done
Mode: managed
Test: none
Regression: none

The accepted roadmap starts with Inception for the single Linux VM lab,
followed by an OCI recovery experiment in Elaboration. Construction makes the
validated workflow repeatable, and Transition checks that an engineer can
follow it independently. The [roadmap decision](progress/sprint_0/sprint_0_design.md)
records the rationale and the scope of the next sprint. The
[closure summary](progress/sprint_0/sprint_0_documentation.md) records the
review and the Product Owner's handover decision.

Backlog Items:

* PBI-001. Establish the product vision
* PBI-002. Derive the initial project plan from the vision

<a name="sprint-1---inception-baseline"></a>

## Sprint I.1 - Inception baseline

Status: Done
Mode: managed
Test: none
Regression: none

Formerly Sprint 1.

Confirm the accepted vision and intended outcomes; define the system view and
stakeholders; define actors, use cases, and success criteria; define
requirements; establish and prioritize the Product Backlog; define the initial
release scope, acceptance criteria, and exclusions; identify constraints,
assumptions, and major risks; define a candidate architecture; then review the
Inception baseline for consistency and viability.

The Product Owner accepted the handover and sprint documentation on
2026-12-04. See the [closure summary](progress/I.1/sprint_I.1_documentation.md).

Backlog Items:

* PBI-003. Define system view and stakeholders
* PBI-004. Define actors, use cases, and success criteria
* PBI-005. Materialize the Software Requirements Specification
* PBI-006. Establish and prioritize the Product Backlog
* PBI-007. Define the initial release scope
* PBI-008. Identify constraints, assumptions, and major risks
* PBI-009. Materialize the candidate architecture
* PBI-010. Review the Inception baseline for consistency and viability

## Elaboration validation plan

The Product Owner approved a sequence on 2026-12-04 that validates the
landing zone and smoke VM in E.1, native volume group recovery in E.2,
and FSDR crash failover in E.3. This isolates storage recovery before
orchestration is introduced. E.4 and E.4.1 cover the combined transition
exercise. After E.4.1, validate each transition in its own automated sprint,
with a complete native walkthrough and ordinary Product Owner demo/handover.
The storage, database, network
and cross-region exercises follow in their existing dependency order as
E.8 through E.11. E.11 reviews the accumulated evidence for Lifecycle
Architecture and a proposed Construction plan.
Construction assignments remain open until the Product Owner decides.

On 2026-12-06 the Product Owner removed the separate operator follow-up sprints
as duplicate walkthrough/demo work. Independent followability and the Product
Owner demo use each main sprint’s native walkthrough under the
[transition sprint execution rules](RUP_patch.md#e5e7-transition-sprint-execution).

Planned sprints use managed mode unless their entry specifies YOLO. The
[test profile](docs/test-profile.md)
and each sprint's test design define the applicable checks. Regression is off
by default under [P1 of the local RUP patch](RUP_patch.md#p1-apply-the-rup-strikes-back-cycle-proportionately).
The Product Owner can opt in for a specific sprint. Review the
[Inception planning decision](progress/I.1/sprint_I.1_setup.md#iteration-plan)
for the scope and rationale.

<a name="sprint-2---elaboration-1-architecture-risk-reduction"></a>
<a name="sprint-e1---validate-private-cross-ad-crash-failover"></a>

## Sprint E.1 - Validate the disposable private landing zone

Status: Done
Mode: managed
Test: smoke, unit, integration
Regression: smoke, unit, integration

Formerly Sprint 2. Use the existing Security Zone when it covers the
child, or create a disposable zone for an uncovered child. Validate the
private VCN and subnets, zero public IPs, Run Command on one disposable
Linux VM and teardown. Check public-subnet denial when the active
recipe includes that control. On 2026-12-04 the Product Owner narrowed
E.1 to this slice so landing-zone risks can be resolved before recovery
work begins. See the [revised E.1 design](progress/E.1/sprint_E.1_design.md).

The Product Owner accepted the live handover on 2026-12-04. The
[closure summary](progress/E.1/sprint_E.1_documentation.md) records the
landing-zone, VM smoke and teardown results.

Backlog Items:

* PBI-030. Validate the disposable private landing zone

## Sprint E.2 - Validate cross-AD volume group replication and activation

Status: Done
Mode: YOLO
Test: smoke, unit, integration
Regression: smoke, unit, integration

Use the validated landing zone and keep the source VM running. Replicate
its boot volume as a group, activate the standby replica through OCI
Block Volume, then prove a temporary private VM in the standby AD can
boot from the activated volume and return the exact source marker.
Verify teardown.

Backlog Items:

* PBI-031. Validate cross-AD volume group replication and activation

## Sprint E.3 - Validate FSDR crash failover

Status: Done
Mode: YOLO
Test: smoke, unit, integration
Regression: none

Use the validated landing zone and volume group replication to exercise
FSDR crash failover. Verify prechecks, forced primary loss, FSDR
execution, private standby boot and marker recovery in two unattended
attempts with verified teardown after each.
On 2026-12-05 the Product Owner removed Security Zone enforcement from
E.3 acceptance. Continue with private networking and ownership/cleanup checks;
the inherited tenancy policy remains untouched. See the
[scope decision](progress/E.3/sprint_E.3_openquestions.md#product-owner-decision--2026-12-05).

Closed on 2026-12-06 after passing smoke/unit, two unattended native recoveries
with exact teardown, and the corrected direct native handover. See the
[completion record](progress/E.3/sprint_E.3_documentation.md#closure-and-root-item-acceptance--2026-12-06).

Backlog Items:

* PBI-011. Build an executable architectural prototype
* PBI-012. Validate critical technical assumptions and use cases
* PBI-013. Refine use cases and supplementary requirements
* PBI-014. Stabilize the architecture baseline
* PBI-017. Rehearse cross-AD crash failover in a private lab

## Sprint E.4 - Validate failback, drills and planned transitions

Status: Done
Mode: YOLO
Speed: NORMAL
Time limit: none
Test: smoke, unit, integration
Regression: none

Use the E.3 evidence to validate failback after a crash. Then verify
recovery drill isolation and cleanup, planned switchover, and return
switchover with guest and role checks in each direction.
The Product Owner selected autonomous YOLO execution on 2026-12-06;
routine phase decisions proceed without Product Owner approval pauses.

Closed on 2026-12-06 after all four native outcomes, A1/A2/A3, exact teardown,
P9 handover and P8/Phase 5 documentation acceptance. See the
[closure record](progress/E.4/sprint_E.4_documentation.md) and
[handover](progress/E.4/sprint_E.4_handover.md). Mode and coverage are unchanged.

Backlog Items:

* PBI-018. Fail back after crash failover
* PBI-019. Run and stop a recovery drill
* PBI-020. Perform a planned switchover between availability domains
* PBI-021. Return after planned switchover

## Sprint E.4.1 - Independently validate the corrected E.4 walkthrough

Status: Done
Mode: YOLO
Speed: NORMAL
Time limit: none
Test: smoke, unit, integration
Regression: none

The Product Owner authorized `E.4.1` as a one-off sprint ID for this Elaboration
follow-up, scheduled before E.5. By the Product Owner's explicit resume decision,
a simulated independent operator will use the corrected walkthrough from a fresh private lab to complete
crash failback, an isolated drill and both planned moves. Verify guest data,
restored protection and exact teardown, and record the time to guest verification
and restored protection. Record any assistance or repair required.
The operator simulation does not establish independent human usability.
YOLO execution and ordinary phase decisions require no further confirmation.

Backlog Items:

* PBI-032. Independently validate the corrected E.4 walkthrough

## Sprint E.5 - Validate unattended crash failover and failback

Status: Done
Mode: YOLO
Speed: NORMAL
Time limit: none
Test: smoke, unit, integration
Regression: none

After E.4.1 closes, run crash failover and failback in a fresh private lab
without operator interaction. Verify exact guest data at both checkpoints,
restored roles and protection, timing and exact teardown. Follow the
[E.5 native walkthrough](progress/E.5/sprint_E.5_increment_demo.md).

Closed on 2026-12-06 after exact crash/return data, restored protection, A1/A2/A3, verified empty teardown, native P9 handover and the final documentation audit. See the [completion record](progress/E.5/sprint_E.5_documentation.md). Mode and coverage are unchanged.

Backlog Items:

* PBI-034. Validate unattended crash failover and failback

## Sprint E.6 - Validate unattended planned switchover and return

Status: Done
Mode: YOLO
Speed: NORMAL
Time limit: none
Test: smoke, unit, integration
Regression: none

Run both planned moves in a fresh private lab without operator interaction.
Verify exact guest data and placement after each move, restored roles and
protection, timing and exact teardown. For each move, report native Switchover duration, OCI Run Command wait and time to exact guest verification as separate measurements. Use the [native walkthrough](progress/E.6/sprint_E.6_increment_demo.md) for the manual journey and demo.

Backlog Items:

* PBI-035. Validate unattended planned switchover and return

Closed after the fresh native planned round trip, A1/A2/A3 and YOLO handover passed.
Both exact guest markers, restored protection and exact empty teardown were verified.
The [completion record](progress/E.6/sprint_E.6_documentation.md) links the timing
breakdown, retained recovery limits and final audit. E.7 remains Planned.

## Sprint E.7 - Validate unattended recovery drill and Stop Drill

Status: Done
Mode: YOLO
Speed: NORMAL
Time limit: none
Test: smoke, unit, integration
Regression: none

Run an isolated recovery drill and Stop Drill in a fresh private lab without
operator interaction. Following the E.5 and E.6 Run Command findings, verify
exact local marker data from both private guests through fresh reports in a
private OCI Object Storage bucket. Measure native Start Drill and Stop Drill
duration, marker availability, and end-to-end verification. Verify drill
cleanup, restored protection and exact teardown. See the [bucket marker plan](progress/E.7/sprint_E.7_increment_demo.md#bucket-marker-verification-plan).

Backlog Items:

* PBI-037. Validate unattended recovery drill and Stop Drill

Closed after fresh exact private bucket proofs, native Start/Stop Drill, restored protection, A1/A2/A3, exact empty teardown and the YOLO handover/documentation audit. See the [completion record](progress/E.7/sprint_E.7_documentation.md). Mode and coverage are unchanged.

## Sprint E.7.1 - Validate a minimal private recovery drill

Status: Done
Mode: YOLO
Speed: FAST
Time limit: none
Test: none
Regression: none

The Product Owner assigned E.7.1 as an Elaboration follow-up to E.7. Deliver a
short walkthrough that reuses the qualified lab setup, native operations,
and marker publication and verification. Scope is walkthrough simplification
and one fresh unattended live experiment under [P2.2](RUP_patch.md#p22-run-the-smallest-decisive-elaboration-experiment).

Run Start Drill once and verify fresh exact markers from both guests through
private Object Storage. Each guest reads from its own boot volume. Run Stop
Drill once, confirm temporary resource removal and normal protection, and
verify exact teardown. Record native operation time, replica readiness wait
and guest verification time separately. Use the live result as the acceptance
evidence. Separate automated suites and altered-report cases are out of scope.

Backlog Items:

* PBI-037. Validate unattended recovery drill and Stop Drill

Closed after the one fresh unattended experiment passed exact private local reports,
normal protection, exact teardown and the YOLO handover/documentation audit.
See the [completion record](progress/E.7.1/sprint_E.7.1_documentation.md).
Mode, speed and coverage are unchanged.

## Sprint E.7.2 - Correct the drill marker freshness checkpoint

Status: Planned
Mode: YOLO
Speed: FAST
Time limit: none
Test: unit, integration
Regression: none

Deliver PBI-037 again with [BUG-025](BUGS.md#bug-025) corrected: later reports
of one unchanged marker must not advance its original write checkpoint.
Verify the correction with focused unit checks and one fresh unattended full
native procedure using the approved fixture. Write and fsync one unique marker
only, verify exact fresh local data and identity from both private guests,
run Start Drill and Stop Drill once each, confirm normal protection and removal
of temporary drill resources, archive evidence and verify exact teardown against
the original baseline. Record total elapsed time, replica readiness, native
operations and guest verification separately; local or synthetic evidence alone
does not complete this sprint.

Backlog Items:

* PBI-037. Validate unattended recovery drill and Stop Drill

Bug Fixes:

* [BUG-025 — Replica freshness checkpoint can select a later report of an unchanged marker](BUGS.md#bug-025).

Direct bug assignment follows the [project-wide bug policy](RUP_patch.md#project-wide-bug-register).

Product Owner reset decision, 2026-12-07: withdraw the previous E.7.2 delivery
and completion, remove its implementation and delivery products, and return
E.7.2 to Planned with existing PBI-037 and BUG-025 assigned. This explicit
withdrawal supersedes the former closure; E.7.1 remains Done with its original
PBI-037 assignment and evidence preserved. The fresh procedure has not started.

## Sprint E.8 - Validate block volume and File Storage recovery

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: none

Validate an attached data block volume and a File Storage export in
separate failover exercises. Record the mount and data checks for each
dependency from the recovered VM. Report native Failover duration and any Run Command verification wait separately for each exercise.

Backlog Items:

* PBI-022. Recover an attached data block volume during failover
* PBI-023. Recover OCI File Storage during failover

## Sprint E.9 - Validate database and combined recovery

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: none

Confirm feasibility and cost for both database systems. Validate database
recovery independently, then use the E.8 evidence and the database result
to validate all three dependencies in one failover. Report database or workload verification timing alongside native Failover duration, with any Run Command wait identified separately.

Backlog Items:

* PBI-024. Recover Base Database Service during failover
* PBI-025. Recover the block volume, File Storage, and database together

## Sprint E.10 - Validate private DNS and load balancer continuity

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: none

From an authorized private client, verify that the application name
reaches the active workload after supported transitions. Confirm the
private load balancer serves HTTP from the expected VM. Keep drill
traffic separate and verify cleanup. Time private client verification independently of native transition duration and any Run Command checks.

Backlog Items:

* PBI-026. Preserve the private application name across recovery transitions
* PBI-027. Reach the active workload through a private load balancer

## Sprint E.11 - Validate cross-region recovery and assess the architecture

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: none

Validate recovery and cleanup across regions after estimating applicable
transfer charges. Review the evidence and remaining risks across E.1–E.11
and prepare a Construction plan for Product Owner review. Report native cross-region Failover duration, guest verification time and any Run Command wait separately. Assess the observed verification delay as part of the Lifecycle Architecture review.

Backlog Items:

* PBI-028. Rehearse crash failover across OCI regions
* PBI-015. Assess the Lifecycle Architecture milestone
* PBI-016. Create the Construction plan
