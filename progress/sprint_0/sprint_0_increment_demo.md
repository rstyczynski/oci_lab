# Single-VM sandbox walkthrough

Sprint 0 established the product vision and initial roadmap for a repeatable
OCI Full Stack Disaster Recovery lab. The starting point is this checkout
with the accepted vision and roadmap. A Markdown viewer is sufficient.

1. **Open the [product vision](../../README.md#product-vision) (slides 3–4, PBI-001).**
   Confirm the lab protects one Linux VM across two OCI regions. Read the
   first-release outcome and scenario descriptions. For the drill, check that
   the temporary copy can be removed while primary stays available. For
   switchover, check that the roles exchange. For failover, check that the
   expected outcome is a booted, reachable VM in standby.
2. **Open the [roadmap](sprint_0_design.md) and [sprint plan](../../PLAN.md#sprint-0---vision-and-initial-plan) (slides 5–6, PBI-002).**
   Follow the single-VM journey into Inception. Confirm that Inception will
   agree the scenario details, requirements, candidate architecture, and
   test profile. Follow Elaboration into a live recovery experiment, then
   Construction and Transition into a reproducible lab and independent run.
3. **Open the [review results](sprint_0_tests.md) (slide 6, PBI-001 and PBI-002).**
   Confirm both decisions were recorded. OCI setup, fault simulation, and
   recovery execution are future work. Terraform coverage is still an open
   question. Check that the roadmap gives those questions an owner and phase.

The [review deck](sprint_0_increment_demo.pptx) supports this walkthrough.
See the [reader guide](user_manual.md) for repo access and the
[handover record](sprint_0_handover.md) for the review decision.
