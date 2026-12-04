# E.1 live handover

The [walkthrough](sprint_E.1_increment_demo.md) and its
[PowerPoint companion](sprint_E.1_increment_demo.pptx) show how to
provision the disposable landing zone, confirm the guest can execute
a command, and verify teardown.

## Live demonstration on 4 December 2026

Preflight started at 20:12 Warsaw time. Using `ocs1` in Frankfurt, the
runner confirmed the empty `oci-lab-e1-disposable` child below
`rstyczynski` and discovered the inherited Assurance Managed Security Zone.
The [test record](sprint_E.1_tests.md) includes the rehearsal, regression
results and the earlier attempt in which OCI rejected creation of a
second zone.

| Step | Observed result |
|---|---|
| Landing zone | Terraform provisioned the VCN, two private subnets, route table, security list, service gateway, IAM policy and one VM. OCI confirmed that both subnets prohibit public IP assignment. |
| VM smoke check | OCI reported the guest running in Frankfurt AD-1 with one primary VNIC, no public IP and no IPv6 addresses. Compute Run Command succeeded with exit code 0 and returned the exact run-specific synthetic marker. |
| Teardown | Terraform destroyed eight lab-owned resources. At 20:17:51 Warsaw time, the OCI inventory matched the empty baseline. The disposable child remains available for another run. The inherited Assurance zone remained active with the same recipe and policy IDs. |

[Live stage and result log](tests/e1_live_handover_20261204.log).
The protected evidence directory holds the raw OCI responses and plans.

The inherited recipe lacks public-subnet denial. The runner verified
private subnet configuration and the live VNIC. The disposable-zone
plan is covered by the Terraform mock tests.

## Product Owner review

On 2026-12-04 the Product Owner accepted the live handover for
[PBI-030](../../BACKLOG.md#pbi-030-validate-the-disposable-private-landing-zone)
and directed closure of E.1. The
[closure summary](sprint_E.1_documentation.md) records the disposition.

[E.2](../../PLAN.md#sprint-e2---validate-cross-ad-volume-group-replication-and-activation)
is the next planned sprint. It validates cross-AD volume group
replication, native activation and marker recovery.
