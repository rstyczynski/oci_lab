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

The Product Owner assigned all twelve lab use-case backlog items to
Elaboration in the approved delivery order. Each sprint validates a
coherent capability and retains separate acceptance evidence for its
assigned PBIs. E.1 establishes the cross-AD prototype and E.2 tests
failback. E.7 reviews the accumulated evidence for Lifecycle
Architecture and a proposed Construction plan. Construction assignments
remain open until the Product Owner makes that decision.

The planned sprints use managed mode. Test and regression levels are
provisional until the [test profile](docs/test-profile.md) and each
iteration's test design define the applicable checks. Review the
[Inception planning decision](progress/I.1/sprint_I.1_setup.md#iteration-plan)
for the scope and rationale.

<a name="sprint-2---elaboration-1-architecture-risk-reduction"></a>

## Sprint E.1 - Validate private cross-AD crash failover

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: smoke, unit, integration

Formerly Sprint 2. Establish the private single-VM prototype and validate
Security Zone enforcement, replica readiness, standby guest and marker
recovery, and teardown and rebuild. Capture the first-run evidence and use
it to refine the requirements and architecture. Before building the
prototype, refine PBI-011 into independently reviewable `PBI-XX.YY`
sub-PBIs during E.1 setup and design.

Backlog Items:

* PBI-011. Build an executable architectural prototype
* PBI-012. Validate critical technical assumptions and use cases
* PBI-013. Refine use cases and supplementary requirements
* PBI-014. Stabilize the architecture baseline
* PBI-017. Rehearse cross-AD crash failover in a private lab

## Sprint E.2 - Validate failback after crash failover

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: smoke, unit, integration

Use the validated crash-failover lab to reconcile the old primary, prepare
reverse protection, and verify return to the original AD and restored
protection-group roles.

Backlog Items:

* PBI-018. Fail back after crash failover

## Sprint E.3 - Validate drill and planned transitions

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: smoke, unit, integration

Validate a recovery drill with the primary still reachable and verified
drill cleanup. Then demonstrate a planned switchover and a separate return
switchover with guest and role checks in each direction.

Backlog Items:

* PBI-019. Run and stop a recovery drill
* PBI-020. Perform a planned switchover between availability domains
* PBI-021. Return after planned switchover

## Sprint E.4 - Validate block volume and File Storage recovery

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: smoke, unit, integration

Validate an attached data block volume and a File Storage export in
separate failover exercises. Record the mount and data checks for each
dependency from the recovered VM.

Backlog Items:

* PBI-022. Recover an attached data block volume during failover
* PBI-023. Recover OCI File Storage during failover

## Sprint E.5 - Validate database and combined recovery

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: smoke, unit, integration

Confirm feasibility and cost for both database systems. Validate database
recovery independently, then use the E.4 evidence and the database result
to validate all three dependencies in one failover.

Backlog Items:

* PBI-024. Recover Base Database Service during failover
* PBI-025. Recover the block volume, File Storage, and database together

## Sprint E.6 - Validate private DNS and load balancer continuity

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: smoke, unit, integration

From an authorized private client, verify that the application name and
load balancer route reach the active workload after supported transitions.
Keep drill traffic separate and verify cleanup.

Backlog Items:

* PBI-026. Preserve the private application name across recovery transitions
* PBI-027. Reach the active workload through a private load balancer

## Sprint E.7 - Validate cross-region recovery and assess the architecture

Status: Planned
Mode: managed
Test: smoke, unit, integration
Regression: smoke, unit, integration

Validate recovery and cleanup across regions after estimating applicable
transfer charges. Review the evidence and remaining risks across E.1–E.7
and prepare a Construction plan for Product Owner review.

Backlog Items:

* PBI-028. Rehearse crash failover across OCI regions
* PBI-015. Assess the Lifecycle Architecture milestone
* PBI-016. Create the Construction plan
