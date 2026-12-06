# Make operator guides usable from setup through recovery

Proposed clarification to the RUP Strikes Back 2.6.1
[operating reference guidance](../RUPStrikesBack/rules/generic/codex_adoption.md#walkthrough-presentation-and-supporting-records)
and [user documentation requirements](../RUPStrikesBack/rules/generic/GENERAL_RULES.md#implementation-documentation-requirements).
Based on method revision `54556d07243e0d6a71c5bd598e47136d7b8e14a0`.

## Proposed instruction

Organize the operator guide around the tasks a reader can perform
with the delivered capability. For each task, state the intended
outcome, supported starting conditions and relevant limits. Give the
operator the inputs, access, environment and preparation needed to
complete the task. Identify which inputs are examples and how to
obtain or prepare usable values. Link to the end-to-end walkthrough
where it provides the verified procedure.

Put actions in execution order. Before an action that can change
state, explain what it affects, what it preserves and any material
cost or permission it needs. Describe what preparatory checks
establish and which checks apply to execution. When a command
encapsulates material operations, explain its purpose, significant
effects and failure behavior before the invocation. Provide runnable
commands or equivalent controls and establish the context they
depend on.

For each material result, say what the operator should observe,
where to find it and how to check it. For each supported condition
that changes the result or available evidence, state how to
recognize the condition, what to inspect, and which checks still
apply. Explain how to detect incomplete work, what the system
recovers automatically, what evidence it retains, who owns any
remaining recovery, and what must be verified before trying again.
Cover cleanup and preservation of pre-existing resources where
the operation changes or creates state.

## Documentor review

Follow the procedure against the delivered revision and its verified
inputs. Check command context, expected results and evidence
locations against the actual behavior. Review each supported branch
for matching checks and recovery guidance. Identify any branch whose
instructions were checked against source or controlled tests and
whose live execution remains unverified. Keep the operating steps
and output descriptions consistent with the walkthrough and link to
the test record for observed qualification results.

The [E.1 operator guide](../progress/E.1/user_manual.md#run-the-landing-zone-smoke-check)
shows conditional verification. A recipe with public-subnet denial
produces probe evidence. A recipe without the rule produces a
recorded stage. The subnet, guest and teardown checks apply in both
cases. The [E.1 test record](../progress/E.1/sprint_E.1_tests.md#results-by-accepted-test-case)
identifies what was verified live.
