# One project-wide bug register

Status: locally registered proposal; downstream override applied by explicit
Product Owner request. Upstream acceptance, release scope and publication are
pending. No PR, push, tag or method-pin change is requested or performed.

## Origin and verified baseline

Source: oci_lab Product Owner direction, 2026-12-07. Originating method commit:
`34bcb07491218282e8c10ea0037832a0d086743d`. Project HEAD at preparation: `348cf30fc65ff555063ca18410502ee249db957a`; local changes exist.
Verified the contribution guide through the GitHub API on 2026-12-07. It selects
`release/2.7.0` as the active intake branch and names no successor. Latest published
release is 2.7.0 (2026-12-05); its annotated tag object is
`f288af49cec69d2f48d4187366c2d50b9d5b83d5`, resolving to `34bcb07491218282e8c10ea0037832a0d086743d`.
The remote intake tip and separate checkout also resolve to `34bcb07491218282e8c10ea0037832a0d086743d`. Thus the
verified intake tip has no unreleased commits beyond that release baseline.

A separate local upstream checkout contains this record under
`proposals/project-wide-bug-register/`; its locator is retained privately. This
project directory is the durable review copy. Submitted shareable files under
files/ contain generic rules and a candidate unified patch, not project bug
records, native IDs, credentials or private execution evidence.

## Selectable changes and compatibility

C1 — Central authority and global identity: root BUGS.md replaces the documented
sprint-local storage contract, with stable unique IDs and metadata-based origins.
Classification: MAJOR, because existing projects/adapters must migrate a supported
artifact format/location. Acceptance: one maintained register, no duplicate IDs,
no lost defect/evidence and correct aliases/allocator.

C2 — Direct bug-only sprint assignment and post-closure routing: retain an
existing bug as a bug, link it directly in PLAN/board and preserve Done origin
history; promotion remains conditional. Classification: MINOR considered alone;
depends on C1 in this candidate. Acceptance: assign/reassign an existing bug with
no duplicate PBI or implicit reopening and reconcile canonical ownership/status.

C3 — Legacy redirects, adoption and bootstrap alignment: preserve old source
anchors and update reporting/manager/sprint/bootstrap entry points together.
Classification: MAJOR as part of C1's required migration, not an independent
breaking behavior. Acceptance: clean patch application and all old/new evidence
links resolve; installed adapters cannot reintroduce a second authoritative list.

The full candidate therefore suggests provisional version 3.0.0 from the verified
2.7.0 baseline. This is classification, not permission to create a release. The
maintainer must decide selection, compatibility strategy, final version and exact
release branch point, and approve a verified release commit before tagging.

## Files and evidence

[Candidate method patch](files/method.patch) updates the bug command/policy,
manager registration, sprint command/definition, general/adoption rules and
bootstrap AGENTS/BUGS template and the four affected Codex adapters. [Policy text](files/project-wide-bug-policy.md)
is the independently readable submitted behavior. [Migration and acceptance](files/migration-and-acceptance.md)
defines adoption/verification checks. Downstream uses root RUP_patch.md to apply
the rule while its pinned method remains unchanged.

The downstream migration inventories 25 existing defects, preserves legacy
anchors and historical raw evidence, and schedules its existing checkpoint defect
by one global ID. Validation results are recorded locally; none proves a code
fix or a fresh cloud/human experiment. The upstream patch must receive its own
method/adoption tests during approved release implementation.

## Downstream application verification

The project’s [local application receipt](local-application.json) records migration
counts, anchor/link checks, direct bug assignment, installed-adapter alignment and
clean application of the candidate to baseline copies. This receipt is local
project evidence, not part of the shareable upstream submission; only README and
files/ are registered in the separate upstream proposal checkout.
