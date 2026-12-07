# oci_lab

## Product vision

`oci_lab` gives engineers a repeatable sandbox on Oracle Cloud Infrastructure
(OCI) for rehearsing realistic failures with OCI Full Stack Disaster Recovery
(FSDR). Engineers can see which steps FSDR runs, verify that a Linux VM recovers
in the standby environment, and repeat the exercise to compare outcomes.

The lab is for engineers who know OCI and Linux and are new to FSDR. Once
a tenancy administrator grants sandbox access, an engineer can complete the
lab independently using the supplied configuration and walkthrough. The
walkthrough explains how to prepare recovery, interpret FSDR plan results,
verify the recovered VM, and clean up before another run.

### System boundary

The lab includes the configuration, instructions, and disposable OCI
resources for one Linux VM in an isolated sandbox spanning two availability
domains (ADs) in one OCI region. The engineer uses the lab to provision
the workload and its recovery configuration, run
the supported exercises, inspect results, verify guest recovery, and account
for lab resources during cleanup. The scope includes resources created
during recovery. The OCI tenancy, identity administration, and shared
services are external dependencies. Production workloads remain outside
the sandbox. Lab workloads and test endpoints use private IP addresses.
Private subnet and guest endpoint checks enforce the lab configuration.
Security Zone enforcement is excluded from E.3 acceptance by the
[Product Owner decision](progress/E.3/sprint_E.3_openquestions.md#product-owner-decision--2026-12-05).

### Tenancy administrator prerequisites

- Provide the sandbox compartment and an approved, subscribed OCI region
  with two usable availability domains.
- Enable Cloud Guard in the tenancy and authorize Security Zone
  configuration for the sandbox compartment.
- Grant the engineer compartment-scoped access to provision and remove lab
  resources, configure and run FSDR plans, and read execution results. Set
  up the IAM policies that allow FSDR to act on the lab resources.
- Confirm regional service limits and quotas and capacity in both ADs.
  Specify the approved guest access path and communicate spending or
  evidence-retention limits.

With these prerequisites in place, the engineer owns the exercise from
provisioning through cleanup. The
[Sprint I.1 boundary analysis](progress/I.1/sprint_I.1_setup.md#pbi-003--system-boundary-and-stakeholders)
records what the project still needs to validate.

## First-release outcome

Once access is granted, an engineer can launch an automated exercise that
provisions an isolated lab with a single Linux VM, forces off the primary VM
to simulate a crash, and runs an FSDR Failover plan. The exercise verifies
standby boot, guest verification through OCI Compute Run Command, marker recovery and teardown, then repeats
from a clean rebuild. In an optional final exercise, the engineer can
trigger and observe failover in OCI while automation handles the other steps.

E.1 validates the disposable landing zone and one private smoke VM. The
[E.1 live walkthrough](progress/E.1/sprint_E.1_increment_demo.md) shows
provisioning, the VM response, and teardown. The
[E.1 operator guide](progress/E.1/user_manual.md) covers fixture setup,
preflight and the smoke run. E.2 validates native volume group recovery,
E.3 validates FSDR crash failover, and E.4 covers failback and planned
transitions. [Elaboration plan](PLAN.md#elaboration-validation-plan).

E.2 is closed after all quality gates and live handover passed. Its [operating guide](progress/E.2/user_manual.md)
and [test results](progress/E.2/sprint_E.2_tests.md) describe the guarded native
recovery runner, passing local checks and validated read-only deployment plan.
The [E.2 closure](progress/E.2/sprint_E.2_documentation.md) records its verified
native replication/recovery, full regression and teardown outcomes.

## Scenarios to learn and validate

1. **Recovery drill.** Start a temporary copy of the Linux VM in the standby
   AD while the primary VM stays available. Verify the copy responds to a
   guest check, then
   stop the drill and confirm the temporary resources are cleaned up.
2. **Planned switchover.** Move the VM to the standby AD while both ADs
   are available. Verify the guest responds and the DR protection groups swap
   primary and standby roles.
3. **Crash failover.** Simulate a primary VM crash, run the FSDR Failover
   plan, and verify recovery in the standby AD. This is the first-release
   scenario.
4. **Failback after crash failover.** Reconcile resources left at the old
   primary, prepare it to receive the workload, and run a planned
   switchover back. Verify the guest and the original protection-group roles.
5. **Return switchover.** After a planned switchover, verify that the
   reverse direction is ready and run a second planned switchover to the
   original AD. Verify the guest and the original protection-group roles.

Recovery drill, planned switchover, failback and return switchover follow
the first release.
The recovery drill uses fresh private bucket reports of each guest's local
marker. Planned moves and return exercises use OCI Compute Run Command. The
[guest verification exception](progress/I.1/sprint_I.1_setup.md#run-command-exception-path)
describes SSH through OCI Bastion if a live check establishes the need.

### Extended failover exercises

After the single-VM foundation, rehearse recovery with an attached data
block volume, OCI File Storage (FSS), and Oracle Base Database Service
(DBCS), one dependency at a time. Then rehearse recovery with all three
dependencies in one exercise. Verify the recovered data and access for
each dependency from the recovered VM. The
[Sprint I.1 use-case analysis](progress/I.1/sprint_I.1_setup.md#failover-with-additional-dependencies)
defines the individual success criteria and feasibility questions.

### Private DNS and load balancer exercises

Keep the application FQDN stable across failover, switchover and return.
Update its A record in the OCI private DNS zone visible to the lab VCN so
clients reach the active private endpoint. Use a separate name for drill
traffic. Verify FSDR's load balancer backend updates from a private test
client outside the recovered workload. The
[Sprint I.1 private connectivity use cases](progress/I.1/sprint_I.1_setup.md#private-dns-and-load-balancer-recovery)
define the checks.

## Architecture direction

Use Oracle's moving-instance pattern within one region. The VM runs in the
primary AD and FSDR recreates it in the standby AD from replicated storage.
Assess which resources Oracle-published Terraform can provision for that
configuration. [Oracle FSDR protection groups](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/overview-protection-groups.html)
and [Oracle FSDR Terraform module](https://github.com/oracle-terraform-modules/terraform-oci-fsdr).

Cross-region recovery is a
[follow-on use case](progress/I.1/sprint_I.1_setup.md#cross-region-failover).
Its cost estimate must account for applicable inter-region data-transfer
charges, including replication traffic. [OCI Block Volume replication costs](https://docs.oracle.com/en-us/iaas/Content/Block/Concepts/volumereplication.htm).

## Sandbox walkthrough

[Review the Sprint I.1 Inception baseline and Elaboration handoff.](progress/I.1/sprint_I.1_increment_demo.md)

[Read the original Sprint 0 vision and roadmap walkthrough.](progress/sprint_0/sprint_0_increment_demo.md)

[Read the Sprint I.1 initial analysis of the lab's scope, use cases, and risks.](progress/I.1/sprint_I.1_setup.md#analysis)

[Read the Software Requirements Specification for the lab's behavior and release acceptance criteria.](docs/srs.md)

[Review the E.1 candidate architecture and editable diagram.](docs/architecture.md)

[See the Product Backlog for the approved delivery order.](BACKLOG.md#product-delivery-priorities)

## Recent updates

### Sprint E.7.2 — original marker proof retained

[BUG-025](BUGS.md#bug-025) is verified fixed with five focused unit tests and a direct synthetic-input CLI demonstration. Later identical reports and resumes retain the original checkpoint; fresh recovered-guest identity/data checks remain separate. Use the [current walkthrough](progress/E.7.2/sprint_E.7.2_increment_demo.md), [matching slides](progress/E.7.2/sprint_E.7.2_increment_demo.pptx) and [operating reference](progress/E.7.2/user_manual.md). The [results](progress/E.7.2/sprint_E.7.2_tests.md), [assessment](progress/E.7.2/sprint_E.7.2_validation_assessment.md) and [handover](progress/E.7.2/sprint_E.7.2_handover.md) state evidence and limits. This is the current successor to E.7/E.7.1 source-checkpoint instructions. No fresh cloud run or measured time saving is claimed.

### Sprint E.7.1 — minimal private drill verified

The [six-stage native walkthrough](progress/E.7.1/sprint_E.7.1_increment_demo.md)
reuses the qualified private setup and local marker publisher. One fresh unattended
Start Drill/Stop Drill experiment passed exact 37-byte reports from both guests,
restored protection and exact empty teardown. The
[results](progress/E.7.1/sprint_E.7.1_tests.md) record actual acceptance and
timing; the [handover](progress/E.7.1/sprint_E.7.1_handover.md) links the
presentation and architectural conclusions. The sprint is closed. YOLO/FAST, Test none and
Regression none remain unchanged.

### Sprint E.6 — unattended planned round trip verified

The fresh private lab completed both native planned Switchovers, returned exact
37-byte source and distinct 52-byte data, restored original roles and protection,
and finished with verified empty teardown. A1/A2/A3 passed. Initial source-agent
recovery and a read-only timeout remain visible; this single repaired marker run
does not establish production reliability or independent human usability.

Start with the [native walkthrough](progress/E.6/sprint_E.6_increment_demo.md),
[matching presentation](progress/E.6/sprint_E.6_increment_demo.pptx) and
[manual](progress/E.6/user_manual.md). The [completion record](progress/E.6/sprint_E.6_documentation.md),
[tests](progress/E.6/sprint_E.6_tests.md), [assessment](progress/E.6/sprint_E.6_validation_assessment.md)
and [handover](progress/E.6/sprint_E.6_handover.md) explain evidence and conclusions.

### Sprint E.5 — unattended crash recovery and return verified

The fresh private lab recovered exact guest bytes after source STOP, returned a distinct post-crash value to the original AD, restored protection and finished with exact teardown. The autonomous coordinator repaired two local stops and one source-agent fault in the same lab. This single marker experiment establishes the observed native path, with the recorded limits.

Start with the [native walkthrough](progress/E.5/sprint_E.5_increment_demo.md), [matching presentation](progress/E.5/sprint_E.5_increment_demo.pptx) and [manual](progress/E.5/user_manual.md). The walkthrough includes preparation and all native commands for a manual run and the Product Owner demo; no separate operator wrapper is required. The [completion record](progress/E.5/sprint_E.5_documentation.md), [tests](progress/E.5/sprint_E.5_tests.md), [assessment](progress/E.5/sprint_E.5_validation_assessment.md) and [handover](progress/E.5/sprint_E.5_handover.md) explain evidence and conclusions.

### E.6 and E.7 native walkthroughs

The [E.6 planned Switchover and return walkthrough](progress/E.6/sprint_E.6_increment_demo.md)
is live-qualified with exact cleanup and its recorded recovery limits. The
[E.7 native drill walkthrough](progress/E.7/sprint_E.7_increment_demo.md) and
[matching presentation](progress/E.7/sprint_E.7_increment_demo.pptx) show fresh
exact local bucket proofs from both private guests, native Stop Drill, restored
protection and exact empty teardown. The [E.7 results](progress/E.7/sprint_E.7_tests.md),
[assessment](progress/E.7/sprint_E.7_validation_assessment.md), [manual](progress/E.7/user_manual.md)
and [completion record](progress/E.7/sprint_E.7_documentation.md) explain timings,
retained repairs and verification limits.

### Sprint E.4.1 — corrected walkthrough reproduced

Closed in YOLO mode on 2026-12-06. PBI-032 passed its Product Owner-authorized
simulated-operator criterion: crash return, isolated drill/Stop Drill, both
planned moves, exact guest data, restored protection and exact teardown.
A1/A2/A3 passed. The native Search limit required one documented repair;
original failure evidence is retained and no workload transition was repeated.
Independent human usability remains untested.

Start with the [native walkthrough](progress/E.4.1/sprint_E.4.1_increment_demo.md),
[matching presentation](progress/E.4.1/sprint_E.4.1_increment_demo.pptx) and
[manual](progress/E.4.1/user_manual.md). The
[completion record](progress/E.4.1/sprint_E.4.1_documentation.md),
[test evidence](progress/E.4.1/sprint_E.4.1_tests.md),
[assessment](progress/E.4.1/sprint_E.4.1_validation_assessment.md) and
[handover](progress/E.4.1/sprint_E.4.1_handover.md) explain outcomes and limits.

### Sprint E.4 — native return, drill and planned round trip validated

Closed on 2026-12-06 in YOLO mode; PBI-018–021 are Done. The actual private
native journey passed crash return, isolated drill/Stop Drill and planned moves
in both directions, including exact guest data, roles, protection readiness and
complete teardown. A1/A2/A3 passed; original failed attempts and repairs remain
visible. Start with the [native walkthrough](progress/E.4/sprint_E.4_increment_demo.md),
matching [PowerPoint](progress/E.4/sprint_E.4_increment_demo.pptx) and
[manual](progress/E.4/user_manual.md). [Setup](progress/E.4/sprint_E.4_setup.md),
[design](progress/E.4/sprint_E.4_design.md),
[implementation](progress/E.4/sprint_E.4_implementation.md),
[tests](progress/E.4/sprint_E.4_tests.md),
[assessment](progress/E.4/sprint_E.4_validation_assessment.md),
[handover](progress/E.4/sprint_E.4_handover.md),
[documentation summary](progress/E.4/sprint_E.4_documentation.md) and
[audit](progress/E.4/sprint_E.4_documentation_audit.md) retain scope, decisions,
evidence and limits. Later experiments and Lifecycle Architecture remain planned.

### Sprint E.3 — Native FSDR crash path validated

Closed on 2026-12-06 in YOLO mode; all assigned items are Done.

The opt-in prototype passed smoke/unit gates and
[two unattended native recoveries](progress/E.3/tests/unattended_qualification_20261206.json)
with original exits 0/0, exact private guest markers and empty state/baselines
after each clean rebuild. The developer also completed the corrected
[direct Terraform/OCI walkthrough](progress/E.3/sprint_E.3_increment_demo.md)
and exact teardown. Use its [editable presentation](progress/E.3/sprint_E.3_increment_demo.pptx),
[operating guide](progress/E.3/user_manual.md),
[handover/limits](progress/E.3/sprint_E.3_handover.md) and
[documentation summary](progress/E.3/sprint_E.3_documentation.md) to review the increment.
Security Zone enforcement remains excluded by the explicit
[scope decision](progress/E.3/sprint_E.3_openquestions.md#product-owner-decision--2026-12-05);
shared policy was preserved. This qualifies the one-VM architectural path;
independent engineer followability and initial-release/Lifecycle Architecture
acceptance remain separate. E.3 closure is recorded through PLAN and the board;
no later sprint is activated by these results.

### Sprint E.2 — Native cross-AD volume group recovery

PBI-031 and Sprint E.2 are Done in recorded YOLO mode. Native activation,
private standby boot, exact recovered marker, source RUNNING samples and exact
cleanup passed, followed by the full smoke/unit/integration regression suite.
The [closure summary](progress/E.2/sprint_E.2_documentation.md) links acceptance,
[test evidence](progress/E.2/sprint_E.2_tests.md),
[operating guide](progress/E.2/user_manual.md) and completed
[live walkthrough](progress/E.2/sprint_E.2_increment_demo.md).
The [handover](progress/E.2/sprint_E.2_handover.md) records actual observations,
known limits and final native presentation checks. FSDR crash failover remains
planned E.3 scope; no new sprint is activated by this closure.

### Sprint E.1 — Disposable private landing zone

E.1 closed on 2026-12-04 after the Product Owner accepted the live
Frankfurt run. The private VM returned the expected Run Command marker,
and teardown restored the empty baseline.
[E.1 closure summary](progress/E.1/sprint_E.1_documentation.md).

### Sprint I.1 — Inception baseline

Inception closed on 2026-12-04 with an approved requirements baseline,
candidate architecture and acceptance profile for the private single-VM lab.
The [closure summary](progress/I.1/sprint_I.1_documentation.md) links the
review evidence and the Elaboration starting point.

## Project defect register

[BUGS.md](BUGS.md) is the single maintained list of project defects. It owns
global BUG IDs, current status, discovery/assigned sprints, investigations and
verification links. Sprint documents retain evidence and link to that register;
legacy bug files provide compatibility links only.
