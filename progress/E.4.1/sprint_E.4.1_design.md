# E.4.1 simulated operator experiment

Status: Accepted (YOLO self-approval under explicit Product Owner scope update).

## PBI-032 and feasibility

[Setup](sprint_E.4.1_setup.md) and the [resolved participant decision](sprint_E.4.1_openquestions.md)
trace the [updated criterion](../../BACKLOG.md#pbi-032-independently-validate-the-corrected-e4-walkthrough).
Execute the published [E.4 native walkthrough](../E.4/sprint_E.4_increment_demo.md)
on a new lab, taking commands from that document rather than its old private
runner. Use the approved fixture, a new run identity, protected native state and
evidence, and an exclusive child lock. Inspect initial emptiness and saved create
plan before applying; inspect cleanup identities and destroy plan before removal.
FSDR, Block Volume, Compute and Terraform retain their native responsibilities
as specified by the [architecture](../../docs/architecture.md#e4-transition-validation).

A small local observer sources the published blocks in one shell, records UTC
starts/completions, original exits and protected checkpoints, and pauses for
Codex inspection at material boundaries. It does not replace native lifecycle
operations. Conditional recovery blocks run only on their documented conditions.
Record any added repair separately; do not change E.4 historical artifacts.

### Testing Strategy

Preserve Test smoke/unit/integration and Regression none. Select the existing
unchanged smoke and validator checks as Phase A readiness qualification, then
execute all 27 native stages and qualify their new evidence. No new code or
artificial failing skeleton is needed for this experiment under P1. Existing
checks are reused in Phase A once, without Phase B duplication.

## Test Specification

SM-1 selects `bash tests/smoke/test_transitions.sh` for pinned provider, native
CLI and syntax readiness. UT-1 selects `python3 -B tests/unit/test_transition_evidence.py`
for valid/invalid synthetic evidence qualification (five tests). They do not
establish live recovery or human usability.

IT-1 executes stages 1–17 for fresh topology, crash recovery/return, exact
markers, original roles and restored protection. IT-2 executes stages 18–19
for simultaneous private guest responses, Stop Drill native cleanup and normal
readiness. IT-3 executes stage 20 and stage 21 reverse preparation for the outward planned
move, exact marker, exchanged roles and reverse readiness. IT-4 executes the
stage 21 return and stage 22 for exact final marker, original placement/roles
and renewed protection. Stages 23–27 support all four cases with archival, exact
scoped cleanup, initial/final inventory equality, empty Terraform state, unchanged
inherited zone and lock release. These labels match the existing native checker.
Then select `bash tests/integration/check-transitions.sh`
with E4_NATIVE_EVIDENCE set to this new protected evidence directory.

All four live cases are required for PBI-032 despite the generic YOLO integration
threshold. Record operation start, guest verification, restored protection and
whole-journey durations separately, using UTC observer stamps and native receipts.
Record every assistance/repair and incomplete or absent measurement.

PBI-032 maps to SM-1, UT-1 and IT-1–4. The [test record](sprint_E.4.1_tests.md)
owns exact logs/results. P9 presents the actual live experiment here and the
delivered walkthrough/presentation with explicit simulated-operator limitations.
YOLO permits self-acceptance; do not invent Product Owner attendance or reaction.
