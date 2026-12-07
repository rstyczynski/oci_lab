# Software Requirements Specification

Status: Accepted by the Product Owner on 2026-12-04

The [product vision](../README.md#product-vision) establishes the intended
audience and outcomes. This SRS specifies the lab's observable behavior
and release acceptance criteria for [PBI-005](../BACKLOG.md#pbi-005-materialize-the-software-requirements-specification).
The [Sprint I.1 analysis](../progress/I.1/sprint_I.1_setup.md#analysis)
records the decisions and their rationale. The
[Sprint I.1 design](../progress/I.1/sprint_I.1_design.md) owns the proposed
technical review and links to the [candidate architecture](architecture.md).

## Purpose and system boundary

The lab gives engineers who know Oracle Cloud Infrastructure (OCI) and
Linux a way to learn OCI Full Stack Disaster Recovery (FSDR) independently.
After a tenancy administrator grants sandbox access, the engineer can
prepare a recovery exercise, see what FSDR did, verify the result from
the guest or client, and leave the lab ready for reuse or remove its
resources.

The lab includes the supplied configuration, walkthrough, disposable
exercise resources and resources created during recovery. The foundation
protects one Linux VM across two availability domains (ADs) in one OCI
region. Follow-on exercises extend that foundation with additional
dependencies or a second OCI region. The tenancy, identity administration
and shared OCI services are external dependencies. Production workloads
and data are outside the sandbox.

## Stakeholders

The lab engineer needs an understandable, repeatable exercise. The tenancy
administrator needs the resources to stay within the authorized sandbox
and applicable policies and limits. The Product Owner sets release
priorities and accepts the baseline.

## Actors

**A-01 — Lab engineer.** Provisions the lab, runs the selected scenario,
inspects recovery evidence, verifies the result and performs cleanup.
This is the primary actor for UC-01 through UC-14.

**A-02 — OCI tenancy administrator.** Provides the approved compartment,
region, permissions and private access path. Enables Cloud Guard and
authorizes Security Zone configuration for the sandbox. Confirms quotas
and capacity and resolves tenancy-level prerequisites. Supports UC-01
and any follow-on requiring additional permissions or capacity.

**A-03 — OCI managed services.** Provide infrastructure, replication,
plan execution and observable results. Support UC-01 through UC-14.
The involved services vary by exercise.

## Use cases

### UC-01. Prepare the lab

After A-02 grants access, A-01 verifies the authorized sandbox and private
network configuration. Security Zone enforcement is excluded from the E.3
crash-recovery exercise by the Product Owner decision below.
The engineer provisions the private lab, identifies the primary VM and
standby AD, checks replication readiness, and runs prechecks for the
selected FSDR plan. Success leaves a known starting state and a plan
ready to run. If access, private placement, replication or a precheck fails,
the engineer identifies what needs correction before starting the exercise.
FR-01 and FR-02 apply.

### UC-02. Recover from a primary VM crash

With the lab ready, A-01 records the synthetic marker expected at the
recovery point, forces off the identified primary lab VM, and confirms
that the guest is unavailable. The engineer runs the FSDR Failover plan
and inspects its step results. Success requires a VM boot in the standby
AD, successful OCI Compute Run Command execution on that private guest,
and the expected marker read from the recovered guest. If a plan step fails, the
guest command fails, or the marker differs or is missing, the engineer
records the failed check and retains the available evidence. A successful
run leaves the recovered workload available in the standby AD.
FR-02 and FR-03 apply.

### UC-03. Run and stop a recovery drill

With the lab ready, A-01 runs Start Drill. The temporary standby guest
and primary each publish a fresh report of the expected local marker to a
private bucket during the drill. The engineer runs Stop Drill and verifies
removal of the temporary resources and readiness for another exercise.
Any drill entry point stays separate
from the active workload endpoint. A loss of primary reachability or
residual drill resource fails the corresponding check. FR-02, FR-04
and FR-06 apply.

The [E.7 experiment](../progress/E.7/sprint_E.7_validation_assessment.md) provides one observed private bucket-proof drill, normal readiness and exact teardown result. It does not establish continuous application availability or independent human usability.

### UC-04. Perform a planned switchover

With both ADs available and the plan ready, A-01 runs Switchover.
Success is a guest response in the destination AD and exchange of the
protection-group roles. This exercise ends after the planned move. If
guest verification or the role change fails, the engineer records the
actual outcome and inspects the state before attempting a return.
FR-02, FR-05 and FR-06 apply.

### UC-05. Tear down and repeat

After a successful or interrupted exercise, A-01 inventories lab
resources, follows the teardown procedure and verifies removal of
exercise-owned resources in both ADs and in shared regional services.
If a resource remains, the engineer records its identity, state and next
action. For first-release acceptance, A-01 rebuilds from the documented
starting state, completes a second crash failover with a fresh marker,
and verifies teardown again. FR-07 applies.

### UC-06. Fail back after crash failover

After UC-02, A-01 confirms that the original AD can receive the workload,
reconciles resources left at the old primary, and verifies reverse
replication and return prechecks. The engineer runs a Switchover plan
toward the original AD. Success requires a guest response in that AD,
the original protection-group roles, and restored protection readiness.
If return preparation or prechecks fail, keep the current primary
serving and report the blocker. FR-02, FR-06 and FR-08 apply.

### UC-07. Return after planned switchover

After UC-04, A-01 verifies reverse replication readiness and the return
prechecks, then runs a second Switchover plan toward the original AD.
Success requires a guest response in the original AD, restoration of the
original protection-group roles, and restored protection readiness.
Reuse the return checks from UC-06 as applicable. If preparation or
prechecks fail, keep the current primary serving and report the blocker.
FR-02, FR-06 and FR-09 apply.

### UC-08. Fail over with an attached data block volume

With a synthetic file on a protected data volume, A-01 rehearses failover.
Success requires the recovered VM to have the recovered data volume
attached and mounted and to read the expected file from it. An attachment,
mount or content failure identifies the incomplete part of recovery.
FR-02, FR-07 and FR-10 apply.

### UC-09. Fail over with OCI File Storage

With a synthetic file in protected OCI File Storage (FSS), A-01 rehearses
failover. Success requires the recovered VM to mount the destination
export and read the expected file from that export. A missing mount,
wrong export or content mismatch is a failed check. FR-02, FR-07 and
FR-11 apply.

### UC-10. Fail over with Oracle Base Database Service

With the database pair ready and a synthetic row committed at the source,
A-01 rehearses failover. Success requires the standby database to become
primary and a client on the recovered VM to connect to it and query the
expected row. A role, connection or data mismatch identifies incomplete
recovery. FR-02, FR-07 and FR-12 apply.

### UC-11. Fail over with block volume, File Storage and database together

After the individual dependency checks are established, A-01 starts with
all three dependencies protected and runs a single FSDR Failover plan.
Success requires all three checks from UC-08 to UC-10 to pass from the
recovered VM in that execution. If only some checks pass, the engineer
records partial recovery and identifies the failing dependency. Cleanup
accounts for all three dependencies. FR-02, FR-07 and FR-13 apply.

### UC-12. Preserve the private application FQDN

With a private application endpoint and an authorized private client,
A-01 verifies the same application fully qualified domain name (FQDN)
before and after failover, switchover, failback or return switchover.
When the endpoint changes, its private DNS A record must point to the
active private address. After the configured cache window, the client
resolves the active address, reaches the service, and no longer receives
the previous address. A stale record or unreachable endpoint is a failed
check. A drill uses a separate name and preserves the active name.
FR-14 applies.

### UC-13. Reach the active workload through a private load balancer

With private load balancing configured, A-01 runs the transition and
inspects FSDR's backend update. A private client outside the workload
must reach the private listener and verify that the active application
backend serves the request. When the scenario includes the database,
also confirm that the application reaches the active database. A stale
or unhealthy backend fails verification even if FSDR reports success.
A drill uses a separate test path, which is removed when the drill ends.
FR-02 and FR-15 apply.

### UC-14. Recover the Linux VM in a second OCI region

With a prepared two-region lab and a transfer-cost estimate, A-01
rehearses the crash failover in UC-02 with a regional recovery target.
Success requires boot and authorized login in the standby region,
verification of the expected marker, and teardown accounting in both
regions. Record the failed recovery or cleanup check on an unsuccessful run.
FR-02, FR-07 and FR-16 apply.

### Run Command exception

UC-04, UC-06 and UC-07 use OCI Compute Run Command for guest
verification. If a live check shows that Run Command or Oracle Cloud
Agent blocks verification, record that failure. It can justify a
follow-on backlog item for authorized SSH through OCI Bastion to the
private VM address. Any such fallback must be able to complete the same
guest check while Oracle Cloud Agent is unavailable.

## Functional requirements

**FR-01 — Guided sandbox setup (UC-01).** Provide the configuration and
instructions to prepare the authorized sandbox, provision the private lab,
and determine whether the selected recovery plan is ready.

**FR-02 — Inspect plan execution (UC-01 to UC-04, UC-06 to UC-11,
UC-13 and UC-14).** Make readiness and plan-step results available to
the engineer and identify unsuccessful or incomplete steps.

**FR-03 — Crash recovery (UC-02).** Support simulated loss of the
identified primary lab VM and verify a booted private standby guest and
the expected marker through OCI Compute Run Command.

**FR-04 — Drill lifecycle (UC-03).** Provide a temporary standby guest
while the primary stays available, then remove the drill resources and
report readiness for another exercise.

**FR-05 — Planned move (UC-04).** Move the workload to the other AD on
request, verify guest responsiveness and show the exchanged protection
group roles.

**FR-06 — Follow-on guest checks (UC-03, UC-04, UC-06 and UC-07).**
Verify the expected guest response. For UC-03, require fresh private bucket
reports containing the expected local marker from both guests during the
drill. Use OCI Compute Run Command for the planned moves and return exercises
and expose the applicable exception path when verification fails.
[E.7 validation plan](../progress/E.7/sprint_E.7_increment_demo.md#bucket-marker-verification-plan).

**FR-07 — Teardown and rebuild (UC-05, UC-08 to UC-11 and UC-14).**
Provide a documented teardown and rebuild path, with inventory checks
that identify remaining lab resources after a completed or interrupted run.

**FR-08 — Failback after crash failover (UC-06).** Return the workload
after the old primary has been reconciled and reverse protection is
ready, then verify the guest and original roles.

**FR-09 — Return after planned switchover (UC-07).** Support a second
planned move after reverse readiness checks and verify the guest and
original roles.

**FR-10 — Data block volume recovery (UC-08).** Make the recovered
attached volume available to the guest with the expected test file.

**FR-11 — File Storage recovery (UC-09).** Make the destination export
available to the guest with the expected test file.

**FR-12 — Database recovery (UC-10).** Make the promoted database
available to the recovered guest for a query of the expected test row.

**FR-13 — Combined recovery (UC-11).** Recover the three dependencies
in one run and report the outcome of each check.

**FR-14 — Private DNS update (UC-12).** Preserve the application FQDN
across transitions using the active private A record and isolate drill
name resolution.

**FR-15 — Private load balancing (UC-13).** Use FSDR to update backend
routing and allow a private client to verify the active application
backend. When the database is in scope, verify the application's access
to the active database.

**FR-16 — Regional recovery (UC-14).** Support the crash-recovery outcome
with a second OCI region as the destination and account for resources
and applicable data-transfer costs.

## Non-functional requirements

**NFR-01 — Isolation and access (UC-01, UC-05, UC-12 and UC-13).**
Lab workloads and test endpoints use private addresses inside the
authorized sandbox. Inspect both original and recovered resources for
public endpoints. For E.3, the Product Owner removed Security Zone rejection
from acceptance on 2026-12-05; preserve inherited tenancy policy and verify
private subnet/VNIC settings directly. See the
[scope decision](../progress/E.3/sprint_E.3_openquestions.md#product-owner-decision--2026-12-05).
Use synthetic data and keep credentials out of retained evidence.

**NFR-02 — Independent operation (UC-01, UC-02 and UC-05).** A
representative engineer who knows OCI and Linux and is new to FSDR can
launch the automated exercise and interpret the results after sandbox
access is granted. Observe a run from setup through verified teardown
and record any intervention needed.

**NFR-03 — Diagnosability (UC-01, UC-02, UC-05 and UC-11 to UC-13).**
Evidence distinguishes a failed prerequisite, plan step, guest check
or cleanup step and identifies the affected resource or dependency.
Review failed and partially successful runs for actionable evidence.

**NFR-04 — Repeatability and resource accountability (UC-05).** Compare
the starting and ending inventories across both ADs and shared regional
services. Account for residual lab resources after interruption and
confirm a second successful crash failover after a clean rebuild.

**NFR-05 — Recovery measurement (UC-02).** Record the elapsed time from
simulated unavailability to verified guest and marker, and the observed
age of recovered data when supported by the evidence. Record the basis
and limitations of each measurement. Revisit recovery targets after
Elaboration evidence is available.

**NFR-06 — Cost visibility (UC-01, UC-05, UC-10, UC-11 and UC-14).**
Estimate resource and data-transfer costs before a live run. Include
replica storage, both database systems for database variants, and
applicable cross-region egress. Record the estimate and observed
resource footprint.

**NFR-07 — Prioritize native OCI capabilities (all use cases).** Prefer
OCI services and their native capabilities over custom solutions whenever
they meet the goal. Review which OCI capability owns each operation. If
custom logic is required, record the native options considered, the
specific gap, and why the custom logic is necessary. Apply the
[local native-technology rule](../RUP_patch.md#p14-use-core-technologies-in-their-native-areas).

**NFR-08 — Support technical decisions with sources (all use cases).**
Record a reference to relevant product documentation or a technology blog
for every technical decision. Identify the specific capability, constraint,
or behavior the source supports. During review, verify that each reference
resolves and applies to the selected service, tool, or version.

## Release scope and acceptance

The [Product Backlog delivery priorities](../BACKLOG.md#product-delivery-priorities)
own the order of the product outcomes derived from these use cases.

The first release is UC-01, UC-02 and UC-05 in one region across two
ADs. Acceptance requires a representative engineer to launch the
automated exercise once access is granted. Two unattended runs must
demonstrate private provisioning, plan
readiness, forced primary VM loss, standby boot, guest command execution
and marker recovery, with verified teardown after each run. Document any
demonstrated technology limit and obtain Product Owner agreement on
any manual exception to acceptance. In an optional final exercise, the
engineer may trigger and observe the native FSDR Failover plan while
automation performs the rest of the run.

Recovery drill, planned switchover, both return scenarios, additional
storage and database dependencies, DNS and load balancer transitions,
and cross-region recovery are follow-ons. A real region-wide outage,
production workloads and application-stack recovery are outside the
first release. The Run Command exception remains conditional on live
evidence of a verification blocker.

## Constraints, assumptions and risks

**Sandbox feasibility.** The tenancy must provide a subscribed multi-AD
region, a dedicated compartment, Cloud Guard and scoped permissions,
capacity in each AD, and private access to OCI services for Oracle Cloud Agent. E.1 and E.2 verified the reviewed private sandbox, AD pair, guest access and
storage-recovery scope. E.3 has observed native FSDR service operation, successful prechecks and
exact guest-marker recovery in two complete unattended attempts with automatic
teardown and clean rebuild. This establishes the E.3 prototype path; representative
engineer followability and initial-release acceptance remain separate. The [E.3 assessment](../progress/E.3/sprint_E.3_validation_assessment.md)
separates established evidence from those remaining checks. An unmet prerequisite
blocks exercise readiness.

**Recovery validity.** Plan success can coexist with an unreachable
guest, an unsuitable recovery point or a missing dependency. Verify
guest and data outcomes separately. Capture elapsed time, data age,
operator effort and resource use in the first live run.

**Resource ownership.** Recovery can create resources outside the
starting inventory. Check both ADs and regional services after success
or interruption and document the treatment of residual resources.

**Follow-on feasibility.** Validate File Storage mounting and private
load balancer plan behavior in the chosen AD pair. Confirm the Base
Database configuration, capacity, and cost for both database systems
before that exercise. A direct private database listener remains an
open follow-on design decision.

**Limits.** Project-specific spending, operator-effort, and
evidence-retention limits remain open until the first live run supplies
evidence. Estimate the run and record what it actually required.
Existing tenancy policies, quotas and handling rules apply throughout.

## E.4 acceptance evidence

The [E.4 design](../progress/E.4/sprint_E.4_design.md) maps UC-03, UC-04, UC-06
and UC-07 to unchanged PBI-018–021 acceptance signals. All four passed in a fresh
native private lab, with guest data, roles, reverse readiness, drill cleanup and
exact final teardown recorded in the [test record](../progress/E.4/sprint_E.4_tests.md).
The [native walkthrough](../progress/E.4/sprint_E.4_increment_demo.md) owns operating
steps; [assessment](../progress/E.4/sprint_E.4_validation_assessment.md) explains
scope and limits. Synthetic checker tests establish local trust boundaries only.
One repaired native journey does not establish production recovery objectives,
application consistency or completion of later use cases.

## E.4.1 reproduction evidence

[PBI-032's accepted design](../progress/E.4.1/sprint_E.4.1_design.md) maps the
unchanged transition and cleanup criteria to a fresh native experiment under
the Product Owner's explicit simulated-operator amendment. All four cases
passed with exact guest data, restored protection and exact teardown.
[Tests](../progress/E.4.1/sprint_E.4.1_tests.md) retain actual assistance,
timing and the Search-limit instruction repair. The
[assessment](../progress/E.4.1/sprint_E.4.1_validation_assessment.md) supports
reproduction of the corrected sequence. It does not establish independent
human usability, production recovery objectives or new use-case acceptance.

## E.5 unattended crash evidence

PBI-034 validated the existing UC-01/02/05/06 and FR-01/02/03/06/07/08 marker-workload criteria in one fresh unattended coordinator-led lab. Exact data, original roles/protection and exact teardown passed. Requirements are unchanged.

The [E.5 assessment](../progress/E.5/sprint_E.5_validation_assessment.md) owns conclusions and limits; [tests](../progress/E.5/sprint_E.5_tests.md) owns qualification. The [native walkthrough](../progress/E.5/sprint_E.5_increment_demo.md) and [manual](../progress/E.5/user_manual.md) own operating steps. This one boot-workload run does not establish production recovery objectives or independent human usability.

## E.6 unattended planned-transition evidence

PBI-035 validated the existing UC-01/04/05/07 and FR-01/02/05/06/07/09
marker-workload criteria in one fresh autonomous coordinator-led lab. Both
planned moves, exact guest data/private placement, original roles/protection,
timing and exact teardown passed. Requirements are unchanged.
The [E.6 assessment](../progress/E.6/sprint_E.6_validation_assessment.md) owns
conclusions; [tests](../progress/E.6/sprint_E.6_tests.md) owns actual evidence and
[handover](../progress/E.6/sprint_E.6_handover.md) records the source-agent
recovery and human-usability limits.

## E.7.1 minimal drill evidence

UC-03, FR-04/FR-06 and exact cleanup remain unchanged. The
[E.7.1 experiment](../progress/E.7.1/sprint_E.7.1_tests.md) maps PBI-037's fresh
local marker reports, isolated private guest, Stop Drill, restored protection
and exact teardown to one current execution. Its
[assessment](../progress/E.7.1/sprint_E.7.1_validation_assessment.md) owns the
architectural conclusion and limits. [PLAN](../PLAN.md) owns the narrowed
walkthrough/experiment scope and absence of separate automated suites.
