# Sprint 0 setup

## Contract

Sprint 0 runs in managed mode. The Product Owner supplies product intent and
approves the vision and initial plan. The implementor drafts both for review
and records the evidence behind the proposed decisions. This iteration
produces planning documents. Review for clarity, consistency, and traceability
is the validation method, consistent with the test and regression settings in
the [sprint plan](../../PLAN.md#sprint-0---vision-and-initial-plan).

## Analysis

The Product Owner wants engineers to have a repeatable OCI Full Stack Disaster
Recovery sandbox for experimenting with realistic failover scenarios. The lab
should follow an Oracle blueprint and reuse Oracle's Terraform when suitable.
The Product Owner chose a single Linux VM as the initial workload and asked
to keep the stack as simple as possible.

For [PBI-001](../../BACKLOG.md#pbi-001-establish-the-product-vision), the
[accepted vision](../../README.md#product-vision) proposes one end-to-end
failover as the first release. The engineer verifies that the VM boots and is
reachable in the standby region, then resets or tears down the lab. These are
proposed acceptance outcomes. Oracle's QuickDR moving-instance tutorial is the
topology reference. Terraform coverage for the lab remains to be verified.

On 2026-12-04 the Product Owner accepted the core vision and directed the
scenario and implementation details to Inception. The Product Owner also
requested a list of envisioned scenarios. The README gives the learning and
validation goals for the drill, switchover, and failover using the same VM.

[PBI-002](../../BACKLOG.md#pbi-002-derive-the-initial-project-plan-from-the-vision)
derives the initial roadmap and next sprint proposal from the accepted vision.
The Product Owner accepted the [roadmap](sprint_0_design.md) on 2026-12-04.
