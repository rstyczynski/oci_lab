# E.6 operating reference

Use the [complete native walkthrough](sprint_E.6_increment_demo.md) for
planned switchover and return, including Terminal preparation, approved inputs, all 17
ordered native stages, exact data/state checks, failure handling and cleanup.
It is also the command source for the ordinary Product Owner demo. No E.x.1
operator runbook, wrapper or control-token session is required.

## Starting conditions

Obtain the approved profile, regional service name and protected fixture from
the lab owner. The walkthrough prompts for all values, checks local privacy and
validates native scope/baseline before provisioning. Use one fresh reserved
private disposable child and two ADs with no previous worker or lab active.
Do not run the manual scenario alongside another attempt in the same child.
The existing fixture schema’s e4_estimate_confirmed field records cost approval;
do not invent approval, resource IDs, or a new fixture to bypass a failed check.

## Evidence and limits

The walkthrough prints its protected evidence path. Retain native responses,
state/plans, exact marker comparisons, archival byte counts and cleanup proof.
An interrupted request needs reconciliation in the same lab before retry.
Use the optional unattended sequencer only after reading its explanation and
native stage bodies in the walkthrough. Runtime inputs are OCI_CLI_PROFILE,
OCI_LAB_SERVICE_NAME and OCI_LAB_FIXTURE; all must identify the approved environment.

The [original local instruction review](tests/walkthrough_instruction_review.json)
is historical syntax/dependency evidence. The fresh [test results](sprint_E.6_tests.md),
[assessment](sprint_E.6_validation_assessment.md) and [handover](sprint_E.6_handover.md)
record qualified native execution and its retained source-agent recovery. The
[matching presentation](sprint_E.6_increment_demo.pptx) explains the same journey.
Independent human followability remains untested.
[PLAN](../../PLAN.md) owns sprint status and [BACKLOG](../../BACKLOG.md) owns PBI-035.
