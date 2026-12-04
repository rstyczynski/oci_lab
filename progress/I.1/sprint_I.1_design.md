# Sprint I.1 design — Inception baseline

Review status: Lifecycle Objectives approved. The Product Owner accepted the
[handover](sprint_I.1_handover.md) and sprint documentation on 2026-12-04.

The [Sprint I.1 plan](../../PLAN.md#sprint-i1---inception-baseline) assigns
PBI-003 through PBI-010. The [approved scope decisions](sprint_I.1_setup.md#product-owner-decisions)
control the release. The [product vision](../../README.md#product-vision)
defines the intended audience and outcomes, and the
[Product Backlog](../../BACKLOG.md) owns acceptance criteria. This proposal
defines the baseline to produce and the evidence to review.

## Feasibility and architecture direction

Use a cold standby across two availability domains (ADs) in one OCI
region. Place the Linux VM and its boot volume group in the primary AD and
replicate the volume group to the standby AD. Configure standby network
access and pair two FSDR protection groups in the same region. Use the
standby group's Failover plan to recover the VM in the destination AD.
OCI Compute handles VM lifecycle, Block Volume handles replication, and
Object Storage holds FSDR logs. The selected tenancy, region, AD pair,
guest access path and end-to-end behavior remain to be verified.
[FSDR protection groups](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/overview-protection-groups.html),
[Block Volume replication](https://docs.oracle.com/en-us/iaas/Content/Block/Concepts/volumereplication.htm),
[prechecks](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/prechecks-disaster-recovery.html),
and [OCI CLI plan-execution operations](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/disaster-recovery/dr-plan-execution.html).

Propose Terraform and the OCI provider for declared lab infrastructure,
with one OCI region, explicit source and destination ADs, and dedicated
state per disposable lab. Check whether the Oracle-published FSDR module
supports pairing and configuring two groups in the same region before
selecting a version. Use native OCI provider resources where supported.
Oracle's cross-region QuickDR walkthrough illustrates the moving-instance
pattern. Validate the intra-region setup independently and assign one
provisioning owner per resource.
[Oracle FSDR Terraform module](https://registry.terraform.io/modules/oracle-terraform-modules/fsdr/oci)
and [QuickDR setup options](https://docs.oracle.com/en/learn/full-stack-dr-quickvm-dr/).

The engineer initiates prechecks and failover through FSDR, using the OCI
CLI or console. Keep these operational actions outside Terraform apply so
the engineer controls when an exercise starts and can inspect a failed
execution before taking another action. Use OCI Compute Run Command for
follow-on guest checks. If a live run shows that Run Command or its
Oracle Cloud Agent plugin blocks verification, use that evidence to derive
a backlog item from the guest verification exception. Use OCI Bastion
with a time-limited SSH port-forwarding session to the VM's private
address so the fallback can
work during an agent failure. The first-release crash failover retains
its authorized guest login over an approved private path and marker
check. Assign no public IP addresses to lab workloads or test endpoints.
Terraform handles the
resources declared in its state. OCI-native operations handle recovery-created
resources that are outside that state. Determine teardown order from observed
dependencies and reconcile the inventory in both ADs and the regional
services before rebuild.
Oracle's post-failover guidance identifies resources and relationships that can
change during failover. [OCI Compute Run Command](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm),
[OCI Bastion session types](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/connect-to-instance-private-subnet.htm),
[Run Command exception path](sprint_I.1_setup.md#run-command-exception-path)
and [Oracle post-failover guidance](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/resetting-dr-configuration.html).

Trace UC-08 through UC-11 to the
[extended failover use cases and checks](sprint_I.1_setup.md#failover-with-additional-dependencies).
The moving VM's volume group covers both boot and attached data volumes.
File Storage owns file-system replication, and native FSDR plan groups
handle file-system recovery and mounting. Verify those plan groups and
the Run Command dependency for mounting on the recovered VM in the
chosen AD pair. Oracle Base Database Service uses Data Guard for database
protection, and FSDR documents a built-in database failover step for
cross-AD Data Guard. Confirm database edition, capacity, credentials and
cost for both DB systems before authorizing the live exercise. Run the combined
exercise after the individual checks are established, and use the plan
results and guest checks to identify partial recovery.
[FSDR built-in plan groups](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/built-in-plan-groups.html),
[File Storage replication](https://docs.oracle.com/en-us/iaas/Content/File/Tasks/FSreplication.htm)
and [Oracle Data Guard requirements](https://docs.oracle.com/en/cloud/paas/base-database/guide/dg-about.html).

For UC-12, use OCI Private DNS to own the application A record in a zone
visible to the lab VCN. Propose a narrowly scoped, user-defined FSDR
step to update the record to the active private IP after the destination
endpoint is ready. Test before and after each supported transition from
the same approved private client path. Include resolver caching in the
observations and keep the live application record intact during drills.
[OCI Private DNS](https://docs.oracle.com/en-us/iaas/Content/DNS/Tasks/privatedns.htm)
and [Oracle's example of a DNS update step](https://docs.oracle.com/en/solutions/full-stack-dr-weblogic-platform/prepare-your-scripts.html).

For UC-13, provision the private load balancer resources before recovery
and use FSDR's built-in backend-set updates. Verify that the FSDR member
and plan configuration works in the chosen same-region AD pair. Use a
private listener reachable by an authorized client outside the workload.
A request must identify the active application backend, and the combined
database check must also confirm the application is using the active
database. Evaluate a direct private database listener separately if the
exercise calls for one. [FSDR load balancer plan groups](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/built-in-plan-groups.html)
and [private connectivity success criteria](sprint_I.1_setup.md#private-dns-and-load-balancer-recovery).

```mermaid
flowchart LR
    Engineer[Lab engineer] --> TF[Terraform and OCI provider]
    Engineer --> FSDR[OCI Full Stack DR]
    TF --> Primary[Primary AD VM and boot volume group]
    TF --> Standby[Standby network]
    TF --> FSDR
    Primary -->|Cross-AD Block Volume replication| Replica[Standby AD replica]
    FSDR -->|Activate replica| Replica
    FSDR -->|Recreate VM| Guest[Recovered guest in standby AD]
    Standby --> Guest
    Replica --> Guest
    FSDR --> Logs[Plan results and logs]
    Engineer -->|Guest verification| Guest
```

## PBI-003. System view and stakeholders

Status: Proposed

Carry the boundary and administrator handoff into the SRS for
review. Check that the walkthrough gives an engineer who knows OCI and
Linux and is new to FSDR enough information to proceed independently
from granted access through cleanup. Cover both ADs and
recovery-created resources. Check that the walkthrough teaches FSDR
concepts and explains how to interpret plan results. In the SRS,
distinguish the Product Owner's acceptance responsibility from runtime
actor roles. [System boundary](../../README.md#system-boundary),
[administrator prerequisites](../../README.md#tenancy-administrator-prerequisites)
and [PBI-003](../../BACKLOG.md#pbi-003-define-system-view-and-stakeholders).

## PBI-004. Actors, use cases and success criteria

Status: Proposed

Carry A-01 (lab engineer), A-02 (tenancy administrator) and A-03 (OCI
managed services) into a dedicated SRS Actors chapter. Specify UC-01
(preparation), UC-02 (failover) and UC-05 (teardown and rebuild) with
preconditions, main flow, material failures, observable outcomes and
postconditions. Describe UC-03 (drill), UC-04 (one-way switchover),
UC-06 (failback after crash failover) and UC-07 (return after planned
switchover) as distinct follow-on use cases. Walk through each
actor goal, including access denied, replication unready, failed FSDR
execution, unreachable guest, marker mismatch and incomplete cleanup.
[PBI-004](../../BACKLOG.md#pbi-004-define-actors-use-cases-and-success-criteria).

For UC-01, configure the sandbox Security Zone before deploying the lab.
Propose a custom recipe with policies denying public subnets, public
load balancers and public database access. Use private subnets for compute
in both ADs. Validate that the recipe permits private service access
needed by Run Command and the OCI Bastion fallback, and that FSDR can
launch the recovered VM under the same policies. Record the zone and
recipe and retain denial evidence from an otherwise valid public
configuration attempt in the disposable sandbox. [OCI Security Zone policies](https://docs.oracle.com/en-us/iaas/Content/security-zone/using/security-zone-policies.htm).

FSDR provides Switchover, Failover, Start Drill and Stop Drill plans.
UC-06 and UC-07 both use a Switchover plan toward the original AD after
reverse-direction readiness checks. UC-06 also covers post-failover
cleanup and recovery configuration. UC-07 starts from the new primary
after a successful planned move. Share the return-plan steps and guest
checks where they apply, and review each route against its own prerequisites
and success criteria. [FSDR plan types](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/built-in-plan-groups.html)
and [Oracle post-failover guidance](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/resetting-dr-configuration.html).

## PBI-005. Software Requirements Specification

Status: Proposed

The Product Owner approved the [SRS](../../docs/srs.md) derived from
PBI-003, PBI-004, PBI-007 and PBI-008. It defines observable behavior,
stable identifiers and
traceability from use cases to release and follow-on requirements. Check
provisioning and readiness, visible plan steps, independent verification,
cleanup, repeatability, isolation and authorized access. This design
owns the proposed Terraform and OCI mechanisms. Review each requirement
for clarity, traceability and an observable check.
[PBI-005](../../BACKLOG.md#pbi-005-materialize-the-software-requirements-specification)
and [non-functional requirements for review](sprint_I.1_setup.md#non-functional-requirements-for-review).

## PBI-006. Prioritized Product Backlog

Status: Proposed

Derive proposed product increments from the reviewed use cases, their
success criteria and the approved release boundary. Trace each new
backlog item to its use case or exception path. Give the complete
failover journey through verified teardown and
repeat priority over drill, switchover and return exercises. Keep the eight Sprint I.1
assignments and review related deliverables together, with separate
acceptance evidence for each. Present the proposed product outcomes, order
and requirement links for Product Owner review. Route any subsequent backlog
or sprint-plan changes through the applicable procedure.
[PBI-006](../../BACKLOG.md#pbi-006-establish-and-prioritize-the-product-backlog)
and [Product Owner priority decision](sprint_I.1_setup.md#product-delivery-priorities).

## PBI-007. First-release acceptance

Status: Proposed

**Prepare.** Use approved lab access, record the lab's starting inventory
and AD roles, and pass readiness checks. Write one unique synthetic marker
to the protected guest disk, flush it, and record its expected contents and
time. Before simulating loss, require an available standby replica and sync
evidence consistent with a recovery point containing the marker. OCI exposes
a replica last-sync timestamp. Validate how that metadata relates to the
recovery point FSDR actually uses. The recovered marker establishes the data
check. [Oracle volume-group replica metadata](https://docs.oracle.com/en-us/iaas/tools/python/latest/api/core/models/oci.core.models.VolumeGroupReplica.html).

**Fail over and verify.** After the recovery-point readiness checks, verify
the identity of the primary lab VM and force power it off using OCI
Compute's `STOP` action. This simulates an abrupt crash without a guest
shutdown. Record the stop timestamp, confirm the instance reaches
`STOPPED` and guest access is unavailable, then run the FSDR Failover plan
from standby. Retain the execution identifier and step results. Verify the
recovered instance's standby AD and running state, log into its guest
and compare the marker contents. Record elapsed time from simulated
unavailability to verified guest and marker, and observed data age from
replica or recovery-point evidence, with the measurement basis. If the
point used cannot be established, retain the available observations and
record that limit. [Oracle Compute stop operation](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/restartinginstance-stop-instance.htm).

**Tear down and repeat.** Record resources created or changed by FSDR,
reconcile them with the declared lab inventory, and verify removal of
exercise resources in both ADs and any lab-owned regional resources.
Rebuild to the documented starting state
and run the same acceptance path a second time with a fresh marker. Record
readiness, results and cleanup for both runs. First-release exclusions are
drill, planned switchover, failback, return switchover, production workloads,
multi-VM or application-stack recovery, and cross-region recovery.
[PBI-007](../../BACKLOG.md#pbi-007-define-the-initial-release-scope).

## PBI-008. Constraints and risk validation

Status: Proposed

**Sandbox feasibility.** Confirm an approved multi-AD commercial region,
IAM roles for the operator and FSDR service, Compute capacity in both ADs,
cross-AD volume group replication and private access to the recovered guest.
Capture unmet prerequisites before attempting failover.

**Recovery validity.** Verify that FSDR can recover after the forced
power-off, that it uses a suitable replica, and that native standby
mapping delivers a reachable guest and the expected marker. On failure,
record the last known state, the plan step or guest check that failed,
and any runtime resources requiring cleanup. A partially executed plan
requires state inspection before retry or teardown.

**Resource accountability.** Use a per-run inventory of the region, ADs,
compartments, resources and state ownership. After cleanup, check for
residual volumes, replicas, VMs, FSDR objects and lab-owned logs or network resources as
applicable. If an exercise resource remains, record its identity and
dependency before another run. Save only approved, sanitized evidence
outside the disposable lab.

**Effort and cost.** Estimate setup and operator time, compute, replica
storage, logs and resource lifetime. Confirm sandbox limits and retention
constraints before a live run. Record estimates and assumptions for
Lifecycle Objectives. Measure actual effort, timings and resource use in
Elaboration. Estimate applicable egress and replication transfer charges
when evaluating the [cross-region follow-on use case](sprint_I.1_setup.md#cross-region-failover).
[OCI Block Volume replication costs](https://docs.oracle.com/en-us/iaas/Content/Block/Concepts/volumereplication.htm).
[PBI-008](../../BACKLOG.md#pbi-008-identify-constraints-assumptions-and-major-risks).

## PBI-009. Candidate architecture and test profile

Product Owner review: Candidate architecture and updated test profile approved

Review the [candidate architecture](../../docs/architecture.md) for native ownership
boundaries, topology, dependencies, alternatives, failure handling and
risk-to-evidence traceability. Keep Terraform in charge of declared
infrastructure and FSDR in charge of the recovery plan. The engineer
launches the exercise and reviews the runner's evidence. Require review of module
coverage, compatible versions and unsupported provider operations before
committing to a provisioning path. Assign each gap either to a documented
native operation or to Product Owner review if a required capability is
unavailable.

Apply NFR-07 and NFR-08 to every technical decision. Identify the OCI
capability that can meet the goal and justify any custom logic with the
specific native gap. Cite the applicable product documentation or
technology blog and state what it supports. See the
[SRS requirements](../../docs/srs.md#non-functional-requirements).

The test profile provides native Terraform build, smoke and mock unit
commands. The Product Owner directed that E.1 automate the live scenario
from provisioning through verified cleanup and repeat. The optional
final exercise gives the engineer the native FSDR failover trigger and
keeps the rest of the run automated. E.1 will build the runner and
fixtures, validate tenancy behavior, and document any demonstrated
technology limit requiring a manual step.
[Terraform native tests](https://developer.hashicorp.com/terraform/cli/commands/test),
[Terraform provider mocking](https://developer.hashicorp.com/terraform/language/tests/mocking),
[project test profile](../../docs/test-profile.md) and
[PBI-009](../../BACKLOG.md#pbi-009-materialize-the-candidate-architecture).

## PBI-010. Lifecycle Objectives and Elaboration handoff

Review completed on 2026-12-04. The Product Owner approved Lifecycle
Objectives on 2026-12-04 and accepted this baseline as the starting
point for Elaboration.

**Scope and acceptance.** The vision, actor goals, SRS, PBI-017,
candidate architecture and approved test profile describe the same first
release. An OCI/Linux engineer new to FSDR can launch a private single-VM
exercise after access is granted. UC-01, UC-02 and UC-05 cover setup,
forced primary loss, standby verification and cleanup. Two unattended
cross-AD runs establish acceptance. The optional final exercise lets the
engineer trigger and observe FSDR failover while automation handles the rest.
[Vision](../../README.md#first-release-outcome) ·
[SRS acceptance](../../docs/srs.md#release-scope-and-acceptance) ·
[Test profile](../../docs/test-profile.md#integration).

**Plan coverage.** Each of the twelve approved delivery items PBI-017
through PBI-028 traces to SRS use cases and has one Elaboration assignment.
Crash failover is first in E.1 and failback follows in E.2. Cross-region
recovery remains an E.7 experiment with a transfer-cost estimate before
its live run. PBI-029 is the deferred guided walkthrough. Construction
assignments follow Lifecycle Architecture. The review found no plan change
needed. [Product Backlog](../../BACKLOG.md#product-delivery-priorities) ·
[Elaboration plan](../../PLAN.md#elaboration-validation-plan).

**Viability and open evidence.** The candidate uses native OCI services
for isolation, replication and recovery. The principal E.1 risks are
sandbox access and capacity, unattended private guest access, recovery
from a forced stop, and cleanup of resources created by FSDR. The E.1
profile defines evidence for each. The provisional footprint is one
engineer, tenancy-admin support for access, one VM at the start of each
attempt, and scoped compute, boot and replica storage, FSDR member-hours
and logs through verified teardown. Estimate effort and a currency amount
in E.1 once tenancy, shape, storage and run duration assumptions are known,
before live provisioning. Measure actuals on the first run to inform
project limits. The review used the repository baseline. Live OCI
behavior and runner validation remain E.1 work.
[SRS risks](../../docs/srs.md#constraints-assumptions-and-risks) ·
[Candidate architecture](../../docs/architecture.md#assumptions-e1-will-test).

**Required E.1 checkpoint.** During setup and design, refine PBI-011
into independently reviewable sprint-scoped items. Give each a bounded
outcome, dependencies and acceptance evidence. Obtain Product Owner
approval of the decomposition before prototype construction.
[PBI-010](../../BACKLOG.md#pbi-010-review-the-inception-baseline-for-consistency-and-viability) ·
[E.1 plan](../../PLAN.md#sprint-e1---validate-private-cross-ad-crash-failover).

**Decision and rationale.** The Product Owner approved the baseline.
The review found a coherent release scope, a complete Elaboration
assignment for the approved use cases and explicit E.1 validation for
the remaining risks. The [handover record](sprint_I.1_handover.md) tracks
the separate review of the sprint increment.

### Testing Strategy

**Sprint I.1 Test and Regression** are both `none`. Sprint I.1 produces a
document baseline. Its smoke, unit and integration targets are replaced by
document review and traceability checks. The executable prototype and
live isolation, recovery and cleanup checks belong to Elaboration.

## Test Specification

**Journey and requirements review (PBI-003 to PBI-005).** Compare the
system view with the vision. Walk UC-01, UC-02 and UC-05 with the
identified actors, including Security Zone enforcement, the forced
power-off, a failed precheck and
unsuccessful guest verification. Walk the drill and the two return paths.
Check that a Run Command failure is visible and mapped to the guest
verification exception path and that the SRS covers each observable
outcome. Review
each of the three dependency checks and the combined scenario, including
how an operator identifies partial recovery. Review private DNS answers
and load balancer routing after transitions, with a stale endpoint as a
failure case. Check that the design keeps lab resources private and the
SSH fallback uses a private target during an agent outage. Check UC-14
for recovery evidence, cleanup in both regions and a transfer-cost estimate.

**Priorities, scope and risk review (PBI-006 to PBI-008).** Inspect the
proposed backlog order and requirement links, compare the release criteria
and exclusions with the three approvals, and check that every major risk
has a mitigation or validation observation. Walk the teardown and rebuild
path with a residual resource to check how the operator detects it.

**Architecture and baseline review (PBI-009 and PBI-010).** Compare each
essential requirement and major risk with native service responsibilities,
documented capabilities and planned evidence. Check each custom choice
for a documented native capability gap and each technical decision for
an applicable source. Check the completed test
profile against the selected toolchain. Open the linked baseline artifacts
together, check compatibility and estimates, and confirm the explicit
prototype-refinement checkpoint. Record findings and the Product Owner's
decision. The live failover experiment is a later validation gate.
