# E.4.2 independent operator runbook

## Roles and starting conditions

The operator is an engineer who did not carry out E.4 or E.4.1. The operator reads this runbook, reviews the outputs, and executes each command in a dedicated local Terminal opened in the checkout. Codex coordinates from the sprint session. It issues the numbered instructions, watches receipts, records observations and handles sprint decisions in YOLO mode.

Start after E.4.1 closes and its teardown is verified, with E.4.2 active in [PLAN](../../PLAN.md). Use a fresh, approved private disposable OCI child under the inherited Security Zone and two availability domains. Have Bash, Python 3.10+, OCI CLI, jq, Terraform and Git available. Obtain the OCI API-key profile, regional All Services service name and absolute path of the approved fixture through the local lab owner. The [fixture schema](../E.1/user_manual.md#prepare-the-fixture) and [E.4 runtime configuration](../E.4/sprint_E.4_increment_demo.md#configuration) define the required inputs, including the approved cost estimate, bounded guest timeout and private evidence directory outside Git.

The [native walkthrough](../E.4/sprint_E.4_increment_demo.md#stage-1-configure-one-protected-session) shows the underlying command bodies. The numbers below match its 27 stages. Each command runs the first Bash block of that stage unchanged, with the additional local plan check at step 04 and interactive review at steps 04, 24 and 26. The walkthrough's conditional recovery examples are available when their stated conditions apply. Times and results printed in the historical walkthrough are from earlier runs.

## Coordinator setup

Use the repository's RUP sprint workflow. Before inviting the operator to start, run A1 and A2 and retain their logs. The smoke script checks the pinned Terraform provider, native CLI availability and shell and Python syntax. The unit test exercises the evidence validator against synthetic cases.

```bash
bash tests/smoke/test_transitions.sh
python3 -B tests/unit/test_transition_evidence.py
```

In the coordinator session on the same host and account as the operator Terminal, create one private directory per attempt. Retain its printed path in the sprint checkpoint and provide it to the operator locally.

```bash
e42_session=$(umask 077; mktemp -d "${TMPDIR:-/tmp}/oci-e42.XXXXXXXX")
printf '%s\n' "$e42_session"
```

Open a new Terminal session at the checkout for the operator. Send **“Run step 00 from the E.4.2 operator runbook”** and the private session path. Watch `events.log` in that directory for `step=00 ready`. Then issue **“Run step 01”** and release 01. Continue one step at a time after the preceding `completed` receipt. The Terminal displays the released number and waits for the operator to paste its command. Keep the written instruction to the step number and expected result. Record any additional guidance as assistance.

To release a step, set the exact next number in the command below and run it from the coordinator session. Publish the release by atomic rename so the Terminal can read a complete instruction. When a tool starts a fresh shell, restore `e42_session` from the saved private path first.

```bash
e42_next=01
printf '%s\n' "$e42_next" > "$e42_session/next-step.tmp"
mv "$e42_session/next-step.tmp" "$e42_session/next-step"
```

After each instruction, keep the sprint session active and check the receipt file at a bounded interval, such as 30 seconds. Remain waiting for the operator as long as needed, including while a native OCI wait is running. Use the private evidence when a started command needs diagnosis. During an ordinary wait, keep the same attempt and step. If a command fails or the Terminal disconnects, issue R1 and continue coordinating recovery. Never use a final result or a launcher retry to handle an ordinary operator wait. Handle dependent actions only after the prior result is observed and verified. Do not execute OCI steps for the operator, ask the Product Owner for routine approvals, or start a second run.

If the coordinator restarts, recover the original private session path, read its receipts and check whether the operator Terminal still has a live command. Continue watching the existing session and release the first uncompleted step only when its prerequisites are verified. An interrupted Codex chat status alone says nothing about the Terminal process. The operator runner waits at the next release boundary even if the coordinator is temporarily unavailable.

Record UTC step receipts, native execution IDs and timestamps in protected storage. Record start-to-guest and start-to-restored-protection intervals separately, using exact comparison and protection checkpoints where available. Label an interval derived from a step boundary or guest-agent completion as such. Record time spent waiting for operator input separately where the clocks allow it. Keep raw output, fixture values, profile names, OCI identifiers, state and evidence paths in protected storage. Record operator eligibility, unclear instructions, unexpected results, assistance and repairs in the sanitized sprint record. Step-number prompts are part of the planned procedure. Record any departure from it.

## Copy/paste commands for the operator

At each prompt, paste the single line under the matching step and press Return. Keep the same Terminal and wait for the next number. The runner reports UTC `started` and `completed` receipts in the private session directory for Codex. For steps 04, 24 and 26, inspect the displayed or retained plan or ledger, then type `reviewed` if it matches the stated checks, or `hold` if anything is unclear. Report any unexpected result or assisted action to Codex with the step number and a sanitized summary.

### Step 00. Start the operator session

From the dedicated checkout Terminal, start the runner. It extracts the native blocks into the private session directory, records their source hash, verifies syntax, and executes them in one Bash process as you enter the released step numbers. It retains native state across steps and exits on a failed assertion before further dependent steps. Enter the private session path supplied by Codex at the prompt.

```bash
bash "$(git rev-parse --show-toplevel)/progress/E.4.2/operator_steps.sh"
```

### Step 01. Configure the lab

Enter the approved API-key profile, service name and fixture path at the prompts. The step validates the fixture, acquires the exclusive child lock and prints the protected evidence directory.

```text
step 01
```

### Step 02. Verify scope and inherited policy

Check the approved active parent and child, distinct availability domains and the covering Security Zone.

```text
step 02
```

### Step 03. Verify the starting inventory

The baseline must contain no lab resources. Any inherited policy identities are preserved.

```text
step 03
```

### Step 04. Review the saved create plan

Terraform saves a plan and prints its proposed changes. Review all 13 managed creates: the expected private lab topology, replication and FSDR resources, approved child and run ownership. Confirm there are no other managed changes. Enter `reviewed` or `hold` at the Terminal prompt.

```text
step 04
```

### Step 05. Provision the private lab

Apply the exact reviewed plan and verify the private subnets and source VNIC.

```text
step 05
```

### Step 06. Write the source marker

Write and flush the source marker through OCI Compute Run Command.

```text
step 06
```

### Step 07. Verify the source marker

Read the source marker back and record the successful write time for the freshness check.

```text
step 07
```

### Step 08. Verify replica freshness

Wait for an available standby replica with a native sync strictly newer than the verified source write. The source stays up while this wait runs.

```text
step 08
```

### Step 09. Run the Failover precheck

Verify the native plan and require the correlated precheck to succeed.

```text
step 09
```

### Step 10. Simulate the crash and execute Failover

Stop the scoped source VM and wait for the submitted native Failover execution to succeed.

```text
step 10
```

### Step 11. Inspect Failover execution groups

Inspect the native execution groups and retain their step and log details.

```text
step 11
```

### Step 12. Check the recovered guest

Identify the running recovery guest in the standby AD, verify its private VNIC and request the marker read.

```text
step 12
```

### Step 13. Verify the recovered marker

Wait for the guest agent and compare the recovered bytes with the original marker.

```text
step 13
```

### Step 14. Prepare crash failback

Reconcile the old primary, reverse replication and map the movable VNIC to the original private subnet while the recovered primary remains up.

```text
step 14
```

### Step 15. Verify crash return readiness

Write and verify a distinct marker, wait for a strictly newer reverse replica and pass the return precheck.

```text
step 15
```

### Step 16. Execute crash failback

Run the prechecked native return Switchover and verify the original roles, private placement and exact post-crash marker.

```text
step 16
```

### Step 17. Verify restored protection

Require current opposite-AD replication and successful normal Switchover and Failover prechecks.

```text
step 17
```

### Step 18. Start and verify the isolated drill

Run Start Drill and verify that both the current primary and isolated standby guest return the expected data through independent guest commands.

```text
step 18
```

### Step 19. Stop and verify the drill

Run Stop Drill, verify removal of temporary resources against the pre-drill inventory and recheck normal protection.

```text
step 19
```

### Step 20. Execute the outward planned move

Run the outward Switchover and verify exchanged roles, private standby-AD placement and the exact marker.

```text
step 20
```

### Step 21. Execute the planned return

Write and verify the newest marker, wait for a strictly newer reverse replica and run the prechecked return Switchover.

```text
step 21
```

### Step 22. Verify the final guest and protection

Verify original roles and private placement, the exact new marker, current opposite-AD replication and both normal protection prechecks.

```text
step 22
```

### Step 23. Archive native evidence

Save native execution, group and membership records and archive the referenced log objects before teardown.

```text
step 23
```

### Step 24. Review the exact cleanup ledger

Check that every live deletion candidate matches this run's owned membership or boot-volume lineage, the approved child and ADs, and exclusion from the starting baseline. Review the protected `live-guests.json`, `live-volume-groups.json` and `live-boots.json` and their counts. Enter `reviewed` or `hold`.

```text
step 24
```

### Step 25. Remove the tracked native resources

Disassociate this run's pair, remove only the approved ledger entries, and delete only archived log objects.

```text
step 25
```

### Step 26. Review the saved destroy plan

Review the exact Terraform plan printed in Terminal. Allow only no-ops or deletion of tracked identities with the required ownership and scope. Enter `reviewed` or `hold`.

```text
step 26
```

### Step 27. Apply the saved teardown and verify the baseline

Apply the reviewed destroy plan. Verify empty managed state, exact baseline inventory, unchanged inherited zone and release of the child lock.

```text
step 27
```

### Step 28. Qualify retained evidence

The integration checker reads the saved native responses and verifies all four cases and cleanup without submitting OCI commands. Codex records the result and completes the applicable sprint review and handover after verifying the evidence.

```text
step 28
```

## R1. Hold and diagnose a failed or disconnected step

Give Codex the step number, whether Terminal returned to the shell prompt, and the sanitized error or symptom. Keep the original private session, native evidence, Terraform state and lock. Codex inspects the last receipt and correlated native results, identifies any request still in flight, then issues the next recovery instruction. A timeout alone does not establish that OCI rejected a request. During that check, wait for Codex to issue R2.

To show the local receipt tail after the runner has returned to the shell prompt, paste the following and enter the same private session path. This reads local progress only.

```bash
printf 'Original coordinator session directory: '
IFS= read -r e42_session
tail -n 12 "$e42_session/events.log"
```

## R2. Run the specified recovery block

Use only the recovery block and starting point named by Codex. For an ambiguous initial Terraform apply, use the [stage 5 recovery procedure](../E.4/sprint_E.4_increment_demo.md#recover-a-closed-connection-during-initial-apply) only after inspecting the original state and native work requests. For the specific final Switchover precheck failure, use the [stage 22 recovery procedure](../E.4/sprint_E.4_increment_demo.md#failed-final-protection-precheck-recovery) only after confirming its failure condition and current replica freshness. These are conditional copy/paste blocks. A failed worker cannot be advanced by changing `next-step`. If manual recovery is needed, continue in the reconciled shell and same lab from the exact published block or command Codex identifies. Record the original failure, assistance, repair and subsequent evidence even when the journey ultimately succeeds.
