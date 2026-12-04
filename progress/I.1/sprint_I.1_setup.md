# Sprint I.1 setup

## Contract

The [sprint plan](../../PLAN.md#sprint-i1---inception-baseline) identifies
Sprint I.1 as the sole active sprint, in managed mode. The [accepted product
vision](../../README.md#product-vision) defines the product boundary, and
the [backlog](../../BACKLOG.md) defines acceptance for PBI-003 through PBI-010.
The [Sprint 0 handover](../sprint_0/sprint_0_handover.md) reserved scenario
details for Inception.

The implementor analyzes requirements and risks, proposes priorities and
records the evidence. The Product Owner decides release scope, backlog
priorities, material plan changes and baseline acceptance. The manager's
combined setup format and progress-board states apply. The plan's Sprint I.1
label and the existing linked setup path identify this analysis. The
[local method patch](../../RUPStrikesBack.patch/RUP_patch.md) governs
proportionate review, documentation reconciliation and completion commits.

Both test and regression settings are `none`. Sprint I.1 delivers reviewed
requirements, architecture and planning documents. Its quality gates are
review against each assigned item's acceptance criterion and a joint
Lifecycle Objectives assessment. Live OCI validation belongs to Elaboration.

## Analysis

### Business context and purpose

An engineer needs to rehearse recovery, see what FSDR did, verify the VM
recovered, and leave the lab ready for another run or remove its resources.
A coherent first exercise would take an engineer from preparation through
simulated primary loss to verified standby recovery and reset or teardown.
Isolation from production, visible recovery evidence and repeatability are
central to that outcome. Sprint 0 reviewed the vision and roadmap as
documents and left cloud feasibility to later work. [Sprint 0 roadmap](../sprint_0/sprint_0_design.md)
and [review results](../sprint_0/sprint_0_tests.md).

### PBI-003 — System boundary and stakeholders

The Product Owner specified that the engineer knows OCI and Linux and is
new to FSDR. After the administrator grants sandbox access, the engineer
must be able to complete the lab independently. The boundary
includes the configuration, walkthrough and disposable exercise resources
in two availability domains (ADs) in one OCI region, including resources
created during recovery. The OCI tenancy, IAM administration and shared
services are external dependencies. The Product Owner owns
priorities and baseline acceptance. [System boundary](../../README.md#system-boundary).

Use private IPs for lab workloads and test endpoints, including the VM,
database and load balancer. Reach them from an approved private client path.

The administrator handoff supplies the sandbox compartment,
one approved subscribed region with two usable ADs, engineer permissions,
IAM policies for FSDR, quota information, an approved guest access path and any spending or
retention limits. The engineer provisions, exercises, verifies and removes
the lab. Validate the specific permissions and access path in the chosen
tenancy. [Administrator prerequisites](../../README.md#tenancy-administrator-prerequisites).

Review the boundary and stakeholder responsibilities against the vision and
the full engineer journey. Check that the boundary accounts for both ADs
and for resources created during recovery. [PBI-003 acceptance criterion](../../BACKLOG.md#pbi-003-define-system-view-and-stakeholders).

### PBI-004 — Actors, journeys and success criteria

**A-01 — Lab engineer.** Knows OCI and Linux and is new to FSDR. Uses the
walkthrough to prepare the lab, run an exercise, interpret recovery
evidence and return the lab to a known state independently.

**A-02 — OCI tenancy administrator.** Provides approved access and helps
resolve policy, quota or tenancy constraints when the engineer cannot.

**A-03 — OCI managed services.** Provide regional infrastructure, report
readiness and execute the requested recovery operations. A-01 leads each
journey, A-03 supports each one and A-02 supports preparation when needed.

**UC-01 — Prepare the lab.** With Cloud Guard enabled by the tenancy
administrator and the required sandbox permissions, configure an OCI
Security Zone for the sandbox compartment before provisioning the lab.
Apply a recipe that requires private subnets and blocks public access
for supported workload and endpoint types. Verify that OCI rejects a
public subnet or a VM launch with a public IP, then provision the private
lab. Identify the primary VM and standby environment, and verify
replication readiness and recovery-plan prechecks. Success means the
zone is active, lab workloads and test endpoints use private IPs, and
the selected plan is ready. If permissions, zone enforcement or another
prerequisite fails, identify what needs correction before starting the
exercise. [OCI Security Zone creation](https://docs.oracle.com/en-us/iaas/Content/security-zone/using/create-security-zone.htm)
and [public access policies](https://docs.oracle.com/en-us/iaas/Content/security-zone/using/security-zone-policies.htm#deny-public-access).

**UC-02 — Recover from simulated primary loss.** From a prepared lab,
force power off the primary lab VM to simulate a crash, confirm the guest
is unavailable, and execute the FSDR Failover plan. Inspect its step results,
verify the recovered VM boots in the standby AD, establish authorized guest
access and verify the expected synthetic marker from the recovery point.
If execution fails, the guest is unreachable, or the marker is missing or differs, retain the
available evidence and record the failed step or verification check.

**UC-03 — Run a recovery drill.** From a prepared lab, start a temporary
standby copy. Verify that the copy responds to a guest check and that the
primary remains reachable while the copy runs. Stop the drill and confirm
that the temporary resources are gone and the lab is ready again.

**UC-04 — Perform a planned switchover.** With both ADs available, run the
FSDR Switchover plan. Verify that the guest responds in the destination
AD and the protection groups exchanged primary and standby roles. One
successful move completes this exercise.

**UC-05 — Reset or tear down.** After a successful or interrupted exercise,
follow the documented reset or teardown procedure and inspect resources in
both ADs. Success is either a verified starting state for a subsequent
run or confirmation that the exercise resources are removed. If cleanup is
incomplete, report what remains and which action is needed.

**UC-06 — Fail back after crash failover.** After UC-02 and once the
original AD can receive the workload, reconcile resources left at the old
primary, prepare reverse replication, and pass the return prechecks. Run
the FSDR Switchover plan toward the original AD. Success means the guest
responds there, the protection groups have their original roles, and
protection is ready again.

**UC-07 — Return after planned switchover.** After UC-04, check that
replication is ready in the reverse direction and the return plan passes
prechecks. Run a second FSDR Switchover plan to the original AD. Success
means the guest responds there, the original roles are restored, and
protection is ready again. Reuse UC-06 return-plan guidance and guest
checks where applicable. If either return path fails its prerequisites
or prechecks, keep the current primary serving and identify what needs
to be resolved before attempting the return.

#### Run Command exception path

The Product Owner chose OCI Compute Run Command for guest checks in UC-03,
UC-04, UC-06 and UC-07. An expected guest response is required for
verification. If a live run shows that Run Command or its Oracle Cloud
Agent plugin blocks the check, record the failure. Use that evidence to
derive a backlog item for authorized SSH through OCI Bastion to the VM's
private address. Success for the fallback means completing the same
guest check while Oracle Cloud Agent is unavailable. The first-release
crash failover retains its authorized guest login and recovered-marker
criteria. [OCI Compute Run Command](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm).

Review UC-01 through UC-14 for actors, observable outcomes and success
criteria. Walk the first-release path through UC-01, UC-02 and UC-05.
For the follow-ons, review both UC-02 into UC-06 and UC-04 into UC-07.
[PBI-004 acceptance criterion](../../BACKLOG.md#pbi-004-define-actors-use-cases-and-success-criteria).

#### Failover with additional dependencies

The lab engineer leads each exercise. OCI services provide recovery and
the tenancy administrator supports any additional access or capacity
requirements. Start from the single-VM foundation, extend preparation
and readiness checks for the selected dependency, run the FSDR Failover
plan, verify the guest and recovered data, then account for the added
resources during teardown. These variants follow the first release.

**UC-08 — Fail over with an attached data block volume.** Place a
synthetic file on the extra volume before failover. Success means the
recovered VM has the recovered data volume attached and mounted and can
read the expected file from it.

**UC-09 — Fail over with OCI File Storage (FSS).** Put a synthetic file
in the primary file system before failover. Success means the recovered
VM mounts the destination export and reads the expected file from it.

**UC-10 — Fail over with Oracle Base Database Service (DBCS).** Seed a
synthetic row before failover. Success means the standby database becomes
primary, and a client on the recovered VM connects to that database and
queries the expected row.

**UC-11 — Fail over with block volume, FSS and DBCS together.** Run a
single FSDR Failover plan with all three dependencies. Success requires
the recovered VM to pass all three data checks in the same execution.
Record any partial recovery and identify which dependency failed.

Propose validating UC-08, UC-09 and UC-10 individually before UC-11 so
each dependency's failure can be diagnosed on its own. Confirm native
FSS plan and mount behavior in the chosen AD pair. Confirm a supported
Data Guard configuration, access and costs for both database systems
before authorizing the live database exercise. [Vision for extended failover exercises](../../README.md#extended-failover-exercises)
and [Oracle Data Guard requirements](https://docs.oracle.com/en/cloud/paas/base-database/guide/dg-about.html).

#### Private DNS and load balancer recovery

The lab engineer leads UC-12 and UC-13. OCI FSDR, Private DNS and Load
Balancer support the transitions. The tenancy administrator enables the
private network access and policies needed by FSDR and by the test client.
These are follow-on exercises.

**UC-12 — Keep the application FQDN active across transitions.** After
failover, planned switchover, failback or return switchover, verify that
the same application FQDN resolves from the authorized private client to
the current private application endpoint. Update the A record in the
private zone visible to the lab VCN when the endpoint changes. Success
means the client reaches the active instance or its load balancer after
the configured DNS cache window, and the previous endpoint is no longer
returned. A drill uses a separate name so the active name stays in service.

**UC-13 — Reach the recovered workload through a private load balancer.**
Have FSDR update the destination backend set during the transition. From
a private client outside the workload, make a request to the load
balancer's private listener and verify that the active backend serves it.
For the combined database exercise, verify that the application reaches
the active database. Record the observed backend and flag a stale or
unhealthy backend even if the plan reports success. Use a separate
test path for a drill and verify it is removed when the drill ends.

Confirm that the chosen private load balancer setup passes FSDR
prechecks in the same-region AD pair. During planning, decide whether
any database exercise also needs a direct private database listener.
[Vision for private DNS and load balancing](../../README.md#private-dns-and-load-balancer-exercises).

#### Cross-region failover

**UC-14 — Recover the Linux VM in a second OCI region.** As a later
variant of UC-02, the engineer starts with a prepared cross-region lab
and uses FSDR to recover the VM after simulated primary loss. Success
means the guest boots in the standby region, the engineer logs in and
verifies the expected synthetic marker, and teardown accounts for lab
resources in both regions. Estimate applicable inter-region transfer
charges before authorizing the live exercise.

### PBI-005 — Software Requirements Specification

The Product Owner approved the [SRS](../../docs/srs.md) on 2026-12-04.
It draws on PBI-003 and PBI-004 and owns the requirements and release
acceptance criteria. It has a separate Actors chapter and stable
identifiers. Functional coverage is
preparation, selected exercises, execution visibility, independent recovery
verification, and reset or teardown. Quality requirements should address
isolation, authorized access, understandable failure evidence, repeatability
and resource accountability. PBI-007 and PBI-008 supply the release boundary
and risk context. Review each baseline requirement for a traceable actor
goal and an observable check. [PBI-005 acceptance criterion](../../BACKLOG.md#pbi-005-materialize-the-software-requirements-specification).

#### Non-functional requirements for review

These are inputs to the SRS. The checks describe evidence to collect in
Elaboration or in the relevant follow-on exercise.

**NFR-01 — Isolation and access (UC-01, UC-05, UC-12, UC-13).** Lab
workloads and test endpoints use private addresses and remain inside the
authorized sandbox. Verify that the Security Zone rejects a public
configuration, and check that original and recovered resources have no
public endpoints. Use synthetic data for exercises and exclude credentials
from retained evidence.

**NFR-02 — Independent operation (UC-01, UC-02, UC-05).** An engineer
who knows OCI and Linux and is new to FSDR can complete the first-release
walkthrough after access is granted. Validate with a representative
engineer using the walkthrough independently from preparation through
verified teardown. Record where they needed help or could not proceed.

**NFR-03 — Diagnosability (UC-01, UC-02, UC-05, UC-11 to UC-13).**
The engineer can identify the failed prerequisite, plan step, guest
check or cleanup step and determine what action is needed. Verify that
the evidence distinguishes a failed operation from partial recovery
and identifies the affected resource or dependency.

**NFR-04 — Repeatability and resource accountability (UC-05).** The
engineer can tear down the lab and repeat the exercise from the
documented starting state. Check inventory in both ADs and shared
regional services, account for any remaining lab resources after a
failed or interrupted run, and verify a second successful crash
failover after a clean rebuild.

**NFR-05 — Recovery measurement (UC-02).** Record the elapsed time
from simulated unavailability to verified guest and marker, and the
observed age of the recovered data when supported by the evidence.
Record the basis and gaps in each measurement. Use Elaboration
measurements to decide whether to set recovery targets.

**NFR-06 — Cost visibility (UC-01, UC-05, UC-10, UC-11, UC-14).**
Before a live run, estimate the cost of the resources and data transfer
it will use. Include replica storage for the cross-AD lab, both DB
systems for the database variants, and applicable egress for cross-region
recovery. Record the estimate and the observed resource footprint.

The Product Owner added two cross-cutting requirements. **NFR-07**
prioritizes native OCI services and capabilities. Every proposed custom
solution must identify the native capability gap. **NFR-08** requires
product documentation or a technology blog reference for every technical
decision, with the supported claim identified. The
[SRS](../../docs/srs.md#non-functional-requirements) owns the wording and
review checks.

The Product Owner chose to leave project-specific spending, operator-effort
and evidence-retention limits open until the first live run. Estimate the
run footprint, capture actual resource use and operator effort, and record
which evidence the run needs. Revisit limits when that evidence is
available. Existing tenancy controls apply during the run.

### PBI-006 — Product Backlog priorities

#### Product delivery priorities

The Product Owner approved the order below on 2026-12-04, with cross-AD
crash failover first and failback second. The
[Product Backlog](../../BACKLOG.md#product-delivery-priorities) records
the twelve outcomes. The [Elaboration validation plan](../../PLAN.md#elaboration-validation-plan)
assigns them to named sprints in that order.

1. **Cross-AD crash failover.** Release one complete private lab journey.
   Verify Security Zone enforcement and plan readiness, then force off the
   primary VM. Demonstrate standby boot, private login, marker recovery,
   verified teardown, and a second successful run after rebuild.
   [UC-01](../../docs/srs.md#uc-01-prepare-the-lab),
   [UC-02](../../docs/srs.md#uc-02-recover-from-a-primary-vm-crash) and
   [UC-05](../../docs/srs.md#uc-05-tear-down-and-repeat).
2. **Failback after crash failover.** Reconcile the old primary, prepare
   reverse protection, and verify the guest and original roles after the
   return. This builds directly on the first-release recovery path.
   [UC-06](../../docs/srs.md#uc-06-fail-back-after-crash-failover).
3. **Recovery drill.** Verify that a temporary standby guest responds
   while the primary remains reachable. Stop the drill and confirm removal
   of temporary resources and readiness for another run.
   [UC-03](../../docs/srs.md#uc-03-run-and-stop-a-recovery-drill).
4. **Planned switchover.** Verify the destination guest responds and
   the protection groups exchange roles after one planned move.
   [UC-04](../../docs/srs.md#uc-04-perform-a-planned-switchover).
5. **Return after planned switchover.** After a successful planned move,
   verify reverse readiness and complete a second planned move. Confirm
   the guest, original roles and protection readiness.
   [UC-07](../../docs/srs.md#uc-07-return-after-planned-switchover).
6. **Failover with a data block volume.** Verify the recovered VM mounts
   the recovered volume and reads the expected test file.
   [UC-08](../../docs/srs.md#uc-08-fail-over-with-an-attached-data-block-volume).
7. **Failover with File Storage.** Verify the recovered VM mounts the
   destination export and reads the expected test file.
   [UC-09](../../docs/srs.md#uc-09-fail-over-with-oci-file-storage).
8. **Failover with Base Database Service.** Verify the standby database
   becomes primary and a client on the recovered VM queries the expected
   row. Confirm the feasibility and cost of both database systems before
   scheduling the exercise.
   [UC-10](../../docs/srs.md#uc-10-fail-over-with-oracle-base-database-service).
9. **Combined dependency failover.** Run the attached block volume,
   File Storage and database checks in one execution. Report the result
   of each check, including failures. Use evidence from the three
   individual exercises before running the combined exercise.
   [UC-11](../../docs/srs.md#uc-11-fail-over-with-block-volume-file-storage-and-database-together).
10. **Private DNS continuity.** Verify a private client can use the same
    application FQDN to reach the active endpoint after a transition.
    Preserve the active name during drills.
    [UC-12](../../docs/srs.md#uc-12-preserve-the-private-application-fqdn).
11. **Private load balancer continuity.** Verify a private client reaches
    the active backend through the listener after FSDR updates the
    backend set. When the database is included, also verify application
    access to the active database.
    [UC-13](../../docs/srs.md#uc-13-reach-the-active-workload-through-a-private-load-balancer).
12. **Cross-region failover.** Demonstrate guest and marker recovery in
    a second region, verify cleanup in both regions, and review the
    estimate for applicable transfer charges.
    [UC-14](../../docs/srs.md#uc-14-recover-the-linux-vm-in-a-second-oci-region).

Attach the non-functional requirements to the outcomes they govern.
Derive an SSH-through-Bastion backlog item from the
[Run Command exception](../../docs/srs.md#run-command-exception) if live
evidence shows the check is blocked. The approved order reflects user
value, scenario dependencies and traceability to the SRS.
[PBI-006 acceptance criterion](../../BACKLOG.md#pbi-006-establish-and-prioritize-the-product-backlog).

### PBI-007 — Initial release scope

The first release covers UC-01, UC-02 and UC-05, as approved below. Its
acceptance walkthrough starts from approved sandbox access and records
readiness, simulated loss, FSDR step results, standby guest and marker
verification, cleanup and a second run from the documented starting state.
The scope is limited to one non-production Linux VM and a lab-only simulation.
[First-release vision](../../README.md#first-release-outcome)
and [PBI-007 acceptance criterion](../../BACKLOG.md#pbi-007-define-the-initial-release-scope).

### Product Owner decisions

On 2026-12-04 the Product Owner approved these three inputs to design.

1. Ship simulated single-VM failover first. Keep recovery drill and planned
   switchover as follow-on scenarios in the product vision.
2. Require standby boot, authorized guest login and recovery of one
   synthetic marker known to be present at the chosen recovery point.
   Measure elapsed recovery time and observed data age in Elaboration
   before setting targets.
3. Accept verified teardown and rebuild as the repeatability path. Require
   a second run from the documented starting state. Restoring the existing
   lab to its original primary and standby roles is outside first-release
   scope.

The Product Owner specified a forced power-off of the primary lab VM to
simulate an abrupt crash. Apply it only to the identified lab VM after the
marker and recovery-point readiness checks.

### Recovery topology and cost analysis

The Product Owner chose two availability domains in one OCI region for
first-release crash failover. This exercises the FSDR workflow, recovery
to another AD and guest verification. Recovery from a region-wide outage
is outside first-release scope. Cross-region recovery is the
[UC-14 follow-on](#cross-region-failover).

OCI FSDR supports intra-region protection groups, and Block Volume supports
cross-AD replication in commercial regions with multiple ADs. The Product
Owner confirmed cross-AD first given that OCI charges no network transfer
fees for Block Volume replication between ADs in one region, and accepted
the destination replica storage charge. Include that storage in the
first-release estimate. For cross-region work, include applicable egress
charges for initial replication, ongoing changes and any other
inter-region traffic. [OCI FSDR protection groups](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/overview-protection-groups.html)
and [OCI Block Volume replication and billing](https://docs.oracle.com/en-us/iaas/Content/Block/Concepts/volumereplication.htm).

The [Sprint I.1 design](sprint_I.1_design.md) applies these decisions and is
subject to a separate managed review.

### PBI-008 — Constraints, assumptions and major risks

**Access and capacity.** Assume an approved sandbox and a subscribed,
multi-AD commercial region can be identified. Before a live run, confirm
permissions, cross-AD replication support, quotas, shape capacity and guest
access in both ADs.
A missing prerequisite should produce a specific issue for the engineer or
administrator to resolve.

**Recovery validity and usability.** A successful plan can still leave an
unreachable VM or an unsuitable recovery point. Check plan-step evidence and
independently verify guest access and recovered test data. Record elapsed
recovery time and observed data age in Elaboration as evidence for any
later targets. Keep the simulated failure within the approved lab boundary.

**Cleanup and repeatability.** Inventory provisioned and recovery-created
resources in both ADs before and after the exercise. Validate how
ownership and state are reconciled after a failure or retry. Confirm reset
or teardown with a subsequent readiness or resource inventory check.

**Cost, delivery and governance.** Verify tenancy rules for placement,
credentials, synthetic data and retained logs. Estimate engineer preparation
and run effort, compute, replica storage, logs and how long resources remain
provisioned. The region, AD pair, limits and run
measurements are pending. Review each significant risk for an explicit
assumption, a mitigation or a planned validation step. [PBI-008 acceptance criterion](../../BACKLOG.md#pbi-008-identify-constraints-assumptions-and-major-risks).

### PBI-009 — Candidate architecture and test profile

Oracle's QuickDR tutorial illustrates the moving-instance pattern across
regions. The lab uses the intra-region variant, with the VM recreated in the
standby AD. Assess the published Terraform
module against the configuration and resource lifecycle that this lab
requires. The [candidate architecture](../../docs/architecture.md) records
the proposed native responsibilities and the setup, recovery and cleanup
assumptions for Elaboration to validate.
[Oracle QuickDR tutorial](https://docs.oracle.com/en/learn/full-stack-dr-quickvm-dr/)
and [Oracle-published FSDR Terraform module](https://github.com/oracle-terraform-modules/terraform-oci-fsdr).

The [test profile](../../docs/test-profile.md) records the toolchain,
exact commands, prerequisites and expected results. The Product Owner
approved the candidate architecture and approved the updated test
profile on 2026-12-04.
E.1 will materialize the prototype fixtures and exercise the commands.
[PBI-009 acceptance criterion](../../BACKLOG.md#pbi-009-materialize-the-candidate-architecture).

The Product Owner directed that E.1 automate the complete live scenario.
The optional final exercise lets the engineer trigger and observe native
FSDR failover while automation handles the rest. E.1 records any proven
technology limit and the manual action it requires. A fuller guided lab
is deferred as the unscheduled
[PBI-029](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab).

### PBI-010 — Inception baseline review

Review the vision, SRS, architecture, backlog and completed test profile
together for consistent scope, traceability and viability. At Lifecycle
Objectives, record the Product Owner's decision on readiness for Elaboration,
including the disposition of significant risks, the credibility of resource
and effort estimates, and any material plan changes. E.1 focuses on the
single-VM failover journey and its highest risks. Its setup and design
must refine PBI-011 into independently
reviewable prototype work from the accepted candidate architecture, with
Product Owner approval before construction. The
[baseline review](sprint_I.1_design.md#pbi-010-lifecycle-objectives-and-elaboration-handoff)
records the findings and the Product Owner's Lifecycle Objectives
approval on 2026-12-04. [PBI-010 acceptance criterion](../../BACKLOG.md#pbi-010-review-the-inception-baseline-for-consistency-and-viability)
and [E.1 plan](../../PLAN.md#sprint-e1---validate-private-cross-ad-crash-failover).

#### Iteration plan

The Product Owner directed that all twelve lab use-case backlog items
be scheduled for architecture validation in Elaboration. The
[Elaboration validation plan](../../PLAN.md#elaboration-validation-plan)
records the sprint objectives and assignments. It refines the
[Sprint 0 roadmap](../sprint_0/sprint_0_design.md#later-iterations)
against the accepted SRS, product priorities and OCI risks.

E.1 validates the private cross-AD crash-failover foundation before
E.2 tests failback. E.3 validates planned operations. E.4 proves the
storage dependencies independently before E.5 tests database recovery
and the combined stack. E.6 proves private client continuity and E.7
adds cross-region costs and failure boundaries. Each sprint retains
evidence for the acceptance criterion of every assigned PBI.

I.1 awaits the Product Owner's [handover review](sprint_I.1_handover.md)
before closure.
PBI-015 and PBI-016 are assigned to E.7 so the Lifecycle Architecture assessment and Construction
proposal use the accumulated validation evidence. Construction
assignments follow that separate Product Owner decision.

### Open analysis questions

**Before the live experiment.** Estimate the likely footprint and confirm
existing tenancy constraints. Collect evidence from the first run for
the later decision on project-specific limits.

**For architecture and Elaboration.** Which tenancy, region and AD pair can
support the run? Which roles, capacities and access paths are needed?
Will standby FSDR recover successfully after the forced power-off? Which OCI
resources can the published module manage, and how are recovery-created
resources tracked after reset or teardown? What elapsed time, data age and
resource footprint does the experiment establish?

### Feasibility and readiness

Initial analysis is complete. The documentation work is feasible using the
accepted vision, Sprint 0 roadmap and Oracle reference material. Moderate
complexity comes from coordinating the eight acceptance criteria and tracing
recovery and cleanup through both ADs. Live feasibility depends on the
sandbox and remains to be demonstrated. The approved scope supplies the
inputs for the design. The Product Owner has approved the candidate
architecture, updated test profile and Lifecycle Objectives baseline.
The [Product Owner handover](sprint_I.1_increment_demo.md) presents the
approved baseline and the remaining E.1 validation.
