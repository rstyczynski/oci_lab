# oci_lab quickstart

## 1. Create the public GitHub repository

Run these commands from the `oci_lab` project directory if you are setting it up for the first time. The bootstrap uses the public `origin` you create here.

```bash
git init -b main
gh repo create rstyczynski/oci_lab --public --source=. --remote=origin
```

If the directory is already a Git repository, skip `git init`. Preserve any existing `origin`. If this is an existing checkout of `oci_lab`, initialize the recorded submodule with `git submodule update --init -- RUPStrikesBack`, then verify the setup.

## 2. Bootstrap RUPStrikesBack

For a first-time setup, open `oci_lab` in Codex and paste the following prompt. The release's overlay includes hidden adapters and provides a generic portfolio. Review collisions with existing files before applying it. See [local bootstrap policy](RUP_patch.md#p00-establish-the-git-baseline-during-bootstrap) for local-only setup and publication choices.

The root [local method policy](RUP_patch.md) and [Product Owner preferences](USER_PREFERENCES.md) govern work in this project. For upstream proposals, use [rup-register-patch](.agents/skills/rup-register-patch/SKILL.md). The [handover procedure](RUP_patch.md#p9-demonstrate-each-sprint-increment-at-handover) governs sprint reviews.

```text
Initialise RUPStrikesBack following this procedure: https://github.com/rstyczynski/RUPStrikesBack/blob/2.5.1/bootstrap/BOOTSTRAP_PROMPT.md

Preserve the existing public origin.
Push the bootstrap commit to main and set main to track origin/main.
Stop after bootstrap. Wait for my product intent before starting Sprint 0.
```

## 3. Verify the setup

Run these checks from the project directory.

```bash
gh repo view rstyczynski/oci_lab --json url,visibility,defaultBranchRef
git status --short --branch
git config -f .gitmodules --get submodule.RUPStrikesBack.branch
git submodule status
```

Expect `PUBLIC`, `main` as the default branch, a clean working tree with `main` tracking `origin/main`, and an initialized submodule tracking `release/2.5.1`.

## 4. Start the product vision in managed mode

For a fresh bootstrap, check that Sprint 0 is `Progress` with `Mode: managed`
in [PLAN.md](PLAN.md#sprint-0---vision-and-initial-plan). In the `oci_lab`
Codex project, paste this prompt.

```text
Start Sprint 0 in managed mode using the rup-strikes-back skill. Ask me for the product intent for oci_lab before drafting the vision and initial plan.
```

When Codex asks for the product intent, describe who will use the lab, what
they should be able to do, and any firm constraints. For `oci_lab`, the intent
is a repeatable OCI Full Stack Disaster Recovery sandbox for engineers using
one Linux VM. Use Oracle's single-VM recovery pattern and assess where its
published Terraform can be reused.

Review the draft vision in [README.md](README.md#product-vision) and approve
it or request changes. Then review the initial roadmap and proposed Inception
scope. In managed mode, explicitly accept the handover and documentation
after the walkthrough before closing Sprint 0.

The existing project has already completed Sprint 0. Start with the
[accepted vision](README.md#product-vision) and
[roadmap](progress/sprint_0/sprint_0_design.md).

## 5. Continue from the vision to a working sandbox

1. **Inception.** Discuss which scenarios the lab should support and agree on
   observable results for each. Define the engineer's workflow, requirements,
   OCI prerequisites, and candidate architecture. Assess which Oracle
   Terraform assets fit the design and define the test profile.
2. **Elaboration.** Start with a disposable private OCI lab. Check that
   FSDR can recover the Linux VM in the standby availability domain of the
   same region. Use the evidence to refine the architecture and validate
   the following scenarios in the
   [Elaboration plan](PLAN.md#elaboration-validation-plan).
3. **Construction.** Build the repeatable deployment and write the operator
   walkthrough for the agreed scenarios. Verify provisioning, recovery,
   reset, and teardown from a clean starting state.
4. **Transition.** Have an engineer follow the walkthrough in a fresh lab.
   Fix problems they encounter and hand over the sandbox.

When you are ready for [Inception](PLAN.md#sprint-i1---inception-baseline),
have Sprint I.1 set to `Status: Progress` in [PLAN.md](PLAN.md), then ask Codex
to run it explicitly.

```text
Run the initial analysis for Sprint I.1 — Inception baseline — in managed mode using the repo’s rup-strikes-back skill. Follow PLAN.md for the sprint work, the vision in README.md for product scope, and BACKLOG.md for acceptance criteria. Record the initial analysis in the Sprint I.1 setup file and stop before design. Use the repository’s RUPStrikesBack procedures and local patch for the method. Raise any genuine blocker, and record other open questions in the analysis.
```
