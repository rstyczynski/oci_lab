# Sprint E.1 private landing-zone design

Status: Accepted by the Product Owner on 2026-12-04

The Product Owner chose the disposable landing zone plus one VM smoke
check so networking, policy enforcement and guest command execution can
be proven before recovery. The [sprint plan](../../PLAN.md#sprint-e1---validate-the-disposable-private-landing-zone)
assigns [PBI-030](../../BACKLOG.md#pbi-030-validate-the-disposable-private-landing-zone)
to E.1. E.2 validates native volume group replication and activation.
E.3 validates FSDR crash failover. The [earlier design](sprint_E.1_deferred_failover_design.md)
preserves the PBI-011 child decomposition and technical context for those sprints.

## Scope and enforcement

Use profile `ocs1` and the empty child `oci-lab-e1-disposable` under
`rstyczynski`. The Product Owner approved using an existing active
Security Zone that covers the child. Preflight checks child, parent and
tenancy scope. Terraform creates a disposable zone before provisioning
the IPv4-only VCN when the child is uncovered. Its recipe requires the Oracle
compute public-exposure policy, the public-subnet control and the public
load-balancer and database controls. Both subnets disallow public IPs.
The single smoke VM runs in the primary AD with a private VNIC and zero
ingress. The disposable service gateway permits guest HTTPS egress to
the regional OCI services network. The scoped instance policy permits
each guest to execute its own Run Command tasks. Control-plane access
uses the existing OCI profile and tenancy services. [OCI Security Zone policies](https://docs.oracle.com/en-us/iaas/Content/security-zone/using/security-zone-policies.htm) ·
[OCI Compute Run Command](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm).

The landing-zone runner verifies the recipe, active zone and both private
subnets. If the recipe includes the public-subnet policy, the runner
attempts creation of a public subnet on an unused CIDR and requires a
policy-specific denial. Otherwise it records the absent control. In the event of unexpected
creation it records the verified run-owned subnet for cleanup and fails.
It inspects the smoke VM VNIC for zero public IP addresses, runs a short
synthetic command on the verified VM OCID and compares the exact result.
It tears down the verified resources and compares the ending inventory
with the baseline inventory. Oracle retains inline command text and output
for seven days. The runner sends synthetic data only.

## Test specification

**SM-1** initializes the pinned provider, checks formatting and Terraform
validation, checks shell syntax and exercises runner help.

**UT-1** verifies Security Zone policy membership, the two private
subnets, the single private VM, and the absence of FSDR, replica and
FSDR log bucket resources in the E.1 plan. It rejects duplicate ADs,
a public workload and an incomplete zone recipe.

**UT-2** checks saved-plan and state ownership, empty inventory handling,
and Run Command target verification and exact output. The create and
destroy guards permit only landing-zone addresses and require recovery
to be disabled.

**IT-1** runs one unattended landing-zone attempt. Require an active
zone, a policy-specific negative subnet probe when the policy applies,
zero public IPs on the smoke VM, the exact Run Command result, empty
Terraform state, and final inventory matching the starting baseline. Retain the
saved plans, selected OCI results and smoke output outside Git. See
the [operator guide](user_manual.md) and [test profile](../../docs/test-profile.md).
