# OCI lab candidate architecture

Status: Approved by the Product Owner as the E.1 candidate architecture

This is the PBI-009 candidate for the first Elaboration increment, E.1.
The [SRS](srs.md#release-scope-and-acceptance) owns requirements and
acceptance criteria. The [test profile](test-profile.md) owns the planned
commands and validation evidence. The [Elaboration plan](../PLAN.md#elaboration-validation-plan)
owns sprint assignments. E.1 will refine the design from the first live run.

[Open the editable Draw.io architecture diagram](diagrams/oci-lab-e1.drawio).

## E.1 topology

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
scoped operator and FSDR permissions. Create the Security Zone before the
lab resources. Use a custom OCI recipe that denies public subnets, public
load balancers and public database access. Configure the recipe and zone
through the Cloud Guard reporting region. Keep workload and test endpoints
private. Use the approved private access path for guest SSH. OCI Cloud
Shell Private Networking is a candidate when permitted in the region.
The Run Command exception and conditional OCI Bastion fallback remain
defined in the SRS.
[Security Zone policies](https://docs.oracle.com/en-us/iaas/Content/security-zone/using/security-zone-policies.htm#deny-public-access) ·
[Cloud Guard reporting region](https://docs.oracle.com/en-us/iaas/Content/cloud-guard/using/settings-view-report-region.htm) ·
[FSDR IAM policies](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/policies.html) ·
[Cloud Shell private networking](https://docs.oracle.com/en-us/iaas/Content/API/Concepts/cloudshellintro_topic-Cloud_Shell_Networking.htm) ·
[SRS Run Command exception](srs.md#run-command-exception).

**Provisioning.** Use Terraform with the Oracle OCI provider and isolate
state for each disposable run. Use the provider's direct resources for
the initial volume group, protection groups and plan. They expose replica
placement, peer association and plan configuration directly. The
Oracle-published FSDR module remains a reuse option if E.1 confirms that
its two regional provider inputs can represent the same-region pairing
and required member mappings. Give each resource one provisioning owner.
[OCI provider volume group](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/core_volume_group.html) ·
[OCI provider protection group](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/disaster_recovery_dr_protection_group.html) ·
[OCI provider DR plan](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/disaster_recovery_dr_plan.html) ·
[Oracle FSDR module](https://registry.terraform.io/modules/oracle-terraform-modules/fsdr/oci).

**Recovery and evidence.** The E.1 runner runs OCI prechecks, uses OCI
Compute to force off the lab VM, and starts the FSDR Failover plan.
The optional final exercise gives the engineer the failover trigger
in the OCI Console while the runner carries out the rest of the run.
FSDR owns recovery order, replica activation and VM creation. OCI Object
Storage holds the plan logs. The runner verifies private guest access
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

## Assumptions E.1 will test

E.1 must confirm the tenancy, two ADs and shape capacity, scoped policies,
Security Zone enforcement, same-region pairing and VNIC mapping, and
private guest access. A successful FSDR plan and successful guest and
marker checks are separate observations. E.1 will also determine which
resources remain after success or interruption and whether the same run
can be repeated after teardown. The initial cost estimate should count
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
