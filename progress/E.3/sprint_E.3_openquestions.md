# E.3 policy decision required

Status: Resolved by the Product Owner scope decision below. The earlier
qualification stop and administrator request are historical; they do not block
current E.3 execution.
The [test record](sprint_E.3_tests.md), [SRS](../../docs/srs.md#non-functional-requirements)
and [validation assessment](sprint_E.3_validation_assessment.md) own evidence,
requirements and risk interpretation respectively.

## Historical observed mismatch

The inherited Security Zone is ACTIVE and covers the approved child, but its
recipe contains only `deny load_balancer_with_weak_SSL_communication`.
It does not contain `deny_public_subnets` or the accepted private-exposure controls.
The live run therefore recorded subnet-denial-policy-absent. E.1 allowed that
absence under its narrower acceptance wording; E.3 cannot inherit that exception.
UC-01 requires rejection of a public network configuration and NFR-01 says
“Verify that the Security Zone rejects a public configuration”. PBI-017 requires
a demonstration of Security Zone enforcement. Private Terraform settings alone
cannot demonstrate enforcement by the Security Zone.

The native run created its guarded disposable resources and passed same-region
DR-group/plan creation, then was stopped during the primary guest smoke stage,
before marker preparation, precheck, STOP or Failover. The second attempt did not
start. Existing failure cleanup is retaining native records, disassociating the
owned pair and removing the run. Exact baseline equality was verified at 21:12:31 UTC, and the cleanup lock was
released. Its final outcome is recorded in the test receipt.
No recovery acceptance or clean teardown is inferred before those results exist.

## Historical decision request

Have the tenancy administrator provide a Security Zone configuration for this
approved lab child that enforces deny_public_subnets for the required public-network denial proof, then resume the unchanged crash-recovery acceptance.
The inherited recipe is shared policy outside the approved disposable-resource
mutation scope; this invocation does not authorize changing it for other users.
Alternatively, the Product Owner and administrator can explicitly authorize a
child-scoped Security Zone/recipe change that preserves shared configuration.
Review native nesting/coverage support before applying that alternative.

The agent added and verified an E.3 pre-apply check of the actual effective recipe.
The observed recipe now fails read-only preflight before Terraform initialization
or provisioning. This in-scope fix does not require separate operator permission.
No Product Owner decision is needed for ordinary phase transitions or the existing
scoped tests. The decision concerns the effective shared security policy only.

## Product Owner decision — 2026-12-05

Resolved by explicit Product Owner direction to ignore Security Zone enforcement
and continue E.3. Security Zone rejection is removed from E.3 and PBI-017
acceptance, including UC-01, FR-01 and NFR-01 for this crash-recovery exercise.
Preserve the inherited shared policy and historical E.1/E.2 evidence. The lab
still requires private subnets, zero public guest endpoints, scoped ownership,
synthetic data and exact teardown. No Security Zone denial probe is run by E.3.
The earlier administrator action is no longer a prerequisite. Two complete native
crash-recovery attempts, guest/marker checks and handover remain required.
The [design](sprint_E.3_design.md#security-zone-scope-revision--2026-12-05)
owns the revised validation path; the [SRS](../../docs/srs.md#non-functional-requirements)
and [plan](../../PLAN.md#sprint-e3---validate-fsdr-crash-failover) record the scope.
