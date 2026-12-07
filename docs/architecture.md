# OCI lab candidate architecture

Status: Approved candidate architecture for the landing zone and cross-AD recovery

This is the PBI-009 candidate for Elaboration. E.1 validates the disposable
landing zone and a private smoke VM. E.2 proves volume group replication
and native activation. E.3 evaluates FSDR crash failover.
The [SRS](srs.md#release-scope-and-acceptance) owns requirements and
acceptance criteria. The [test profile](test-profile.md) owns the planned
commands and validation evidence. The [Elaboration plan](../PLAN.md#elaboration-validation-plan)
owns sprint assignments. The [accepted E.1 design](../progress/E.1/sprint_E.1_design.md)
details the experiment scope and implementation choices. The [implementation
record](../progress/E.1/sprint_E.1_implementation.md) tracks validation of
this candidate architecture.

[Open the editable Draw.io architecture diagram](diagrams/oci-lab-e1.drawio).

The [E.2 design](../progress/E.2/sprint_E.2_design.md) records storage-only
configuration and native activation. Its runner reuses E.1's isolated Terraform
lifecycle and adds native Block Volume activation and Compute launch/cleanup.
The [E.2 test record](../progress/E.2/sprint_E.2_tests.md) distinguishes passing
offline checks and read-only planning from verified live recovery and the completed native presentation check.

## Cross-AD recovery topology

Use one disposable compartment, one OCI region with two availability
domains (ADs), and one private VCN. Start with one Linux VM in the
primary AD. Place its boot volume in a volume group and replicate the
group to the standby AD. Pair two FSDR protection groups in the same
region. Register the source VM as a moving instance, map its VNIC to
the private standby subnet, and put the Failover plan on the standby
group. FSDR recreates the VM in the standby AD from the replica. Verify
the target AD and subnet independently after recovery.
[Oracle intra-region protection groups](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/overview-protection-groups.html) ·
[Volume group replication](https://docs.oracle.com/en-us/iaas/Content/Block/Concepts/volumereplication.htm) ·
[Moving-instance network mapping](https://docs.oracle.com/en/cloud/iaas/disaster-recovery/cssgm/manage-disaster-recovery-protection-groups/add-a-moving-instance-to-a-disaster-recovery-protection-group.html).

## Native technology responsibilities

**Tenancy and network.** The administrator enables Cloud Guard and grants
scoped operator and FSDR permissions. Verify any existing Security Zone
that covers the lab child. For an uncovered child, create a disposable
zone before the lab resources with a custom recipe that denies public
subnets, public VM exposure, public load balancers and public database
access. Configure the recipe and zone
through the Cloud Guard reporting region. Keep workload and test endpoints
private. E.3 reuses the inherited zone for baseline discovery only; its
[accepted scope revision](../progress/E.3/sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
removes enforcement validation and the denial probe. A disposable service gateway
and HTTPS egress to the regional
Oracle Services Network let the Oracle Cloud Agent reach OCI services.
The operator submits OCI Compute Run Command requests through the OCI
API. The lab subnets allow zero ingress and use a child-scoped agent
policy. The follow-on Run Command exception remains defined in the SRS.
[Security Zone policies](https://docs.oracle.com/en-us/iaas/Content/security-zone/using/security-zone-policies.htm#deny-public-access) ·
[Cloud Guard reporting region](https://docs.oracle.com/en-us/iaas/Content/cloud-guard/using/settings-view-report-region.htm) ·
[OCI Compute Run Command](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm) ·
[SRS Run Command exception](srs.md#run-command-exception).

**Provisioning.** Use Terraform with the Oracle OCI provider and isolate
state for each disposable run. Use the provider's direct resources for
the initial volume group, protection groups and plan. They expose replica
placement, peer association and plan configuration directly. The
Oracle-published FSDR module remains an unassessed optional consolidation.
E.3 retains the directly validated provider resources; module adoption is not
a baseline dependency or a claimed E.3 result. Give each resource one provisioning owner.
[OCI provider volume group](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/core_volume_group.html) ·
[OCI provider protection group](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/disaster_recovery_dr_protection_group.html) ·
[OCI provider DR plan](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/disaster_recovery_dr_plan.html) ·
[Oracle FSDR module](https://registry.terraform.io/modules/oracle-terraform-modules/fsdr/oci).

**Recovery and evidence.** E.2 activates the replica through OCI Block
Volume and checks the exact source marker from a temporary private VM.
The E.3 recovery workflow runs OCI prechecks, uses OCI
Compute to force off the lab VM, and starts the FSDR Failover plan.
The optional final exercise gives the engineer the failover trigger
in the OCI Console while the runner carries out the rest of the run.
FSDR owns recovery order, replica activation and VM creation. OCI Object
Storage holds the plan logs. The runner verifies successful Run Command execution on the private guest
and the recovered synthetic marker. Replica sync metadata is readiness
evidence. The recovered marker establishes whether the expected data
survived. Preserve the plan results and relevant logs before disassociating
the groups because that operation deletes execution records and logs.
[OCI FSDR prechecks](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/prechecks-disaster-recovery.html) ·
[OCI CLI failover execution](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/disaster-recovery/dr-plan-execution/create-failover.html) ·
[OCI Compute power-off](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/restartinginstance-stop-instance.htm) ·
[FSDR execution results](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/monitor-progress-dr-plan-executions.html) ·
[Protection-group disassociation](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/disassociate-disaster-protection-groups.html).

**E.7 drill verification.** The qualified drill uses the existing private Object
Storage bucket for guest proof under a separate prefix. Each guest publishes
fresh evidence from its local boot-volume marker via the OCI service gateway.
FSDR continues to own the drill and its cleanup. E.7 measures how much time
elapses before both proofs are available. The fresh experiment recovered the exact local marker on both private guests without Run Command, restored normal protection and verified empty teardown. This supports one approved image/AD pair, with trusted guest publication and checkpoint availability limits. [E.7 assessment](../progress/E.7/sprint_E.7_validation_assessment.md) and [E.7 results](../progress/E.7/sprint_E.7_tests.md) own observed conclusions. [E.7 validation plan](../progress/E.7/sprint_E.7_increment_demo.md#bucket-marker-verification-plan) · [SRS drill use case](srs.md#uc-03-run-and-stop-a-recovery-drill).

**Teardown and repeat.** Terraform owns declared resources. Inspect
resources created or changed by FSDR before destroy, resolve recovery
resources outside Terraform state with native OCI operations, and compare
the inventory to the starting baseline. Investigate blocked or partial
recovery before retrying. Rebuild and repeat from verified clean state.
[Oracle post-failover resource changes](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/resetting-dr-configuration.html) ·
[Terraform destroy planning](https://developer.hashicorp.com/terraform/cli/commands/plan#planning-modes) ·
[SRS teardown and repeat](srs.md#uc-05-tear-down-and-repeat).

## Assumptions for Elaboration

E.1 checks tenancy and AD access, scoped policies, Security Zone
enforcement, and guest command execution on a private VM. E.2 validates
replica freshness, native activation and marker recovery. E.3 validates
same-region pairing, VNIC mapping and FSDR execution, with separate
guest and marker checks. Each exercise accounts for residual resources
and verifies teardown. The initial cost estimate should count
compute hours, boot and replica storage, FSDR member-hours, and retained
logs. Record actual effort and costs from the first live run. OCI bills
replica storage and applies no network charge to same-region Block Volume
replication between ADs.
[OCI FSDR billing](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/billing-details.html) ·
[OCI replication costs](https://docs.oracle.com/en-us/iaas/Content/Block/Concepts/volumereplication.htm) ·
[E.1 checks](test-profile.md#integration).

Follow-on sprints will refine failback, planned transitions, storage,
database, and private client continuity. Use native File Storage
replication, Data Guard, and FSDR backend updates where supported.
For the private DNS update, evaluate a scoped FSDR user-defined step
because the documented native plan groups do not cover the application
A-record change. Confirm the selected topology and sources before
adopting that step.
[FSDR built-in plan groups](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/built-in-plan-groups.html) ·
[Oracle example of a DNS plan step](https://docs.oracle.com/en/solutions/full-stack-dr-weblogic-platform/prepare-your-scripts.html) ·
[Follow-on sprint objectives](../PLAN.md#elaboration-validation-plan).

E.2's source teardown retains Terraform ownership: a guarded in-place native
UpdateVolumeGroup disables replication before destroy. The [accepted refinement](../progress/E.2/sprint_E.2_design.md#native-terraform-teardown-prerequisite--2026-12-05)
records the pinned-provider setting and immutable membership/scope boundary.
The [current test record](../progress/E.2/sprint_E.2_tests.md#current-gate-outcome)
records verified activation/private boot attachment and automatic teardown,
including exact guest marker recovery on attempt 4 after the prior plugin timeout.
Its interrupted cleanup was reconciled. Attempt 5 passed original whole-command
A3 and exact cleanup; B1/B2 regression passed. Full integration regression
passed; final native presentation QA passed; see the closure summary.
The first failed run required bounded native recovery.

<a id="e3-qualification-in-progress"></a>

## E.3 validated prototype baseline

The [E.3 design](../progress/E.3/sprint_E.3_design.md) refines PBI-011 into
explicit native topology, saved-plan guards and guarded crash execution. The
[test record](../progress/E.3/sprint_E.3_tests.md) separates mock/provider and
synthetic checks from native results. Live same-region pairing, precheck,
Failover, standby AD/private VNIC placement and exact guest-marker recovery
have been observed. Earlier complete-attempt outcomes failed during cleanup;
these recoveries alone did not satisfy the two-run criterion. Fresh unattended
qualification on the corrected cleanup source subsequently passed twice with
original exits 0/0 and exact empty state/baselines. See the
[criterion receipt](../progress/E.3/tests/unattended_qualification_20261206.json).

Terraform owns the original infrastructure. Native FSDR owns recovery order,
replica activation, recovered compute membership and runtime disassociation.
Cleanup archives every native log before state changes, verifies both owned
peers and terminal executions, and handles the exact successful-Failover
manual-restate condition with native same-role PRIMARY update and a fresh ETag.
The native work request must succeed for the owned resource and both groups
must reread ACTIVE before disassociation. Match complete structured identities
and the intact execution/restate phrase; native free-text lifecycle detail can
be truncated at 255 characters. Unknown attention conditions remain blocking.

Recovered compute/storage deletion uses group membership and original replica
lineage. A guarded targeted Terraform update disables original replication
without restoring FSDR-moved DR membership, then an exact destroy removes the
remaining original resources. Zero state and final inventory equality remain
mandatory. The [operating guide](../progress/E.3/user_manual.md) and
[direct native walkthrough](../progress/E.3/sprint_E.3_increment_demo.md) expose
these operations independently of the supporting test harness. The
[validation assessment](../progress/E.3/sprint_E.3_validation_assessment.md)
retains remaining risks; E.3 does not establish Lifecycle Architecture.

The original inherited-recipe [acceptance gap](../progress/E.3/sprint_E.3_openquestions.md)
was resolved by the Product Owner's 2026-12-05 scope decision removing Security
Zone enforcement proof from E.3 acceptance. The E.3 runner skips that guard and
public-subnet probe while retaining direct private subnet/VNIC checks. Shared
policy remains unchanged; no enforcement guarantee is claimed. Historical
[native cancellation evidence](../progress/E.3/tests/live_qualification_receipt_20261205.json)
and the current bug/test records preserve the observed failures and exact
reconciliations. The [technical baseline review](../progress/E.3/sprint_E.3_validation_assessment.md#technical-acceptance-review--2026-12-06)
passes with release risks retained; the corrected direct native handover also
passed. Sprint closure follows the recorded quality/audit procedure.

## E.4 transition validation

The [E.4 accepted experiment](../progress/E.4/sprint_E.4_design.md) validated
crash return, isolated drill/Stop Drill and planned Switchover in both directions
on a fresh private boot-volume lab. FSDR owns plans and transitions; Block Volume
owns reverse replication. Manual post-failover reconciliation, reverse protection
and movable-member subnet mapping are demonstrated native preparation steps.
Wait for exact mutual group settlement and the current AVAILABLE replica with
sync newer than the completed write. Prepare plans from their actual state:
Refresh/Verify when required, directly review ACTIVE plans, then precheck.

[Tests](../progress/E.4/sprint_E.4_tests.md) verify exact guest data, current member
and boot lineage, private placement, roles, readiness and exact final teardown.
Generated planned-move source termination groups were disabled; retained stopped
copies were explicitly reconciled and removed. Normal Terraform convergence can
restore obsolete members after FSDR movement, so cleanup requires native identity
review and a saved scoped destroy plan. The
[operating guide](../progress/E.4/user_manual.md) and
[direct walkthrough](../progress/E.4/sprint_E.4_increment_demo.md) own that sequence.
The [assessment](../progress/E.4/sprint_E.4_validation_assessment.md) records six
repaired failures, measurements and remaining uncertainty. These point-in-time
boot-volume results do not establish application consistency, unattended
reliability, later storage/workload cases or Lifecycle Architecture acceptance.

## E.4.1 corrected sequence reproduction

The [fresh simulated-operator experiment](../progress/E.4.1/sprint_E.4.1_validation_assessment.md)
reproduced crash return, isolated Start/Stop Drill and both planned moves with
exact guest data, current placement/roles, fresh reverse replicas and normal
protection prechecks. No workload lifecycle repair or repeated transition was
needed. An ACTIVE return plan proceeded directly to precheck, supporting the
conditional plan-preparation rule. Native responsibilities remain unchanged.

The archival Search guard exposed the published 100-record limit. The current
[walkthrough](../progress/E.4.1/sprint_E.4.1_increment_demo.md) requests 1,000
and still rejects continuation; larger inventories need complete pagination.
All 115 records and log objects qualified after correction. Native identity
ledgers and the saved Terraform destroy plan restored the exact empty baseline,
with empty state, unchanged inherited zone and released lock.
[Tests](../progress/E.4.1/sprint_E.4.1_tests.md) distinguish guest verification,
service duration and protection timing. These single-run observations support
the corrected sequence under simulation; human usability and production
reliability remain unproven.

## E.5 unattended native crash and return

The fresh E.5 experiment completed native crash recovery and return with exact source and distinct post-crash markers, direct boot lineage, original ACTIVE roles, strict replica freshness and normal protection readiness. Conditional plan Refresh/Verify and native ownership ledgers retain the existing service boundaries. The source agent required one native reboot before initial marker verification; its underlying fault remains unproven.

The [E.5 assessment](../progress/E.5/sprint_E.5_validation_assessment.md) owns conclusions and limits; [tests](../progress/E.5/sprint_E.5_tests.md) owns qualification. The [native walkthrough](../progress/E.5/sprint_E.5_increment_demo.md) and [manual](../progress/E.5/user_manual.md) own operating steps. This one boot-workload run does not establish production recovery objectives or independent human usability.

## E.6 unattended native planned round trip

The fresh planned-only E.6 experiment completed native Switchover and return,
with exact source/distinct destination data, current boot lineage, private
placement, original ACTIVE roles, fresh replication, normal protection prechecks
and exact teardown. Terraform remained the topology/residual-destroy owner;
FSDR, Block Volume, Run Command and Object Storage retained their responsibilities.
The initial source-agent recovery used native Compute/plugin operations and
restored the complete original agent configuration before either transition.
Its underlying cause and effective repair remain unproven.

The [E.6 assessment](../progress/E.6/sprint_E.6_validation_assessment.md) owns
conclusions and measurement limits; [tests](../progress/E.6/sprint_E.6_tests.md)
owns qualification. The [walkthrough](../progress/E.6/sprint_E.6_increment_demo.md)
and [manual](../progress/E.6/user_manual.md) own operating steps. One repaired
boot-workload run does not establish application consistency, independent human
usability, production reliability or the Lifecycle Architecture milestone.

## E.7.1 minimal private drill experiment

The [E.7.1 design](../progress/E.7.1/sprint_E.7.1_design.md) reuses the qualified
private topology and local-file publisher with native FSDR Start/Stop Drill.
The observer reads fresh private Object Storage reports and matches exact
local marker bytes, run and independently discovered guest identity.
Terraform retains initial provisioning/final teardown ownership. No production
architecture or publisher change is part of this follow-up. The
[assessment](../progress/E.7.1/sprint_E.7.1_validation_assessment.md) owns the
fresh experiment's conclusion and uncertainty; the
[walkthrough](../progress/E.7.1/sprint_E.7.1_increment_demo.md) owns direct
operating commands and the [results](../progress/E.7.1/sprint_E.7.1_tests.md)
owns observations. The fresh run passed exact local reports, restored normal protection
and exact teardown; its measured readiness wait remains separate from native
operation duration. This does not accept the Lifecycle Architecture milestone.

## E.7.2 source-checkpoint correction

The [E.7.2 assessment](../progress/E.7.2/sprint_E.7.2_validation_assessment.md) corrects the observer's conflation of repeated marker reports with the original durable write. The first accepted source proof is retained with run/source/AD/bytes and the pre-provisioning boundary. Later reports and resumes reuse it; conflicting or missing original evidence fails closed. Replica metadata remains readiness evidence. Fresh exact local reports from the actual drill guest remain the recovered-data proof. Native lifecycle ownership and guest publisher are unchanged. The [current walkthrough](../progress/E.7.2/sprint_E.7.2_increment_demo.md) supersedes historical E.7/E.7.1 checkpoint instructions; its changed logic is locally unit-qualified, with no new cloud timing claim.
