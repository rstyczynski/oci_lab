# E.7.1 live experiment record

## Result and configuration

PASS: one fresh unattended native drill, original recorder exit 0, with one Start Drill and one Stop Drill. All accepted live criteria passed. YOLO/FAST, Time limit none, Test none and Regression none remained unchanged. A1/A2/A3 and B1/B2/B3 are not selected, not passing automated suites. No new test skeletons, synthetic or altered-report cases were executed. [Design](sprint_E.7.1_design.md) owns the acceptance mapping; [walkthrough](sprint_E.7.1_increment_demo.md) owns all six direct native stages and expected outcomes.

## PBI-037 acceptance evidence

Fresh exact local reports passed for both independently discovered private guests: all 37 bytes matched the local expected marker. The source seeded/fsynced its boot-volume file and the standby read its own replicated file. Run/identity/AD, freshness, private VNICs and NoPublicAccess bucket checks passed. Another primary proof followed the drill comparison. [Native receipt](tests/native_run_receipt.json) retains sanitized outcomes, with raw accepted bodies/metadata outside Git. A trusted guest publisher supplies this evidence; no separate guest attestation is claimed.

Native Start and Stop Drill each succeeded once. The drill guest terminated; exact non-history resource identities returned to the pre-drill baseline; original ACTIVE roles, AVAILABLE replica and a normal protection precheck passed. Native/proof archives contain 43 log objects (244867 bytes) and 124 proof objects (40796 bytes), with every downloaded size checked before deletion. Final inventory equals the original empty inventory, Terraform managed state is empty, the inherited zone summary is unchanged and the exclusive child lock was released.

The current walkthrough has 630 lines and six stages, compared with E.7's 1013 lines and sixteen stages (37.8% fewer lines). This measures the delivered text, not engineering effort or cloud performance. No production source changed. [Command provenance](tests/command_provenance.json) confirms each current executable stage matches the admitted block from this actual run.

## Timing and interpretation

Replica readiness observation took 468.000 seconds, from 2026-12-07T07:22:10Z to 2026-12-07T07:29:58Z. The poll log shows PROVISIONING/no sync, then AVAILABLE with an older sync, then an observed sync newer than the source checkpoint. The final accepted sync timestamp is retained in the poll log. These timestamps explain the gate condition and observation interval; they do not establish the service's internal cause of delay.

Native Start Drill ran 199.230 seconds by start/end timestamps; OCI's separate duration field is 215 seconds. Native Stop Drill ran 308.375 seconds by timestamps; its duration field is 315 seconds. Retain both definitions rather than treating them as interchangeable. Native group durations and inter-group/edge gaps are in the timing receipt; their internal causes remain unproven.

The drill guest's first accepted object was created 185.513 seconds after native Start began. Both first exact comparisons completed after 218.052 seconds from native start, or 236.906 seconds from local submission. The primary supplied another fresh exact report after the drill comparison. The proof receipt separates guest observation, Object Storage creation and local verifier acceptance. Guest/service clock calibration is unmeasured.

From native Stop start, temporary-resource removal was observed after 334.576 seconds and normal protection after 401.576 seconds. Final archival/teardown after readiness took 659.000 seconds. Exact final cleanup passed at 2026-12-07T07:58:11Z. Original-entry-to-cleanup elapsed was 2361.000 seconds, including 200.000 seconds before the replica wait. These are one-run observations, not recovery objectives.

The inherited recorder resets live-started-at after consolidated stage 1. The separately preserved experiment-started-at and stage history retain the original 07:18:50 UTC entry, so experiment_total_seconds includes provisioning. The inherited whole_journey_seconds field begins after stage 1 and must not be used for total provisioning-to-cleanup time. No operation was repeated to repair or improve a measurement.

## Execution and reproduction

Follow the [walkthrough](sprint_E.7.1_increment_demo.md) in one Bash session using the approved protected fixture and native tools. Its individual assertions establish acceptance directly. The private rehearsal recorder reused the qualified E.7 extraction/checkpoint logic against the six current stages and required no operator interaction or cloud recovery. Its local locator is `${TMPDIR}/oci-e71-native.path`; the recorder's demo.path locates protected raw evidence. The recorder itself is a private execution aid, not a new product entry point or separate test suite.

OCI CLI 3.63.0, Terraform 1.16.1 and locked provider 9.15.0 match the qualified path. Python 3.14.7 and jq 1.8.2 were observed. Setup scope/empty baseline, privacy, source data, replica freshness, native prechecks, transitions, temporary cleanup, archive sizes and final equality all ran in this same fresh lab. No Run Command request, native submission retry, repeated transition or second experiment was needed.

## Artifacts

[Timestamped experiment log](experiment_20261207_071850.log), [Native outcome](tests/native_run_receipt.json), [UTC timing and group arithmetic](tests/timing_breakdown.json), [replica deciding observations](tests/replica_readiness.jsonl), [native session history](tests/native_session_history.log), [source checkpoint](tests/source_checkpoint.json), [command provenance](tests/command_provenance.json). Original block stdout/stderr, native responses, fixture, plans/state, accepted reports and archives remain protected outside Git. Final document/presentation checks are retained with the documentation audit.

## Verification limits

One approved image/region/AD pair, trusted publisher and checkpoint availability. No continuous application availability, production recovery objective, invoice cost, independent human usability or calibrated-clock guarantee. Historical E.7 qualification supports component reuse only. The shorter text does not isolate a cause for any change in native timing. Native PowerPoint window access was unavailable; the handover states the current rendered/package checks and reused layout evidence without claiming fresh native application inspection.
