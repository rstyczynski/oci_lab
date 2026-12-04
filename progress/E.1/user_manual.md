# E.1 prototype operator guide

Follow the [E.1 live walkthrough](sprint_E.1_increment_demo.md) to
provision the landing zone, verify a guest response, and confirm teardown.

Use the [accepted E.1 design](sprint_E.1_design.md) for the architecture and
scope, the [test profile](../../docs/test-profile.md) for the quality gates,
and the [test record](sprint_E.1_tests.md) for observed results. The
[accepted handover](sprint_E.1_handover.md) records the live verification
of this disposable OCI experiment.

## Prepare the fixture

Run from a host with Terraform 1.16.1, OCI CLI 3.63.0, Bash, jq, Python
3.10 or later, and Git. Configure the `ocs1` API-key profile in
`~/.oci/config`. Ask the administrator to reserve a disposable child directly
under `rstyczynski`, with no subcompartments or unrelated resources. Reserve the child exclusively for the smoke attempt.

Use a supported Oracle Linux image with Oracle Cloud Agent. The runner
checks the OCI API with `ocs1`. Terraform creates a service gateway,
zero-ingress security rules and a self-scoped guest agent policy inside the
child. The operator principal needs permission to manage Run Command
requests, and Terraform needs permission to create the disposable policy.
Confirm compute capacity and quotas before a live run.
[OCI Run Command](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm) ·
[OCI Run Command IAM](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/instances.htm#instances__run_command).

Create an approved JSON fixture outside the checkout. The sample values
below are illustrative placeholders. Use the actual compartment, tenancy,
image, AD names, isolated network allocation, cost estimate, and
existing local paths. The two workload subnets and public probe CIDR must
be nonoverlapping parts of the VCN CIDR. Keep the fixture and evidence
private. The runner sends synthetic marker content through Run Command.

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

Estimate the cost per attempt before authorizing it. Account for compute
hours and boot storage during the smoke check. The values in
the example do not represent a cost or capacity measurement.

## Check the live prerequisites

The runner's preflight mode validates the local fixture.
It uses OCI CLI reads to verify compartment lineage, the AD pair, Cloud
Guard configuration and covering zone, the OCI services destination, image-shape
availability, initial inventory and Run Command API visibility. It generates an input file for inspection in the evidence
directory. Passing preflight establishes configuration visibility.
Live provisioning and guest command execution still need their own checks. Set
`E1_FIXTURE` to the approved fixture's absolute path before running.

```bash
cd "$(git rev-parse --show-toplevel)"
bash tests/integration/run-e1.sh --fixture "$E1_FIXTURE" --preflight
```

Expect a printed evidence directory and a final `preflight-verified` stage
if the inputs and discovery checks pass.

## Run the landing-zone smoke check

After authorizing the live scope and cost, run the landing-zone runner
from the same shell. It applies a validated plan for the disposable
private networking, service gateway and one Linux VM. A disposable
Security Zone is included when preflight finds no covering zone. The
runner records public-subnet denial when the policy applies, inspects the VM's VNIC and
runs a synthetic command through OCI Compute Run Command. It then
destroys the run-owned infrastructure and verifies the starting baseline.

```bash
bash tests/integration/run-e1.sh --fixture "$E1_FIXTURE"
```

A successful run reaches `smoke-verified` and `cleanup-verified`. Inspect
`zone.json`, `recipe.json`, `probe-error.log`, `primary-vnics.json`,
`smoke-execution.json`, `smoke-output`, `initial.json` and `final.json`
in the printed evidence directory.

## Recover from an interrupted or failed run

The runner exits nonzero and prints the retained evidence directory.
Review `stages.log`, saved plans and OCI responses for the last operation.
If a plan execution may still be active or ownership is uncertain,
reconcile using the recorded OCI IDs and the run's Terraform state with
the sandbox administrator. The runner retains state and residual resource
identities outside Git. Start another attempt only after the dedicated child
returns to its starting baseline and the previous runner has released its lock.
