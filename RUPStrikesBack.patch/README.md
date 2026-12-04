# RUP Strikes Back Local Patch

This directory is the project-local adoption layer for the `RUPStrikesBack`
Git submodule. The submodule remains the source for the generic delivery
method; this package supplies the local policy and bootstrap materials.

## Bootstrap the method

For a new project without this wrapper, use the
[2.4.0 bootstrap prompt](https://github.com/rstyczynski/RUPStrikesBack/blob/2.4.0/bootstrap/BOOTSTRAP_PROMPT.md).
It pins the submodule to the `2.4.0` release tag and installs the generic
overlay from `bootstrap/project/`. For an existing installation, use the
[2.4.0 upgrade guide](https://github.com/rstyczynski/RUPStrikesBack/blob/2.4.0/UPGRADE.md).

When this wrapper is already installed, ask Codex from the project root to
read and execute `RUPStrikesBack.patch/BOOTSTRAP_PROMPT.md`.

```md
bootstrap

@RUPStrikesBack.patch/BOOTSTRAP_PROMPT.md

Read and execute this bootstrap prompt.
```

The local bootstrap flow works as follows.

1. Confirms that the project is a Git repository and preserves an existing
   `origin` remote.
2. Adds the `RUPStrikesBack` submodule at the `2.4.0` release or inspects
   the existing submodule without advancing its pin.
3. Reads the pinned method's
   [shared Codex rules](../RUPStrikesBack/rules/generic/codex_adoption.md)
   and the local policy, then overlays `RUPStrikesBack.patch/bootstrap/`
   onto the project root, including `.agents/`.
4. Stops if a non-bootstrap project artifact would be overwritten, so the
   Product Owner can decide how to handle the conflict.
5. Commits only the method, local wrapper, and generic bootstrap artifacts.
   A local-only instruction skips remote repository creation and all pushes;
   otherwise it pushes the current branch to `origin` without force.

Bootstrap establishes a generic portfolio only. It does not define a product
or execute a sprint. It preselects Sprint 0 with `Status: Progress`, ready for
an explicit Product Owner request.

## Propose a local improvement upstream

Run this in Codex from the root of the downstream project after installing
the 2.4.0 skills. The skill leaves the project's backlog and method pin
unchanged. It registers the proposal in a separate method checkout.
Submission through a proposal-only fork PR is optional.

```text
Use $rup-register-patch to register the following RUP Strikes Back changes.
[List the files, diff, or patch sections to submit.]
Classify the proposal and keep it local for review.
```

The [contribution guide](https://github.com/rstyczynski/RUPStrikesBack/blob/release/2.4.0/CONTRIBUTING.md)
describes the optional submission and maintainer approval workflow.

## Start Sprint 0

Sprint 0 is already marked `Status: Progress` by the bootstrap plan. Ask
Codex explicitly to start Sprint 0 with the `rup-strikes-back` skill,
and supply the initial product intent. Include the intended users, their
problem, desired outcome, and important constraints.

Example:

```text
Start Sprint 0 in managed mode using the rup-strikes-back skill.
Product intent: [Describe the product, intended users, problem to solve,
desired outcome, and important constraints.]
```

Sprint 0 runs in managed mode by default. Codex will seek Product Owner
approval for the product vision (`README.md`) and then for the initial roadmap
and next-sprint proposal. The generic Sprint 0 backlog contains PBI-001
(product vision) and PBI-002 (initial project plan); the Product Owner may
refine that work based on the supplied intent.

## Sprint handover and Product Owner presentation

The mandatory procedure is [P9. Demonstrate each sprint increment at
handover](RUP_patch.md#p9-demonstrate-each-sprint-increment-at-handover). It
covers preparation, a live demonstration, documentation quality review,
Product Owner feedback and the explicit decision preceding sprint closure.
It runs through the `rup-strikes-back` workflow; it is not a separate skill.

Each sprint delivers one current pair in `progress/sprint_N/`:
`sprint_N_increment_demo.pptx` and `sprint_N_increment_demo.md`. The Markdown
is the step-by-step end-to-end walkthrough with real prerequisites, copyable
commands or GUI actions, expected results and matching slide references. The
PPTX starts with an agenda, goals and architecture, uses section dividers,
shows the same journey, explains measurements and failures, enumerates
completed/unfinished PBIs, and ends with conclusions and next decisions.
The sprint user manual and handover record link to that pair. Logs and
captures belong in the sprint's `tests/` directory as supporting evidence.

For example, ask: "Prepare the Sprint 2 Product Owner handover using P9.
Verify the presentation pair and rehearse its complete user journey. Record
remaining limitations and prepare it for my review." Preparation or passing
tests does not record Product Owner acceptance; the live review and decision
must be captured before the normal sprint-close procedure proceeds.

## User preferences

The Product Owner can make a durable writing or presentation preference part
of this project's method. Preferences live in the separate, ordinary Markdown
file [`USER_PREFERENCES.md`](USER_PREFERENCES.md). Open that file to see or
edit them. Ask Codex to record a new preference there in your own words and,
if useful, say which artifacts it applies to. Codex should show the file
change for review and apply it to new or revised project artifacts. A later
explicit preference can amend an earlier one.

For example, you can say: “Add to `RUPStrikesBack.patch/USER_PREFERENCES.md`:
use paragraphs with clear headings in Markdown documents; avoid Markdown
tables in narrative reports.” The local [RUP patch](RUP_patch.md#p7-read-the-separate-product-owner-preferences-file)
requires agents to read this file during sprint work. The canonical
four-column progress board remains a table unless you explicitly request a
separate change to that method format.
