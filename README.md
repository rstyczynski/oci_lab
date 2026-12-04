# oci_lab

## Product vision

**Core vision accepted in Sprint 0**

`oci_lab` gives engineers a repeatable sandbox on Oracle Cloud Infrastructure
(OCI) for rehearsing realistic failures with OCI Full Stack Disaster Recovery
(FSDR). Engineers can see which steps FSDR runs, verify that a Linux VM recovers
in the standby environment, and repeat the exercise to compare outcomes.

## Proposed first-release outcome

An engineer can provision an isolated lab with a single OCI Compute VM running
Linux, simulate a primary-site outage, and run an FSDR failover. The engineer
can verify that the VM boots and is reachable in the standby region. The lab
includes instructions to reset it for another exercise or tear it down.

## Scenarios to learn and validate

1. **Recovery drill.** Start a temporary copy of the Linux VM in the standby
   region while the primary VM stays available. Verify the copy boots, then
   stop the drill and confirm the temporary resources are cleaned up.
2. **Planned switchover.** Move the VM to the standby region while both regions
   are available. Verify the VM is reachable and the DR protection groups swap
   primary and standby roles.
3. **Unplanned failover.** Simulate loss of the primary site, run the FSDR
   Failover plan, and verify that the recovered VM boots and can be reached in
   the standby region. Define how to reset the lab for the next run.

Inception will define the exact checks, scenario order, and any release scope
changes. Oracle's tutorial shows the drill and switchover and prepares a
Failover plan. See [Oracle's QuickDR walkthrough](https://docs.oracle.com/en/learn/full-stack-dr-quickvm-dr/)
and [FSDR plan behavior for moving instances](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/built-in-plan-groups.html).

## Architecture direction

Use Oracle's single-VM recovery pattern. The VM runs in the primary region
and FSDR recreates it in the standby region during failover. Keep the lab to
the Linux VM and the OCI resources needed to recover it. Use Oracle's
QuickDR tutorial as the reference for the topology and assess which parts
Oracle-published Terraform can provision. See [Oracle's QuickDR tutorial for
moving instances](https://docs.oracle.com/en/learn/full-stack-dr-quickvm-dr/)
and the [Oracle FSDR Terraform module](https://github.com/oracle-terraform-modules/terraform-oci-fsdr).

[Sprint 0 setup](progress/sprint_0/sprint_0_setup.md) records the product
intent, review criteria, and decisions that will inform the initial plan.
