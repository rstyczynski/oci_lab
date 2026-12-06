# Product Backlog

### PBI-001. Establish the product vision

Produce `README.md` as the accepted product vision, using the Product Owner’s stated intent. It must clearly state the intended user value, problem, outcome, and important constraints.

Test: Review confirms that the product vision is understandable, internally consistent, and accepted by the Product Owner.

### PBI-002. Derive the initial project plan from the vision

Create the project-specific roadmap and propose the next sprint from the accepted vision. The resulting work must be prioritized, outcome-oriented, and open to iterative refinement.

Test: Review confirms that the roadmap and proposed next sprint are traceable to the accepted vision and ready for Product Owner acceptance.

### PBI-003. Define system view and stakeholders

Define the system boundary, context, and stakeholders that shape the accepted vision.

Test: Review confirms that the system view and stakeholders are understandable and traceable to the vision.

### PBI-004. Define actors, use cases, and success criteria

Identify the actors and define representative end-to-end use cases and success criteria for the accepted vision.

Test: Review confirms that each use case has a clear actor, outcome, and success criterion.

### PBI-005. Materialize the Software Requirements Specification

Create `docs/srs.md` as the Software Requirements Specification for the agreed system boundary, stakeholders, use cases, success criteria, functional and non-functional requirements, release scope, constraints, assumptions, and risks.

Test: Review confirms that the SRS is understandable, testable, and traceable to use cases and the accepted vision.

### PBI-006. Establish and prioritize the Product Backlog

Establish and prioritize Product Owner-level product increments from the agreed requirements.

Test: Review confirms that the backlog is outcome-oriented, ordered, and traceable to requirements.

### PBI-007. Define the initial release scope

Select the smallest valuable initial release from the prioritized backlog, with acceptance criteria and explicit exclusions.

Test: Review confirms that the initial release scope has measurable acceptance criteria and explicit exclusions.

### PBI-008. Identify constraints, assumptions, and major risks

Identify material product, legal, technical, delivery, and usability constraints, assumptions, and risks affecting the initial release.

Test: Review confirms that significant risks have a planned mitigation or validation approach and assumptions are explicit.

### PBI-009. Materialize the candidate architecture

Create `docs/architecture.md` as a candidate architecture that supports the selected initial release and identifies assumptions requiring validation. Identify the architectural guidance needed to refine the later prototype work without inventing that work prematurely. Complete the project test profile with the selected toolchain's exact build and test commands before the Elaboration iteration starts.

Test: Review confirms that the candidate architecture addresses essential requirements and significant risks, and that the project test profile contains the exact commands required for the Elaboration iteration.

### PBI-010. Review the Inception baseline for consistency and viability

Review the vision and intended outcomes, `docs/srs.md`, `docs/architecture.md`, Product Backlog, and test profile as one coherent Inception baseline. Record the checkpoint requiring the next Elaboration iteration to refine the prototype PBI into independently reviewable work items from the accepted architecture.

Test: Review confirms that the baseline is internally consistent, viable, ready for Elaboration, and has the required prototype-refinement checkpoint.

### PBI-011. Build an executable architectural prototype

Build a focused executable prototype that exercises the initial release's architecturally significant paths without claiming to be production implementation.

Test: Review confirms that the prototype can be executed and covers the intended architectural paths.

### PBI-012. Validate critical technical assumptions and use cases

Use the prototype to gather evidence for the highest-risk technical assumptions and use cases.

Test: Review confirms that each significant assumption and use case has validation evidence or explicitly defined remaining work.

### PBI-013. Refine use cases and supplementary requirements

Refine the use cases and supplementary requirements when prototype evidence exposes gaps, constraints, or changed assumptions.

Test: Review confirms that refinements are traceable to prototype evidence and remain consistent with the accepted vision.

### PBI-014. Stabilize the architecture baseline

Formulate and stabilize the architecture baseline from prototype evidence.

Test: Review confirms that the baseline addresses the initial release and its significant risks.

### PBI-015. Assess the Lifecycle Architecture milestone

Decide whether the stabilized architecture is ready to support Construction. If it is not, identify the remaining Elaboration objective rather than asserting the milestone prematurely.

Test: Review confirms that the milestone decision has explicit supporting evidence and remaining objectives where needed.

### PBI-016. Create the Construction plan

Create the Construction plan from the validation evidence, including the updated backlog, delivery order, resource assumptions, and remaining risks.

Test: Review confirms that the Construction plan follows accepted decisions, unresolved risks, resource assumptions, and the milestone assessment.

## Product delivery priorities

### PBI-017. Rehearse cross-AD crash failover in a private lab

Status: Proposed

Give an engineer new to FSDR a repeatable, automated exercise for recovering one Linux VM in another availability domain in the same OCI region. The engineer can launch the exercise after access is granted and review recovery and cleanup evidence for each run. [UC-01](docs/srs.md#uc-01-prepare-the-lab), [UC-02](docs/srs.md#uc-02-recover-from-a-primary-vm-crash) and [UC-05](docs/srs.md#uc-05-tear-down-and-repeat).

Test: Demonstrate private provisioning, plan readiness, forced primary power-off, standby boot, successful guest command execution, and marker recovery in two unattended runs separated by a clean rebuild, with verified teardown after each run.

### PBI-018. Fail back after crash failover

Status: Proposed

Give the engineer a way to restore the recovered workload to its original availability domain after a crash. The exercise includes reconciling resources left at the old primary and confirming that reverse protection is ready before the return. [UC-06](docs/srs.md#uc-06-fail-back-after-crash-failover).

Test: Demonstrate a successful return and verify guest response in the original AD, restoration of the original protection-group roles, and protection readiness.

### PBI-019. Run and stop a recovery drill

Status: Proposed

Let the engineer rehearse recovery with a temporary standby guest while the primary remains available. End the exercise with the temporary resources removed and the lab ready for another run. [UC-03](docs/srs.md#uc-03-run-and-stop-a-recovery-drill).

Test: Verify that the standby guest responds while the primary remains reachable, then verify resource removal and readiness after Stop Drill.

### PBI-020. Perform a planned switchover between availability domains

Status: Proposed

Let the engineer rehearse an orderly move of the workload while both availability domains are available. The exercise ends with the workload serving from the destination AD and the protection groups in their exchanged roles. [UC-04](docs/srs.md#uc-04-perform-a-planned-switchover).

Test: Demonstrate one planned move and verify the destination guest responds and the protection groups exchange roles.

### PBI-021. Return after planned switchover

Status: Proposed

Let the engineer restore the original placement after a successful planned move. Confirm reverse readiness before the return and verify that the lab is protected again afterward. [UC-07](docs/srs.md#uc-07-return-after-planned-switchover).

Test: Demonstrate a second planned move and verify the guest in the original AD, the original protection-group roles, and protection readiness.

### PBI-022. Recover an attached data block volume during failover

Status: Proposed

Extend the crash exercise to cover a Linux VM with an attached data volume. The engineer can verify that the recovered workload can use the expected data on that volume. [UC-08](docs/srs.md#uc-08-fail-over-with-an-attached-data-block-volume).

Test: Verify that the recovered VM has the recovered data volume attached and mounted and reads the expected test file from it.

### PBI-023. Recover OCI File Storage during failover

Status: Proposed

Extend the crash exercise to a VM that depends on shared file storage. The engineer can verify that the recovered workload reaches the destination export and can use the recovered files. [UC-09](docs/srs.md#uc-09-fail-over-with-oci-file-storage).

Test: Verify that the recovered VM mounts the destination export and reads the expected test file from it.

### PBI-024. Recover Base Database Service during failover

Status: Proposed

Extend the exercise to a workload that depends on Oracle Base Database Service. The engineer can verify the database role change and application-side data access. Confirm feasibility and estimate the cost of both database systems before authorizing the live exercise. [UC-10](docs/srs.md#uc-10-fail-over-with-oracle-base-database-service).

Test: Verify the standby database becomes primary and a client on the recovered VM queries the expected test row from it.

### PBI-025. Recover the block volume, File Storage, and database together

Status: Proposed

Combine the three individually verified dependency exercises in one failover. The engineer can see which dependencies recovered and identify any that failed. [UC-11](docs/srs.md#uc-11-fail-over-with-block-volume-file-storage-and-database-together).

Test: Demonstrate all three data checks passing from the recovered VM in the same failover and verify that each check has its own recorded outcome.

### PBI-026. Preserve the private application name across recovery transitions

Status: Proposed

Keep the application name usable from a private client after failover, switchover, or return. Preserve the active application name during a drill by using a separate drill name. [UC-12](docs/srs.md#uc-12-preserve-the-private-application-fqdn).

Test: Verify that the application name resolves to the active private endpoint after the DNS cache window, reaches the service, and remains intact during a drill.

### PBI-027. Reach the active workload through a private load balancer

Status: Proposed

Let a private client outside the workload reach a small HTTP server on the active backend VM after an FSDR transition. The server returns a simple VM identity marker so the engineer can verify which backend answered. When the exercise includes the database, the engineer also verifies that the application reaches the active database. [UC-13](docs/srs.md#uc-13-reach-the-active-workload-through-a-private-load-balancer).

Test: Verify FSDR updates backend routing, private HTTP requests through the load balancer return HTTP 200 and the expected VM marker before and after the transition, the app reaches the active database when included, and any drill route is removed after the drill.

### PBI-028. Rehearse crash failover across OCI regions

Status: Proposed

Extend the single-VM crash exercise to recovery in a second OCI region. The engineer verifies recovery and cleanup across regions. Estimate applicable inter-region transfer charges before authorizing the live exercise. [UC-14](docs/srs.md#uc-14-recover-the-linux-vm-in-a-second-oci-region).

Test: Demonstrate standby-region boot, private guest login and marker recovery, verify cleanup in both regions, and review the transfer-cost estimate.

### PBI-029. Guide an engineer through the private cross-AD failover lab

Status: Proposed

Give an engineer new to FSDR a guided walkthrough of the already automated cross-AD crash exercise. Explain what happens during setup, failover, recovery verification and teardown so the engineer can connect each observation to the expected outcome. [UC-01](docs/srs.md#uc-01-prepare-the-lab), [UC-02](docs/srs.md#uc-02-recover-from-a-primary-vm-crash) and [UC-05](docs/srs.md#uc-05-tear-down-and-repeat).

Test: Observe an engineer complete the walkthrough independently and use the evidence to explain the failover result, recovered marker and verified teardown.

### PBI-030. Validate the disposable private landing zone

Establish a repeatable, isolated OCI foundation for the recovery exercises. An engineer verifies its private design and runs a guest smoke check on one disposable Linux VM before later recovery work depends on it.

Test: Verify the active Security Zone and its public-subnet denial where configured, confirm that the smoke VM has zero public IP addresses and returns the expected guest command output, and verify that teardown restores the starting child inventory.

### PBI-031. Validate cross-AD volume group replication and activation

Status: Proposed

Prove that a disposable VM's boot volume replicates as part of a volume group to a second availability domain in the same OCI region. Activate the group replica through OCI Block Volume and verify its contents on a temporary private VM while the source VM stays running.

Test: Verify a standby sync newer than the source marker write, activate the volume group replica, boot the temporary VM from the activated volume, read the exact marker through OCI Compute Run Command, and verify teardown.

### PBI-032. Independently validate the corrected E.4 walkthrough

Status: Proposed

Use a simulated independent operator to follow the corrected walkthrough from a fresh private lab, as authorized by the Product Owner. Check whether the published instructions are sufficient to complete crash failback, an isolated drill, and both planned moves, recording any assistance or improvised repairs. This validates reproducibility under simulation; it does not establish independent human usability.

Test: Observe a simulated independent operator complete a fresh live run that verifies exact guest data, restored protection, and exact teardown, and records assistance, repairs and elapsed time to guest verification and restored protection.

### PBI-034. Validate unattended crash failover and failback

Status: Proposed

Run the crash recovery and return exercise end to end on a fresh private lab without operator interaction. Demonstrate recovered guest data in the standby AD and restoration of the original roles and protection after failback.

Test: Verify exact marker data in both ADs at the expected checkpoints, elapsed time to guest verification and restored protection, and exact teardown in an unattended run.

### PBI-035. Validate unattended planned switchover and return

Status: Proposed

Exercise an orderly move to the standby AD and a planned return in a fresh private lab without operator interaction. Verify that role changes, private placement and fresh data follow each move and that normal protection is ready afterward.

Test: Verify both planned moves, exact guest data, original roles and restored protection, timing, and exact teardown in an unattended run.

### PBI-037. Validate unattended recovery drill and Stop Drill

Status: Proposed

Run a recovery drill and Stop Drill in a fresh private lab without operator interaction. Use fresh reports in a private bucket to verify the primary and isolated drill guest and remove the Run Command dependency observed in E.5 and E.6. Verify that the lab returns to normal protection after the temporary resources are removed.

Test: Verify fresh bucket reports with exact local marker data from both private guests during the drill, record native and verification timings, and verify drill cleanup, restored protection and exact teardown in an unattended run.
