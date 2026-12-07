# E.7.1 validation assessment

## Decision and criterion

The [accepted design](sprint_E.7.1_design.md) asks whether a shorter presentation of the qualified private-bucket sequence can reproduce Start Drill, exact source/drill local markers, Stop Drill, normal protection and exact teardown in one fresh unattended experiment. [PBI-037](../../BACKLOG.md#pbi-037-validate-unattended-recovery-drill-and-stop-drill) and [PLAN](../../PLAN.md) own scope; [results](sprint_E.7.1_tests.md) owns acceptance evidence; [architecture](../../docs/architecture.md) owns the maintained baseline.

## Conclusions

The experiment passed all accepted outcomes with original exit 0 and no operator assistance or cloud repair. Both private guests supplied exact 37-byte local-file reports, including a primary report after the drill comparison. This second fresh exercise supports reusing private Object Storage verification without a Run Command dependency for this boot-volume drill. It establishes local recovered data and observed checkpoint availability, not continuous workload service or cryptographic attestation.

Native FSDR Start/Stop Drill and the original technology boundaries remain appropriate. Stop Drill restored the exact non-history temporary baseline, original ACTIVE roles and normal protection; the owned ledger and saved Terraform destroy returned to empty inventory/state and preserved inherited policy. The simpler six-stage document can retain the qualified operational guards without a new orchestration framework or auxiliary automated suite. Its 630 versus 1013 lines establish a text reduction only. The experiment does not isolate a reason for timing differences from E.7.

Replica readiness and native transition duration must remain separate measures. The readiness gate waited 468.000 seconds for an observed newer sync despite the earlier AVAILABLE state. The retained polling values explain exactly why it waited and when it advanced. They do not prove an internal replication delay or its cause. Guest proof creation and verifier observation also differ and must not be reported as one service duration.

Replica readiness observation took 468.000 seconds, from 2026-12-07T07:22:10Z to 2026-12-07T07:29:58Z. The poll log shows PROVISIONING/no sync, then AVAILABLE with an older sync, then an observed sync newer than the source checkpoint. The final accepted sync timestamp is retained in the poll log. These timestamps explain the gate condition and observation interval; they do not establish the service's internal cause of delay.

Native Start Drill ran 199.230 seconds by start/end timestamps; OCI's separate duration field is 215 seconds. Native Stop Drill ran 308.375 seconds by timestamps; its duration field is 315 seconds. Retain both definitions rather than treating them as interchangeable. Native group durations and inter-group/edge gaps are in the timing receipt; their internal causes remain unproven.

The drill guest's first accepted object was created 185.513 seconds after native Start began. Both first exact comparisons completed after 218.052 seconds from native start, or 236.906 seconds from local submission. The primary supplied another fresh exact report after the drill comparison. The proof receipt separates guest observation, Object Storage creation and local verifier acceptance. Guest/service clock calibration is unmeasured.

From native Stop start, temporary-resource removal was observed after 334.576 seconds and normal protection after 401.576 seconds. Final archival/teardown after readiness took 659.000 seconds. Exact final cleanup passed at 2026-12-07T07:58:11Z. Original-entry-to-cleanup elapsed was 2361.000 seconds, including 200.000 seconds before the replica wait. These are one-run observations, not recovery objectives.

## Remaining uncertainty and next useful work

No E.7.1 acceptance criterion remains open. Trusted guest reporting, one image/region/AD pair, independent human usability, continuous application consistency/availability, production reliability, invoice cost and clock calibration remain limits. Later storage, database, DNS/load-balancer and cross-region work stays in the already planned later sprints. These observations inform the later Lifecycle Architecture assessment; this sprint does not accept that milestone or authorize the next sprint. [Handover](sprint_E.7.1_handover.md) summarizes the demonstration and current material review.
