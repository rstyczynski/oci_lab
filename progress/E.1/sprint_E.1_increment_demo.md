# E.1 live increment walkthrough

E.1 gives an engineer a disposable private OCI landing zone before
storage recovery is introduced. This walkthrough runs the actual E.1
runner, verifies a guest response from one private Linux VM, and checks
that teardown restores the starting inventory. It demonstrates
[PBI-030](../../BACKLOG.md#pbi-030-validate-the-disposable-private-landing-zone)
and the [isolation and access requirement](../../docs/srs.md#non-functional-requirements).
The [PowerPoint companion](sprint_E.1_increment_demo.pptx) follows the
same stages. The [operator guide](user_manual.md) describes the fixture
contract and failure recovery.

## Starting state and prerequisites

The live fixture uses `ocs1` in Frankfurt and the disposable child
`oci-lab-e1-disposable` under `rstyczynski`. At start the child has
zero lab resources and inherits the active Assurance Managed Security
Zone. Keep the fixture and raw evidence outside Git. Set up the
[fixture and tools](user_manual.md#prepare-the-fixture) before starting.
This is one real OCI VM running a command with synthetic content.

The runner has two zone paths. It reuses an active zone already covering
the child, or provisions a disposable zone for an uncovered child. The
live fixture exercises reuse. Both paths use private subnets and a VM
with zero public IP addresses. The repository's native Terraform mock
suite covers the disposable-zone plan.

## 1. Provision and inspect the private landing zone

**Slides 3–5.** The runner uses `ocs1` to check the child, inventory
and effective zone. It validates one saved Terraform plan, applies it
inside the child and writes the OCI subnet and VM results, plus the
zone and recipe, to the displayed evidence directory. Enter the absolute
path to the staged fixture when Bash prompts for it.

```bash
cd "$(git rev-parse --show-toplevel)"
read -r -p 'Absolute E.1 fixture path: ' E1_FIXTURE
bash tests/integration/run-e1.sh --fixture "$E1_FIXTURE"
```

As the runner continues in Terminal A, use Terminal B for inspection.
Enter the evidence path printed by the runner. Wait for the
`smoke-vm` stage before inspecting the subnet files.

```bash
read -r -p 'Evidence directory printed by the runner: ' E1_EVIDENCE
cat "$E1_EVIDENCE/stages.log"
jq '.data | {zone:."display-name",state:."lifecycle-state"}' "$E1_EVIDENCE/zone.json"
jq '.data | {subnet:."cidr-block",public_ip_prohibited:."prohibit-public-ip-on-vnic"}' \
  "$E1_EVIDENCE/primary-subnet.json" "$E1_EVIDENCE/standby-subnet.json"
jq '.data[] | {primary:."is-primary",has_public_ip:(."public-ip" != null),
  ipv6_addresses:(."ipv6-addresses" // [] | length)}' "$E1_EVIDENCE/primary-vnics.json"
```

Expect an active zone, both subnets prohibiting public IPs, and a single
primary VM VNIC with no public IPv4 address and zero IPv6 addresses. The
runner also checks that the VNIC uses the intended private subnet.

## 2. Verify the Run Command smoke response

**Slide 6.** The runner submits a short OCI Compute Run Command task
against the verified VM OCID. Oracle Cloud Agent returns a token unique
to this run. Once Terminal A prints `smoke-verified`, use the same
Terminal B session to check the guest exit code and exact output.

```bash
jq '.data | {state:."lifecycle-state",exit_code:.content."exit-code"}' \
  "$E1_EVIDENCE/smoke-execution.json"
printf 'Expected: '
cat "$E1_EVIDENCE/smoke-expected"
printf '\nActual:   '
cat "$E1_EVIDENCE/smoke-output"
printf '\n'
cmp "$E1_EVIDENCE/smoke-expected" "$E1_EVIDENCE/smoke-output" &&
  printf 'Exact match\n'
```

Expect `SUCCEEDED`, exit code `0`, and an exact match. This checks
guest command execution on a real VM using synthetic text.

## 3. Verify teardown

**Slide 7.** After the guest check the runner validates a destroy plan
against run-owned state, removes the lab resources, and polls OCI
inventory. Once Terminal A prints `cleanup-verified`, check the
inventory and Terraform result.

```bash
jq -n --slurpfile before "$E1_EVIDENCE/initial.json" \
  --slurpfile after "$E1_EVIDENCE/final.json" \
  '{before:($before[0]|length),after:($after[0]|length),same:($before[0]==$after[0])}'
tail -1 "$E1_EVIDENCE/teardown.log"
```

Expect zero resources before and after, equal inventories, and eight
Terraform resources destroyed. OCI-managed DNS inventory can take time
to converge. The operator guide covers a cleanup failure or residual
inventory.

## Limits and decision

**Slides 8–11.** The first integration attempt encountered the inherited
Assurance zone when it tried to create a disposable zone. Cleanup restored
the starting inventory. The current runner discovers and reuses an
existing covering zone. Its live Assurance recipe lacks the public-subnet
denial policy, so the runner records `subnet-denial-policy-absent` and
checks the subnet and VNIC privacy directly. OCI retains inline Run
Command text and responses for seven days, so the runner uses a synthetic
token.

PBI-030 is Done on the [progress board](../../PROGRESS_BOARD.md).
[E.2](../../PLAN.md#sprint-e2---validate-cross-ad-volume-group-replication-and-activation)
takes the next planned item, [PBI-031](../../BACKLOG.md#pbi-031-validate-cross-ad-volume-group-replication-and-activation),
for native volume-group replication, activation and marker recovery.
The [handover record](sprint_E.1_handover.md) records the live
demonstration and the Product Owner's acceptance. The PowerPoint
captures the status at the time of the demonstration.
