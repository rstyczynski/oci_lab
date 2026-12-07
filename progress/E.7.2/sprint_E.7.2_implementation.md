# E.7.2 implementation

Implemented the [accepted design](sprint_E.7.2_design.md) for [BUG-025](../../BUGS.md#bug-025) under existing PBI-037. The new [observer adapter](../../infra/lab/marker_checkpoint.py) retains full first accepted source object/body and original run/guest/AD/bytes/boundary context in first-source-proof.json. Exclusive writes and fsync preserve it across later observations and fresh-process resumes. Conflicting derivatives, changed context and missing original proof with derivatives fail closed. Partial records fail closed rather than silently selecting a later report.

The [current walkthrough](sprint_E.7.2_increment_demo.md) searches from the original pre-provisioning boundary, pins the earliest valid source report, reuses the retained original, then polls the unchanged native replica state/sync condition. It separately verifies fresh reports and exact local bytes from the actual drill guest. The publisher, Terraform topology, native FSDR transition commands and exact cleanup are unchanged. The retained object timestamp conservatively follows the durable write; it is not the measured filesystem write instant.

The [unattended runner](../../infra/lab/unattended-drill.sh) now extracts the six current stages and preserves the initial boundary instead of replacing it after provisioning. All six extracted blocks pass Bash syntax preflight. Historical walkthroughs and native evidence are untouched by this sprint.

## YOLO decisions

Keep this small observer adapter as an Elaboration prototype supporting evidence retention; no replacement lifecycle manager or guest schema change. Use five focused new-work unit tests and the direct synthetic demo, with no cloud rerun or regression, as selected by PLAN/P2.2. Fail closed on interrupted/corrupt original evidence; recover the original protected record or begin a genuinely new authorized run. [Tests](sprint_E.7.2_tests.md) owns outcomes; [assessment](sprint_E.7.2_validation_assessment.md) owns conclusions and limits. [Audit](sprint_E.7.2_documentation_audit.md) owns pre-commit reconciliation.
