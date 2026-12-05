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

Item: PBI-011.2. Severity: high. Status: fixed in code; external effective-policy prerequisite remains open.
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
with real execution logs still requires the pending full crash attempts.
