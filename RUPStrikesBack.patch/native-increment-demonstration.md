# Demonstrate the sprint technology directly at handover

Proposed clarification to the RUP Strikes Back 2.7.0
[P9 walkthrough guidance](../RUPStrikesBack/rules/generic/codex_adoption.md#walkthrough-presentation-and-supporting-records).
Based on method revision `34bcb07491218282e8c10ea0037832a0d086743d`.
The [local P9 rule](../RUP_patch.md#the-markdown-end-to-end-walkthrough)
applies this requirement to `oci_lab`.

## Proposed instruction

In `<sprint-stem>_increment_demo.md`, demonstrate each material operation
through the technology that implements it. Give the reader the native command,
API request, or product control, the required inputs, the expected result,
and how to inspect that result through the technology's own interface.
Show the steps in execution order so the reader can reproduce the live
demonstration directly.

Integration test scripts and automated assertions can exercise the same
behavior and supply supporting evidence. Keep the walkthrough independently
runnable without a test harness. An optional demo runner can automate the
documented native steps for presentation or rehearsal.

## Documentor review

Verify that each material operation has a direct step and an inspectable
result. A step that requires a test harness to perform the operation or
show its outcome blocks handover acceptance until corrected.
