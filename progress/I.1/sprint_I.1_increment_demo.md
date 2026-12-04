# Sprint I.1 Product Owner walkthrough

I.1 established the scope, acceptance criteria and candidate architecture
for an OCI Full Stack Disaster Recovery (FSDR) lab. Follow the documents
in this order to see how the engineer's goal becomes an Elaboration
experiment with observable acceptance evidence.

Start from this checkout with a Markdown viewer. Use the linked headings
to open the delivered documents. An optional [PowerPoint deck](sprint_I.1_increment_demo.pptx)
follows the same sequence. [Draw.io](../../docs/diagrams/oci-lab-e1.drawio)
can show the editable topology if a compatible viewer is available.
This walkthrough inspects the documentation baseline. OCI provisioning,
the fault simulation and the recovery run belong to E.1.
See the [reader guide](user_manual.md) and [handover record](sprint_I.1_handover.md).

## 1. Confirm the release boundary (slides 3–4)

Open the [first-release vision](../../README.md#first-release-outcome) and
the SRS sections for [actors](../../docs/srs.md#actors) and
[release acceptance](../../docs/srs.md#release-scope-and-acceptance).
Identify the engineer who knows OCI and Linux and the tenancy
administrator who provides approved sandbox access. Check that the release
begins with one Linux VM in one multi-AD region. Recovery targets a second
AD over private networking. Confirm that the release requires two
unattended runs with verified teardown after each. This demonstrates
PBI-003 through PBI-005 and PBI-007.

## 2. Trace the recovery path (slides 5–6)

Review the Draw.io diagram on slide 6 and open the
[candidate topology](../../docs/architecture.md#e1-topology).
Follow the moving VM from the primary AD through the replicated boot volume
group to the standby AD. In the [native responsibilities](../../docs/architecture.md#native-technology-responsibilities),
check that Terraform provisions the sandbox and FSDR executes the recovery
plan on the standby group. Check where the runner gets evidence and why
it must preserve FSDR execution results before disassociating the groups.
Open the editable diagram for a closer look at the same path. This
demonstrates PBI-009 and traces the architecture to UC-01, UC-02 and UC-05.

## 3. Follow the acceptance evidence (slides 7–9)

Begin at [provision and verify the Security Zone](../../docs/test-profile.md#provision-and-verify-the-security-zone).
Trace one fixture through private provisioning and the negative public
subnet check. The expected result is an explicit Security Zone denial.
Open [prepare the recovery point and run failover](../../docs/test-profile.md#prepare-the-recovery-point-and-run-failover)
and locate the marker, replica readiness and successful standby precheck
before the forced primary stop. A failed precheck stops the failover
sequence. The runner is planned to preserve evidence and attempt safe,
scoped cleanup on failure.

In [verify recovery, tear down and repeat](../../docs/test-profile.md#verify-recovery-tear-down-and-repeat),
check the two distinct results. The native plan succeeds, then the
private standby guest returns the original marker. Find the inventory
comparison that verifies cleanup before a fresh second run. In the
[optional final exercise](../../docs/test-profile.md#optional-final-exercise-with-a-human-failover-trigger),
the engineer triggers and observes failover in the OCI Console while the
runner handles the other steps. These are expected E.1 results and
cover PBI-007 through PBI-009, UC-01, UC-02 and UC-05.

## 4. Review the decision and next checkpoint (slides 10–12)

Open the [PBI-010 baseline review](sprint_I.1_design.md#pbi-010-lifecycle-objectives-and-elaboration-handoff)
and confirm the recorded Lifecycle Objectives approval. In the
[Elaboration plan](../../PLAN.md#elaboration-validation-plan), locate
cross-AD crash failover in E.1, failback in E.2 and cross-region recovery
in E.7. Confirm that the [guided walkthrough](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab)
is deferred. Check that E.1 refines PBI-011 into reviewable units before
prototype construction and confirms sandbox access and estimates before
the live run. I.1 provides a reviewed document baseline. Live recovery,
cleanup and run measurements remain Elaboration evidence.
This completes the walkthrough of PBI-006, PBI-008 and PBI-010.

Use the [handover record](sprint_I.1_handover.md) to review I.1 or request
corrections. The Product Owner's handover decision precedes sprint closure.
