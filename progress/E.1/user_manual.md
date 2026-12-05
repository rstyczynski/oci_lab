# E.1 prototype operator guide

Use this guide to check whether the dedicated Frankfurt child is ready,
run one disposable private Linux VM, verify its guest response, and
confirm that teardown restored the starting inventory. Follow the
[E.1 live walkthrough](sprint_E.1_increment_demo.md) for the corresponding
demonstration and inspection commands.

Use the [accepted E.1 design](sprint_E.1_design.md) for the architecture and
scope, the [test profile](../../docs/test-profile.md) for the quality gates,
and the [test record](sprint_E.1_tests.md) for observed results. The
[accepted handover](sprint_E.1_handover.md) records the live verification
of this disposable OCI experiment.

## Prepare the fixture

Run from a checkout on a host with Terraform 1.16.1, OCI CLI 3.63.0,
Bash, jq, Python 3.10 or later, and Git. Configure the `ocs1` API-key
profile in `~/.oci/config` for the fixture's tenancy. Ask the administrator
to reserve an active child directly under `rstyczynski`, with no
subcompartments or unrelated resources. Reserve the child exclusively
for the smoke attempt. An active Security Zone may already cover it.

Use a supported Oracle Linux image with Oracle Cloud Agent. The runner
checks the OCI API with `ocs1`. Terraform creates a service gateway,
zero-ingress security rules and a self-scoped guest agent policy inside the
child. The operator principal needs read access for preflight, permission
to submit and inspect Run Command requests, and permission to create and
remove the disposable resources, including the IAM policy and, for an
uncovered child, the Security Zone and recipe.
Confirm compute capacity and quotas before a live run.
[OCI Run Command](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm) ·
[OCI Run Command IAM](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/instances.htm#instances__run_command).

Create an approved JSON fixture and an existing writable evidence
directory outside the checkout. Keep both private. Replace the sample
tenancy and compartment identifiers with those from the administrator's
reservation. Use the region's approved image and flexible shape, the two
actual availability domain names, and the tenancy's Cloud Guard reporting
region. Choose nonoverlapping ranges for both workload subnets and the
public probe inside the allocated private VCN range. The runner requires
all three ranges even if the probe is inapplicable. It sends a synthetic
marker through Run Command.

```json
{
  "tenancy_id": "ocid1.tenancy.oc1..replace",
  "parent_id": "ocid1.compartment.oc1..replace",
  "compartment_id": "ocid1.compartment.oc1..replace-with-approved-child",
  "region": "eu-frankfurt-1",
  "reporting_region": "eu-frankfurt-1",
  "primary_ad": "replace:EU-FRANKFURT-1-AD-1",
  "standby_ad": "replace:EU-FRANKFURT-1-AD-2",
  "image_id": "ocid1.image.oc1.eu-frankfurt-1.replace",
  "shape": "VM.Standard.E5.Flex",
  "ocpus": 1,
  "memory_in_gbs": 8,
  "vcn_cidr": "10.10.0.0/24",
  "primary_cidr": "10.10.0.0/27",
  "standby_cidr": "10.10.0.32/27",
  "probe_cidr": "10.10.0.64/27",
  "evidence_directory": "/private/path/to/e1-evidence",
  "guest_timeout": 600,
  "estimated_run_cost": 10,
  "cost_currency": "EUR"
}
```

Supply a positive per-attempt cost estimate in EUR or USD based on the
compute time and boot storage. The runner records that estimate. The
operator approves the live run separately. Set `guest_timeout` to an integer
from 1 through 14,400 seconds. It controls guest-result polling and
inventory reconciliation during teardown.

## Check the live prerequisites

Preflight validates the fixture and uses only OCI read operations. It
checks the compartment lineage and inventory, availability domains,
Cloud Guard and covering zone, image and shape, regional service
destination, and Run Command API visibility. It writes the starting
inventory and derived Terraform inputs to a new run directory. Enter
the fixture's absolute path when prompted. Keep this Bash session for
the live step.

```bash
cd "$(git rev-parse --show-toplevel)"
read -r -p 'Absolute E.1 fixture path: ' E1_FIXTURE
bash tests/integration/run-e1.sh --fixture "$E1_FIXTURE" --preflight
```

Expect `E.1 evidence: <directory>`, the `preflight-verified` stage, and
exit status zero. Review `initial.json` for the starting inventory
and `terraform.tfvars.json` for the selected child and zone setting.
When a zone already covers the child, `existing-zone.json` records it
and `create_security_zone` is false. Otherwise it is true. Preflight
qualifies input and service visibility. The live attempt verifies
resource creation, guest execution and teardown.

## Run the landing-zone smoke check

After approving the live scope and cost, use the same shell. The runner
creates a fresh evidence directory and repeats preflight before applying
a checked Terraform plan. It creates private networking, a service
gateway, the guest IAM policy and one Linux VM in the child. It creates
a disposable zone and recipe for an uncovered child. A covering zone
and its recipe stay outside the run's Terraform state. The runner tests
subnet denial when applicable, checks the VM and its guest response,
then removes run-owned infrastructure and verifies the starting
inventory. The child remains available for reuse.

```bash
bash tests/integration/run-e1.sh --fixture "$E1_FIXTURE"
```

### Verify the live result

Expect exit status zero after `smoke-verified` and `cleanup-verified`.
Use the evidence directory printed by the live attempt.

1. In `zone.json`, check that the zone is active and covers the child.
   The recipe ID should match `recipe.json`. If the recipe includes the
   public-subnet denial rule, check for `subnet-denial-verified` in
   `stages.log` and a policy-specific rejection in `probe-error.log`.
   If the rule is absent, expect `subnet-denial-policy-absent`.
2. In both branches, check that `primary-subnet.json` and
   `standby-subnet.json` have `prohibit-public-ip-on-vnic` set to true.
   Check `primary-vnics.json` for one primary VNIC in the intended
   subnet with a private IPv4 address and zero public or IPv6 addresses.
3. Check `smoke-execution.json` for `SUCCEEDED` and exit code zero.
   Use the walkthrough's comparison to check that `smoke-output`
   matches `smoke-expected` byte for byte.
4. After `cleanup-verified`, check `teardown.log` and confirm
   `initial.json` and `final.json` match. The runner checks that
   Terraform state has no remaining resources before verifying inventory.

The handover exercised the inherited Assurance zone, whose recipe
omitted the public-subnet denial rule. The disposable-zone
configuration was checked with mocks and a saved plan. The
policy-specific denial branch has no recorded live result.
[Inspection commands](sprint_E.1_increment_demo.md#2-verify-the-run-command-smoke-response) ·
[Teardown verification](sprint_E.1_increment_demo.md#3-verify-teardown) ·
[Test evidence](sprint_E.1_tests.md#results-by-accepted-test-case).

## Recover from an interrupted or failed run

If the runner rejects the fixture or cannot acquire the child lock,
use the terminal error to resolve the problem. These checks occur
before the run evidence directory is created. For a failure during
preflight or plan validation, inspect the terminal error, `stages.log`
and any saved plan output. The apply begins after plan validation.

If a failure occurs once apply may have started and before normal
cleanup starts, the runner attempts cleanup on exit. Check
`failure-cleanup.log` for `cleanup-verified` and compare the two
inventory files. The attempt still exits nonzero. If OCI unexpectedly
accepts the public-subnet probe, the runner fails the attempt and
saves its ID in `probe.id` when it can verify ownership. Cleanup uses
that ID to remove the probe before destroying Terraform-owned resources.

If cleanup fails after it starts, the runner reports
`Cleanup requires reconciliation before another run.` A forced
termination can interrupt cleanup and leave the lock directory
`.e1-<child OCID>` under the fixture's evidence directory. With the
sandbox administrator, confirm the previous runner and Terraform
process have stopped. Reconcile the OCI resource IDs against
`terraform.tfstate`, the retained plans, and the latest inventory or OCI
responses available. Restore the starting inventory while preserving
pre-existing resources. Resolve any stale lock after confirming it has
no active owner. Start another attempt only once the baseline and lock
are clear.
