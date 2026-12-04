# Sprint E.1 test record

The [accepted design](sprint_E.1_design.md#test-specification) owns the
test cases. The [test profile](../../docs/test-profile.md) owns the native
commands. The local gates below ran on 2026-12-04 with Terraform 1.16.1,
OCI provider 9.15.0 and OCI CLI 3.63.0 available.

## Live attempt and existing Security Zone handling

The first live attempt on 2026-12-04 stopped at zone creation. OCI
reported that an Assurance Security Zone already applied to the
compartment. Automatic cleanup removed the run-owned recipe and IAM
policy and restored the empty baseline. Read-only inspection verified
that the child inherits the active Assurance Managed Security Zone.
Its recipe lists the weak load-balancer SSL control.

The Product Owner approved using an existing zone when it covers the
child. The revised runner leaves that zone and its recipe outside
Terraform state. It records public-subnet denial as applicable when
the active recipe includes that policy. Private subnet settings and
the zero-public-IP VM check apply in both modes. Five Terraform mock
cases passed, including existing-zone protection. Both native plan
variants passed the saved-plan validator.

The revised live integration attempt passed at 18:45 UTC. OCI reported
one primary VNIC with no public IP and no IPv6 addresses. Run Command
returned exit code 0 and exactly the expected synthetic text. The
Assurance recipe lacked the public-subnet control, so the runner
recorded that observation in place of a denial. Terraform destroyed all
eight run-owned resources and the starting and ending inventories were
empty. The existing zone and recipe policy IDs matched after teardown.
[Live integration log](tests/test_run_A3_integration_20261204_184033.log).

## Landing-zone regression

The regression sequence passed on 2026-12-04. B1 validated build and
shell syntax. B2 passed five Terraform mock tests, four Python unit
tests and the Bash lifecycle checks. B3 repeated the live deployment
from an empty baseline and reached cleanup verification at 18:51 UTC.
The VM had zero public IP addresses, OCI Run Command returned the
exact synthetic output, and teardown removed all eight run-owned
resources. The Assurance zone was active and its recipe policy IDs
matched after teardown.
[B1 smoke](tests/test_run_B1_smoke_20261204_184610.log) ·
[B2 unit](tests/test_run_B2_unit_20261204_184610.log) ·
[B3 live integration](tests/test_run_B3_integration_20261204_184634.log).

## Live handover

The [handover record](sprint_E.1_handover.md) covers the 4 December live
demonstration. The [live result log](tests/e1_live_handover_20261204.log)
records the actual guest response, verified teardown and inherited zone
check for that run.

## Current landing-zone scope

The Product Owner chose the disposable landing zone plus one private VM
smoke check. Terraform validation, four native mock cases, Python scope
checks, Bash lifecycle checks and shell syntax passed. The
provider-generated plan contained ten landing-zone resources, including
exactly one VM and the Security Zone. The validator rejected the same
plan with the recovery flag enabled.

Read-only `ocs1` preflight exited successfully at `preflight-verified`
at 18:29 UTC on 2026-12-04. It resolved the four required active Oracle
policies, checked the child inventory and verified Compute Run Command
API listing access. The live result for the revised zone handling is
recorded above. The previous cross-AD prototype checks below
remain historical evidence for the storage and FSDR work now assigned
to E.2 and E.3.

## Run Command revision

The revised topology passed Terraform validation, three Terraform mock
tests, four Python unit tests, shell syntax and the lifecycle tests. The
lifecycle tests verified command targeting and exact output using
synthetic service responses. The saved-plan validator accepted the new
provider plan and rejected a modified copy containing an ingress rule.

Read-only preflight with `ocs1` exited successfully at
`preflight-verified` at 18:20 UTC on 2026-12-04. It verified the empty
child, regional OCI service destination and Run Command listing access.
Agent delivery, IAM policy application, actual command execution on each
VM and the two live failovers remain pending.

## Security Zone public-exposure enforcement

The `ocs1` catalog returned an active Oracle policy named
`deny public_exposure_of_security_zone_instances`. Its description
covers public IP assignment, public subnet placement and public VNIC
attachments. The custom recipe now requires this policy and the three
existing public-access policies. The provider-generated plan passed
with the policy present and failed the scope check after removal.
Terraform's four mock tests passed, including rejection of a fixture
with the direct public-exposure policy missing. The live public-subnet
denial and guest VNIC inspections remain pending.

## Initial prototype checks

## A1 smoke

Passed. `bash tests/smoke/test_e1.sh` initialized the signed provider from
the locked version, checked Terraform formatting, validated the
configuration, checked both integration scripts for shell syntax and
verified the runner's command-line help.

## A2 unit

Passed. The native Terraform mock suite passed three cases covering private
cross-AD topology, a rejected same-AD input and a rejected public-workload
setting. Five Python unit cases covered replica freshness, SSH host identity,
unique standby membership, cleanup-plan scope and altered resource identity.
The Bash test checked execution timeout and residual inventory handling.

A provider-generated Terraform saved plan with synthetic inputs also
passed the scope validator. The validator rejected the same JSON after the
primary public-IP flag was changed. The plan was generated in a temporary
directory without applying it.

## Initial preflight and integration status

Pending. Read-only calls showed active `ocs1` access, the
tenancy-level `rstyczynski` parent, three Frankfurt availability domains,
Cloud Guard enabled with Frankfurt as its reporting region, and all three
required Security Zone policy names in the catalog. Following the Product
Owner's provisioning request, `ocs1` created the active
`oci-lab-e1-disposable` child under `rstyczynski`. Live read-only preflight
confirmed the empty child inventory and Oracle Linux 9 image compatibility
with E5 Flex in Frankfurt AD-1 and AD-2. The protected fixture and raw
evidence are outside Git. Preflight ended at `preflight-route-pending`
while awaiting the approved DRG and route CIDRs.

IT-1 requires two successful unattended attempts with verified cleanup
after each. IT-2 is the optional console trigger exercise. The private
route check, OCI applies, Security Zone negative control, replication,
stop, failover, guest recovery and cleanup remain pending. The formal regression
gates follow A3. The [operating guide](user_manual.md) specifies how to
run the checks once the fixture is available.

## Artifacts

- [A1 smoke log](tests/test_run_A1_smoke_20261204_165040.log)
- [A2 unit log](tests/test_run_A2_unit_20261204_165040.log)
- [Saved-plan scope check](tests/saved_plan_guard_20261204_165040.log)
- [A3 live integration log](tests/test_run_A3_integration_20261204_184033.log)
- [B1 smoke regression log](tests/test_run_B1_smoke_20261204_184610.log)
- [B2 unit regression log](tests/test_run_B2_unit_20261204_184610.log)
- [B3 live integration regression log](tests/test_run_B3_integration_20261204_184634.log)
- [Live handover results](tests/e1_live_handover_20261204.log)
