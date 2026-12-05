# E.2 increment walkthrough

## Goal and starting state

PBI-031 promises native cross-AD volume group recovery while the source VM
stays running. The engineer starts with the approved disposable empty child,
ocs1 credentials, Frankfurt AD-1/AD-2, the protected fixture, Terraform 1.16.1,
OCI CLI 3.63.0, Bash, jq and Python. The VS Code `code` command is needed to
view local files. The [operating guide](user_manual.md) owns prerequisites,
cost assumptions and interrupted-run reconciliation. The [test record](sprint_E.2_tests.md)
owns results. This walkthrough documents the performed live native journey; final material acceptance passed, including the final current export native check. The
[matching PowerPoint](sprint_E.2_increment_demo.pptx) is the validated live-review presentation.
Attempt 5 passed an unattended technical rehearsal; the subsequent actual live
handover passed. Slides 1–4 introduce scope and architecture, 5–10 cover the journey,
and 11–19 explain the experiments, verified recovery and known limits.

## 1. Inspect scope and evidence — slides 1–6

The commands below position the terminal through Git discovery and open the
actual scope, implementation guide and acceptance results. Check that the
selected sprint is E.2 in YOLO mode, assigned only PBI-031, and distinguish
synthetic local checks from actual live results. This supports PBI-031 and
SRS NFR-03. Keep the following steps in this same Bash session.

```bash
cd "$(git rev-parse --show-toplevel)"
code progress/E.2/user_manual.md
code progress/E.2/sprint_E.2_tests.md
```

## 2. Verify the disposable plan — slide 7

The runner delegates source provisioning to Terraform and API scope checks to
OCI. It validates fixture ownership, inherited Security Zone, empty inventory,
private networking and exactly the allowed resource actions. Plan-only saves
a fresh native Terraform plan outside Git without applying it. Expected stages
are e2-plan-verified and preflight-verified; the retained earlier receipt shows
these stages. Current live results are reported separately in the test record.
PBI-031 and NFR-01/04/06 apply.

```bash
read -r -p "Approved protected fixture absolute path: " E2_FIXTURE
bash tests/integration/run-e2.sh --fixture "$E2_FIXTURE" --plan-only
```

Inspect the protected evidence directory printed by the runner. Open its
setup-plan.log and stages.log with `code`, using that actual directory.
The expected plan has nine creates, one source boot-volume group, a standby
replica and zero FSDR resources. Do not copy raw tenancy output into shared
artifacts. A failed scope or empty-child check requires reconciliation before
continuation; broadening the guard is not a recovery action.

## 3. Run native activation and read the recovered marker — slides 8–10

The execute action provisions the private source through Terraform. Run
Command writes and syncs a unique marker. The runner waits for a strictly newer
replica sync, activates through OCI Block Volume and launches a private Compute
VM from the cloned boot volume. Attachment/VNIC checks establish that the
expected cloned volume is in the expected AD and subnet with no public IP.
Run Command reads the exact marker bytes; source RUNNING checks surround the
activation/read. Finally native APIs remove clones and Terraform removes the
source, then inventories must equal baseline. This is the complete PBI-031
acceptance path and supports NFR-01/03/04/07.

```bash
bash tests/integration/run-e2.sh --fixture "$E2_FIXTURE" --execute
```

Expected visible stages include e2-marker-write, e2-replica-sync, e2-activate,
e2-standby-boot, e2-marker-verified and cleanup-verified. These expectations
are not a claim that the live journey passed. In the actual protected output,
inspect marker-completed-at, replica.json, activated.json,
standby-boot-attachments.json and source observation files. Compare
marker-expected with recovered-marker-output and initial.json with final.json.
During a live handover, pause for Product Owner inspection before drawing the
acceptance conclusion; an unattended test is not a live handover.

### Inspect the actual recovery result

Use the actual protected directory printed by this invocation, in the same
Bash session. Wait until e2-marker-verified before inspecting guest recovery,
and until cleanup-verified before comparing final inventory. These commands
read retained native responses; they do not activate or delete resources.
The replica timestamp must be strictly newer than the marker completion.
The expected source observations are three RUNNING values. The byte-for-byte
comparisons print their success labels only when the actual files match.
This supports the evidence discussion for slides 8–10; raw responses stay local.

```bash
read -r -p "Evidence directory printed by the live runner: " E2_RUN_DIR
cat "$E2_RUN_DIR/marker-completed-at"
jq '{state:.data."lifecycle-state",last_synced:.data."time-last-synced"}' "$E2_RUN_DIR/replica.json"
jq -s '[.[].data."lifecycle-state"]' "$E2_RUN_DIR/source-before-activation-instance.json" "$E2_RUN_DIR/source-before-read-instance.json" "$E2_RUN_DIR/source-after-read-instance.json"
cmp "$E2_RUN_DIR/marker-expected" "$E2_RUN_DIR/recovered-marker-output" && printf '%s\n' 'Exact recovered marker verified'
cmp "$E2_RUN_DIR/initial.json" "$E2_RUN_DIR/final.json" && printf '%s\n' 'Exact baseline inventory restored'
```

The native runner additionally verifies replica source/destination identity,
activation lineage, exactly one boot member, private VNIC placement and the
actual attached boot-volume identity. Open activated.json and
standby-boot-attachments.json with `code` in the protected directory to inspect
those exact identities together. A timestamp, successful API call or RUNNING
instance alone does not establish recovered contents.

## 4. Explain limits and feedback — slides 11–19

RUNNING samples cannot prove uninterrupted guest availability. A stale sync,
wrong lineage, unavailable agent, marker mismatch or nonempty final inventory
fails its own acceptance check even when a native API succeeded. Failure output
identifies the protected evidence directory. Preserve that directory and state;
follow the guide's interrupted-run reconciliation before another attempt.
Do not treat synthetic unit responses as a recovered workload.

The [handover record](sprint_E.2_handover.md) will retain live steps, questions,
feedback and the observed decision. PBI-031 is Done after tested acceptance and final native material QA. E.3 FSDR crash failover is already planned later work;
no crash or FSDR behavior is delivered or claimed in E.2.

## Observed first attempt and repair — slide 12

The first A3 attempt passed source smoke but failed marker write with a sudo
password/terminal error. Activation and standby launch never started. The
[bug record](sprint_E.2_bugs.md) explains the correction: perform marker I/O
as the native command user, preserving umask 077, sync and exact-byte checks.
Fresh smoke and unit tests passed after a retained expected-red assertion.
Source marker writes subsequently succeeded in attempts 2 and 3. Attempt 5 subsequently passed exact recovered-marker qualification; full integration regression remains required.

The [presentation validation receipt](tests/handover_presentation_validation_20261205.json)
records all 19 slide renders and visual inspection, including unchanged render
reuse and native inspection of the changed ending. It borrows E.1's plain
engineering cover and Arial/teal layout. Native PowerPoint open and shared-layout
propagation are now verified for this draft. Attempt 5 passed unattended technical rehearsal; the developer-led live
demonstration passed; no outcome-specific Product Owner feedback was received.

## Replication-enabled destroy failure — slide 13

Original automatic cleanup returned 409 Conflict: disable group replication
before deletion. An empty-member update returned 400. Owned-state recovery
preserved the sole boot member, disabled replicas natively, and resumed guarded
Terraform teardown. Cleanup finally reached exact empty inventory equality at
00:12:01Z. That recovery does not turn the failed first A3 into a passing run.

The repeatable correction keeps Terraform as the source owner. The runner now
saves and validates an in-place group update with the pinned provider's native
replica-deletion setting before destroy. It rejects membership/scope changes
and every unrelated mutation. Fresh A1/A2 passed; automatic teardown succeeded in attempts 2 and 3.
Slides 16–19 cover launcher interruption, verified recovery, acceptance results and feedback. Live review and final result updates passed.

## Installed CLI launch failure — slide 14

The second attempt proved a newer replica sync and native activation with a
single boot member, then CLI 3.63.0 rejected --create-vnic-details before a
launch request. The correction uses --subnet-id and --assign-public-ip false
for the same private subnet. A retained native parser test failed first, then
passed with fresh smoke/unit gates. The failed run automatically removed clones,
disabled source replication through guarded Terraform and restored an empty
inventory at 00:28:15Z. Attempt 3 proved the private standby launch and exact
boot attachment, then exposed the guest-agent failure on slide 15. This failed second attempt did not establish handover. The subsequent final B3
live review passed. Slides 16–19 explain recovery results, acceptance and feedback.

## Intermittent guest-agent failure — slide 15

Attempt 3 proved newer sync, native activation and private standby attachment,
then timed out waiting for the recovered marker. The standby Run Command
plugin reported INVALID with a local socket connection-refused error. Native
cleanup and Terraform teardown succeeded with exact empty inventories. See the
[current outcome](sprint_E.2_tests.md#current-outcome--2026-12-05) and
[BUG-04](sprint_E.2_bugs.md#bug-04-standby-guest-run-command-plugin-unavailable).
The 19-slide draft gives this failure its own slide. Unchanged attempts 4 and 5
subsequently returned the exact marker without any plugin reset. The symptom
has no proven root cause or isolated fix. It remains a documented limitation.
The retrieved console
excerpt cannot locate a boot stall because complete retrieval was not verified.
The old standby is removed; saved reset inputs for it must not be used.


## Interrupted runner and retained exit — slide 16

Attempt 4 completed recovery but the chat launcher interrupted source teardown.
Its original process exit is unknown. A process check preceded guarded
cleanup-only resume, which restored exact empty inventories at 08:07:57 UTC.
The detached supervisor retains original exits and prevents downstream gates
from starting after failure. This is launcher resilience around native tests;
Terraform and OCI retain lifecycle ownership. Attempt 4 remains interrupted.

## Verified recovery and next checks — slides 17–19

Attempt 5 used unchanged source. Marker completion at 08:15:46.682852 UTC
preceded replica sync at 08:16:23 UTC. Native activation returned AVAILABLE
with one verified boot member, and the private temporary guest attached that
exact boot volume. Run Command returned the exact source marker at 08:21:30
UTC. All three source samples were RUNNING, with no plugin mutation.

The original process exited 0 after exact cleanup at 08:29:21 UTC: initial and
final inventories both [], Terraform resources zero and source hashes unchanged.
B1 smoke and B2 full unit regression passed. E.1 B3 then passed original exit
0 with exact cleanup at 08:44:27 UTC. Fresh read-only preflight passed at
08:45:16 UTC; actual E.2 B3/live walkthrough started at 08:45:34 UTC. The handover record distinguishes technical rehearsal
from actual live review and records only feedback that occurs. Q&A closes the
presentation; no Product Owner satisfaction is invented.

## Final observed outcome

Final E.2 B3 exited 0 after exact cleanup at 09:04:59 UTC; source and recovered marker matched exactly, all three source samples were RUNNING, both inventories were [] and Terraform retained zero resources. All required A/B gates passed. The [handover](sprint_E.2_handover.md#remaining-native-presentation-check) records the current export native check as the resolved material acceptance gate. Earlier pending references describe historical snapshots; no Product Owner satisfaction is invented.

The final current PowerPoint export was opened and inspected natively after its last text revision. Slide 18 records the pre-closure live-review checkpoint; current lifecycle status is owned by the [closure summary](sprint_E.2_documentation.md), PLAN and board.
