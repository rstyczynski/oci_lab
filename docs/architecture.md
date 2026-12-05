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
Oracle-published FSDR module remains a reuse option if E.3 confirms that
its two regional provider inputs can represent the same-region pairing
and required member mappings. Give each resource one provisioning owner.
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
The [current test record](../progress/E.2/sprint_E.2_tests.md#current-outcome--2026-12-05)
records verified activation/private boot attachment and automatic teardown,
including exact guest marker recovery on attempt 4 after the prior plugin timeout.
Its interrupted cleanup was reconciled. Attempt 5 passed original whole-command
A3 and exact cleanup; B1/B2 regression passed. Full integration regression
passed; final native presentation QA passed; see the closure summary.
The first failed run required bounded native recovery.

## E.3 qualification in progress

The [E.3 design](../progress/E.3/sprint_E.3_design.md) refines PBI-011 into
configuration qualification and guarded native execution. Its
[test record](../progress/E.3/sprint_E.3_tests.md) distinguishes mock provider
coverage from pending live FSDR acceptance. Explicitly map movable compute to
the standby AD as well as its private subnet. Same-region peer support is
documented, but live permissions, plan readiness, failover and recovery-created
resource cleanup remain unverified. E.3 does not establish Lifecycle Architecture.

The [E.3 operating guide](../progress/E.3/user_manual.md) documents read-only
FSDR inventory and saved-plan checks. E.3's separate guard retains E.1/E.2's
mutation boundaries by checking only the explicit FSDR additions before delegating
the unchanged resources. The live execution/teardown prototype is now under qualification; its two-run
acceptance remains pending.

The [E.3 validation assessment](../progress/E.3/sprint_E.3_validation_assessment.md)
tracks current risks and native ownership. Its integrated prototype archives logs
before native FSDR disassociation and uses a guarded targeted Terraform update
to disable original replication without restoring moved DR members. Native live
results must qualify this path before the E.3 baseline can be stabilized.

E.3's first live provisioning succeeded, then stopped on a Security Zone
[acceptance gap](../progress/E.3/sprint_E.3_openquestions.md). The Product Owner
subsequently removed enforcement proof from E.3 acceptance on 2026-12-05.
The current E.3 runner skips the effective-recipe guard and public-subnet probe,
while verifying private subnets, zero public guest endpoints, guest ownership and
exact smoke output. Shared policy remains untouched. The canceled attempt's
[native receipt](../progress/E.3/tests/live_qualification_receipt_20261205.json)
records exact teardown; fresh crash-recovery qualification is still required.
