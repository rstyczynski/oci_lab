# E.2 runner checkpoint — initial managed invocation

## Verified starting state

This invocation began with AGENTS.md and the installed
[rup-strikes-back skill](../../.agents/skills/rup-strikes-back/SKILL.md).
The initial PLAN.md read selected E.2 as the only Progress sprint, in managed
mode, with smoke, unit and integration for both Test and Regression and no
regression scope restriction. PBI-031 was under_analysis and the E.2 evidence
directory did not exist. Project HEAD was
`bc27ffff5d86c30a38b5f41a3a94dba732879882`; the method pin was
`7294192089584bc4b6d8c5f411d58cb875f53aa6` (2.5.1).

Read the plan, backlog, progress board, local policy, Product Owner preferences,
canonical manager and generic rules, contract/analysis and design/test adapters
and their canonical procedures. Inspected SRS requirements, architecture,
test profile, E.1 design, implementation, results, closure and operating guide,
and the delivered Terraform and runner/guard implementation. Existing staged
adoption/documentation changes and unstaged plan/board changes were preserved.

## Checks and evidence

Terraform reported 1.16.1 and OCI CLI reported 3.63.0, matching the test profile.
`bash tests/smoke/test_e1.sh` completed successfully: locked OCI provider 9.15.0
initialization, formatting, configuration validation, Bash syntax and runner
help. Output is retained in [readiness smoke log](tests/readiness_smoke_20261205.log).
`python3 -B tests/unit/test_e1_guard.py` passed four tests and
`bash tests/unit/test_e1_lifecycle.sh` passed its residual inventory, catalog,
Run Command identity/output and existing-zone checks. Output is retained in
[readiness unit log](tests/readiness_unit_20261205.log).

These are readiness observations, not E.2 quality-gate qualification. Files
changed concurrently, so the checks cannot be attributed to a stable final
E.2 implementation. No live OCI operation was performed by this invocation.
A local CLI JSON-input generation attempt was rejected by the execution tool;
no schema result was obtained and the command was not retried.

Feasibility research retrieved Oracle's
[native activation procedure](https://docs.oracle.com/en-us/iaas/Content/Block/Tasks/create-activate-replica-bv-volume-group.htm),
[replica identity/sync model](https://docs.oracle.com/en-us/iaas/tools/python/latest/api/core/models/oci.core.models.VolumeGroupReplica.html),
[provider 9.15.0 volume-group contract](https://raw.githubusercontent.com/oracle/terraform-provider-oci/v9.15.0/website/docs/r/core_volume_group.html.markdown)
and [provider 9.15.0 instance contract](https://raw.githubusercontent.com/oracle/terraform-provider-oci/v9.15.0/website/docs/r/core_instance.html.markdown).
They support group-replica activation and boot-volume instance sources.
The provider also documents separate accountability for copied member volumes.
This supports API availability only, not a live acceptance result.

## Concurrent-writer stop

A later working-tree diff showed E.2 Mode: YOLO, differing from the initial
Mode: managed. This invocation did not change PLAN.md. The canonical manager
fixes mode at startup; its managed approval checkpoints therefore remain in
force for this invocation.

While a managed design proposal was being prepared, another writer created
E.2 setup/design/manifest files, self-accepted its design under YOLO, changed
Terraform and the component manifest, and advanced the board to
under_construction. An attempted multi-file patch failed its expected-state
check against the changed board row and applied no changes. The other writer's
artifacts were subsequently inspected, not replaced. This invocation changed
no implementation, test source, board, plan, backlog or shared product document.

Continuing to edit the same sprint would risk overwriting concurrent work.
Retain this note and the readiness logs; do not infer Product Owner acceptance
from another writer's self-approval. No commit was made: no completed PBI
increment or accepted managed design exists for this invocation, and local P8
prohibits phase-only completion commits. No remote write was attempted.

## Resume requirement and outstanding acceptance

The Product Owner or operator must establish one active writer for E.2 and
confirm the intended execution mode. Then verify the latest artifacts and
approval provenance before resuming; do not restart already verified work or
reset the other writer's changes. If managed mode applies, obtain explicit
design approval before implementation/test skeletons. If a new YOLO invocation
is authorized, detect that mode at its own startup. Obtain explicit authority
for the concrete live deployment scope and cost before provisioning.

PBI-031 still needs verified newer-than-marker sync, activation lineage,
private standby boot, exact Run Command marker recovery, source-running
observations and complete teardown. This invocation supplies no result for
those criteria. All E.2 gates, full regression, documentation reconciliation,
live handover acceptance and sprint closure remain unverified here. The other
writer's ongoing files must be checked before determining their latest outcome.
No session-history archive or UI capture was required at this checkpoint.
