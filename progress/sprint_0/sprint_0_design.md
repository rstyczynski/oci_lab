# Sprint 0 roadmap

## PBI-002. Derive the initial project plan from the vision

Status: Accepted

The Product Owner approved the roadmap on 2026-12-04 and reserved scenario
details for Inception. Keeping the existing Inception assignments gives the
single-VM lab a requirements and architecture baseline before live OCI work.

### Next sprint — Inception

Define what an engineer must be able to do with the [single-VM lab](../../README.md#product-vision),
from setup through a recovery exercise and cleanup. Discuss the scenarios with
the Product Owner and agree on how to verify each one. Confirm the OCI access,
region and resource prerequisites, and check which infrastructure Oracle's
published Terraform can provision. The sprint ends with agreed requirements,
a candidate architecture, and a test profile for the first live OCI exercise.

Keep the existing Inception assignments, PBI-003 through PBI-010, and use the
single-VM journey to focus their outputs. The published Oracle pattern gives
the sprint a concrete starting point for the requirements and architecture.
See the [current sprint definitions](../../PLAN.md).

### Later iterations

1. **Elaboration.** Use a disposable OCI lab to verify the highest-risk part
   of the design. Demonstrate that FSDR can recover the Linux VM in the
   other region and capture what it takes to repeat the run.
2. **Construction.** Turn the verified approach into a repeatable deployment
   and operator walkthrough for the agreed scenarios. Verify setup, recovery,
   reset, and teardown from a clean starting state.
3. **Transition.** Have an engineer follow the walkthrough in a fresh lab.
   Use their results to fix gaps before handing over the sandbox.

### Testing strategy

Review this proposal against the accepted vision and the
[PBI-002 acceptance criterion](../../BACKLOG.md#pbi-002-derive-the-initial-project-plan-from-the-vision).
The review checks that each iteration contributes to a repeatable single-VM
lab and that Inception leaves the team with enough information to choose and
run a useful Elaboration experiment. Automated test and regression gates do
not apply to this Sprint 0 planning increment.
