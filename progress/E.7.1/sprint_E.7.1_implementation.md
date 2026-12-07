# Sprint E.7.1 — Implementation

## PBI-037

The [accepted design](sprint_E.7.1_design.md) delivers a documentation/experiment increment. The [walkthrough](sprint_E.7.1_increment_demo.md) consolidates the qualified E.7 native sequence from sixteen stages into six. It removes historical comparison and auxiliary testing directions and retains every original create/destroy scope, private-placement, native state, exact proof and inventory guard. Terraform and publisher implementation are unchanged. [Manual](user_manual.md) owns operating boundaries; [results](sprint_E.7.1_tests.md) owns live acceptance.

A runtime fixture passes approved child/AD/image/CIDR and service inputs to Terraform through lab.tfvars.json. `enable_marker_publisher:true` enables the existing guest service. The source reads/writes its local marker and publishes a create-only report; the replicated service on the drill guest reads its own boot volume. The native CLI observer decodes marker_base64 and compares the exact expected bytes together with run, VM/AD and timestamps. Native ownership discovery and private VNIC checks precede acceptance. A missing/stale/mismatched report fails without changing marker data or widening permission.

The reused code artifacts are the [Terraform topology](../../infra/lab/main.tf),
[recovery configuration](../../infra/lab/recovery.tf),
[marker configuration](../../infra/lab/marker.tf),
[guest publisher](../../infra/lab/marker_publisher.py) and
[startup script](../../infra/lab/marker-start.sh). The native `lab` output supplies
primary_id, primary_subnet_id, standby_subnet_id, volume_group_id, replica_id,
primary_group_id, standby_group_id and bucket_name to the visible commands.
The private rehearsal recorder reuses the
[qualified sequencer](../../infra/lab/unattended-drill.sh) with this sprint's
source path and six stages, retaining its stop/checkpoint behavior.

## YOLO Mode Decisions

Reuse the qualified recorder privately for this one experiment, pointing it at the six current walkthrough blocks. It syntax-checks, sources them in order, saves scalar/function checkpoints and stops on failure. It does not replace FSDR orchestration and is not a new supported product tool. Its protected path is retained in the local locator `oci-e71-native.path`; the runner directory's demo.path locates raw evidence after stage 1. Before stage 1 completes, block-01.log records that path. Settings/credentials/raw responses are excluded from Git.

The only polling refinement records replica-wait start/end and each observed lifecycle/last-sync timestamp, checking stable identity once. The existing timeout is unchanged. This explains readiness without introducing diagnostic suites or repeated cloud experiments. The fresh experiment passed with original exit 0, both exact local reports, restored protection and exact teardown; no earlier E.7 result counts as E.7.1 acceptance. See the [native receipt](tests/native_run_receipt.json). This prototype is not production-ready. Commits wait for the completed increment and P8 audit; no push is authorized.

## Post-experiment defect registration

[BUG-025](../../BUGS.md#bug-025) is the open checkpoint-selection defect found
in E.7.1 and assigned directly to E.7.2 under affected PBI-037. One original
marker write remains sufficient. Root BUGS.md owns its status and assignment;
the old sprint-local identifier is only a historical alias. No fix, further
cloud execution or measured time saving is claimed by this registration.
