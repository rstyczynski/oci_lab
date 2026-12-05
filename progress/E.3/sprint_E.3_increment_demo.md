# E.3 increment walkthrough

Status: Draft for the pending P9 live handover. Native qualification is running;
no completed demonstration, PowerPoint review or Product Owner reaction is claimed.
The [operating guide](user_manual.md) explains the current commands and cleanup;
[design](sprint_E.3_design.md) owns scope; [test results](sprint_E.3_tests.md) own
actual outcomes; [validation assessment](sprint_E.3_validation_assessment.md) owns
remaining risks. A matching sprint_E.3_increment_demo.pptx remains to be prepared
and visually checked after the native outcomes are known. Section references below
are the current navigation; slide references are pending.

## Goal and starting state

An OCI/Linux engineer should see one private Linux VM recovered in another AD
through native FSDR, verify its exact synthetic marker through Run Command and
leave a clean sandbox. The promised variations are two unattended attempts with
fresh state and marker, separated by verified teardown and rebuild. The current
live sequence is testing those variations; its success is not yet established.
The actual starting state is the approved disposable direct child, inherited
active Security Zone, Frankfurt AD pair and protected ocs1 fixture from E.1/E.2.

## 1. Prepare and inspect the native plan

The guide's prerequisites and protected fixture procedure establish the profile,
private evidence location, selected image/shape, timeout and FSDR-inclusive
estimate. The code explanation in its readiness section describes inventory,
locking, native Terraform planning and exact plan guards. No apply occurs with
--plan-only. Run this in one Bash session from an OCI lab checkout:

```bash
cd "$(git rev-parse --show-toplevel)"
read -r -p "Approved protected E.3 fixture absolute path: " E3_FIXTURE
bash tests/integration/run-e3.sh --fixture "$E3_FIXTURE" --plan-only
```

Expected visible result: e3-plan-verified and preflight-verified, with the
protected evidence directory printed. The initial native plan qualification
observed 13 creates and no change/destroy, including private workload, replicated
boot group, log bucket, two DR groups and Failover plan. A fresh execution always
builds and guards its own plan. This supports PBI-011/UC-01, not guest recovery.

## 2. Run the first crash exercise

The guide's integrated-operation explanation describes the hidden native commands
and evidence checks before this invocation. --execute applies only the exact guarded
plan, checks private subnet/guest behavior, writes and flushes the marker,
requires newer replica metadata, passes native precheck, verifies and stops the
owned primary, then submits native FSDR Failover. FSDR owns activation and recovery
steps. The runner independently checks recovered group membership, private AD/subnet,
Run Command and exact marker bytes, then performs guarded cleanup.

```bash
bash tests/integration/run-e3.sh --fixture "$E3_FIXTURE" --execute
```

Intended visible milestones are precheck success, e3-primary-stop, failover success,
e3-marker-verified and cleanup-verified. These milestones remain pending native
qualification and must not be presented as observed until the test record confirms
them. This stage covers PBI-017/UC-02 and UC-05. Inspect native execution JSON and
archived step logs as well as the separate marker check; plan success alone does
not establish that the guest or expected data recovered.

## 3. Inspect the retained evidence and rebuild

The code command must be on PATH. The protected evidence directory printed by the
runner contains stages.log, exact marker input/output, native plan/execution JSON,
archived log objects, timestamps and initial/final inventories. Enter that actual
path; do not copy private fixture/state or resource IDs into public slides.

```bash
read -r -p "Protected completed attempt directory: " E3_EVIDENCE
code "$E3_EVIDENCE/stages.log"
code "$E3_EVIDENCE/marker-expected"
code "$E3_EVIDENCE/recovered-marker-output"
code "$E3_EVIDENCE/fsdr-archive"
code "$E3_EVIDENCE/initial.json"
code "$E3_EVIDENCE/final.json"
```

Actual file existence and contents are pending qualification at this writing.
Only proceed to the next exercise after original exit 0 and cleanup-verified,
including exact initial/final inventory equality. The same runner creates fresh
state, resources and marker for the second attempt; the protected sequential
qualification process enforces this stop-on-failure boundary automatically.

```bash
bash tests/integration/run-e3.sh --fixture "$E3_FIXTURE" --execute
```

PBI-017 requires both native attempts. Report each original exit and guest/marker/
cleanup result separately, including any intervention and why it was needed.

## 4. Explain a failure and the measurement limits

Show an actual native failure if one occurs; preserve the failed operation,
evidence, repair and its measured outcome. The local negative checks currently
prove rejection of mismatched identities, failed prechecks, unexpected STOP state,
wrong marker, active execution during cleanup, incomplete log bytes and unarchived
objects only with synthetic APIs. Label those checks synthetic, not a cloud demo.
A failed prerequisite prevents crash; ambiguity in recovery lineage stops deletion.
Do not start a parallel rebuild while the old native run or cleanup is active.

Explain the [assessment's](sprint_E.3_validation_assessment.md) timing/data basis,
actual runtime and resource footprint, and distinction between estimate and invoice.
The first-release requirement does not promise a production recovery target or
prove application-wide data consistency from one synthetic marker.

## 5. Review the increment and record feedback

All assigned root PBIs currently remain incomplete. PBI-011 has three qualified
prerequisites and integrated execution under qualification. PBI-012's assessment
tracks evidence and remaining work; PBI-013's SRS refinement scopes established
sandbox evidence; PBI-014's architecture stabilization still needs native outcomes;
PBI-017 still needs two complete native attempts. No future sprint is executed.

After qualification, update this walkthrough and the matching deck with actual
outputs, rehearse on the intended environment, then operate the real journey with
the Product Owner. Invite inspection/questions and record actual feedback in
sprint_E.3_handover.md. Neither these draft instructions nor passing tests complete
P9. Complete the documentor audit and canonical closure only after all required
outcomes and handover checks have been verified.

## Scope correction — 2026-12-05

The [Product Owner decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
removes Security Zone enforcement proof. Preserve inherited policy and demonstrate
private networking directly; no public-subnet denial probe is part of E.3.
