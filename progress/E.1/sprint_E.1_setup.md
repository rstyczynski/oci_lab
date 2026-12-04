# Sprint E.1 setup

## Approved scope

On 2026-12-04 the Product Owner selected a disposable private landing
zone and one VM smoke check. E.1 validates Security Zone enforcement,
zero public IPs, Run Command and verified teardown under `ocs1`.
The [sprint plan](../../PLAN.md#sprint-e1---validate-the-disposable-private-landing-zone)
and [accepted landing-zone design](sprint_E.1_design.md) own the current
scope. E.2 validates native volume group recovery, followed by FSDR in
E.3. The initial setup below
records the context before that decision.

## Initial contract

E.1 is the active managed sprint. New work and regression both use smoke, unit and integration gates. The objective is to validate the private cross-availability-domain crash failover of one Linux VM in one OCI region. The [sprint plan](../../PLAN.md#sprint-e1---validate-private-cross-ad-crash-failover) owns the assignment, the [SRS](../../docs/srs.md#release-scope-and-acceptance) owns release acceptance, and the [approved test profile](../../docs/test-profile.md) owns the planned command interface.

The Product Owner selected OCI CLI profile `ocs1` and the compartment named `rstyczynski` as the root of the experiment. Read-only OCI lookup on 2026-12-04 confirmed that the compartment is active and directly below the tenancy root. A read-only availability-domain query returned three domains in Frankfurt (`eu-frankfurt-1`). These checks establish visibility. Live readiness still depends on the selected child compartment, scoped operator and service permissions, the Cloud Guard reporting region, quotas, available capacity and successful guest command execution. The Product Owner selected OCI Compute Run Command and disposable infrastructure for guest verification.

The implementor owns the design, reproducible tests, evidence and teardown of run-owned resources. The Product Owner approves the managed design and PBI-011 decomposition before test skeletons or construction. An OCI administrator supplies the authorized sandbox and service permissions. The [E.1 design](sprint_E.1_design.md) records the proposed sandbox boundary. Live changes require an authorized fixture and approved run scope.

## Initial analysis

**PBI-011** delivers a runnable prototype. Provisioning, recovery execution and teardown have different dependencies and failure modes, so the design proposes independently reviewable children with separate evidence. **PBI-012** uses the prototype to test Security Zone enforcement, replica readiness, standby placement, private guest access, marker recovery and cleanup. The report will record an observation or remaining work for every material assumption.

**PBI-013** reviews UC-01, UC-02 and UC-05 against observed behavior and updates the SRS when evidence exposes a gap. **PBI-014** uses the same evidence to update the architecture baseline, including failed assumptions, ownership and recovery constraints. Both depend on PBI-012 evidence.

**PBI-017** exercises the integrated path twice unattended, with verified teardown after each run and a clean rebuild between them. The optional console-trigger exercise follows those runs. A native limitation requiring manual intervention goes to the Product Owner with its evidence and impact on the acceptance criterion.

The [accepted Inception baseline](../I.1/sprint_I.1_documentation.md) supplies the requirements, candidate topology and approved test interface. Local version checks confirmed Terraform 1.16.1 and OCI CLI 3.63.0. The checkout has no existing lab implementation or executable lab test suite. E.1 will establish the first Terraform and runner test baseline within the published interfaces. The design is ready for review, with live prerequisites and provisional deployment choices recorded in the design.
