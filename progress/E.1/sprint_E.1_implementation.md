# Sprint E.1 implementation

## PBI-030 — Validate the disposable private landing zone

E.1 implemented an isolated OCI landing zone in Frankfurt and ran one
Linux VM entirely on private networking. This Elaboration prototype
established the network and policy baseline for later recovery
experiments. The implementation below describes the E.1 closure
baseline at commit `19e4a8e`. [Backlog item](../../BACKLOG.md#pbi-030-validate-the-disposable-private-landing-zone) ·
[Accepted design](sprint_E.1_design.md).

### Compartment and ownership

The landing zone occupies the dedicated child compartment
`oci-lab-e1-disposable` under `rstyczynski`. The child is reserved
for the experiment and starts with an empty lab inventory. It is the
boundary for the VCN, compute resources and the disposable guest
IAM policy. The child and the covering Assurance Security Zone on
the live tenancy were already in place. Terraform tracks the
resources it creates in per-run local state and marks them with the
`oci-lab-e1-run` tag. The child remains available for reuse after
teardown. [Accepted scope](sprint_E.1_design.md#scope-and-enforcement) ·
[Terraform resource ownership](../../infra/lab/main.tf) ·
[Live handover](sprint_E.1_handover.md).

### Private network and compute

The Terraform root creates an IPv4-only VCN and two private subnets in
different availability domains. The VCN uses private IPv4 address
space and each subnet has its own CIDR within it. Both subnets set
`prohibit_public_ip_on_vnic = true`. The primary subnet hosts one
flexible-shape VM launched from an Oracle Linux image, with
`assign_public_ip = false` on its primary VNIC. OCI provisions the
VM's boot volume from the image and Terraform exposes its ID as
`lab.boot_volume_id`. The standby subnet is empty and establishes
placement for later recovery work. Replication and failover are
deferred. [Terraform network and compute resources](../../infra/lab/main.tf) ·
[Terraform outputs](../../infra/lab/outputs.tf) ·
[Deferred failover design](sprint_E.1_deferred_failover_design.md).

Both subnets use the same route table and security list. The route
table's sole rule directs traffic for the regional Oracle Services
Network to the VCN's service gateway. The security list allows
stateful TCP 443 egress to that service destination and has zero
ingress rules. [Terraform route and security list](../../infra/lab/main.tf).

### Operator and guest access

The operator uses the existing OCI API-key profile to call the OCI
control plane. Cloud Guard calls use its reporting region and the
workload calls use the lab region. On the VM, Oracle Cloud Agent's
enabled Compute Run Command plugin communicates over HTTPS through
the primary subnet's service route and gateway. The VM depends on
the child-compartment IAM policy, which lets an instance use the
command-execution APIs for its own instance ID. This is the path
that lets the operator verify the guest with zero ingress to the VM.
The root pins Terraform 1.16.1 and the OCI provider 9.15.0.
[Terraform providers, VM and IAM policy](../../infra/lab/main.tf) ·
[Version constraints](../../infra/lab/versions.tf).

### Security Zone ownership and policy

The first live attempt found that an Assurance Managed Security Zone
already covered the child when OCI rejected creation of a second
zone. The Product Owner approved using an existing active zone. When
a zone covers the child, `create_security_zone` is set to `false` and
the existing zone and recipe stay outside the run's Terraform state.
For an uncovered child, the boolean defaults to `true`. Terraform
creates a disposable recipe and zone before the VCN. The recipe
includes Oracle controls for public compute exposure, public subnets,
public load balancers and public database access.

The inherited Assurance recipe lacked the public-subnet denial rule.
In that environment, the subnet settings and VM VNIC configuration
enforced private placement. A policy-level denial is exercised when the
active recipe includes the rule. The disposable-zone path was covered
by Terraform mocks and a provider-generated saved plan.
[Accepted scope and enforcement](sprint_E.1_design.md#scope-and-enforcement) ·
[Terraform zone and recipe](../../infra/lab/main.tf) ·
[Zone creation input](../../infra/lab/variables.tf) ·
[Test record](sprint_E.1_tests.md).

### Live validation and teardown

In the accepted live run, OCI reported both subnets with public IP
assignment prohibited. The running VM had one primary VNIC with a
private IPv4 address and zero public or IPv6 addresses. The enabled
agent used the regional service path and returned the exact synthetic
marker through Compute Run Command. This verified guest command
execution under the implemented network and IAM configuration.

Teardown removed the eight run-owned resources and restored the
starting inventory. The inherited zone remained active with the same
recipe and policy IDs. The runner checks that the destroy plan is
limited to resource identities owned by the run, then compares the
final OCI inventory with the baseline. An inventory mismatch fails
the attempt and leaves the resource evidence available for
reconciliation. The Product Owner accepted the live handover on
2026-12-04. [Lifecycle checks](../../tests/integration/e1_lifecycle.sh) ·
[Test record](sprint_E.1_tests.md) ·
[Live handover and teardown evidence](sprint_E.1_handover.md).

### Operating reference

Use the operator guide for the approved fixture, prerequisites, runner
commands, expected output and recovery steps. [Operator guide](user_manual.md).
