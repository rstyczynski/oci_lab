# E.3 bugs

## BUG-1: Moving-instance destination AD unspecified

Item: PBI-011.1. Severity: high. Status: fixed. Verified by final A1 and A2 logs in the test record.
The [red mock apply](tests/red_topology_apply.log) failed the explicit standby AD
assertion while default-off passed. recovery.tf mapped a subnet but omitted
`destination_availability_domain`. Set it to the approved standby AD. This fixes
a configuration gap; no live FSDR failure or recovery is claimed.
The first [plan-only attempt](tests/red_topology.log) could not resolve computed
member values; revised only the recovery test to mocked apply, which creates no
OCI resources, to compare the actual constructed topology.

## BUG-2: E.1's conditional recipe probe was reused for unconditional E.3 acceptance

Item: PBI-011.2. Severity: high. Status: superseded by the explicit
[Product Owner scope decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05).
The following paragraph preserves the earlier checkpoint; it is not a current
policy-change or approval request. Private placement remains mandatory.
The first live E.3 run observed an ACTIVE inherited recipe containing only
`deny load_balancer_with_weak_SSL_communication` and recorded
subnet-denial-policy-absent. E.1 permitted that case; UC-01/NFR-01/PBI-017 do not
waive enforcement for E.3. Qualification was terminated before primary STOP;
owned native failure cleanup is being verified. The shared recipe was preserved.
The in-scope fix adds a pre-apply check of effective inherited private-access
controls. Pure positive/negative policy tests pass; the live read-only rejection
must be verified after teardown. The [external policy decision](sprint_E.3_openquestions.md)
remains required even after the code fix: no check can enable absent shared policy.

## BUG-3: Native Object Storage CLI list envelope differs from synthetic fixture

Item: PBI-011.2. Severity: high. Status: fixed.
The canceled native run's empty object list was `{"prefixes":[]}`. Review found
that nonempty native --all responses use a data array, while the initial synthetic
fixture used data.objects. Added strict normalization of native data arrays,
wrapped objects and the observed empty response to an objects array. Unknown
shapes or missing object metadata fail closed; name/size fields are requested
explicitly. Native execution had not begun and the bucket was empty, so this
run had no FSDR log objects to lose. Updated archive tests cover native-empty,
native-array and wrapped responses before final A1/A2. Live archive correctness
with real execution logs was subsequently verified in both complete repaired-source
attempts: six logs/50,979 bytes each, archived before native state changes.

## BUG-4: Post-failover group state and terminal cleanup work requests

Item: PBI-011.2. Severity: high. Status: fixed; both repaired-source unattended attempts passed.
The following chronology retains the failures and repair; current verification is below.
The scope-revised attempt passed precheck, STOP, native Failover and exact private
guest marker, then disassociation failed because its peer required manual restate.
The success-only CLI waiter hid the terminal failure until read-only inspection.
Original exit 143 is retained after stopping only that failed request's waiter;
no second attempt started. Six logs totaling 50,720 bytes were archived before
state changes. A later successful native role-update request and ACTIVE destination
were observed; the initiating actor is not established by that observation. Our
same-role request using an older ETag returned 412, and a fresh read prevented an
unnecessary retry because the group was already ACTIVE. Cleanup reconciliation,
a guard for this exact post-failover condition and explicit terminal-state handling
are required before two new unattended attempts.

The first repair's native retry passed recovery but rejected the manual-restate
reason at cleanup, returning original exit 1. The native detail was exactly 255
characters and ended inside its group identifier. Full execution identity and the
manual-restate phrase were intact; the guard incorrectly expected a second full
identifier in that free text. The new red/green UT-8 case reproduces truncation
and rejects a foreign execution reason. Full group/run/compartment/peer checks
remain structured and exact. Fresh A1/A2 at 22:58:09 UTC passed. During scoped
reconciliation, the corrected native same-role update returned SUCCEEDED and the
group reread ACTIVE. Automatic two-attempt qualification remains due.

### BUG-4 current verification — 2026-12-06

The [final A3 pair](tests/unattended_qualification_20261206.json) passed original
exits 0/0 on unchanged repaired source, including successful owned native restate,
both-peer ACTIVE checks, successful disassociation, archive byte checks, recovered
resource cleanup, source replication disable, empty state and exact baseline
comparison after each. The two failed original exits remain 143 and 1; both were
exactly reconciled before new admission and are not counted as passes. Runtime
variation is not attributed to the repair or host idle-sleep prevention. No open
product defect remains from these four fold-in findings; final handover still
has its own quality gate.

## BUG-5: Embedded Python indentation in the direct native walkthrough

Item: PBI-017 handover material. Severity: medium. Status: fixed and verified in the completed corrected native journey. Native replica metadata was valid, but the
walkthrough's multiline Python comparison inherited four spaces after its
unindented import line and raised IndentationError. Bash syntax checks did not
compile embedded Python. No source STOP or Failover had been submitted.
The local read-only poll was interrupted; its original shell exit is 130 and
its log is preserved. The child lock and native resources were retained.

Unindented the Python body, compiled every embedded Python command and checked
the actual newer timestamp and an older/equal boundary. Restored only shell
variables/functions from retained native inputs/outputs, independently reread
the exact owned source RUNNING, and reran the corrected direct block successfully
at 00:35:34 UTC. The [comparison receipt](tests/native_timestamp_comparison_20261206.json)
retains compilation, boundary checks and original failed-log hashes. The A1/A2/A3 product source was unchanged and its two original
zero exits remain valid. The corrected native journey subsequently completed all 21 blocks, exact guest
marker and empty state/baseline; its resumed shell exited 0. The interrupted
manual session is not an unattended pass.
