# Sprint E.1 test record

## Qualification outcome

PBI-030's disposable private landing zone passed the live integration,
regression and handover checks on 2026-12-04. OCI confirmed both
subnets prohibited public IP assignment and the smoke VM had one
primary VNIC with no public IP or IPv6 addresses. The VM returned the
exact synthetic Run Command marker. Teardown removed eight run-owned
resources, restored the empty starting inventory and preserved the
inherited Assurance Security Zone and its recipe policy IDs. Live
public-subnet denial did not apply because that recipe lacked the rule.
The disposable-zone configuration was checked with Terraform mocks
and a provider-generated plan. [Backlog item](../../BACKLOG.md#pbi-030-validate-the-disposable-private-landing-zone) ·
[Live handover and acceptance](sprint_E.1_handover.md).

The accepted design owns the test cases and the project test profile
owns the native commands. This record covers the landing zone delivered
at E.1 closure, commit `19e4a8e`. The gates ran on 2026-12-04 with
Terraform 1.16.1, OCI provider 9.15.0 and OCI CLI 3.63.0 available.
The live checks used the dedicated Frankfurt child compartment and
its inherited Assurance zone. [Accepted test specification](sprint_E.1_design.md#test-specification) ·
[Test profile](../../docs/test-profile.md) · [Operator guide](user_manual.md).

## Results by accepted test case

**SM-1 — Smoke passed.** The regression smoke script initialized the
pinned provider, checked Terraform formatting and validation, verified
shell syntax and exercised runner help.
[B1 smoke log](tests/test_run_B1_smoke_20261204_184610.log).

**UT-1 — Terraform plan and policy checks passed.** Five mock cases
covered the private topology with recovery disabled, rejection of
duplicate availability domains, rejection of a public workload, a
missing compute exposure policy, and preservation of an existing
zone. Both disposable-zone and existing-zone saved-plan variants
passed the guard as recorded below. [B2 unit log](tests/test_run_B2_unit_20261204_184610.log) ·
[Zone handling and plan checks](#first-live-attempt-and-correction).

**UT-2 — Guard and lifecycle checks passed.** The Python cleanup
tests accepted an owned destroy plan and rejected altered resource
identity, scope or action. The Bash checks covered residual inventory,
zone discovery, and Run Command target identity and exact output.
The same Python suite also ran two retained prototype checks for
replica freshness and standby membership using synthetic inputs.
[B2 unit log](tests/test_run_B2_unit_20261204_184610.log).

**IT-1 — Live integration passed.** The runner verified the active
zone, private subnets, VNIC and exact guest response, then verified
empty Terraform state and an OCI inventory matching the baseline.
The logs record `subnet-denial-policy-absent` for the inherited
recipe. [A3 integration log](tests/test_run_A3_integration_20261204_184033.log) ·
[B3 regression log](tests/test_run_B3_integration_20261204_184634.log) ·
[Handover log](tests/e1_live_handover_20261204.log).

## Phase A implementation gates

The indexed A1 smoke and A2 unit logs are from the earlier cross-AD
prototype. A1 exercised the earlier runner interface and A2 recorded
three Terraform and five Python cases. The accepted landing-zone
scope is covered by the B1 and B2 results above. A3 is the revised
live landing-zone attempt and passed at 18:45 UTC. It exercised the
same single-attempt runner path documented for B3. [Earlier prototype
logs](#artifacts) · [A3 integration log](tests/test_run_A3_integration_20261204_184033.log).

## Phase B regression groups

The three groups below cover the E.1 entries in
`tests/manifests/component_oci_lab.manifest` at commit `19e4a8e`.
B3 repeated the A3 landing-zone assertions in a separate deployment
from the empty baseline.
[Closure audit and native commands](sprint_E.1_documentation_audit.md#closure-review-on-2026-12-04).

**B1 — Build and smoke.** Run `bash tests/smoke/test_e1.sh` from the
repository root. This selects provider initialization, formatting,
validation, shell syntax and runner help. Passed.
[B1 log](tests/test_run_B1_smoke_20261204_184610.log).

**B2 — Offline unit and lifecycle.** Use the Terraform selector
`terraform -chdir=infra/lab test -filter=tests/unit.tftest.hcl -no-color`,
the Python suite `python3 -B tests/unit/test_e1_guard.py` and the
Bash suite `bash tests/unit/test_e1_lifecycle.sh`. This group covers
the private topology and policy configuration, scope guards and
synthetic lifecycle checks. Five Terraform cases, four Python cases
and the Bash lifecycle checks passed.
[B2 log](tests/test_run_B2_unit_20261204_184610.log).

**B3 — Live landing-zone regression.** Use one authorized attempt
with `bash tests/integration/run-e1.sh --fixture "$E1_FIXTURE"` and the
approved Frankfurt child fixture. This group covers the active
Security Zone, both private subnets, the VM VNIC, exact guest marker
and teardown. It passed at 18:51 UTC with the public-subnet denial
assertion inapplicable to the inherited recipe.
[B3 log](tests/test_run_B3_integration_20261204_184634.log).

## First live attempt and correction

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

## Live handover

The [handover record](sprint_E.1_handover.md) covers the 4 December live
demonstration. The [live result log](tests/e1_live_handover_20261204.log)
records the actual guest response, verified teardown and inherited zone
check for that run.

## Historical checks before closure

These observations describe earlier implementation stages. The
pending items and earlier test requirements below reflect those
stages. The accepted landing-zone results are recorded above.

### Landing-zone scope before the inherited-zone correction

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

### Run Command revision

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

### Security Zone public-exposure enforcement

The `ocs1` catalog returned an active Oracle policy named
`deny public_exposure_of_security_zone_instances`. Its description
covers public IP assignment, public subnet placement and public VNIC
attachments. The custom recipe now requires this policy and the three
existing public-access policies. The provider-generated plan passed
with the policy present and failed the scope check after removal.
Terraform's four mock tests passed, including rejection of a fixture
with the direct public-exposure policy missing. The live public-subnet
denial and guest VNIC inspections remain pending.

### Initial cross-AD prototype checks

#### A1 smoke

Passed. `bash tests/smoke/test_e1.sh` initialized the signed provider from
the locked version, checked Terraform formatting, validated the
configuration, checked both integration scripts for shell syntax and
verified the runner's command-line help.

#### A2 unit

Passed. The native Terraform mock suite passed three cases covering private
cross-AD topology, a rejected same-AD input and a rejected public-workload
setting. Five Python unit cases covered replica freshness, SSH host identity,
unique standby membership, cleanup-plan scope and altered resource identity.
The Bash test checked execution timeout and residual inventory handling.

A provider-generated Terraform saved plan with synthetic inputs also
passed the scope validator. The validator rejected the same JSON after the
primary public-IP flag was changed. The plan was generated in a temporary
directory without applying it.

#### Initial preflight and integration status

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

- [Earlier prototype A1 smoke log](tests/test_run_A1_smoke_20261204_165040.log)
- [Earlier prototype A2 unit log](tests/test_run_A2_unit_20261204_165040.log)
- [Earlier prototype saved-plan scope check](tests/saved_plan_guard_20261204_165040.log)
- [A3 live integration log](tests/test_run_A3_integration_20261204_184033.log)
- [B1 smoke regression log](tests/test_run_B1_smoke_20261204_184610.log)
- [B2 unit regression log](tests/test_run_B2_unit_20261204_184610.log)
- [B3 live integration regression log](tests/test_run_B3_integration_20261204_184634.log)
- [Live handover results](tests/e1_live_handover_20261204.log)
