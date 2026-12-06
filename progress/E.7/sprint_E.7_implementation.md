# Sprint E.7 — Implementation

## PBI-037

Status: tested

The accepted [design](sprint_E.7_design.md) is implemented as an opt-in architectural prototype in [marker.tf](../../infra/lab/marker.tf), [marker_publisher.py](../../infra/lab/marker_publisher.py) and [marker-start.sh](../../infra/lab/marker-start.sh). `enable_marker_publisher` defaults to false. When enabled, the existing instance receives cloud-init metadata, a root-only settings file, publisher and enabled systemd service. The existing policy adds only scoped OBJECT_CREATE for instance principals, the approved child, run bucket and proof prefix. Source seeding is AD-restricted and fsynced. The inherited service reads its local file afresh and uses OCI SDK instance principals and create-only PutObject. Missing local data in the standby fails closed.

[The 16-stage walkthrough](sprint_E.7_increment_demo.md) supplies native Terraform provisioning, guest proof observation, FSDR Start/Stop Drill/prechecks, native resource inspection, archival and exact teardown. A visible native CLI polling function lists/gets proof objects and inline Python compares expected bytes, current identity and freshness. It performs no lifecycle operation. [unattended-drill.sh](../../infra/lab/unattended-drill.sh) extracts those exact stages, verifies syntax, runs them sequentially and checkpoints protected context; FSDR remains the orchestration service.

[The read-only qualifier](../../tests/integration/drill_evidence.py) validates native plan/execution ownership and correlation, active/drill group states, exact source/drill reports, replica freshness, private placement, removed temporary resources, restored readiness, native logs/proof archive byte counts and exact empty teardown. [Unit tests](../../tests/unit/test_marker_reports.py) exercise local seeding and report corruption. The existing recovery Terraform test file adds an opt-in policy/metadata check. [Tests](sprint_E.7_tests.md) owns actual qualification; implementation existence is not cloud acceptance.

## YOLO Mode Decisions

Use the approved Oracle Linux 9 image's native OCI SDK package when no installed interpreter imports OCI. No API credentials, public address or public-network dependency is embedded in the publisher. Keep native logs and marker proof archives separate. Stop the remaining source before final bucket listing so publication cannot race deletion. Preserve the same scope, run tag, state and lock through recovery. Initial design red test failed because the publisher module did not yet exist; later local tests passed. No earlier sprint artifacts were edited by this execution. The completion commit includes only the completed E.7 increment and its attributable shared changes after P8; no remote push.

## Qualification and retention

Live qualification passed, including six actual-proof corruption rejections. This is an Elaboration experiment, not a production-ready monitoring agent. The report's declared identity is trusted guest code correlated against independent Compute discovery, rather than a separate attestation system. Publication and polling delay do not establish continuous application availability. Human usability and Product Owner reactions require actual observations. Do not treat passing offline checks as a live outcome.
