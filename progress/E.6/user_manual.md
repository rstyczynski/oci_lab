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
The [local instruction review](tests/walkthrough_instruction_review.json) records
syntax/dependency checks only. Isolated E.6 native execution, independent
human followability and demo acceptance remain pending their actual execution.
[PLAN](../../PLAN.md) owns sprint status and [BACKLOG](../../BACKLOG.md) owns PBI-035.
