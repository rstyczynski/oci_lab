# Project test profile

Status: E.1 native build and test commands with accepted live results

This profile specifies the commands for the [E.1 candidate architecture](architecture.md)
and the acceptance checks for the [first release](srs.md#release-scope-and-acceptance).
The [accepted E.1 test specification](../progress/E.1/sprint_E.1_design.md#test-specification)
defines the cases, assertions and evidence for the sprint gates. The
[E.1 test record](../progress/E.1/sprint_E.1_tests.md) owns actual results.

## Toolchain and prerequisites

Use Terraform 1.16.1, the Oracle OCI provider 9.15.0, OCI CLI 3.63.0,
Bash, jq, Python 3.10 or later, and standard shell utilities.
`infra/lab/.terraform.lock.hcl` pins the provider and
`infra/lab/tests/unit.tftest.hcl` owns the provider-mock tests. The basic
build and smoke checks, and mock unit tests, require provider packages
and no OCI credentials.
[Oracle OCI provider release](https://github.com/oracle/terraform-provider-oci/releases/tag/v9.15.0) ·
[Terraform provider lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock) ·
[Terraform mock providers](https://developer.hashicorp.com/terraform/language/tests/mocking).

The [E.1 operating guide](../progress/E.1/user_manual.md) defines the fixture,
approved disposable child, service access and evidence handling. The runner
and Terraform configuration both select `ocs1`.

## Build, smoke and unit

Run these blocks in one Bash session from an OCI lab checkout. Initialize
with the backend disabled and the provider lock file read-only. Build
passes when the pinned provider initializes. Smoke passes when formatting
and validation pass. Unit uses `mock_provider "oci"` and plan-only runs
to verify distinct ADs, private subnet and VNIC settings, the required
Security Zone policy, and zero recovery resources in the E.1 plan. Cover a rejected same-AD input and a
rejected public workload setting in the unit fixture.
[Terraform init](https://developer.hashicorp.com/terraform/cli/commands/init) ·
[Terraform test filters](https://developer.hashicorp.com/terraform/cli/commands/test).

### Build

```bash
cd "$(git rev-parse --show-toplevel)"
TF_DATA_DIR="$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-tf.XXXXXX")"
export TF_DATA_DIR
terraform -chdir=infra/lab init -backend=false -input=false -lockfile=readonly
```

### Smoke

```bash
terraform -chdir=infra/lab fmt -check -recursive
terraform -chdir=infra/lab validate -no-color
```

### Unit

Terraform evaluates the topology with a mocked OCI provider. The Python and
Bash tests exercise scope validation, instance identity, command output
and residual inventory with synthetic inputs.

```bash
terraform -chdir=infra/lab test -filter=tests/unit.tftest.hcl -no-color
python3 -B tests/unit/test_e1_guard.py
bash tests/unit/test_e1_lifecycle.sh
```

## Integration

The [E.1 operator guide](../progress/E.1/user_manual.md) supplies the fixture
and command for one unattended landing-zone smoke attempt. The runner
checks the active Security Zone, public-subnet denial when configured,
private VNIC settings and exact Run Command output from one Linux VM.
It verifies teardown against the starting inventory. The
[accepted E.1 test specification](../progress/E.1/sprint_E.1_design.md#test-specification)
owns the gate's acceptance evidence.

## Regression and review

Use the build, smoke and unit commands above for affected changes.
Run the live smoke path when changes can affect policy, placement, guest access or cleanup. The sprint test record distinguishes local
validation from live evidence and tracks integration and regression.
