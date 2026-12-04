# Sprint E.1 implementation

The [accepted design](sprint_E.1_design.md) owns the scope and test
specification for [PBI-030](../../BACKLOG.md#pbi-030-validate-the-disposable-private-landing-zone).
The [operator guide](user_manual.md) describes the fixture and procedure.
The [test record](sprint_E.1_tests.md) reports the evidence.

Preflight verifies any active zone covering the child. Terraform
preserves that zone and its recipe, and provisions a disposable zone
before the isolated VCN when the child is uncovered.
Both private subnets prohibit public IPs, and the smoke VM has zero
ingress. A disposable service gateway and scoped instance policy
support OCI Compute Run Command. The [Terraform root](../../infra/lab/main.tf)
owns all of these resources.

The [runner](../../tests/integration/run-e1.sh) checks the zone and
tests public-subnet denial when that policy applies. It inspects the verified smoke VM VNIC,
compares a synthetic command result and verifies full teardown. Its
saved-plan validator permits only landing-zone addresses and
requires recovery resources to be disabled.

The [preserved prototype design](sprint_E.1_deferred_failover_design.md),
[deferred recovery Terraform](../../infra/lab/recovery.tf) and
[deferred runner functions](deferred_failover_draft.sh) provide inputs
for E.2 storage validation and E.3 FSDR validation. They have no live
entry point through the E.1 runner.
